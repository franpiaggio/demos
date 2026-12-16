import { createDune } from './renderer.js';

const canvas = document.querySelector('canvas');
const retry = document.querySelector('button');
const duration = 991 / 30;
const chapters = { salida: 0, orbita: 5.6333, descenso: 15.6333, desierto: 22.0833 };
const mobile = matchMedia('(pointer: coarse)').matches;
let dune, seconds = 0, playing = true, previous, drag, ticket;
let pan = 0, tilt = 0, x = 0, y = 0;
let quality = mobile ? .79 : 1, resizeNeeded = true, dirty = true;
let elapsed = 0, frames = 0;
const clamp = (v, limit = 1) => Math.max(-limit, Math.min(limit, v));

function seek(at) {
  seconds = (at + duration) % duration;
  x = y = pan = tilt = 0;
  dirty = true;
  previous = undefined;
}
function locate() {
  const key = location.hash.slice(1);
  seek(Object.hasOwn(chapters, key) ? chapters[key] : 0);
}
function toggle() {
  playing = !playing;
  canvas.setAttribute('aria-label', playing ? 'Pausar Dune' : 'Reanudar Dune');
  previous = undefined;
  resizeNeeded = true;
}
function fail(error) {
  console.error(error);
  cancelAnimationFrame(ticket);
  retry.hidden = false;
}
function adapt(dt) {
  elapsed += dt;
  frames++;
  if (elapsed < 1) return;
  const avg = elapsed / frames;
  const next = avg > .037 ? Math.max(.4, quality * .82) :
    avg < .019 ? Math.min(1, quality * 1.07) : quality;
  if (next !== quality) resizeNeeded = true;
  quality = next;
  elapsed = frames = 0;
}
function animate(now) {
  try {
    const dt = previous === undefined ? 0 : Math.max(0, Math.min((now - previous) / 1000, .1));
    previous = now;
    if (playing) {
      seconds = (seconds + dt) % duration;
      if (!drag) { x *= Math.exp(-3.16 * dt); y *= Math.exp(-3.16 * dt); }
      if (dt > 0) adapt(dt);
    }
    const easing = 1 - Math.exp(-dt * (drag ? 13 : 9));
    const moving = Math.abs(x - pan) + Math.abs(y - tilt) > .00001;
    if (moving) { pan += (x - pan) * easing; tilt += (y - tilt) * easing; }
    if (resizeNeeded) {
      const maxPixels = mobile ? 1060000 : 2073600;
      const ratio = Math.min(devicePixelRatio, Math.sqrt(maxPixels / (innerWidth * innerHeight)));
      const scale = ratio * (playing ? quality : 1);
      dune.resize(Math.max(1, innerWidth * scale), Math.max(1, innerHeight * scale));
      dirty = true;
      resizeNeeded = false;
    }
    if (playing || moving || dirty) {
      dune.draw(seconds, pan, tilt);
      dirty = false;
    }
    ticket = requestAnimationFrame(animate);
  } catch (error) { fail(error); }
}
canvas.addEventListener('pointerdown', e => {
  if (drag || e.button !== 0) return;
  drag = { id: e.pointerId, x: e.clientX, y: e.clientY, pan: x, tilt: y, moved: false };
  canvas.setPointerCapture(e.pointerId);
});
canvas.addEventListener('pointermove', e => {
  if (drag?.id !== e.pointerId) return;
  const dx = e.clientX - drag.x, dy = e.clientY - drag.y;
  if (Math.hypot(dx, dy) > 5) drag.moved = true;
  if (!drag.moved) return;
  x = clamp(drag.pan + dx * 1.86 / innerWidth, 1.3);
  y = clamp(drag.tilt - dy * 1.68 / innerHeight, .96);
});
canvas.addEventListener('pointerup', e => {
  if (drag?.id !== e.pointerId) return;
  if (!drag.moved) toggle();
  drag = null;
});
canvas.addEventListener('lostpointercapture', () => { drag = null; });
canvas.addEventListener('webglcontextlost', e => {
  e.preventDefault();
  cancelAnimationFrame(ticket);
});
canvas.addEventListener('webglcontextrestored', () => {
  previous = undefined;
  resizeNeeded = true;
  ticket = requestAnimationFrame(animate);
});
addEventListener('keydown', e => {
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  if (e.key === ' ' || e.key === 'Enter') {
    e.preventDefault();
    if (!e.repeat) toggle();
  }
  if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') seek(seconds + (e.key === 'ArrowRight' ? 1 : -1));
  if (e.key.toLowerCase() === 'r') seek(0);
  if (/^[1-4]$/.test(e.key)) seek(Object.values(chapters)[Number(e.key) - 1]);
});
addEventListener('resize', () => { resizeNeeded = true; });
addEventListener('hashchange', locate);
document.addEventListener('visibilitychange', () => { previous = undefined; });

async function loadFragment() {
  const response = await fetch('./dune.frag');
  if (!response.ok) throw Error('GLSL ' + response.status);
  return response.text();
}

loadFragment().then(source => {
  dune = createDune(canvas, source);
  locate();
  animate(0);
  previous = undefined;
}).catch(fail);
