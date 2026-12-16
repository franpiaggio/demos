import {webgpu, webgl} from './engines.js';

const worlds = [
  // Slug, etiqueta accesible, aspecto mínimo de cámara, posición en la tira de miniaturas
  ['geminis',  'Géminis',  .59,  7],
  ['calipso',  'Calipso', 1.22,  0],
  ['umbra',    'Umbra',      0,  6],
  ['talasa',   'Talasa',  1.22,  3],
  ['ocaso',    'Ocaso',   1.22,  1],
  ['fractura', 'Fractura',   0,  8],
  ['ignea',    'Ígnea',   1.22,  2],
  ['siroco',   'Siroco',     0,  9],
  ['boreal',   'Boreal',  1.46,  4],
  ['selene',   'Selene',  1.22, 10],
  ['mirador',  'Mirador', 1.22,  5]
].map(([id, name, aspect, slot]) => ({id, name, aspect, slot}));

const byId = id => document.getElementById(id);
const sky = byId('sky');
const still = byId('still');
const stats = byId('stats');
const notice = byId('notice');
const body = document.body;
const query = new URLSearchParams(location.search);
const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));
const duration = 9;
const inputs = new Float32Array(8);
const camera = [0,0,0];
const target = [0,0,0];
let clock = 0, orbit = 0, elapsed = 0;
let paused = false, tour = true, manual = false;
let index = 0, selected = 0, ticket = 0;
let engine, scene, switching = false, gallery = false;
let dirty = true, quality = 1, pixelRatio = 1;
let lastFrame, lastSample, frames = 0, fps = 0;
let prefetch, fadeUI, hideNotice;

for (const [i, world] of worlds.entries()) {
  const button = document.createElement('button');
  button.title = world.name;
  button.className = 'world';
  button.setAttribute('aria-label', world.name);
  const image = document.createElement('span');
  image.style.backgroundPosition = (world.slot * 10) + '% 50%';
  button.append(image);
  byId('worlds').append(button);
  button.onclick = () => choose(i);
  world.button = button;
}

function poster(id) {
  const vertical = id === 'geminis' && matchMedia('(max-aspect-ratio: 4/5)').matches;
  const src = 'stills/' + (vertical ? 'vertical' : id) + '.webp';
  if (still.getAttribute('src') !== src) still.src = src;
}

function visible(show) {
  clearTimeout(fadeUI);
  body.classList.toggle('idle', !show);
  body.classList.toggle('quiet', quiet);
  if (show) progress();
  if (show) fadeUI = setTimeout(() => {
    if (matchMedia('(hover:hover)').matches && document.querySelector('nav:hover, #tools:hover')) return;
    visible(false);
  }, 3200);
}

function toast(message) {
  clearTimeout(hideNotice);
  notice.hidden = false;
  notice.textContent = message;
  hideNotice = setTimeout(() => {
    notice.hidden = !gallery;
    notice.textContent = 'Vista fija · Activá WebGPU o WebGL 2 para mover la cámara.';
  }, 3000);
}

function status() {
  stats.hidden = gallery || byId('info').getAttribute('aria-pressed') !== 'true';
  if (!stats.hidden && engine) {
    const c = engine.canvas;
    const rate = paused ? 'Pausa' : fps ? fps + ' fps' : '…';
    stats.textContent = worlds[index].name + ' · ' + engine.name + '\n' + c.width + ' × ' + c.height + ' · ' + rate;
  }
}

function progress() {
  const value = tour ? Math.min(100, 100 * elapsed / duration) : 100;
  worlds[index].button.style.setProperty('--progress', value.toFixed(1) + '%');
}

function sync() {
  byId('pause').setAttribute('aria-label', paused ? 'Reproducir' : 'Pausar');
  body.classList.toggle('paused', paused);
  byId('tour').setAttribute('aria-pressed', String(tour));
  worlds.forEach((world, i) => world.button.setAttribute('aria-pressed', String(i === selected)));
  progress();
  status();
}

function resize() {
  if (!engine) {
    poster(worlds[selected].id);
    return;
  }
  const {canvas} = engine;
  const w = Math.max(1, sky.clientWidth), h = Math.max(1, sky.clientHeight);
  pixelRatio = Math.min(window.devicePixelRatio || 1, Math.sqrt(2700000/(w*h)), 4096/w, 4096/h);
  const width = Math.max(1, Math.round(w * pixelRatio * quality));
  const height = Math.max(1, Math.round(h * pixelRatio * quality));
  if (canvas.width !== width || canvas.height !== height) {
    canvas.width = width;
    canvas.height = height;
    dirty = true;
  }
  status();
}

function render() {
  if (!engine || !scene) return;
  const {canvas} = engine;
  const w = canvas.width, h = canvas.height;
  const aspect = worlds[index].aspect;
  const view = aspect ? Math.min(h, w/aspect) : h;
  inputs.set([w, view, clock, (h - view)*.5, ...camera, orbit]);
  engine.draw(scene, inputs);
  dirty = false;
}

function sample(now) {
  frames++;
  const period = now-lastSample;
  if (period < 1050) return;
  fps = Math.round(1000*frames/period);
  const old = quality;
  if (!paused && !switching) {
    if (fps < 29) quality = Math.max(.42, quality * (fps < 16 ? .72 : .88));
    if (fps >= 54) quality = Math.min(1, quality * 1.08);
  }
  if (quality !== old) resize();
  lastSample = now;
  frames = 0;
  status();
}

function tick(now) {
  requestAnimationFrame(tick);
  const dt = Math.max(0, Math.min(.12, (now - (lastFrame ?? now))/1000));
  lastFrame = now;
  if (document.hidden || (!scene && !gallery)) return;

  if (!paused) {
    clock += dt;
    if (!manual) orbit += dt;
    if (tour && !switching) {
      elapsed += dt;
      if (!quiet || !body.classList.contains('idle')) progress();
      if (elapsed >= duration) select((index + 1) % worlds.length);
    }
    dirty = true;
  }
  if (gallery) return;
  for (let k = 0; k < 3; k++) {
    const delta = target[k] - camera[k];
    if (delta === 0) continue;
    camera[k] = Math.abs(delta)<.0001 ? target[k] : camera[k]+delta*(1-Math.exp(-dt*19));
    dirty = true;
  }
  if (dirty && scene) {
    render();
    if (!paused) sample(now);
  }
}

function warmNext() {
  clearTimeout(prefetch);
  if (!engine || !tour || paused) return;
  prefetch = setTimeout(() => {
    engine?.load(worlds[(index+1) % worlds.length].id).catch(() => {});
  }, 1350);
}

function restore(pose) {
  clock = pose?.t ?? 0;
  orbit = pose?.k ?? clock;
  manual = !!pose?.manual;
  camera.splice(0,3,...(pose?.cam || [0,0,0]));
  target.splice(0,3,...camera);
  elapsed = 0;
  lastFrame = undefined;
  lastSample = performance.now();
  frames = fps = 0;
  dirty = true;
}

function pose() {
  return {t: clock, k: orbit, manual, cam: camera.slice()};
}

async function select(i, state) {
  const serial = ++ticket;
  selected = i;
  switching = true;
  clearTimeout(prefetch);
  const id = worlds[i].id;
  if (!scene) poster(id);
  sync();
  if (!engine && !gallery) return;
  try {
    const next = gallery ? null : await engine.load(id);
    if (serial !== ticket) return;
    index = i;
    restore(state);
    scene = next;
    if (engine) {
      if (!engine.canvas.isConnected) sky.append(engine.canvas);
      resize();
      render();
      still.hidden = true;
    }
    switching = false;
    sync();
    warmNext();
  } catch (error) {
    if (serial === ticket) fallback(error, state);
  }
}

let engines = query.get('motor') === 'webgl' ? [webgl] : [webgpu, webgl];
async function start(state) {
  const make = engines.shift();
  const requested = selected;
  if (make) {
    const canvas = document.createElement('canvas');
    try {
      const next = await make(canvas, error => {
        if (engine?.canvas === canvas) fallback(error, pose());
      });
      engine = next;
    } catch (error) {
      console.debug(error);
      return start(requested === selected ? state : null);
    }
  } else {
    gallery = true;
    body.classList.add('stills');
    notice.hidden = false;
    notice.textContent = 'Vista fija · Activá WebGPU o WebGL 2 para mover la cámara.';
  }
  select(selected, requested === selected ? state : null);
}

function fallback(error, state) {
  console.warn(error);
  ++ticket;
  poster(worlds[selected].id);
  still.hidden = false;
  engine?.canvas.remove();
  engine?.dispose();
  scene = engine = null;
  start(state);
}

function address() {
  const hash = tour ? '' : '#' + worlds[selected].id;
  history.replaceState(null, '', location.pathname + location.search + hash);
}

function readLink() {
  const [id, param] = location.hash.slice(1).split('?');
  const i = worlds.findIndex(w => w.id === id);
  tour = i < 0;
  selected = Math.max(0, i);
  const args = new URLSearchParams(param);
  const num = (key, min, max) => clamp(Number(args.get(key)) || 0, min, max);
  paused = args.has('pause');
  manual = args.has('m');
  return {
    t: num('t',0,86400), k: num('k',0,86400), manual,
    cam: [num('x',-.65,.65), num('y',-.30,.30), num('z',-.35,.8)]
  };
}

function choose(i) {
  tour = false;
  select((i+worlds.length) % worlds.length);
  address();
}

function center() {
  if (gallery) return;
  manual = false;
  target.fill(0);
  sync();
}

function steer(dx,dy,dz) {
  if (gallery || !scene || switching) return;
  if (!manual || tour) {
    tour = false;
    manual = true;
    clearTimeout(prefetch);
    sync();
    address();
  }
  target[0] = clamp(target[0]+dx,-.65,.65);
  target[1] = clamp(target[1]+dy,-.30,.30);
  target[2] = clamp(target[2]+dz,-.35,.8);
}

byId('pause').onclick = () => {
  paused = !paused;
  lastSample = performance.now();
  frames = 0;
  sync();
  warmNext();
};
byId('tour').onclick = () => {
  tour = !tour;
  elapsed = 0;
  if (tour) {
    paused = false;
    center();
  }
  sync();
  address();
  warmNext();
};
byId('info').onclick = function () {
  this.setAttribute('aria-pressed', String(stats.hidden));
  status();
};

const full = byId('full');
const root = document.documentElement;
full.hidden = !(document.fullscreenEnabled || document.webkitFullscreenEnabled);
full.onclick = async () => {
  if (full.hidden) return;
  try {
    if (document.fullscreenElement || document.webkitFullscreenElement) {
      await (document.exitFullscreen || document.webkitExitFullscreen).call(document);
    } else {
      await (root.requestFullscreen || root.webkitRequestFullscreen).call(root);
      visible(false);
    }
  } catch {
    toast('Este navegador no permite pantalla completa.');
  }
};

async function copyView() {
  const url = new URL(location.href);
  url.search = '';
  const at = new URLSearchParams();
  if (scene && !gallery) {
    at.set('t', clock.toFixed(4));
    at.set('k', orbit.toFixed(4));
    if (manual || camera.some(v => v)) {
      at.set('m', '1');
      camera.forEach((v,i) => at.set('xyz'[i], v.toFixed(5)));
    }
    if (paused) at.set('pause', '1');
  }
  url.hash = worlds[index].id + (at.toString() ? '?' + at : '');
  try {
    await navigator.clipboard.writeText(url.href);
  } catch {
    const field = document.createElement('textarea');
    field.style.cssText = 'position:fixed;top:0;opacity:0;user-select:text;-webkit-user-select:text';
    field.value = url.href;
    body.append(field);
    field.select();
    const copied = document.execCommand('copy');
    field.remove();
    if (!copied) return prompt('Enlace a esta vista', url.href);
  }
  toast('Enlace copiado');
}

byId('shot').onclick = () => {
  if (!scene) return;
  const name = worlds[index].id + '-' + Math.round(clock*1000) + '.png';
  render();
  engine.canvas.toBlob(blob => {
    if (!blob) return toast('No se pudo guardar el fotograma.');
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = name;
    body.append(a);
    a.click();
    a.remove();
    setTimeout(() => URL.revokeObjectURL(a.href),30000);
  }, 'image/png');
  byId('shutter').animate([{background:'#fff4'}, {background:'transparent'}], 220);
};

const pointers = new Map();
let anchor, moved = false, lastTap, lastTouch = 0;
let quiet = query.get('cine') === '1';
function gesture() {
  const [a,b] = pointers.values();
  if (!b) return {...a, distance:0};
  return {x:(a.x+b.x)/2, y:(a.y+b.y)/2, distance:Math.hypot(b.x-a.x, b.y-a.y)};
}

sky.onpointerdown = e => {
  if (e.button !== 0 || pointers.size >= 2) return;
  if (e.pointerType === 'touch') lastTouch = performance.now();
  sky.setPointerCapture(e.pointerId);
  pointers.set(e.pointerId, {x:e.clientX,y:e.clientY});
  anchor = gesture();
  moved = pointers.size > 1;
  if (moved) visible(false);
};

sky.onpointermove = e => {
  if (!pointers.has(e.pointerId)) return;
  pointers.set(e.pointerId, {x:e.clientX,y:e.clientY});
  const point = gesture();
  const dx = point.x-anchor.x, dy = point.y-anchor.y;
  if (!moved && Math.hypot(dx,dy)<3) return;
  if (!moved) visible(false);
  moved = true;
  const span = Math.min(sky.clientWidth, sky.clientHeight);
  const scale = 1.65 / span;
  const zoom = Math.log(Math.max(12,point.distance) / Math.max(12,anchor.distance));
  const id = worlds[index].id;
  let angle = 0;
  if (id === 'fractura') angle = -1.32;
  if (id === 'geminis') angle = -1.1 * clamp((1.31-sky.clientWidth/sky.clientHeight)/.75,0,1);
  const c = Math.cos(angle)*scale, s = Math.sin(angle)*scale;
  steer(-dx*c-dy*s, -dx*s+dy*c, zoom);
  anchor = point;
};

function release(e) {
  if (!pointers.delete(e.pointerId)) return;
  if (pointers.size) {
    anchor = gesture();
    return;
  }
  if (!moved && e.type === 'pointerup') {
    const now = performance.now();
    if (lastTap && now-lastTap.time < 330 && Math.hypot(e.clientX-lastTap.x,e.clientY-lastTap.y)<30) {
      center();
      lastTap = null;
    } else {
      lastTap = {x:e.clientX,y:e.clientY,time:now};
      visible(body.classList.contains('idle'));
    }
  } else if (!quiet && !gallery) visible(true);
}
sky.onpointerup = sky.onpointercancel = sky.onlostpointercapture = release;
sky.addEventListener('wheel', e => {
  e.preventDefault();
  const delta = e.deltaY * [1,16,sky.clientHeight][e.deltaMode];
  steer(0,0,-delta*(e.ctrlKey ? .009 : .0013));
  visible(false);
}, {passive:false});

document.addEventListener('pointermove', e => {
  if (!quiet && !pointers.size && e.pointerType === 'mouse' && performance.now()-lastTouch>600) visible(true);
});
byId('overlay').addEventListener('pointerdown', () => visible(true));
document.addEventListener('focusin', e => {
  if (e.target.matches('button:focus-visible')) visible(true);
});
document.addEventListener('keydown', e => {
  if (e.metaKey || e.ctrlKey || e.altKey) return;
  if (e.code === 'Space' && e.target.matches('button:focus-visible')) return;
  const key = e.key.toLowerCase();
  const controls = {' ':'pause', t:'tour', f:'full', i:'info', s:'shot'};
  if (key === 'h') {
    quiet = !quiet;
    visible(!quiet);
  } else if (key === 'arrowright') choose(selected+1);
  else if (key === 'arrowleft') choose(selected-1);
  else if (key === '+' || key === '=') steer(0,0,.1);
  else if (key === '-') steer(0,0,-.1);
  else if (key === 'r') center();
  else if (key === 'c') copyView();
  else if (controls[key]) byId(controls[key]).click();
  else return;
  e.preventDefault();
});
window.addEventListener('resize', resize);
window.addEventListener('hashchange', () => {
  const saved = readLink();
  select(selected,saved);
});
document.addEventListener('visibilitychange', () => {
  lastFrame = undefined;
  lastSample = performance.now();
  frames = 0;
  dirty = true;
});
const initial = readLink();
index = selected;
poster(worlds[index].id);
byId('info').setAttribute('aria-pressed', String(query.get('stats') === '1'));
visible(!quiet);
sync();
start(initial);
requestAnimationFrame(tick);
