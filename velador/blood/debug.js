// The debug mode of Velador in Blood: look around freely, see the layers of the picture, and go back to the demo.
// This file only draws the buttons and reads fingers and keys. The flight and the layers are in src/fly.blood and src/lab.blood.
// It opens with ?debug in the address or with the D key.
const short = n => n < 1e3 ? n : n < 1e6 ? Math.round(n / 1e3) + 'k' : (n / 1e6).toFixed(1) + 'M';
const LAYERS = [
  ['wireframe', 'Wireframe', (calls, tris) => short(tris) + ' triangles. Gold is the room, blue is the city.'],
  ['clay', 'Clay', () => 'Only the light, without textures.'],
  ['normals', 'Normals', () => 'Each colour is the direction a surface faces.'],
  ['depth', 'Depth', () => 'How far things are. The brightest line is the focus.'],
  ['draws', 'Draw calls', calls => calls + ' draw calls, one colour each.'],
];
// what a link can turn off, and the names that the first links used
const PARTS = ['textures', 'normalmaps', 'baked', 'moon', 'reflections', 'dof', 'bloom', 'aa'];

const STYLE = `
#debug{--gold:#ffcd8c;--ink:#fbf7ee;--mute:#b9b3a7;--line:#ffffff24;--panel:#16130ff2;--tall:44px;--edge:max(10px,env(safe-area-inset-left),env(safe-area-inset-right));--low:max(12px,env(safe-area-inset-bottom));
 position:fixed;inset:0;pointer-events:none;color:var(--ink);font:14px/1.3 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;font-variant-numeric:tabular-nums}
#debug,#debug+button{user-select:none;-webkit-user-select:none;-webkit-touch-callout:none;-webkit-tap-highlight-color:transparent}
#debug[hidden],#debug [hidden],#debug+button[hidden]{display:none!important}
#debug button{font:inherit;color:inherit;background:none;border:0;padding:0;display:flex;align-items:center;justify-content:center;gap:8px;cursor:pointer;touch-action:manipulation;pointer-events:auto;white-space:nowrap}
#debug svg{width:20px;height:20px;flex:none;fill:none;stroke:currentColor;stroke-width:1.7;stroke-linecap:round;stroke-linejoin:round;pointer-events:none}
#debug :focus-visible,#debug+button:focus-visible{outline:2px solid var(--gold);outline-offset:2px}
#debug kbd{display:inline-grid;place-items:center;min-width:20px;height:20px;padding:0 5px;border:1px solid #ffffff40;border-radius:5px;font:inherit;font-size:11px;line-height:1;color:var(--ink)}
#debug .stats{position:absolute;left:var(--edge);top:max(10px,env(safe-area-inset-top));height:34px;padding:0 13px;border-radius:17px;background:var(--panel);border:1px solid var(--line);display:flex;align-items:center;gap:11px;font-size:12.5px;color:var(--mute);white-space:nowrap}
#debug .stats b{font-weight:600;color:var(--ink)}
#debug .corner{position:absolute;right:var(--edge);top:max(10px,env(safe-area-inset-top));display:flex;gap:6px}
#debug .corner button{width:40px;height:40px;border-radius:50%;background:var(--panel);border:1px solid var(--line)}
#debug .split{position:absolute;top:0;bottom:0;width:44px;margin-left:-22px;cursor:ew-resize;touch-action:none;pointer-events:none}
#debug .split:before{content:"";position:absolute;left:21.25px;top:0;bottom:0;width:1.5px;background:var(--ink);opacity:.85}
#debug .split.edge:before{opacity:0}
#debug .split u{position:absolute;left:0;top:42%;width:44px;height:44px;border-radius:50%;background:var(--panel);border:1.5px solid var(--ink);display:grid;place-items:center;text-decoration:none;pointer-events:auto}
#debug .split em{position:absolute;top:calc(42% + 11px);font-style:normal;padding:2px 9px;border-radius:8px;background:var(--panel);font-size:12.5px;white-space:nowrap}
#debug .split em:first-of-type{right:52px}#debug .split em:last-of-type{left:52px}
#debug .toast{position:absolute;left:50%;top:calc(max(10px,env(safe-area-inset-top)) + 54px);transform:translateX(-50%);padding:9px 15px;border-radius:12px;background:var(--panel);border:1px solid var(--line);white-space:nowrap}
#debug .dock{position:absolute;left:0;right:0;bottom:var(--low);margin:auto;width:min(540px,calc(100% - 2*var(--edge)));box-sizing:border-box;padding:8px;background:var(--panel);border:1px solid var(--line);border-radius:20px;pointer-events:auto;box-shadow:0 8px 28px #0005}
#debug .film{display:flex;align-items:center;gap:8px;height:34px;padding-right:10px;margin-bottom:4px}
#debug .film button{width:40px;height:34px;color:var(--ink)}#debug .film svg{fill:currentColor;stroke:none}
#debug .line{position:relative;flex:1;height:34px;cursor:pointer;touch-action:none}
#debug .line:before,#debug .line i{content:"";position:absolute;left:0;top:15px;width:100%;height:4px;border-radius:2px;background:#ffffff2b}
#debug .line i{display:block;width:0;background:var(--gold)}
#debug .line i:after{content:"";position:absolute;right:-7px;top:-5px;width:14px;height:14px;border-radius:50%;background:var(--gold)}
#debug .film span{width:34px;text-align:right;font-size:12.5px;color:var(--mute)}
#debug .keys{display:none;align-items:center;justify-content:center;gap:20px;height:34px;margin-bottom:4px;color:var(--mute);font-size:13px;white-space:nowrap}
#debug .keys span{display:flex;align-items:center;gap:4px}#debug .keys kbd:last-of-type{margin-right:3px}
#debug .main{display:grid;grid-template-columns:1fr 1fr;gap:8px}
#debug .main button{height:var(--tall);border-radius:13px;background:#ffffff14;font-size:15px;font-weight:550}
#debug .main kbd{margin-left:2px;border-color:currentColor;opacity:.55;color:inherit}
#debug .main .look{background:var(--gold);color:#1d1812}
#debug .main .layers[aria-expanded=true]{background:#ffcd8c1f;box-shadow:inset 0 0 0 1.5px var(--gold);color:var(--gold)}
#debug .sheet{margin-bottom:10px}
#debug .list{display:flex;gap:2px;padding:3px;border-radius:13px;background:#ffffff0f}
#debug .list button{flex:1 1 auto;height:calc(var(--tall) - 8px);padding:0 7px;border-radius:10px;color:#ddd7ca}
#debug .list [aria-checked=true]{background:var(--ink);color:#1d1812;font-weight:550}
#debug .sheet p{position:static;display:block;padding:9px 6px 0;font:inherit;font-size:13px;color:var(--mute);text-align:center}
#debug .stick,#debug .hint{display:none;position:absolute;bottom:100%}
#debug .stick{left:6px;margin-bottom:18px;width:136px;height:136px;box-sizing:border-box;border-radius:50%;background:#16130f80;border:1.5px solid #ffffff59;touch-action:none;pointer-events:auto}
#debug .stick b{position:absolute;left:50%;top:50%;width:64px;height:64px;margin:-32px;border-radius:50%;background:#fbf7eee6;color:#1d1812;display:grid;place-items:center;font-size:14px;font-weight:600;box-shadow:0 2px 10px #0006;pointer-events:none}
#debug .stick.fast{border-color:var(--gold)}#debug .stick.fast b{background:var(--gold)}
#debug .hint{right:10px;margin-bottom:66px;align-items:center;gap:8px;height:40px;padding:0 15px;border-radius:20px;background:var(--panel);border:1px solid var(--line);font-weight:550;transition:opacity .4s}
#debug .hint.done{opacity:0}
#debug.free .film{display:none}#debug.free:not(.touch) .keys{display:flex}#debug.free.touch .stick{display:block}#debug.free.touch .hint{display:flex}
#debug.free.touch .split u{top:26%}#debug.free.touch .split em{top:calc(26% + 11px)}
#debug.touch kbd{display:none}
#debug:not(.held) .keys .held,#debug.held .keys .loose{display:none}
#debug+button{position:fixed;right:max(12px,env(safe-area-inset-right));bottom:max(14px,env(safe-area-inset-bottom));height:38px;padding:0 15px;border-radius:19px;border:1px solid #ffffff24;background:#16130fb3;color:#fbf7ee;font:550 14px/1 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;cursor:pointer;touch-action:manipulation}
@media(hover:hover){#debug .main button:hover{background:#ffffff24}#debug .main .look:hover{background:#ffd9a6}#debug .list button:not([aria-checked=true]):hover,#debug .film button:hover{background:#ffffff14;border-radius:10px}#debug .corner button:hover,#debug+button:hover{background:#2a251df2}}
@media(pointer:coarse){#debug{--tall:50px}#debug .corner button{width:44px;height:44px}#debug .stats{height:36px}#debug .list button{height:42px}}
@media(max-width:374px){#debug .list button{font-size:13px;padding:0 4px}#debug .stats span:nth-of-type(2){display:none}#debug .main button{font-size:14px;gap:6px}}
@media(max-width:340px){#debug .list button{font-size:12px;padding:0 2px}#debug .list{gap:0}}
@media(max-height:480px){#debug{--tall:44px}#debug .list button{height:36px}#debug .split u{top:24%}#debug .split em{top:calc(24% + 11px)}#debug .stick{width:118px;height:118px;margin-bottom:10px}#debug .hint{margin-bottom:46px}}
@media(max-height:480px) and (min-width:640px){#debug .dock{width:400px}#debug .stick,#debug .hint{position:fixed;margin:0}#debug .stick{left:max(16px,env(safe-area-inset-left));bottom:max(16px,env(safe-area-inset-bottom))}#debug .hint{right:max(16px,env(safe-area-inset-right));bottom:max(54px,env(safe-area-inset-bottom))}}`;

const icon = d => `<svg viewBox="0 0 20 20" aria-hidden="true"><path d="${d}"/></svg>`;
const MOVE = icon('M10 2.5v15M2.5 10h15M7.8 4.7 10 2.5l2.2 2.2M7.8 15.3l2.2 2.2 2.2-2.2M4.7 7.8 2.5 10l2.2 2.2M15.3 7.8l2.2 2.2-2.2 2.2'), BACK = icon('M7.5 3.5 3.5 7.5l4 4M3.5 7.5H12a4.4 4.4 0 0 1 0 8.8H8'), STACK = icon('m10 3.5 7 3.8-7 3.8-7-3.8zM3 11l7 3.8 7-3.8'), CROSS = icon('m5 5 10 10M5 15 15 5');
const MARKUP = `
<div class="stats" title="What each frame costs: the engine, written in Blood, on the processor, and the picture on the GPU"></div>
<div class="corner"><button class="share" title="Copy a link to this view" aria-label="Share">${icon('M10 12.5V3m0 0L6.8 6.2M10 3l3.2 3.2M5 9.5H4v7h12v-7h-1')}</button><button class="close" title="Close" aria-label="Close debug mode">${CROSS}</button></div>
<div class="split" role="slider" tabindex="0" aria-label="Compare the demo with the layer" aria-valuemin="0" aria-valuemax="100" hidden><em>Demo</em><u>${icon('M7.5 6.5 4 10l3.5 3.5M12.5 6.5 16 10l-3.5 3.5')}</u><em></em></div>
<div class="toast" role="status" hidden></div>
<section class="dock" aria-label="Debug mode">
 <div class="stick" aria-label="Move"><b>Move</b></div><div class="hint">${icon('M3 10h14M6 7l-3 3 3 3M14 7l3 3-3 3')}Drag to look</div>
 <div class="sheet" hidden><div class="list" role="radiogroup" aria-label="Layers">${LAYERS.map(([k, n], i) => `<button role="radio" data-layer="${k}" title="${n} · ${i + 1}">${n}</button>`).join('')}</div><p></p></div>
 <div class="film"><button class="play"></button><div class="line" role="slider" tabindex="0" aria-label="Moment of the demo" aria-valuemin="0"><i></i></div><span></span></div>
 <div class="keys"><span><kbd>W</kbd><kbd>A</kbd><kbd>S</kbd><kbd>D</kbd>move</span><span class="held"><kbd>Mouse</kbd>look</span><span class="loose"><kbd>Click</kbd>look around</span><span><kbd>Shift</kbd>faster</span><span class="held"><kbd>Esc</kbd>free the cursor</span></div>
 <div class="main"><button class="look"></button><button class="layers" aria-expanded="false"></button></div>
</section>`;

export default async function ({ E, h, canvas, doubles, pill }) {
  const clamp = (v, a, b) => Math.min(b, Math.max(a, v)), media = q => matchMedia(q).matches, coarse = media('(pointer: coarse)'), calm = media('(prefers-reduced-motion: reduce)');
  const S = { free: false, layer: null, last: 'wireframe', split: .5, off: 0 };
  // second, seconds in a lap, paused, GPU clock, ms of GPU, ms of processor, draw calls, triangles, free camera
  const P = E.blood_alloc(8 * 13, 16) >>> 0, read = () => { E.v_state(h, P, 13); return doubles(P, 13); };
  E.v_lab_start(h); let ready; while (!(ready = E.v_lab_ready(h))) await new Promise(requestAnimationFrame); if (ready > 1) throw new Error('The layers could not be prepared');

  const box = document.createElement('div'); box.id = 'debug'; box.lang = 'en'; box.hidden = true; box.innerHTML = MARKUP; if (coarse) box.classList.add('touch');
  const again = document.createElement('button'); again.textContent = 'Debug'; again.hidden = true; again.onclick = () => open();
  const css = document.createElement('style'); css.textContent = STYLE; document.head.append(css); document.body.append(box, again);
  const $ = q => box.querySelector(q), $$ = q => [...box.querySelectorAll(q)], line = $('.line'), pad = $('.stick'), split = $('.split');

  // ---- what is on
  function paint() {
    const on = S.layer, full = S.split < .02, x = clamp(S.split * box.clientWidth, 30, Math.max(30, box.clientWidth - 30));
    box.classList.toggle('free', S.free); split.hidden = !on; split.style.left = x + 'px'; split.classList.toggle('edge', full || S.split > .98); split.setAttribute('aria-valuenow', Math.round(100 * S.split));
    if (on) { split.lastElementChild.textContent = LAYERS.find(l => l[0] === on)[1]; split.firstElementChild.hidden = full || x < 90; split.lastElementChild.hidden = S.split > .98 || x > box.clientWidth - 110; }
    $$('[data-layer]').forEach(b => { const v = b.dataset.layer === (on || S.last); b.setAttribute('aria-checked', v); b.tabIndex = v ? 0 : -1; });
    E.v_lab_view(h, LAYERS.findIndex(l => l[0] === on) + 1, full ? 0 : 1, S.split, S.off);
  }
  function buttons() {
    $('.look').innerHTML = S.free ? BACK + 'Back to demo<kbd>F</kbd>' : MOVE + 'Free look<kbd>F</kbd>';
    const o = !$('.sheet').hidden; $('.layers').innerHTML = o ? CROSS + 'Close layers<kbd>L</kbd>' : STACK + 'Layers<kbd>L</kbd>'; $('.layers').setAttribute('aria-expanded', o); numbers();
  }
  let sliding = 0;
  function slide(to, then) { // the divider travels to its place
    cancelAnimationFrame(sliding); const from = S.split, t = performance.now(); if (calm) { S.split = to; paint(); then && then(); return; }
    (function go() { const x = Math.min(1, (performance.now() - t) / 420), k = 1 - (1 - x) ** 3; S.split = from + (to - from) * k; paint(); if (x < 1) sliding = requestAnimationFrame(go); else if (then) then(); })();
  }
  function setLayers(on) {
    if (on === !$('.sheet').hidden) return; $('.sheet').hidden = !on; buttons();
    if (on) { S.layer = S.last; S.split = 1; slide(.5); } else slide(1, () => { S.layer = null; paint(); });
  }
  function setLayer(k) { S.last = k; if ($('.sheet').hidden) setLayers(true); else { S.layer = k; paint(); } numbers(); }
  function setFree(on, e) {
    if (on === S.free) return; still(); S.free = on; E.v_fly(h, +on);
    if (on && e && e.pointerType !== 'touch' && !coarse) hold(); if (!on) { if (document.pointerLockElement) document.exitPointerLock(); if (read()[2]) E.v_do(h, 3); }
    paint(); buttons();
  }
  const home = () => { setFree(false); setLayers(false); if (S.off) { S.off = 0; paint(); } };
  const hold = () => { if (canvas.requestPointerLock) { const p = canvas.requestPointerLock(); if (p && p.catch) p.catch(() => {}); } };

  // ---- numbers
  const ticks = [];
  function numbers() {
    const [t, lap, paused, clock, gpu, cpu, calls, tris] = read(), now = performance.now(); while (ticks.length && now - ticks[0] > 1000) ticks.shift();
    const n = ticks.length > 1 ? (ticks.length - 1) * 1000 / (ticks[ticks.length - 1] - ticks[0]) : 0;
    $('.stats').innerHTML = `<b>${paused && n < 5 ? 'Paused' : Math.round(n) + ' fps'}</b><span>Blood ${cpu.toFixed(1)} ms</span>${clock && gpu ? `<span>GPU ${gpu.toFixed(1)} ms</span>` : ''}`;
    $('.sheet p').textContent = LAYERS.find(l => l[0] === S.last)[2](calls, tris); $('.film span').textContent = Math.floor(t) + ' s';
    line.setAttribute('aria-valuemax', lap); line.setAttribute('aria-valuenow', t.toFixed(1)); line.setAttribute('aria-valuetext', t.toFixed(1) + ' seconds'); needle(t, lap);
    const b = $('.play'), w = paused ? 'Play' : 'Pause'; if (b.getAttribute('aria-label') !== w) { b.setAttribute('aria-label', w); b.title = w; b.innerHTML = icon(paused ? 'M6.5 4v12l10-6z' : 'M5.5 4h3v12h-3zM11.5 4h3v12h-3z'); }
  }
  const needle = (t, lap) => { line.firstElementChild.style.width = 100 * t / lap + '%'; };

  // ---- free look: the stick or the keys move, dragging or the mouse looks
  const keys = new Set(), stick = [0, 0, 1], eye = { id: null }, KEYS = ['w', 'a', 's', 'd', 'q', 'e', 'arrowup', 'arrowdown', 'arrowleft', 'arrowright', 'shift']; let freed = -1e4;
  const hands = () => { const on = (...k) => k.some(n => keys.has(n)) ? 1 : 0; E.v_hands(h, stick[0] + on('d', 'arrowright') - on('a', 'arrowleft'), on('e') - on('q'), stick[1] + on('s', 'arrowdown') - on('w', 'arrowup'), on('shift') ? 2.6 : stick[2]); };
  const knob = (x, y, fast) => { pad.firstElementChild.style.transform = `translate(${x}px,${y}px)`; pad.classList.toggle('fast', fast); };
  const still = () => { keys.clear(); stick.splice(0, 3, 0, 0, 1); hands(); eye.id = null; knob(0, 0, false); };
  function takes(e) { // a pointer on the picture while the camera is free
    if (box.hidden || !S.free) return false; const t = e.type;
    if (document.pointerLockElement === canvas) { if (t === 'pointermove') E.v_turn(h, e.movementX, e.movementY, .0021); return true; }
    if (t === 'pointerdown') { if (e.pointerType === 'touch') box.classList.add('touch'); if (eye.id === null) { canvas.setPointerCapture(e.pointerId); Object.assign(eye, { id: e.pointerId, x: e.clientX, y: e.clientY, far: 0, t: e.timeStamp }); } return true; }
    if (e.pointerId !== eye.id) return true;
    if (t === 'pointermove') { const x = e.clientX - eye.x, y = e.clientY - eye.y; E.v_turn(h, x, y, 2.4 / Math.min(canvas.clientWidth, canvas.clientHeight)); eye.x = e.clientX; eye.y = e.clientY; eye.far += Math.abs(x) + Math.abs(y); if (eye.far > 60) $('.hint').classList.add('done'); return true; }
    eye.id = null; if (t === 'pointerup' && e.pointerType === 'mouse' && e.timeStamp - eye.t < 300 && eye.far < 6) hold(); return true;
  }
  function key(e) { // keys, before the page sees them
    if (box.hidden) return false; const k = e.key.toLowerCase(), i = +k - 1;
    if (S.free && KEYS.includes(k)) { keys.add(k); hands(); e.preventDefault(); return true; }
    if (k === 'escape') { if (document.pointerLockElement || performance.now() - freed < 400) return true; S.free || S.layer ? home() : close(); }
    else if (k === 'f') S.free ? home() : setFree(true, e); else if (k === 'l') setLayers($('.sheet').hidden); else if (k === 'd') close(); else if (LAYERS[i]) setLayer(LAYERS[i][0]); else return false;
    return true;
  }

  // ---- the link keeps the moment, the layer and the camera
  function link() {
    const d = read(), q = ['t=' + d[0].toFixed(1), d[2] && 'paused', S.layer && 'view=' + S.layer, S.layer && 'split=' + S.split.toFixed(2), S.free && 'cam=' + [...d.subarray(8, 13)].map(v => +v.toPrecision(6)).join(',')].filter(Boolean).join('&');
    return location.origin + location.pathname.replace(/[^/]*$/, '') + 'debug/#' + q;
  }
  function readLink() {
    const q = new URLSearchParams(location.hash.slice(1)), v = q.get('view'), s = parseFloat(q.get('split')), c = (q.get('cam') || '').split(',').map(Number);
    if (q.has('t')) E.v_seek(h, parseFloat(q.get('t')) || 0); if (q.has('paused') && !read()[2]) E.v_do(h, 3);
    (q.get('off') || '').split(',').forEach(k => { const i = PARTS.indexOf(k); if (i >= 0) S.off |= 1 << i; });
    if (LAYERS.some(l => l[0] === v)) { S.layer = S.last = v; S.split = isNaN(s) ? .5 : clamp(s, 0, 1); $('.sheet').hidden = false; }
    if (c.length > 4 && c.every(isFinite)) { E.v_fly_from(h, ...c.slice(0, 5), c[5] || 0); S.free = true; }
  }
  let fade = 0; const say = s => { const a = $('.toast'); a.textContent = s; a.hidden = false; clearTimeout(fade); fade = setTimeout(() => a.hidden = true, 2200); };
  async function share() {
    const url = link(); history.replaceState(null, '', location.pathname + '?debug#' + url.split('#')[1]);
    if (coarse && navigator.share) { try { await navigator.share({ title: 'Velador in Blood', url }); } catch (e) { if (e.name !== 'AbortError') say('The link is in the address bar'); } return; }
    try { await navigator.clipboard.writeText(url); say('Link copied'); } catch (e) { say('The link is in the address bar'); }
  }

  // ---- controls
  $('.close').onclick = () => close(); $('.share').onclick = share; $('.look').onclick = e => S.free ? home() : setFree(true, e); $('.layers').onclick = () => setLayers($('.sheet').hidden); $('.play').onclick = () => { E.v_do(h, 3); numbers(); };
  $$('[data-layer]').forEach(b => b.onclick = () => setLayer(b.dataset.layer));
  box.addEventListener('click', e => { const a = document.activeElement; if (e.detail && a && box.contains(a)) a.blur(); }); // so the space bar keeps pausing
  const drag = (el, move, end) => el.addEventListener('pointerdown', e => { if (e.button) return; e.preventDefault(); e.stopPropagation(); el.setPointerCapture(e.pointerId); move(e, true); const id = e.pointerId, m = v => v.pointerId === id && move(v, false), f = v => { if (v.pointerId !== id) return; el.removeEventListener('pointermove', m); el.removeEventListener('lostpointercapture', f); end && end(); }; el.addEventListener('pointermove', m); el.addEventListener('lostpointercapture', f); });
  drag(split, e => { cancelAnimationFrame(sliding); const x = e.clientX / box.clientWidth, m = 34 / box.clientWidth; S.split = x < m ? 0 : x > 1 - m ? 1 : x; paint(); });
  let was = false; drag(line, (e, first) => { const r = line.getBoundingClientRect(), d = read(); if (first) { was = !d[2]; if (was) E.v_do(h, 3); } E.v_seek(h, clamp((e.clientX - r.left) / r.width, 0, .9999) * d[1]); numbers(); }, () => { if (was && read()[2]) E.v_do(h, 3); });
  drag(pad, e => { const b = pad.getBoundingClientRect(), R = b.width * .32, x = (e.clientX - b.left - b.width / 2) / R, y = (e.clientY - b.top - b.height / 2) / R, m = Math.hypot(x, y), k = m > 1 ? 1 / m : 1, fast = m > 2; stick.splice(0, 3, ...(m < .12 ? [0, 0, 1] : [x * k, y * k, fast ? 2.6 : 1])); hands(); knob(x * k * R, y * k * R, fast); }, () => { stick.splice(0, 3, 0, 0, 1); hands(); knob(0, 0, false); });
  split.addEventListener('keydown', e => { const d = { ArrowLeft: -.02, ArrowRight: .02 }[e.key]; if (d) { S.split = clamp(S.split + d, 0, 1); paint(); e.stopPropagation(); } });
  line.addEventListener('keydown', e => { const d = { ArrowLeft: -.1, ArrowRight: .1, PageDown: -2, PageUp: 2 }[e.key]; if (d) { E.v_seek(h, read()[0] + d); numbers(); e.stopPropagation(); } });
  $('.list').addEventListener('keydown', e => { const d = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (d) { const n = LAYERS.length, k = LAYERS[(LAYERS.findIndex(l => l[0] === S.last) + d + n) % n][0]; setLayer(k); $(`[data-layer=${k}]`).focus(); e.stopPropagation(); } });
  box.addEventListener('keydown', e => { if (e.key === ' ' && e.target.tagName === 'BUTTON') e.stopPropagation(); });
  canvas.addEventListener('wheel', e => { if (box.hidden || !S.free) return; e.preventDefault(); E.v_push(h, clamp(e.deltaY * (e.deltaMode ? 16 : 1), -120, 120) / 120 * .9); }, { passive: false });
  addEventListener('keyup', e => { if (keys.delete(e.key.toLowerCase())) hands(); }); addEventListener('blur', () => { keys.clear(); hands(); });
  addEventListener('resize', () => { if (box.hidden) return; paint(); if (S.free) requestAnimationFrame(() => E.v_reshape(h)); });
  document.addEventListener('pointerlockchange', () => { const on = document.pointerLockElement === canvas; box.classList.toggle('held', on); if (!on) freed = performance.now(); });

  let timer = 0, first = true;
  function close() { home(); cancelAnimationFrame(sliding); S.layer = null; paint(); box.hidden = true; clearInterval(timer); E.v_lab_open(h, 0); again.hidden = !pill; }
  function open() { if (!box.hidden) return; E.v_lab_open(h, 1); if (first) readLink(); first = false; again.hidden = true; box.hidden = false; paint(); buttons(); timer = setInterval(numbers, 250); }
  return { open, key, takes, painted() { ticks.push(performance.now()); const d = read(); needle(d[0], d[1]); }, get on() { return !box.hidden; } };
}
