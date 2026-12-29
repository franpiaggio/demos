import {model, frame, passes} from './film.js';

const canvas = document.getElementById('scene');
const duration = 44;
const clamp = t => Math.max(0, Math.min(duration, t));
const query = new URL(location.href).searchParams;
const phone = matchMedia('(pointer: coarse)').matches;
let seconds = clamp(Number(query.get('t')) || 0);
let playing = seconds < duration && query.get('pausa') !== '1';
let quality = 1;
let geometry, draw, movie, pending = 0, previous, sample = 0, frames = 0;

function createRenderer(gl) {
  function buffer(data) {
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, data, gl.STATIC_DRAW);
  }
  const vertex = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, vertex);
  gl.bufferData(gl.ARRAY_BUFFER, Float32Array.from({length:8192}, (_,i) => i), gl.STATIC_DRAW);

  // Let the driver compile all the programs while the geometry is generated.
  const programs = passes.map(pass => {
    const program = gl.createProgram();
    for (const [kind, source] of [[gl.VERTEX_SHADER, pass.vert], [gl.FRAGMENT_SHADER, pass.frag]]) {
      const shader = gl.createShader(kind);
      gl.shaderSource(shader, source);
      gl.compileShader(shader);
      gl.attachShader(program, shader);
      gl.deleteShader(shader);
    }
    gl.linkProgram(program);
    return {...pass, program, uniforms:[]};
  });
  if (!geometry) geometry = model();
  for (const p of programs) {
    if (!gl.getProgramParameter(p.program, gl.LINK_STATUS)) {
      const logs = (gl.getAttachedShaders(p.program) || []).map(s => gl.getShaderInfoLog(s));
      throw new Error([p.name, ...logs, gl.getProgramInfoLog(p.program)].join('\n'));
    }
    const n = gl.getProgramParameter(p.program, gl.ACTIVE_UNIFORMS);
    for (let k = 0; k < n; k++) {
      const {name} = gl.getActiveUniform(p.program, k);
      if (name === 'uField') {
        if (geometry.field) {
          gl.useProgram(p.program);
          gl.uniform1i(gl.getUniformLocation(p.program, name), 1);
        }
      } else if (name !== 'uImage' && name !== 'uJoints') {
        p.uniforms.push([name, gl.getUniformLocation(p.program, name)]);
      }
    }
    p.vao = gl.createVertexArray();
    gl.bindVertexArray(p.vao);
    if (p.instanced) {
      gl.bindBuffer(gl.ARRAY_BUFFER, vertex);
      gl.enableVertexAttribArray(2);
      gl.vertexAttribPointer(2, 1, gl.FLOAT, false, 4, 0);
      const data = geometry[p.name];
      buffer(data);
      p.instances = data.length / 8;
      for (let i = 0; i < 2; i++) {
        gl.enableVertexAttribArray(i);
        gl.vertexAttribPointer(i, 4, gl.FLOAT, false, 32, i * 16);
        gl.vertexAttribDivisor(i, 1);
      }
    }
  }

  const tex = gl.TEXTURE_2D;
  function texture(w, h, format, mip) {
    const id = gl.createTexture();
    gl.bindTexture(tex, id);
    const levels = mip ? 1 + Math.floor(Math.log2(Math.max(w,h))) : 1;
    gl.texStorage2D(tex, levels, format, w, h);
    gl.texParameteri(tex, gl.TEXTURE_MIN_FILTER, mip ? gl.LINEAR_MIPMAP_LINEAR : gl.NEAREST);
    gl.texParameteri(tex, gl.TEXTURE_MAG_FILTER, mip ? gl.LINEAR : gl.NEAREST);
    gl.texParameteri(tex, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(tex, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    return id;
  }
  // Static terrain occupies unit 1 for the life of this context. The
  // changing joint atlas and post-process color image share unit 0.
  const {rig, field} = geometry;
  if (field) {
    gl.activeTexture(gl.TEXTURE1);
    texture(field.w, field.h, gl.RGBA8, true);
    gl.texSubImage2D(tex, 0, 0, 0, field.w, field.h, gl.RGBA, gl.UNSIGNED_BYTE, field.pixels);
    gl.generateMipmap(tex);
    gl.activeTexture(gl.TEXTURE0);
  }
  const atlas = texture(rig.width, rig.height, gl.RGBA32F, false);
  const fbo = gl.createFramebuffer();
  const depth = gl.createRenderbuffer();
  const pixelLimit = phone ? 1250000 : 2200000;
  gl.depthFunc(gl.LEQUAL);
  let image, w = 0, h = 0;
  function resize() {
    const x = Math.max(1, canvas.clientWidth);
    const y = Math.max(1, canvas.clientHeight);
    // Resolve the final still at full quality, even after a slower passage.
    const scale = Math.min(devicePixelRatio || 1, Math.sqrt(pixelLimit / (x*y))) *
                  (seconds === duration && !gesture ? 1 : quality);
    const W = Math.max(1, Math.round(x*scale));
    const H = Math.max(1, Math.round(y*scale));
    if (W === w && H === h) return;
    canvas.width = w = W;
    canvas.height = h = H;
    gl.viewport(0,0,w,h);
    if (image) gl.deleteTexture(image);
    image = texture(w, h, gl.RGBA8, true);
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, tex, image, 0);
    gl.bindRenderbuffer(gl.RENDERBUFFER, depth);
    gl.renderbufferStorage(gl.RENDERBUFFER, gl.DEPTH_COMPONENT24, w, h);
    gl.framebufferRenderbuffer(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.RENDERBUFFER, depth);
    if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) {
      throw new Error('Framebuffer incompleto');
    }
  }
  return time => {
    gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
    resize();
    // Only the first tree uses the joint atlas. Scrubbing back into it
    // restores the pose for the requested instant, independent of playback.
    if (time <= 13.1) {
      gl.bindTexture(tex, atlas);
      gl.texSubImage2D(tex, 0, 0, 0, rig.width, rig.height, gl.RGBA, gl.FLOAT, rig.pose(time));
    } else {
      gl.bindTexture(tex, null);
    }
    gl.clear(gl.DEPTH_BUFFER_BIT | gl.COLOR_BUFFER_BIT);
    const values = frame(time,w,h);
    for (const p of programs) {
      if (p.instances === 0 || p.skip?.(time)) continue;
      if (p.name === 'post') {
        gl.bindFramebuffer(gl.FRAMEBUFFER, null);
        gl.bindTexture(tex, image);
        gl.generateMipmap(tex);
      }
      gl.useProgram(p.program);
      gl.bindVertexArray(p.vao);
      for (const [name, loc] of p.uniforms) {
        const v = values[name];
        gl['uniform' + v.length + 'fv'](loc, v);
      }
      if (p.depth) gl.enable(gl.DEPTH_TEST);
      else gl.disable(gl.DEPTH_TEST);
      if (p.blend || p.additive) {
        gl.enable(gl.BLEND);
        gl.blendFunc(gl.SRC_ALPHA, p.additive ? gl.ONE : gl.ONE_MINUS_SRC_ALPHA);
      } else gl.disable(gl.BLEND);
      if (p.noWrite) gl.depthMask(false);
      if (p.instanced) gl.drawArraysInstanced(gl.TRIANGLES, 0, p.count ?? 6, p.instances);
      else gl.drawArrays(gl.TRIANGLES, 0, p.count ?? 3);
      if (p.noWrite) gl.depthMask(true);
    }
  };
}

function schedule() {
  if (draw && !pending && !document.hidden) pending = requestAnimationFrame(tick);
}
function stop() {
  cancelAnimationFrame(pending);
  pending = 0;
  previous = undefined;
  sample = frames = 0;
}
function tick(now) {
  pending = 0;
  if (!draw || document.hidden) return;
  if (playing && previous !== undefined) {
    const dt = Math.min(170, now-previous);
    seconds = clamp(seconds + dt/1000);
    sample += dt;
    // Avoid oscillation near a moving frame-rate threshold.
    if (++frames === 48) {
      if (sample/frames > 44) quality = Math.max(.63, quality*.84);
      sample = frames = 0;
    }
  }
  if (seconds === duration) playing = false;
  previous = playing ? now : undefined;
  try { draw(seconds); }
  catch (error) { fallback(error); return; }
  if (playing) schedule();
}

let attempt = 0;
function syncVideo() {
  const id = ++attempt;
  if (!playing || document.hidden) movie.pause();
  else movie.play().catch(() => {
    if (id === attempt) playing = false;
  });
}
// Seek just inside the last video frame. Some players clear the video
// surface when parked exactly at the end of the media timeline.
function positionVideo() {
  if (!movie?.readyState) return;
  const end = Number.isFinite(movie.duration) ? movie.duration : duration;
  movie.currentTime = Math.min(seconds, Math.max(0, end - 1/120));
}
let view;
function updateVideo() {
  const next=innerWidth >= innerHeight ? 'landscape' : 'fallback';
  if (next === view) return;
  const src = next === 'landscape' ? './wide.mp4' : './tall.mp4';
  if (view && movie.readyState && seconds !== duration) seconds = movie.currentTime;
  view=next;
  movie.src=src;
  syncVideo();
}
function fallback(error) {
  if (error) console.warn(error);
  stop();
  draw = null;
  if (movie) return;
  // The video copy is consulted only if live rendering fails.
  movie = document.createElement('video');
  movie.muted = movie.defaultMuted = movie.playsInline = true;
  movie.loop = false;
  movie.setAttribute('aria-label', canvas.getAttribute('aria-label'));
  movie.preload = 'auto';
  movie.onloadedmetadata = positionVideo;
  movie.onloadeddata = () => { canvas.hidden = true; };
  movie.disablePictureInPicture = true;
  movie.controls = false;
  movie.onended = () => {
    if (movie.ended && seconds !== duration) seek(duration);
  };
  document.body.append(movie);
  updateVideo();
}
function init() {
  if (movie || draw) return;
  if(query.get('video')==='1')return fallback();
  try {
    const gl = canvas.getContext('webgl2', {alpha:false, antialias:false, depth:false, stencil:false});
    if (!gl) return fallback();
    draw = createRenderer(gl);
    schedule();
  } catch (error) { fallback(error); }
}
canvas.addEventListener('webglcontextlost', e => { e.preventDefault(); fallback(); });
canvas.addEventListener('webglcontextrestored', init);
document.addEventListener('visibilitychange', () => {
  stop();
  if (movie) syncVideo();
  else schedule();
});
addEventListener('resize', () => movie ? updateVideo() : schedule());
const clock = () => movie?.readyState && seconds < duration ? clamp(movie.currentTime) : seconds;
function play(state) {
  playing = state && seconds < duration;
  previous = undefined;
  if (movie) syncVideo();
  else schedule();
}
function seek(t) {
  seconds = clamp(t);
  previous = undefined;
  if (seconds === duration) playing = false;
  if (movie) {
    if (seconds === duration) syncVideo();
    positionVideo();
  } else schedule();
}
function restart() { quality = 1; seek(0); play(true); }
function toggle() {
  if (clock() === duration || movie?.ended) restart();
  else play(!playing);
}

let gesture, tap;
const distance = (a,b) => Math.hypot(a.clientX-b.clientX,a.clientY-b.clientY);
addEventListener('pointerdown', e => {
  if (e.button || gesture || !e.isPrimary) return;
  e.target.setPointerCapture(e.pointerId);
  gesture = {start:e, time:clock(), moved:false};
});
addEventListener('pointermove', e => {
  if (!gesture || e.pointerId !== gesture.start.pointerId) return;
  const dx = e.clientX - gesture.start.clientX;
  if (!gesture.moved) {
    if (Math.abs(dx) < 7) return;
    gesture.moved = true;
    tap = null;
    play(false);
  }
  seek(gesture.time + duration * dx / innerWidth);
});
function release(e) {
  if (!gesture || e.pointerId !== gesture.start.pointerId) return;
  const {start,moved} = gesture;
  gesture = null;
  if (moved) play(seconds < duration);
  else if (e.type === 'pointerup' && distance(start,e) < 12 && e.timeStamp-start.timeStamp < 500) {
    if (tap && e.timeStamp-tap.timeStamp < 330 && distance(tap,e) < 28) {
      tap = null;
      restart();
    } else {
      tap = e;
      toggle();
    }
  }
}
addEventListener('pointerup', release);
addEventListener('pointercancel', release);
addEventListener('lostpointercapture', release);
addEventListener('keydown', e => {
  if (e.metaKey || e.ctrlKey || e.altKey) return;
  if (e.code === 'Space') { if (!e.repeat) toggle(); }
  else if (e.key === 'ArrowLeft') seek(clock()-1);
  else if (e.key === 'ArrowRight') seek(clock()+1);
  else if (e.key === 'Home' || e.key.toLowerCase() === 'r') restart();
  else return;
  e.preventDefault();
});
// Paint the opening still before generating the valley.
requestAnimationFrame(() => requestAnimationFrame(init));
