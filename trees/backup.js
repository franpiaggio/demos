// Same four stops as the flower shader. Map the light level of a rendered
// petal to a channel delta, preserving local detail between stops.
function flowerLUT(base, tint) {
  const rgb = hex => hex.match(/../g).map(s => parseInt(s, 16));
  const src = base.ramp.slice(0, 4).map(rgb);
  const dst = tint.ramp.slice(0, 4).map(rgb);
  const levels = src.map(([r, g, b]) => r + 3 * g + b);
  const delta = new Float32Array(4 * 1276);
  for (let light = 0; light <= 1275; light++) {
    const a = light < levels[1] ? 0 : light < levels[2] ? 1 : 2;
    const f = Math.max(0, Math.min(1, (light - levels[a]) / (levels[a + 1] - levels[a])));
    for (let c = 0; c < 3; c++) {
      delta[4 * light + c] = (1 - f) * (dst[a][c] - src[a][c]) +
                                   f * (dst[a + 1][c] - src[a + 1][c]);
    }
  }
  // Blue sky, dark shoots and the low-chroma bark fall outside the mask.
  const pink = base.id === 'rosa';
  const weight = new Float32Array(65536);
  // Pink petals have more blue than green except at the pale edge.
  // Requiring a red component as well keeps the blue sky untouched.
  if (pink) {
    for (let g = 0; g < 256; g++) {
      const edge = g - Math.max(0, g - 145) * .29;
      for (let b = 0; b < 256; b++) {
        weight[g * 256 + b] = Math.max(0, Math.min(1, (b - edge + 4) / 14));
      }
    }
  } else {
    for (let g = 34; g < 256; g++) {
      const limit = g * .65 + Math.max(0, g - 205) * 1.42;
      for (let b = 0; b < limit; b++) {
        weight[g * 256 + b] = Math.min(1, (limit - b) / (g * .24), (g - 34) / 35);
      }
    }
  }
  return data => {
    for (let i = 0; i < data.length; i += 4) {
      const r = data[i], g = data[i + 1], b = data[i + 2];
      const w = pink
        ? weight[256 * g + b] * Math.min(1, Math.max(0, (r - g - 4) / 37))
        : (r + 9 < g ? 0 : weight[256 * g + b]);
      if (!w) continue;
      const j = (r + 3 * g + b) * 4;
      data[i] += w * delta[j];
      data[i + 1] += w * delta[j + 1];
      data[i + 2] += w * delta[j + 2];
    }
  };
}

export function backup({views, colors, index, color = 0, playing = false, time = 0, onBlocked}) {
  const still = document.getElementById('still');
  const radial = () => views[index].id === 'radial';
  const rose = colors.find(c => c.id === 'rosa');
  const gold = colors.find(c => c.id === 'oro');
  const error = document.getElementById('error');
  const paint = document.createElement('canvas');
  paint.setAttribute('aria-hidden', 'true');
  paint.style.cssText = 'z-index:0;pointer-events:none;opacity:1;display:none';
  document.getElementById('scene').before(paint);
  document.body.classList.add('fallback');
  const ctx = paint.getContext('2d', {alpha:false, willReadFrequently:true});
  let movie, orientation, active = still, attempt = 0, task = 0;
  let x = 0, y = 0, zoom = 1, recolor, last = -1;

  // Scale the uncropped source so panning can reveal the overscan.
  function position() {
    const ratio = active.videoWidth ? active.videoWidth / active.videoHeight :
      still.naturalWidth ? still.naturalWidth / still.naturalHeight : 1;
    const fit = ratio * innerHeight / innerWidth;
    const w = Math.max(1, fit) * zoom, h = Math.max(1, 1 / fit) * zoom;
    const style = {width:w * 100 + '%', height:h * 100 + '%',
      left:(1 - w) * (1 - x) * 50 + '%', top:(1 - h) * (1 + y) * 50 + '%'};
    Object.assign(active.style, style);
    Object.assign(paint.style, style);
  }

  function draw() {
    if (!recolor || !ctx) { paint.style.display = 'none'; return; }
    const video = active === movie;
    if (video ? movie.readyState < 2 : !still.complete || !still.naturalWidth) return;
    const w = video ? movie.videoWidth : still.naturalWidth;
    const h = video ? movie.videoHeight : still.naturalHeight;
    const k = video ? Math.min(1, Math.sqrt(900000 / (w * h))) : 1;
    if (paint.width !== Math.round(w * k)) paint.width = Math.round(w * k);
    if (paint.height !== Math.round(h * k)) paint.height = Math.round(h * k);
    ctx.drawImage(active, 0, 0, paint.width, paint.height);
    const pixels = ctx.getImageData(0, 0, paint.width, paint.height);
    recolor(pixels.data);
    ctx.putImageData(pixels, 0, 0);
    paint.style.display = 'block';
  }

  function stopFrames() {
    if (!task) return;
    if (movie.cancelVideoFrameCallback) movie.cancelVideoFrameCallback(task);
    else cancelAnimationFrame(task);
    task = 0;
  }
  function schedule() {
    if (!playing || !recolor || active !== movie || task) return;
    const update = () => {
      task = 0;
      if (active !== movie || !playing) return;
      if (last !== movie.currentTime) { last = movie.currentTime; draw(); }
      schedule();
    };
    task = movie.requestVideoFrameCallback ? movie.requestVideoFrameCallback(update) : requestAnimationFrame(update);
  }
  function show(source) {
    active = source;
    still.hidden = source !== still;
    position();
    draw();
    schedule();
  }
  function loadStill() {
    error.hidden = true;
    paint.style.display = 'none';
    const poster = radial() ? 'radial-rosa' : views[index].id;
    still.src = './stills/' + poster + '-' + orientation + '.webp?v=5';
    show(still);
  }
  still.onload = () => { if (active === still) show(still); };
  still.onerror = () => {
    if (active !== still) return;
    error.textContent = 'No se pudo cargar esta vista.';
    error.hidden = false;
  };

  function release() {
    ++attempt;
    stopFrames();
    if (!movie) return;
    movie.onloadedmetadata = movie.onloadeddata = movie.onseeked = movie.onerror = null;
    movie.pause();
    movie.removeAttribute('src');
    movie.load();
    movie.remove();
    movie = null;
    last = -1;
  }
  function blocked() {
    if (!playing) return;
    playing = false;
    release();
    show(still);
    onBlocked?.();
  }
  function loadMovie() {
    const clip = movie = document.createElement('video');
    clip.muted = clip.defaultMuted = clip.loop = clip.playsInline = true;
    clip.preload = 'auto';
    clip.setAttribute('aria-hidden', 'true');
    still.before(clip);
    clip.onloadedmetadata = () => {
      if (time > 0) clip.currentTime = time % (clip.duration || 28);
    };
    clip.onloadeddata = clip.onseeked = () => {
      if (clip !== movie || clip.seeking) return;
      error.hidden = true;
      show(clip);
    };
    clip.onerror = blocked;
    const orbit = radial() ? 'radial' : 'oro';
    clip.src = './' + orbit + '-' + orientation + '.mp4?v=5';
  }
  function play(value) {
    playing = value;
    const token = ++attempt;
    if (!value) {
      stopFrames();
      movie?.pause();
      return;
    }
    if (!movie) loadMovie();
    // Stay in the original tap gesture for iOS. A pause or source change
    // can abort the promise and must not be reported as an autoplay block.
    movie.play().catch(() => { if (token === attempt) blocked(); });
    schedule();
  }
  function resize() {
    const next = innerWidth >= .97 * innerHeight ? 'wide' : 'tall';
    if (orientation === next) { position(); return; }
    orientation = next;
    const orbit = !!movie;
    if (orbit) {
      if (movie.readyState) time = movie.currentTime;
      release();
    }
    loadStill();
    if (playing) play(true);
    else if (orbit) loadMovie();
  }
  function mapColor() {
    const base = radial() ? rose : gold;
    recolor = base === colors[color] ? null : flowerLUT(base, colors[color]);
  }
  function setColor(i) {
    stopFrames();
    color = i;
    mapColor();
    draw();
    schedule();
  }
  function camera(dx, dy, scale) {
    x = dx; y = dy; zoom = Math.max(1, scale);
    position();
  }
  function select(i) {
    playing = false;
    release();
    index = i;
    mapColor();
    time = x = y = 0;
    zoom = 1;
    loadStill();
  }
  function destroy() {
    playing = false;
    release();
    still.onload = still.onerror = null;
    still.hidden = error.hidden = true;
    still.removeAttribute('style');
    paint.remove();
    document.body.classList.remove('fallback');
  }
  mapColor();
  resize();
  return {select, play, reset:() => select(index), setColor, camera, resize, destroy};
}
