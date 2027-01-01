// The panel of Velador in Blood: views, layers, a free camera and frame times. It only draws buttons and reads fingers and
// keys. The views, the flight, the focus and the counting are in src/lab.blood, src/fly.blood and src/pace.blood.
// It opens with ?debug in the address or with the D key.
const VIEWS = [['final', 'Final', 'Final'], ['wireframe', 'Wire', 'Wireframe'], ['clay', 'Clay', 'Clay'], ['normals', 'Normals', 'Normals'], ['depth', 'Depth', 'Depth'], ['draws', 'Draws', 'Draw calls']];
const LAYERS = [['textures', 'Textures'], ['normalmaps', 'Normal maps'], ['baked', 'Baked light'], ['moon', 'Moonlight'], ['reflections', 'Reflections'], ['dof', 'Depth of field'], ['bloom', 'Bloom'], ['aa', 'Antialiasing']];
const STOPS = ['The moon', 'Balconies', 'The door', 'The room', 'The lamp', 'The model', 'The city', 'The square'];
// names used by the first links, which were in Spanish
const OLD = { malla: 'wireframe', arcilla: 'clay', normales: 'normals', distancia: 'depth', tandas: 'draws', texturas: 'textures', relieve: 'normalmaps', calculada: 'baked', luna: 'moon', reflejos: 'reflections', foco: 'dof', resplandor: 'bloom', suavizado: 'aa' };

const STYLE = `
#debug{--gold:#ffcd8c;--ink:#fbf7ee;--mute:#b8b2a6;--line:#ffffff26;--panel:#16130ff5;--h:36px;position:fixed;inset:0;pointer-events:none;color:var(--ink);
 font:13px/1.35 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;font-variant-numeric:tabular-nums;user-select:none;-webkit-user-select:none;-webkit-touch-callout:none;-webkit-tap-highlight-color:transparent}
#debug[hidden],#debug [hidden]{display:none!important}
#debug button{font:inherit;color:inherit;background:none;border:0;padding:0;display:flex;align-items:center;justify-content:center;gap:7px;cursor:pointer;touch-action:manipulation;pointer-events:auto;white-space:nowrap}
#debug svg{width:18px;height:18px;flex:none;fill:none;stroke:currentColor;stroke-width:1.6;stroke-linecap:round;stroke-linejoin:round;pointer-events:none}
#debug :focus-visible{outline:2px solid var(--gold);outline-offset:2px}
#debug .stats{position:absolute;display:block;text-align:left;left:max(10px,env(safe-area-inset-left));top:max(10px,env(safe-area-inset-top));max-width:calc(100% - 122px);padding:7px 13px 8px;border-radius:14px;background:var(--panel);border:1px solid var(--line);font-size:12px;line-height:1.4;color:#d8d2c5;white-space:normal}
#debug .stats b{font-size:17px;font-weight:600;letter-spacing:-.01em;color:var(--ink)}#debug .stats span{white-space:nowrap}#debug .stats .more{white-space:normal}
#debug .stats.brief .more{display:none}
#debug .corner{position:absolute;right:max(10px,env(safe-area-inset-right));top:max(10px,env(safe-area-inset-top));display:flex;gap:6px}
#debug .corner button{height:40px;min-width:40px;padding:0 11px;border-radius:22px;background:var(--panel);border:1px solid var(--line)}
#debug .split{position:absolute;top:0;bottom:0;width:44px;margin-left:-22px;cursor:ew-resize;touch-action:none;pointer-events:auto}
#debug .split:before{content:"";position:absolute;left:21.25px;top:0;bottom:0;width:1.5px;background:var(--ink);opacity:.85}
#debug .split u{position:absolute;left:2px;top:42%;width:40px;height:40px;border-radius:50%;background:var(--panel);border:1.5px solid var(--ink);display:grid;place-items:center;text-decoration:none}
#debug.free .split{pointer-events:none}#debug.free .split u{pointer-events:auto}
#debug .split em{position:absolute;top:calc(42% + 9px);font-style:normal;padding:2px 8px;border-radius:7px;background:var(--panel);font-size:12px;white-space:nowrap}
#debug .split em:first-of-type{right:50px}#debug .split em:last-of-type{left:50px}
#debug .tip{position:absolute;left:50%;transform:translateX(-50%);top:calc(max(10px,env(safe-area-inset-top)) + 102px);padding:8px 14px;border-radius:12px;background:var(--panel);border:1px solid var(--line);width:max-content;max-width:calc(100% - 32px);text-align:center;transition:opacity .5s}
#debug .dock{position:absolute;left:0;right:0;bottom:max(12px,env(safe-area-inset-bottom));margin:auto;width:min(1060px,calc(100% - 24px - env(safe-area-inset-left) - env(safe-area-inset-right)));
 background:var(--panel);border:1px solid var(--line);border-radius:18px;pointer-events:auto;box-shadow:0 8px 28px #0005}
#debug .row{display:flex;align-items:center;justify-content:space-between;gap:10px;padding:8px 8px 0}
#debug.free .row{padding-bottom:8px}#debug.free .time,#debug.free .stops{display:none}
#debug .views{display:flex;gap:2px;padding:2px;border-radius:12px;background:#ffffff0d;overflow-x:auto;scrollbar-width:none}
#debug .views::-webkit-scrollbar{display:none}
#debug .views button{height:calc(var(--h) - 2px);padding:0 12px;border-radius:10px;color:#ddd7ca}#debug .views small{display:none;font:inherit}
#debug .views [aria-checked=true]{background:var(--gold);color:#1d1812;font-weight:550}
#debug .modes{display:flex;gap:4px}
#debug .modes button{height:var(--h);padding:0 11px;border-radius:11px;color:var(--mute)}
#debug .modes [aria-pressed=true],#debug .modes [aria-expanded=true]{color:var(--gold);background:#ffcd8c1c}
#debug .modes [aria-disabled=true]{opacity:.4}
#debug .some:after{content:"";width:6px;height:6px;margin-left:-2px;border-radius:50%;background:var(--gold)}
#debug .layers{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:0 6px;padding:8px 10px 6px;border-bottom:1px solid var(--line)}
#debug .layers button{justify-content:flex-start;height:var(--h);gap:9px;padding:0 6px;border-radius:8px}
#debug .layers button:before{content:"";flex:none;width:15px;height:15px;border:1px solid #ffffff66;border-radius:4px;box-sizing:border-box}
#debug .layers [aria-pressed=true]:before{border-color:transparent;background:var(--gold) center/13px 13px no-repeat url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3E%3Cpath d='m3 8 3 3 7-7' fill='none' stroke='%231d1812' stroke-width='2.1' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E")}
#debug .layers [aria-pressed=false]{color:var(--mute)}
#debug .time{display:flex;align-items:flex-start;gap:8px;padding:8px 14px 9px 6px}
#debug .time>button{width:40px;height:40px;color:var(--gold);border-radius:11px}
#debug .time>button svg{fill:currentColor;stroke:none}
#debug .line{position:relative;flex:1;height:40px;cursor:pointer;touch-action:none;min-width:0}
#debug .line canvas{position:static;width:100%;height:40px;opacity:1;transition:none;cursor:inherit}
#debug .line s{position:absolute;top:0;height:40px;width:2px;margin-left:-1px;background:var(--ink);border-radius:1px;pointer-events:none}
#debug .clock{width:58px;padding-top:4px;text-align:right;line-height:1.25}#debug .clock small{display:block;font-size:11px;color:var(--mute)}
#debug .stops{position:relative;height:17px;margin:-4px 80px 8px 54px;font-size:11px}
#debug .stops button{position:absolute;color:var(--mute);transform:translateX(-50%);height:17px}
#debug .stick,#debug .lift{display:none;position:absolute;bottom:100%;margin-bottom:16px;pointer-events:auto;touch-action:none}
#debug.free.touch .stick{display:block}#debug.free.touch .lift{display:flex}
#debug .stick{left:4px;width:132px;height:132px;border-radius:50%;background:#16130f80;border:1.5px solid #ffffff59;box-sizing:border-box}
#debug .stick b{position:absolute;left:50%;top:50%;width:58px;height:58px;margin:-29px;border-radius:50%;background:#fbf7eee0;box-shadow:0 2px 10px #0006;pointer-events:none}
#debug .stick.fast{border-color:var(--gold)}#debug .stick.fast b{background:var(--gold)}
#debug .lift{right:4px;flex-direction:column;gap:12px}
#debug .lift button{width:60px;height:60px;border-radius:50%;background:#16130fb0;border:1.5px solid #ffffff59;touch-action:none}#debug .lift button.on{background:var(--gold);color:#1d1812}
#debug .lift svg{width:24px;height:24px;stroke-width:2}
@media(hover:hover){#debug .views button:not([aria-checked=true]):hover,#debug .modes button:hover,#debug .layers button:hover,#debug .time>button:hover{background:#ffffff14}#debug .stops button:hover{color:var(--ink)}}
@media(pointer:coarse){#debug{--h:46px;font-size:14px}#debug .corner button{height:44px;min-width:44px}}
@media(max-width:819px){
 #debug .dock{bottom:max(8px,env(safe-area-inset-bottom));width:calc(100% - 16px - env(safe-area-inset-left) - env(safe-area-inset-right));border-radius:20px}
 #debug .row{flex-direction:column;align-items:stretch;gap:5px;padding:6px 6px 0}#debug.free .row{padding-bottom:6px}
 #debug .views button{flex:1 0 auto;padding:0 7px}#debug .views span{display:none}#debug .views small{display:inline}#debug .modes button{flex:1 0 auto;padding:0 6px}
 #debug .layers{grid-template-columns:repeat(2,minmax(0,1fr))}#debug .stops{display:none}#debug .time{padding:4px 14px 7px 5px}#debug .time>button{width:46px;height:44px}
 #debug .share span{display:none}#debug .share{padding:0!important}
 #debug .inlayers .views,#debug .inlayers .time{display:none}#debug .inlayers .row{padding-bottom:6px}
}
@media(max-height:480px){
 #debug .row{flex-direction:row}#debug .modes button{flex:none;padding:0 10px}#debug .stops{display:none}#debug .layers{grid-template-columns:repeat(4,minmax(0,1fr))}#debug .tip{top:calc(max(10px,env(safe-area-inset-top)) + 6px)}
 #debug .stick{width:116px;height:116px}#debug .stick,#debug .lift{margin-bottom:10px}#debug .lift{gap:8px}#debug .lift button{width:52px;height:52px}
}`;

const icon = d => `<svg viewBox="0 0 20 20" aria-hidden="true"><path d="${d}"/></svg>`;
const MARKUP = `
<button class="stats" title="Show more or less"></button>
<div class="corner"><button class="share" title="Copy a link to this view" aria-label="Share">${icon('M10 12.5V3m0 0L6.8 6.2M10 3l3.2 3.2M5 9.5H4v7h12v-7h-1')}<span>Share</span></button><button class="close" aria-label="Close debug mode" title="Close · D">${icon('m5 5 10 10M5 15 15 5')}</button></div>
<div class="split" role="slider" tabindex="0" aria-label="Compare" aria-valuemin="0" aria-valuemax="100"><em>Final</em><u>${icon('M7.5 6.5 4 10l3.5 3.5M12.5 6.5 16 10l-3.5 3.5')}</u><em></em></div>
<div class="tip" role="status" hidden></div>
<section class="dock" aria-label="Debug mode">
 <div class="stick" aria-hidden="true"><b></b></div><div class="lift"><button data-lift="1" aria-label="Go up">${icon('M10 15.5v-11M5 9.5l5-5 5 5')}</button><button data-lift="-1" aria-label="Go down">${icon('M10 4.5v11M5 10.5l5 5 5-5')}</button></div>
 <div class="layers" role="group" aria-label="Layers" hidden>${LAYERS.map(([k, n]) => `<button data-layer="${k}" aria-pressed="true">${n}</button>`).join('')}</div>
 <div class="row"><div class="views" role="radiogroup" aria-label="View">${VIEWS.map(([k, s, n], i) => `<button role="radio" data-view="${k}" aria-label="${n}" title="${n} · ${i + 1}"><span>${n}</span><small>${s}</small></button>`).join('')}</div>
 <div class="modes"><button class="compare" title="Compare with the final frame · C">${icon('M10 3v14M3.5 5h13v10h-13z')}Compare</button><button class="fly" title="Free camera · F">${icon('M3 7h9.5v7H3zM12.5 9.8 17 7.5v6l-4.5-2.3')}<span>Free camera</span></button><button class="open" aria-expanded="false">${icon('m10 3.5 7 3.8-7 3.8-7-3.8zM3 11l7 3.8 7-3.8')}Layers</button></div></div>
 <div class="time"><button class="play"></button><div class="line" role="slider" tabindex="0" aria-label="Moment of the take" aria-valuemin="0"><canvas></canvas><s></s></div><div class="clock"></div></div>
 <div class="stops"></div>
</section>`;

export default async function ({ E, h, gl, canvas, floats, doubles }) {
  const S = { view: 'wireframe', compare: true, split: .5, off: new Set(), free: false }, LOOP = 44, BARS = 220, MOMENTS = [2.1, 8.5, 14, 18, 23.5, 31, 36.5, 40.8];
  const clamp = (v, a, b) => Math.min(b, Math.max(a, v)), media = q => matchMedia(q).matches, coarse = media('(pointer: coarse)');

  // ---- what the engine tells: second, paused, width drawn, canvas, clock, milliseconds, calls, triangles, camera, CPU
  const P = E.blood_alloc(8 * 20 + 4 * BARS, 16) >>> 0, read = () => { E.v_state(h, P, 20, P + 160, BARS); return doubles(P, 20); };
  const M = { get T() { return read()[0]; }, set T(t) { E.v_seek(h, t); }, get paused() { return !!read()[1]; }, set paused(v) { if (v !== M.paused) E.v_do(h, 3); } };
  E.v_lab_start(h); let ready; while (!(ready = E.v_lab_ready(h))) await new Promise(requestAnimationFrame); if (ready > 1) throw new Error('The views could not be prepared');

  // ---- hands for the free camera
  const keys = new Set(), stick = [0, 0, 1], look = { id: null }, KEYS = ['w', 'a', 's', 'd', 'q', 'e', 'arrowup', 'arrowdown', 'arrowleft', 'arrowright', 'shift']; let lift = 0, freed = -1e4;
  const hands = () => { const on = (...k) => k.some(n => keys.has(n)) ? 1 : 0; E.v_hands(h, stick[0] + on('d', 'arrowright') - on('a', 'arrowleft'), lift + on('e') - on('q'), stick[1] + on('s', 'arrowdown') - on('w', 'arrowup'), on('shift') ? 2.6 : stick[2]); };
  const turn = (dx, dy, k) => E.v_turn(h, dx, dy, k);
  function point(e) { // pointer on the image while the camera is free: look around
    if (!S.free) return false; const t = e.type;
    if (document.pointerLockElement === canvas) { if (t === 'pointermove') turn(e.movementX, e.movementY, .0021); return true; }
    if (t === 'pointerdown') { if (e.pointerType === 'touch') box.classList.add('touch'); if (look.id === null) { canvas.setPointerCapture(e.pointerId); Object.assign(look, { id: e.pointerId, x: e.clientX, y: e.clientY, x0: e.clientX, y0: e.clientY, t: e.timeStamp }); } return true; }
    if (e.pointerId !== look.id) return true;
    if (t === 'pointermove') { turn(e.clientX - look.x, e.clientY - look.y, 2.4 / Math.min(canvas.clientWidth, canvas.clientHeight)); look.x = e.clientX; look.y = e.clientY; return true; }
    look.id = null; if (t === 'pointerup' && e.pointerType === 'mouse' && e.timeStamp - look.t < 300 && Math.hypot(e.clientX - look.x0, e.clientY - look.y0) < 5 && canvas.requestPointerLock) { const p = canvas.requestPointerLock(); if (p && p.catch) p.catch(() => {}); }
    return true;
  }
  function key(e) { // keys, before the page sees them
    if (box.hidden || e.ctrlKey || e.metaKey || e.altKey) return false; const k = e.key.toLowerCase();
    if (S.free && KEYS.includes(k)) { keys.add(k); hands(); hideTip(); e.preventDefault(); return true; }
    if (k === 'escape') { if (document.pointerLockElement || performance.now() - freed < 400) return true; S.free ? setFree(false) : close(); }
    else if (k === 'd') close(); else if (k === 'c') toggleCompare(); else if (k === 'f') setFree(!S.free); else if (VIEWS[+k - 1]) setView(VIEWS[+k - 1][0]); else return false;
    return true;
  }

  // ---- panel
  const box = document.createElement('div'); box.id = 'debug'; box.lang = 'en'; box.hidden = true; box.innerHTML = MARKUP; if (coarse) box.classList.add('touch'); const css = document.createElement('style'); css.textContent = STYLE; document.head.append(css); document.body.append(box);
  const $ = q => box.querySelector(q), $$ = q => [...box.querySelectorAll(q)], num = v => Math.round(v).toLocaleString('en-US');
  const ticks = []; let hide = 0, intro = 0;
  const card = (() => { const x = gl.getExtension('WEBGL_debug_renderer_info'); return String(gl.getParameter(x ? x.UNMASKED_RENDERER_WEBGL : gl.RENDERER)).replace(/^ANGLE \([^,]+, /, '').replace(/ANGLE Metal Renderer: /, '').replace(/\((R|TM)\)/g, '').replace(/ ?\(0x.*$/, '').replace(/ Direct3D.*$| OpenGL.*$|, .*$/, '').replace(/\s+/g, ' ').trim(); })();
  const line = $('.line'), plot = line.querySelector('canvas'), g2 = plot.getContext('2d'), hand = line.querySelector('s');
  $('.stops').innerHTML = MOMENTS.map((t, i) => `<button data-t="${t}" style="left:${100 * t / LOOP}%">${STOPS[i] || ''}</button>`).join(''); $('.stats').classList.toggle('brief', media('(max-width: 819px), (max-height: 480px)'));

  function needle() { hand.style.left = 100 * M.T / LOOP + '%'; }
  function bars() {
    const times = floats(P + 160, BARS), w = line.clientWidth, h = 40, r = Math.min(3, devicePixelRatio || 1); if (!w) return; if (plot.width !== Math.round(w * r)) { plot.width = Math.round(w * r); plot.height = h * r; }
    const order = [...times].filter(v => v).sort((a, b) => a - b), top = Math.max(20, (order[Math.floor(order.length * .97)] || 0) * 1.15), y = v => h - 1 - (h - 4) * Math.min(1, v / top); g2.setTransform(r, 0, 0, r, 0, 0); g2.clearRect(0, 0, w, h);
    const step = w / BARS; for (let i = 0; i < BARS; i++) { const v = times[i]; g2.fillStyle = !v ? '#ffffff2e' : v > 17.2 ? '#ff8f6b' : '#ffcd8cb0'; const a = v ? y(v) : h - 2.5; g2.fillRect(i * step, a, Math.max(.8, step - .7), h - a); }
    g2.fillStyle = '#ffffff40'; g2.fillRect(0, Math.round(y(16.67)), w, 1.5 / r); g2.fillStyle = '#c9c2b4'; g2.font = '10px -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif'; g2.fillText('16.7 ms', 2, Math.max(9, y(16.67) - 3));
  }
  function numbers() {
    const d = read(), [T, paused, wide, W, H, clock, ms, calls, tris] = d, cpu = d[15], now = performance.now(); while (ticks.length && now - ticks[0] > 1000) ticks.shift(); const n = ticks.length > 1 ? (ticks.length - 1) * 1000 / (ticks[ticks.length - 1] - ticks[0]) : 0;
    $('.stats').innerHTML = `<b>${paused && n < 5 ? 'Paused' : Math.round(n) + ' fps'}</b> <span>${ms ? ms.toFixed(1) + (clock ? ' ms GPU' : ' ms') : ''}</span><span class="more"><br>${num(tris)} triangles in ${calls} draw calls<br>${card}, ${W}×${H} at ${Math.round(100 * wide / W)}%<br>Engine in Blood, ${cpu.toFixed(1)} ms of CPU</span>`;
    $('.clock').innerHTML = `${T.toFixed(1)} s<small>of ${LOOP} s</small>`; line.setAttribute('aria-valuemax', LOOP); line.setAttribute('aria-valuenow', T.toFixed(1)); line.setAttribute('aria-valuetext', T.toFixed(1) + ' seconds'); needle(); bars(); playIcon();
  }
  let shown = null; const playIcon = () => { const p = M.paused; if (shown === p) return; shown = p; const b = $('.play'); b.innerHTML = icon(p ? 'M6.5 4v12l10-6z' : 'M5.5 4h3v12h-3zM11.5 4h3v12h-3z'); b.setAttribute('aria-label', p ? 'Play' : 'Pause'); };
  function paint() {
    $$('[data-view]').forEach(b => { const v = b.dataset.view === S.view; b.setAttribute('aria-checked', v); b.tabIndex = v ? 0 : -1; }); $$('[data-layer]').forEach(b => b.setAttribute('aria-pressed', !S.off.has(b.dataset.layer)));
    const c = S.compare && S.view !== 'final', x = $('.split'); $('.compare').setAttribute('aria-pressed', c); $('.compare').setAttribute('aria-disabled', S.view === 'final'); $('.fly').setAttribute('aria-pressed', S.free); $('.fly span').textContent = S.free ? 'Back to film' : 'Free camera'; $('.open').classList.toggle('some', S.off.size > 0); box.classList.toggle('free', S.free);
    x.hidden = !c; x.style.left = 100 * S.split + '%'; x.setAttribute('aria-valuenow', Math.round(100 * S.split)); x.querySelector('em:last-of-type').textContent = VIEWS.find(v => v[0] === S.view)[2];
    E.v_lab_view(h, VIEWS.findIndex(v => v[0] === S.view), +S.compare, S.split, LAYERS.reduce((n, [k], i) => n | (S.off.has(k) ? 1 << i : 0), 0));
  }
  const hideTip = () => { const a = $('.tip'); if (a.hidden || a.style.opacity === '0') return; a.style.opacity = 0; clearTimeout(hide); hide = setTimeout(() => a.hidden = true, 500); }, tip = (t, ms = 7000) => { const a = $('.tip'); clearTimeout(hide); a.textContent = t; a.hidden = false; a.style.opacity = 1; hide = setTimeout(hideTip, ms); };
  const setView = k => { if (S.view !== k) { S.view = k; $(`[data-view=${k}]`).scrollIntoView({ block: 'nearest', inline: 'center', behavior: 'smooth' }); } paint(); };
  const toggleCompare = () => { if (S.view === 'final') { S.view = 'wireframe'; S.compare = true; } else S.compare = !S.compare; paint(); };
  let before = null;
  function setFree(on) {
    if (on === S.free) return; idle();
    if (on) {
      E.v_fly(h, 1); S.free = true; if (coarse && S.view !== 'final') { before = [S.view, S.compare]; S.view = 'final'; } // on a phone, the whole screen for the image
      tip(box.classList.contains('touch') ? 'Left stick to move, drag anywhere to look' : 'W A S D to move, drag or click to look, E and Q for up and down, Shift to go faster');
    } else { S.free = false; E.v_fly(h, 0); if (before && S.view === 'final') [S.view, S.compare] = before; before = null; if (document.pointerLockElement) document.exitPointerLock(); hideTip(); }
    paint();
  }
  const idle = () => { keys.clear(); stick.splice(0, 3, 0, 0, 1); lift = 0; hands(); look.id = null; knob(0, 0, false); $$('[data-lift]').forEach(b => b.classList.remove('on')); };
  const pad = $('.stick'), knob = (x, y, fast) => { pad.firstElementChild.style.transform = `translate(${x}px,${y}px)`; pad.classList.toggle('fast', fast); };

  // ---- the link keeps the moment, the view, the layers and the camera
  function link() {
    const n = v => +v.toPrecision(6), s = read(), q = ['t=' + s[0].toFixed(1), s[1] && 'paused', 'view=' + S.view, S.view !== 'final' && 'split=' + (S.compare ? S.split.toFixed(2) : 0), S.off.size && 'off=' + [...S.off].join(','), S.free && 'cam=' + [...s.subarray(10, 15)].map(n).join(',')].filter(Boolean).join('&');
    return location.origin + location.pathname.replace(/[^/]*$/, '') + 'debug/#' + q;
  }
  function readLink() {
    const q = new URLSearchParams(location.hash.slice(1)), get = (a, b) => q.get(a) ?? q.get(b), name = k => OLD[k] || k, v = name(get('view', 'ver')), s = parseFloat(get('split', 'corte')); if (q.has('t')) M.T = parseFloat(q.get('t')) || 0; if (q.has('paused') || q.has('pausa')) M.paused = true;
    if (VIEWS.some(x => x[0] === v)) S.view = v; if (!isNaN(s)) { S.compare = s > 0; if (s > 0) S.split = clamp(s, .03, .97); } (get('off', 'sin') || '').split(',').map(name).forEach(k => LAYERS.some(c => c[0] === k) && S.off.add(k));
    const c = (q.get('cam') || '').split(',').map(Number); if (c.length > 4 && c.every(isFinite)) { E.v_fly_from(h, ...c.slice(0, 5), c[5] || 0); S.free = true; }
    return !isNaN(s) || S.free;
  }
  async function share() {
    const url = link(), say = s => tip(s, 2200); history.replaceState(null, '', location.pathname + '?debug#' + url.split('#')[1]);
    if (coarse && navigator.share) { try { await navigator.share({ title: 'Velador', url }); } catch (e) { if (e.name !== 'AbortError') say('The link is in the address bar'); } return; }
    try { await navigator.clipboard.writeText(url); say('Link copied'); } catch (e) { say('The link is in the address bar'); }
  }

  // ---- controls
  $('.close').onclick = () => close(); $('.share').onclick = share; $('.compare').onclick = toggleCompare; $('.fly').onclick = () => setFree(!S.free); $('.play').onclick = () => { E.v_do(h, 3); playIcon(); }; $('.stats').onclick = e => e.currentTarget.classList.toggle('brief');
  $('.open').onclick = e => { const c = $('.layers'); c.hidden = !c.hidden; e.currentTarget.setAttribute('aria-expanded', !c.hidden); $('.dock').classList.toggle('inlayers', !c.hidden); };
  $$('[data-view]').forEach(b => b.onclick = () => setView(b.dataset.view)); $$('[data-layer]').forEach(b => b.onclick = () => { const k = b.dataset.layer; S.off.has(k) ? S.off.delete(k) : S.off.add(k); paint(); }); $$('[data-t]').forEach(b => b.onclick = () => { M.T = +b.dataset.t; });
  box.addEventListener('click', e => { if (e.detail && document.activeElement && box.contains(document.activeElement)) document.activeElement.blur(); }); // so the space bar keeps pausing
  const drag = (el, move, end) => el.addEventListener('pointerdown', e => { if (e.button) return; e.preventDefault(); e.stopPropagation(); el.setPointerCapture(e.pointerId); move(e, true); const id = e.pointerId, m = v => v.pointerId === id && move(v, false), f = v => { if (v.pointerId !== id) return; el.removeEventListener('pointermove', m); el.removeEventListener('lostpointercapture', f); end && end(); }; el.addEventListener('pointermove', m); el.addEventListener('lostpointercapture', f); });
  drag($('.split'), e => { cancelAnimationFrame(intro); S.split = clamp(e.clientX / box.clientWidth, .03, .97); paint(); });
  let was = false; drag(line, (e, first) => { if (first) { was = !M.paused; M.paused = true; } const r = line.getBoundingClientRect(); M.T = clamp((e.clientX - r.left) / r.width, 0, .9999) * LOOP; }, () => { if (was) M.paused = false; });
  drag(pad, e => { const b = pad.getBoundingClientRect(), R = b.width * .32, x = (e.clientX - b.left - b.width / 2) / R, y = (e.clientY - b.top - b.height / 2) / R, m = Math.hypot(x, y), k = m > 1 ? 1 / m : 1, fast = m > 2; stick.splice(0, 3, ...(m < .12 ? [0, 0, 1] : [x * k, y * k, fast ? 2.6 : 1])); hands(); knob(x * k * R, y * k * R, fast); hideTip(); }, () => { stick.splice(0, 3, 0, 0, 1); hands(); knob(0, 0, false); });
  $$('[data-lift]').forEach(b => drag(b, (e, first) => { if (first) { lift = +b.dataset.lift; hands(); b.classList.add('on'); hideTip(); } }, () => { lift = 0; hands(); b.classList.remove('on'); }));
  $('.split').addEventListener('keydown', e => { const d = { ArrowLeft: -.02, ArrowRight: .02 }[e.key]; if (d) { S.split = clamp(S.split + d, .03, .97); paint(); e.stopPropagation(); } });
  line.addEventListener('keydown', e => { const d = { ArrowLeft: -.1, ArrowRight: .1, PageDown: -2, PageUp: 2 }[e.key]; if (d) { M.T += d; e.stopPropagation(); } });
  $('.views').addEventListener('keydown', e => { const d = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (d) { const i = VIEWS.findIndex(v => v[0] === S.view), k = VIEWS[(i + d + VIEWS.length) % VIEWS.length][0]; setView(k); $(`[data-view=${k}]`).focus(); e.stopPropagation(); } });
  box.addEventListener('keydown', e => { if (e.key === ' ' && e.target.tagName === 'BUTTON') e.stopPropagation(); });
  canvas.addEventListener('wheel', e => { if (box.hidden || !S.free) return; e.preventDefault(); E.v_push(h, clamp(e.deltaY * (e.deltaMode ? 16 : 1), -120, 120) / 120 * .9); hideTip(); }, { passive: false });
  addEventListener('keyup', e => { if (keys.delete(e.key.toLowerCase())) hands(); }); addEventListener('blur', () => { keys.clear(); hands(); }); addEventListener('resize', () => { if (!box.hidden) { if (S.free) requestAnimationFrame(() => E.v_reshape(h)); numbers(); } }); document.addEventListener('pointerlockchange', () => { if (!document.pointerLockElement) freed = performance.now(); else hideTip(); });

  let timer = 0, first = true;
  function close() { box.hidden = true; clearInterval(timer); cancelAnimationFrame(intro); if (document.pointerLockElement) document.exitPointerLock(); idle(); S.free = false; before = null; E.v_lab_open(h, 0); }
  function open() {
    if (!box.hidden) return; E.v_lab_open(h, 1); const set = first && readLink(); box.hidden = false; paint(); numbers(); timer = setInterval(numbers, 250);
    if (first && !set && S.view !== 'final' && !media('(prefers-reduced-motion: reduce)')) { const t = performance.now(); (function enter() { const x = clamp((performance.now() - t - 300) / 1100, 0, 1), k = 1 - (1 - x) ** 3; S.split = .97 - .47 * k; paint(); if (x < 1) intro = requestAnimationFrame(enter); })(); }
    first = false;
  }
  return { open, key, takes: e => !box.hidden && point(e), painted() { ticks.push(performance.now()); needle(); }, get on() { return !box.hidden; } };
}
