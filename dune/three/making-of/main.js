import { createDune } from '../renderer.js';

const canvas = document.querySelector('canvas');
const opening = 4;
const duration = opening + 1308 / 30;
const chapters = {
  uv: 0, planeta: 1.4, carguero: 3.75, flota: 15.1,
  descenso: 23.35, dunas: 28.65, gusano: 31.25, ciudad: 38.45
};
const mobile = matchMedia('(pointer: coarse)').matches;
let dune, seconds = 0, playing = true, previous, drag, ticket;
let quality = mobile ? .76 : 1, resizeNeeded = true, dirty = true;
let elapsed = 0, frames = 0;
function seek(at) {
  seconds = (at + duration) % duration;
  dirty = true;
  previous = undefined;
}
function locate() {
  const hash = location.hash.slice(1);
  seek(Object.hasOwn(chapters, hash) ? opening + chapters[hash] : 0);
}
function setPlaying(value) {
  playing = value;
  canvas.setAttribute('aria-label', playing ? 'Pausar el making of' : 'Reanudar el making of');
  previous = undefined;
  resizeNeeded = true;
}
function fail(error) {
  console.error(error);
  cancelAnimationFrame(ticket);
  document.querySelector('button').hidden = false;
}
function adapt(dt) {
  frames++;
  elapsed += dt;
  if (elapsed < 1) return;
  const avg = elapsed / frames;
  const next = avg > .038 ? Math.max(.38, quality * .82) :
    avg < .019 ? Math.min(1, quality * 1.08) : quality;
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
      if (dt > 0) adapt(dt);
    }
    if (resizeNeeded) {
      const maxPixels = mobile ? 1060000 : 2073600;
      const ratio = Math.min(devicePixelRatio, Math.sqrt(maxPixels / (innerWidth * innerHeight)));
      const scale = ratio * (playing || drag?.moved ? quality : 1);
      dune.resize(Math.max(1, innerWidth * scale), Math.max(1, innerHeight * scale));
      dirty = true;
      resizeNeeded = false;
    }
    if (playing || dirty) {
      dune.draw(seconds);
      dirty = false;
    }
    ticket = requestAnimationFrame(animate);
  } catch (error) { fail(error); }
}
canvas.addEventListener('pointerdown', e => {
  if (drag || e.button !== 0) return;
  drag = { id: e.pointerId, x: e.clientX, at: seconds, moved: false };
  canvas.setPointerCapture(e.pointerId);
});
canvas.addEventListener('pointermove', e => {
  if (e.pointerId !== drag?.id) return;
  const dx = e.clientX - drag.x;
  if (!drag.moved && Math.abs(dx) <= 4) return;
  if (!drag.moved) setPlaying(false);
  drag.moved = true;
  seek(Math.max(0, Math.min(duration - 1/30, drag.at + dx * 16 / innerWidth)));
});
function release(e) {
  if (drag?.id !== e.pointerId) return;
  if (!drag.moved && e.type === 'pointerup') setPlaying(!playing);
  drag = null;
  resizeNeeded = true;
}
canvas.addEventListener('pointerup', release);
canvas.addEventListener('lostpointercapture', release);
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
    if (!e.repeat) setPlaying(!playing);
  }
  if (e.key === 'ArrowRight' || e.key === 'ArrowLeft') {
    e.preventDefault();
    const step = playing || e.shiftKey ? 1 : 1/30;
    seek(seconds + (e.key === 'ArrowRight' ? step : -step));
  }
  if (e.key.toLowerCase() === 'r') seek(0);
  if (/^[1-8]$/.test(e.key)) seek(opening + Object.values(chapters)[Number(e.key) - 1]);
});
addEventListener('resize', () => { resizeNeeded = true; });
addEventListener('hashchange', locate);
document.addEventListener('visibilitychange', () => { previous = undefined; });
async function loadFragment() {
  const response = await fetch('./making.frag');
  if (!response.ok) throw Error('GLSL ' + response.status);
  return response.text();
}

loadFragment().then(source => {
  dune = createDune(canvas, source);
  locate();
  animate(0);
  previous = undefined;
}).catch(fail);
