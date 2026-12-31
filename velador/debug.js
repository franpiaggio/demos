// Velador from the inside: views, layers, a free camera and frame times, on the same scene the page is running.
// It opens with ?debug in the address or with the D key.
const VIEWS = [['final', 'Final', 'Final'], ['wireframe', 'Wire', 'Wireframe'], ['clay', 'Clay', 'Clay'], ['normals', 'Normals', 'Normals'], ['depth', 'Depth', 'Depth'], ['draws', 'Draws', 'Draw calls']];
const LAYERS = [['textures', 'Textures'], ['normalmaps', 'Normal maps'], ['baked', 'Baked light'], ['moon', 'Moonlight'], ['reflections', 'Reflections'], ['dof', 'Depth of field'], ['bloom', 'Bloom'], ['aa', 'Antialiasing']];
const STOPS = ['The moon', 'Balconies', 'The door', 'The room', 'The lamp', 'The model', 'The city', 'The square'];
// names used by the first links, which were in Spanish
const OLD = { malla: 'wireframe', arcilla: 'clay', normales: 'normals', distancia: 'depth', tandas: 'draws', texturas: 'textures', relieve: 'normalmaps', calculada: 'baked', luna: 'moon', reflejos: 'reflections', foco: 'dof', resplandor: 'bloom', suavizado: 'aa' };

// The path of the take and its camera, as ribbons with a fixed width on screen
const PATH_V = `layout(location=0) in vec4 aA; layout(location=1) in vec4 aB;
uniform mat4 uVP; uniform vec3 uCam; uniform float uEsc,uWide,uNear,uHide; uniform vec2 uRes; out float vT,vD;
void main(){
 vec3 a=(aA.xyz-uCam)*uEsc,b=(aB.xyz-uCam)*uEsc; vec4 p=uVP*vec4(a,1.),q=uVP*vec4(b,1.);
 if(p.w<uNear&&q.w<uNear||min(length(a),length(b))<uHide){ gl_Position=vec4(0.,0.,2.,1.); return; }
 if(p.w<uNear) p=mix(q,p,(q.w-uNear)/(q.w-p.w)); if(q.w<uNear) q=mix(p,q,(p.w-uNear)/(p.w-q.w));
 vec2 s=(q.xy/q.w-p.xy/p.w)*uRes; s/=max(length(s),1e-5); bool end=gl_VertexID>1; vec4 r=end?q:p;
 r.xy+=(vec2(-s.y,s.x)*(float(gl_VertexID&1)*2.-1.)+s*(end?.6:-.6))*uWide/uRes*r.w; vT=end?aB.w:aA.w; vD=length(end?b:a); gl_Position=r;
}`;
const PATH_F = `in float vT,vD; uniform vec3 uCol; uniform float uT; out vec4 oC; void main(){ oC=vec4(uCol*(vT<=uT?1.:.20),vD); }`;

const GOLD = [1, .62, .27], BLUE = [.24, .47, 1];
const FLAT = { // far windows and background of each view, in linear light
  wireframe: [[.012, .012, .014], [.0035, .0042, .0065]],
  normals: [[.218, .218, 1], [.010, .011, .017]],
  depth: [[.008, .035, .12], [.004, .008, .020]],
  draws: [[.12, .12, .13], [.008, .008, .011]],
};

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
#debug .tip{position:absolute;left:50%;transform:translateX(-50%);top:calc(max(10px,env(safe-area-inset-top)) + 84px);padding:8px 14px;border-radius:12px;background:var(--panel);border:1px solid var(--line);width:max-content;max-width:calc(100% - 32px);text-align:center;transition:opacity .5s}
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

export default async function (M) {
  const { gl, canvas, usa, atar, hacia, todo, aM, deM, LOOP, KE, FIJO } = M;
  const S = { view: 'wireframe', compare: true, split: .5, off: new Set(), free: false };
  const clamp = (v, a, b) => Math.min(b, Math.max(a, v)), add = (a, b, k = 1) => a.map((v, i) => v + b[i] * k), len = v => Math.hypot(...v), media = q => matchMedia(q).matches, coarse = media('(pointer: coarse)');

  // ---- the same programs of the scene, with the views inside
  const pr = {}; M.VARS.forEach(k => M.variante(k, pr, '#define VER\n'));
  const SHOW = M.prog(M.PV, '#define VER\n' + M.src('final_f'), 'view'), PATH = M.prog(PATH_V, PATH_F, 'path');
  const wait = gl.getExtension('KHR_parallel_shader_compile'), fresh = [...Object.values(pr), SHOW, PATH];
  while (wait && fresh.some(o => !gl.getProgramParameter(o.p, wait.COMPLETION_STATUS_KHR))) await new Promise(requestAnimationFrame);
  fresh.forEach(M.lista);

  // ---- wireframe: every edge once, from the triangles that are already on the GPU
  function edges(l) {
    let ix = l.ix;
    if (!ix) { ix = l.t === gl.UNSIGNED_INT ? new Uint32Array(l.n) : new Uint16Array(l.n); gl.bindBuffer(gl.COPY_READ_BUFFER, l.ib); gl.getBufferSubData(gl.COPY_READ_BUFFER, 0, ix); }
    const m = 2 ** Math.ceil(Math.log2(l.n + 1) + .5) - 1, A = new Int32Array(m + 1).fill(-1), B = new Int32Array(m + 1), o = new ix.constructor(l.n * 2); let n = 0;
    for (let i = 0; i < l.n; i += 3) for (let k = 0; k < 3; k++) {
      let a = ix[i + k], b = ix[i + (k + 1) % 3]; if (a > b) [a, b] = [b, a];
      let h = (Math.imul(a, 73856093) ^ Math.imul(b, 19349663)) & m; while (A[h] >= 0 && (A[h] !== a || B[h] !== b)) h = h + 1 & m;
      if (A[h] < 0) { A[h] = a; B[h] = b; o[n++] = a; o[n++] = b; }
    }
    const b = gl.createBuffer(); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, b); gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, o.subarray(0, n), gl.STATIC_DRAW); l.ix = null;
    return { b, n };
  }
  const faces = (l, g) => g === 'ramas' ? gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 6, l.n) : gl.drawElements(gl.TRIANGLES, l.n, l.t, 0);
  const hue = i => { // one colour per draw call, all equally bright (OKLCH to linear RGB)
    const h = i * 2.39996, l = .60 + .10 * (i * 7 % 3), a = .105 * Math.cos(h), b = .105 * Math.sin(h), L = (l + .3963 * a + .2158 * b) ** 3, m = (l - .1056 * a - .0639 * b) ** 3, s = (l - .0895 * a - 1.2915 * b) ** 3;
    return [4.0767 * L - 3.3077 * m + .2310 * s, -1.2685 * L + 2.6098 * m - .3413 * s, -.0042 * L - .7034 * m + 1.7076 * s].map(v => clamp(v, .01, 1)).concat(1);
  };
  const BATCH = {
    wireframe(o, l, g) { // the dark face goes first, so it hides what is behind
      gl.uniform4fv(o.u.uCol[0], [...(g === 'pieza' || g === 'aspas' ? GOLD : BLUE), 1]); gl.uniform1i(o.u.uVer[0], 1);
      gl.enable(gl.POLYGON_OFFSET_FILL); gl.polygonOffset(1, 1); faces(l, g); gl.disable(gl.POLYGON_OFFSET_FILL); gl.uniform1i(o.u.uVer[0], 5);
      if (g === 'ramas') return gl.drawArraysInstanced(gl.LINE_STRIP, 0, 6, l.n);
      const e = l.edges = l.edges || edges(l); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, e.b); gl.drawElements(gl.LINES, e.n, l.t, 0); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, l.ib);
    },
    draws(o, l, g) { l.hue = l.hue || hue(g === 'ramas' ? 5.3 : M.LOT.indexOf(l) + 1); gl.uniform4fv(o.u.uCol[0], l.hue); faces(l, g); },
  };

  // ---- how much is drawn per frame
  const count = { on: false, calls: 0, tris: 0 };
  const TRIS = { drawElements: (m, n) => m === gl.TRIANGLES ? n / 3 : 0, drawArrays: (m, a, n) => m === gl.TRIANGLES ? n / 3 : m === gl.TRIANGLE_STRIP ? n - 2 : 0, drawArraysInstanced: (m, a, n, i) => m === gl.TRIANGLE_STRIP ? (n - 2) * i : 0 };
  const watch = () => { for (const k in TRIS) { const f = gl[k]; gl[k] = (...a) => { if (count.on) { count.calls++; count.tris += TRIS[k](...a); } f.apply(gl, a); }; } }, unwatch = () => { for (const k in TRIS) delete gl[k]; };

  // ---- free camera: first person, no walls. It gets a hundred times smaller on the way into the model, and the scale next door is the same place
  const C = { pos: [0, 0, 0], vel: [0, 0, 0], yaw: 0, yawT: 0, pit: 0, pitT: 0, f: 1, fT: 1, F: 1, FT: 1, u0: 0, r0: 1, r: 1, t: 0, back: 0, last: null };
  const keys = new Set(), stick = [0, 0, 1], look = { id: null }; let lift = 0, freed = -1e4;
  const rel = c => add(c, FIJO, -1), KEYS = ['w', 'a', 's', 'd', 'q', 'e', 'arrowup', 'arrowdown', 'arrowleft', 'arrowright', 'shift'];
  function release(e) {
    C.yaw = C.yawT = e.yaw + (e.look ? e.look[0] : 0); C.pit = C.pitT = e.pit + (e.look ? e.look[1] : 0); C.pos = e.cam.slice(); C.vel = [0, 0, 0]; C.F = C.FT = e.F; C.f = e.f; C.fT = M.lente(canvas.width, canvas.height) * .82;
    C.u0 = e.T / LOOP; C.r0 = C.r = len(rel(e.cam)); C.t = performance.now(); C.back = 0; M.mira[0] = M.mira[1] = 0;
  }
  function fly(e) {
    const now = performance.now(), dt = Math.min(.1, (now - C.t) / 1000), ease = k => 1 - Math.exp(-dt * k); C.t = now;
    C.yaw += (C.yawT - C.yaw) * ease(26); C.pit += (C.pitT - C.pit) * ease(26); C.f += (C.fT - C.f) * ease(5);
    const [right, , back] = M.ejes(C.yaw, C.pit), on = (...k) => k.some(n => keys.has(n)) ? 1 : 0;
    const x = stick[0] + on('d', 'arrowright') - on('a', 'arrowleft'), y = lift + on('e') - on('q'), z = stick[1] + on('s', 'arrowdown') - on('w', 'arrowup');
    const v = .42 * C.r * (on('shift') ? 2.6 : stick[2]) / Math.max(1, Math.hypot(x, y, z)), want = add(add([0, y * v, 0], right, x * v), back, z * v); // the speed follows the scale of the place
    C.vel = C.vel.map((q, i) => q + (want[i] - q) * ease(8)); C.pos = add(C.pos, C.vel, dt); C.r = len(rel(C.pos));
    if (C.r > 60 || C.r < .25) {
      const g = C.r > 60 ? deM : aM, k = C.r > 60 ? 1 / KE : KE; C.pos = g(C.pos); C.vel = C.vel.map(q => q * k); C.F *= k; C.FT *= k; C.r *= k; probe.skip = true;
      for (const s of [M.PRI, SEC]) if (s.antes) s.antes.cam = g(s.antes.cam);
    }
    C.F *= (C.FT / C.F) ** ease(6);
    if (x || y || z || len(C.vel) > .002 * C.r || Math.abs(C.yawT - C.yaw) + Math.abs(C.pitT - C.pit) > 1e-4 || Math.abs(Math.log(C.FT / C.F)) > .01 || Math.abs(C.fT - C.f) > .002) M.repinta();
    const u = ((C.u0 - Math.log(C.r / C.r0) / Math.log(KE)) % 1 + 1) % 1, b = M.estado(u * LOOP, 1);
    return C.last = { ...e, libre: true, cam: C.pos, yaw: C.yaw, pit: C.pit, look: [0, 0], f: C.f, F: C.F, Ap: .42 * C.F * b.Ap / b.F, x: b.x, real: b.real, cerca: Math.min(.3, .010 + .006 * C.r) };
  }
  function comeBack(e) { // one second to go back to the path
    const now = performance.now(); C.back = Math.max(0, C.back - Math.min(.1, (now - C.t) / 1000) / .9); C.t = now; const a = C.last, w = C.back * C.back * (3 - 2 * C.back), mix = (p, q) => q + (p - q) * w, mixl = (p, q) => Math.exp(mix(Math.log(p), Math.log(q)));
    const p = rel(a.cam), q = rel(e.cam), rp = len(p), rq = len(q), d = p.map((v, i) => mix(v / rp, q[i] / rq)), n = len(d), r = mixl(rp, rq), turn = Math.round((e.yaw - a.yaw) / 6.2831853) * 6.2831853; M.repinta();
    return { ...e, libre: true, cam: d.map((v, i) => FIJO[i] + v / n * r), yaw: mix(a.yaw + turn, e.yaw), pit: mix(a.pit, e.pit), f: mix(a.f, e.f), F: mixl(a.F, e.F), Ap: mix(a.Ap, e.Ap), x: mix(a.x, e.x), real: mix(a.real, e.real) };
  }
  // autofocus: how far are a few points around the centre of the frame. The answer arrives some frames later, so nothing waits for it
  const SPOTS = [[0, 0], [0, -.14], [0, -.27], [-.13, -.07], [.13, -.07], [-.09, .09], [.09, .09]], probe = { b: null, sync: null, skip: false, v: new Float32Array(4 * SPOTS.length), done: false };
  function focus(v) {
    if (probe.done) return; probe.done = true;
    if (probe.sync) {
      if (gl.getSyncParameter(probe.sync, gl.SYNC_STATUS) !== gl.SIGNALED) return; gl.deleteSync(probe.sync); probe.sync = null; gl.bindBuffer(gl.PIXEL_PACK_BUFFER, probe.b); gl.getBufferSubData(gl.PIXEL_PACK_BUFFER, 0, probe.v); gl.bindBuffer(gl.PIXEL_PACK_BUFFER, null); gl.deleteBuffer(probe.b);
      const near = SPOTS.map((p, i) => probe.v[4 * i + 3]).filter(d => d > 0 && d < 4 * C.r).sort((a, b) => a - b); if (!probe.skip && near.length) C.FT = Math.max(.03 * C.r, near[Math.floor((near.length - 1) * .35)]); probe.skip = false;
    }
    probe.b = gl.createBuffer(); gl.bindBuffer(gl.PIXEL_PACK_BUFFER, probe.b); gl.bufferData(gl.PIXEL_PACK_BUFFER, probe.v.byteLength, gl.STREAM_READ); SPOTS.forEach(([x, y], i) => gl.readPixels(Math.floor((.5 + x) * v.W), Math.floor((.5 + y) * v.H), 1, 1, gl.RGBA, gl.FLOAT, 16 * i)); gl.bindBuffer(gl.PIXEL_PACK_BUFFER, null); probe.sync = gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0);
  }
  const turn = (dx, dy, k) => { C.yawT += dx * k; C.pitT = clamp(C.pitT - dy * k, -1.5, 1.5); M.repinta(); };
  function point(e) { // pointer on the image while the camera is free: look around
    if (!S.free) return false; const t = e.type;
    if (document.pointerLockElement === canvas) { if (t === 'pointermove') turn(e.movementX, e.movementY, .0021); return true; }
    if (t === 'pointerdown') { if (e.pointerType === 'touch') box.classList.add('touch'); if (look.id === null) { canvas.setPointerCapture(e.pointerId); Object.assign(look, { id: e.pointerId, x: e.clientX, y: e.clientY, x0: e.clientX, y0: e.clientY, t: e.timeStamp }); } return true; }
    if (e.pointerId !== look.id) return true;
    if (t === 'pointermove') { turn(e.clientX - look.x, e.clientY - look.y, 2.4 / Math.min(canvas.clientWidth, canvas.clientHeight)); look.x = e.clientX; look.y = e.clientY; return true; }
    look.id = null; if (t === 'pointerup' && e.pointerType === 'mouse' && e.timeStamp - look.t < 300 && Math.hypot(e.clientX - look.x0, e.clientY - look.y0) < 5 && canvas.requestPointerLock) { const p = canvas.requestPointerLock(); if (p && p.catch) p.catch(() => {}); }
    return true;
  }

  // ---- the path of the take: a curve that goes into the model and continues there, a hundred times smaller
  const N = 520, curve = gl.createVertexArray(), marker = gl.createVertexArray(), buf = gl.createBuffer(); let film = null;
  {
    const P = new Float32Array((N + 1) * 4); for (let i = 0; i <= N; i++) P.set([...M.estado(i / N * LOOP, 1).cam, i / N], i * 4);
    const build = (v, b, d, stride) => { gl.bindVertexArray(v); gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.bufferData(gl.ARRAY_BUFFER, d, gl.DYNAMIC_DRAW); for (const i of [0, 1]) { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, 4, gl.FLOAT, false, stride, 16 * i); gl.vertexAttribDivisor(i, 1); } gl.bindVertexArray(null); };
    build(curve, gl.createBuffer(), P, 16); build(marker, buf, new Float32Array(8 * 8), 32);
  }
  function drawPath(v) {
    if (S.free) focus(v); if (!S.free && !C.back || !film || !C.last) return; const e = film, [d, a, t] = M.ejes(e.yaw, e.pit), z = .085 * len(rel(e.cam)), W = canvas.width, H = canvas.height, f = e.f / (1 + (W / H + H / W) / (64 * e.f * e.f)), x = .5 * Math.sqrt(W / H) / f * z, y = .5 * Math.sqrt(H / W) / f * z;
    const c = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([i, j]) => add(add(add(e.cam, t, -z), d, i * x), a, j * y)), s = []; for (let i = 0; i < 4; i++) s.push(...e.cam, 0, ...c[i], 0, ...c[i], 0, ...c[(i + 1) % 4], 0);
    gl.bindBuffer(gl.ARRAY_BUFFER, buf); gl.bufferSubData(gl.ARRAY_BUFFER, 0, new Float32Array(s));
    const w = (S.free ? 1 : C.back) * (modo.liso ? 1 : 1.5 / C.last.x);
    for (const j of [-1, 0, 1]) {
      const n = M.vistaEn(v, j); usa(PATH, { uVP: v.vp, uCam: n.cam, uEsc: n.esc, uRes: [v.W, v.H], uWide: Math.max(1.1, .0011 * Math.sqrt(v.W * v.H)), uNear: C.last.cerca, uHide: .1 * C.r, uT: e.T / LOOP, uCol: GOLD.map(q => q * w) });
      gl.bindVertexArray(curve); gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, N); if (len(add(n.cam, e.cam, -1)) < .2 * len(rel(e.cam))) continue; // not from inside the camera itself
      gl.bindVertexArray(marker); usa(PATH, { uCol: [1, .86, .62].map(q => q * w) }); gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, 8);
    }
  }

  // ---- what the page calls on every frame
  const SEC = M.serie(); let stale = true;
  const layers = () => { const s = S.off, op = {}; if (s.has('moon')) { op.luna = [.012, .011, .010]; op.lam = [0, 0, 0]; } if (s.has('reflections')) op.cub = 0; if (s.has('normalmaps')) op.nor = 0; return { op, uni: { uVer: 0, uCap: [s.has('textures') ? 0 : 1, s.has('baked') ? 0 : 1], uFoc: 1 } }; };
  const modo = {
    pr, uni: {}, op: {}, lote: null, liso: null, traza: drawPath, toma: point,
    limpia() { gl.disable(gl.DEPTH_TEST); gl.disable(gl.BLEND); gl.clearColor(...FLAT[S.view][1], 4e4); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT); },
    entero: () => S.view === 'final' || S.compare,
    antes(e) {
      Object.assign(modo, layers()); film = e; probe.done = false; Object.assign(count, { on: true, calls: 0, tris: 0 });
      const r = S.free ? fly(e) : C.back > 0 && C.last ? comeBack(e) : { ...e }; if (S.off.has('dof')) r.Ap = 0; if (S.off.has('bloom')) r.niebla = 0; if (S.off.has('aa')) r.fijo = true; return r;
    },
    encima(e, W, H, fresh) {
      if (S.view !== 'final') {
        const clay = S.view === 'clay'; if (!clay) { W = canvas.width; H = canvas.height; } // these are cheap, so they always run at full size
        if (S.compare) count.on = false; const c = S.compare ? S.split : 0, cw = canvas.width, ch = canvas.height, f = e.f / (1 + (W / H + H / W) / (64 * e.f * e.f)), tan = [.5 * Math.sqrt(W / H) / f, .5 * Math.sqrt(H / W) / f];
        const x0 = Math.max(0, Math.floor((c > .5 ? .5 + (c - .5) / (1 + .125 * (tan[0] ** 2 + tan[1] ** 2)) : c) * W) - 4);
        modo.uni = { uVer: { clay: 0, normals: 2, depth: 3 }[S.view] ?? 4, uCap: clay ? [0, 1] : [1, 1], uFoc: e.F }; if (clay) modo.op = { ...modo.op, nor: 0, cub: 0 }; modo.lote = BATCH[S.view] || null; modo.liso = clay ? null : FLAT[S.view][0];
        gl.enable(gl.SCISSOR_TEST); gl.scissor(x0, 0, W - x0, H); const { a } = M.escena({ ...e, Ap: 0, desde: x0 }, W, H, fresh || stale || e.fijo, SEC); stale = false;
        const x = Math.round(c * cw); gl.scissor(x, 0, cw - x, ch); hacia(null, cw, ch); usa(SHOW, { iLuz: 0, uUso: [W, H], uRes: [cw, ch], uTan: tan, iExp: e.x, iTono: clay ? 1 : 0 }); atar(0, a.tex); todo(); gl.disable(gl.SCISSOR_TEST); modo.lote = modo.liso = null;
      }
      count.on = false; ticks.push(performance.now()); if (!M.reloj && !M.pausa) modo.midio(e.T, M.tardo); needle();
    },
    midio(T, ms) { const i = Math.floor(T / LOOP * BARS) % BARS; times[i] = times[i] ? times[i] + (ms - times[i]) * .35 : ms; lastMs = lastMs ? lastMs + (ms - lastMs) * .12 : ms; },
    tecla(e) { // keys, before the page sees them
      if (e.ctrlKey || e.metaKey || e.altKey) return false; const k = e.key.toLowerCase();
      if (S.free && KEYS.includes(k)) { keys.add(k); hideTip(); M.repinta(); e.preventDefault(); return true; }
      if (k === 'escape') { if (document.pointerLockElement || performance.now() - freed < 400) return true; S.free ? setFree(false) : close(); }
      else if (k === 'd') close(); else if (k === 'c') toggleCompare(); else if (k === 'f') setFree(!S.free); else if (VIEWS[+k - 1]) setView(VIEWS[+k - 1][0]); else return false;
      return true;
    },
  };

  // ---- panel
  const box = document.createElement('div'); box.id = 'debug'; box.lang = 'en'; box.hidden = true; box.innerHTML = MARKUP; if (coarse) box.classList.add('touch'); const css = document.createElement('style'); css.textContent = STYLE; document.head.append(css); document.body.append(box);
  const $ = q => box.querySelector(q), $$ = q => [...box.querySelectorAll(q)], num = v => Math.round(v).toLocaleString('en-US');
  const BARS = 220, times = new Float32Array(BARS), ticks = []; let lastMs = 0, hide = 0, intro = 0;
  const card = (() => { const x = gl.getExtension('WEBGL_debug_renderer_info'); return String(gl.getParameter(x ? x.UNMASKED_RENDERER_WEBGL : gl.RENDERER)).replace(/^ANGLE \([^,]+, /, '').replace(/ANGLE Metal Renderer: /, '').replace(/\((R|TM)\)/g, '').replace(/ ?\(0x.*$/, '').replace(/ Direct3D.*$| OpenGL.*$|, .*$/, '').replace(/\s+/g, ' ').trim(); })();
  const line = $('.line'), plot = line.querySelector('canvas'), g2 = plot.getContext('2d'), hand = line.querySelector('s');
  $('.stops').innerHTML = M.MOMENTOS.map((t, i) => `<button data-t="${t}" style="left:${100 * t / LOOP}%">${STOPS[i] || ''}</button>`).join(''); $('.stats').classList.toggle('brief', media('(max-width: 819px), (max-height: 480px)'));

  function needle() { hand.style.left = 100 * M.T / LOOP + '%'; }
  function bars() {
    const w = line.clientWidth, h = 40, r = Math.min(3, devicePixelRatio || 1); if (!w) return; if (plot.width !== Math.round(w * r)) { plot.width = Math.round(w * r); plot.height = h * r; }
    const order = [...times].filter(v => v).sort((a, b) => a - b), top = Math.max(20, (order[Math.floor(order.length * .97)] || 0) * 1.15), y = v => h - 1 - (h - 4) * Math.min(1, v / top); g2.setTransform(r, 0, 0, r, 0, 0); g2.clearRect(0, 0, w, h);
    const step = w / BARS; for (let i = 0; i < BARS; i++) { const v = times[i]; g2.fillStyle = !v ? '#ffffff2e' : v > 17.2 ? '#ff8f6b' : '#ffcd8cb0'; const a = v ? y(v) : h - 2.5; g2.fillRect(i * step, a, Math.max(.8, step - .7), h - a); }
    g2.fillStyle = '#ffffff40'; g2.fillRect(0, Math.round(y(16.67)), w, 1.5 / r); g2.fillStyle = '#c9c2b4'; g2.font = '10px -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif'; g2.fillText('16.7 ms', 2, Math.max(9, y(16.67) - 3));
  }
  function numbers() {
    const now = performance.now(); while (ticks.length && now - ticks[0] > 1000) ticks.shift(); const n = ticks.length > 1 ? (ticks.length - 1) * 1000 / (ticks[ticks.length - 1] - ticks[0]) : 0;
    $('.stats').innerHTML = `<b>${M.pausa && n < 5 ? 'Paused' : Math.round(n) + ' fps'}</b> <span>${lastMs ? lastMs.toFixed(1) + (M.reloj ? ' ms GPU' : ' ms') : ''}</span><span class="more"><br>${num(count.tris)} triangles in ${count.calls} draw calls<br>${card}, ${canvas.width}×${canvas.height} at ${Math.round(100 * M.ancho / canvas.width)}%</span>`;
    $('.clock').innerHTML = `${M.T.toFixed(1)} s<small>of ${LOOP} s</small>`; line.setAttribute('aria-valuemax', LOOP); line.setAttribute('aria-valuenow', M.T.toFixed(1)); line.setAttribute('aria-valuetext', M.T.toFixed(1) + ' seconds'); needle(); bars(); playIcon();
  }
  let shown = null; const playIcon = () => { if (shown === M.pausa) return; shown = M.pausa; const b = $('.play'); b.innerHTML = icon(M.pausa ? 'M6.5 4v12l10-6z' : 'M5.5 4h3v12h-3zM11.5 4h3v12h-3z'); b.setAttribute('aria-label', M.pausa ? 'Play' : 'Pause'); };
  function paint() {
    $$('[data-view]').forEach(b => { const v = b.dataset.view === S.view; b.setAttribute('aria-checked', v); b.tabIndex = v ? 0 : -1; }); $$('[data-layer]').forEach(b => b.setAttribute('aria-pressed', !S.off.has(b.dataset.layer)));
    const c = S.compare && S.view !== 'final', x = $('.split'); $('.compare').setAttribute('aria-pressed', c); $('.compare').setAttribute('aria-disabled', S.view === 'final'); $('.fly').setAttribute('aria-pressed', S.free); $('.fly span').textContent = S.free ? 'Back to film' : 'Free camera'; $('.open').classList.toggle('some', S.off.size > 0); box.classList.toggle('free', S.free);
    x.hidden = !c; x.style.left = 100 * S.split + '%'; x.setAttribute('aria-valuenow', Math.round(100 * S.split)); x.querySelector('em:last-of-type').textContent = VIEWS.find(v => v[0] === S.view)[2]; M.repinta();
  }
  const hideTip = () => { const a = $('.tip'); if (a.hidden || a.style.opacity === '0') return; a.style.opacity = 0; clearTimeout(hide); hide = setTimeout(() => a.hidden = true, 500); }, tip = (t, ms = 7000) => { const a = $('.tip'); clearTimeout(hide); a.textContent = t; a.hidden = false; a.style.opacity = 1; hide = setTimeout(hideTip, ms); };
  const setView = k => { if (S.view !== k) { S.view = k; stale = true; $(`[data-view=${k}]`).scrollIntoView({ block: 'nearest', inline: 'center', behavior: 'smooth' }); } paint(); };
  const toggleCompare = () => { if (S.view === 'final') { S.view = 'wireframe'; S.compare = true; } else S.compare = !S.compare; stale = true; paint(); };
  let before = null;
  function setFree(on) {
    if (on === S.free) return; idle();
    if (on) {
      release(C.back && C.last ? C.last : { ...film, look: M.mira.slice() }); S.free = true; if (coarse && S.view !== 'final') { before = [S.view, S.compare]; S.view = 'final'; } // on a phone, the whole screen for the image
      tip(box.classList.contains('touch') ? 'Left stick to move, drag anywhere to look' : 'W A S D to move, drag or click to look, E and Q for up and down, Shift to go faster');
    } else { S.free = false; C.back = 1; C.t = performance.now(); if (before && S.view === 'final') [S.view, S.compare] = before; before = null; if (document.pointerLockElement) document.exitPointerLock(); hideTip(); }
    stale = true; paint();
  }
  const idle = () => { keys.clear(); stick.splice(0, 3, 0, 0, 1); lift = 0; look.id = null; knob(0, 0, false); $$('[data-lift]').forEach(b => b.classList.remove('on')); };
  const pad = $('.stick'), knob = (x, y, fast) => { pad.firstElementChild.style.transform = `translate(${x}px,${y}px)`; pad.classList.toggle('fast', fast); };

  // ---- the link keeps the moment, the view, the layers and the camera
  function link() {
    const n = v => +v.toPrecision(6), h = ['t=' + M.T.toFixed(1), M.pausa && 'paused', 'view=' + S.view, S.view !== 'final' && 'split=' + (S.compare ? S.split.toFixed(2) : 0), S.off.size && 'off=' + [...S.off].join(','), S.free && 'cam=' + [...C.pos, C.yaw, C.pit].map(n).join(',')].filter(Boolean).join('&');
    return location.origin + location.pathname.replace(/[^/]*$/, '') + 'debug/#' + h;
  }
  function readLink() {
    const q = new URLSearchParams(location.hash.slice(1)), get = (a, b) => q.get(a) ?? q.get(b), name = k => OLD[k] || k, v = name(get('view', 'ver')), s = parseFloat(get('split', 'corte')); if (q.has('t')) M.T = parseFloat(q.get('t')) || 0; if (q.has('paused') || q.has('pausa')) M.pausa = true;
    if (VIEWS.some(x => x[0] === v)) S.view = v; if (!isNaN(s)) { S.compare = s > 0; if (s > 0) S.split = clamp(s, .03, .97); } (get('off', 'sin') || '').split(',').map(name).forEach(k => LAYERS.some(c => c[0] === k) && S.off.add(k));
    const c = (q.get('cam') || '').split(',').map(Number); if (c.length > 4 && c.every(isFinite)) { release(M.estado(M.T, M.lente(canvas.width, canvas.height))); const p = c.slice(0, 3); Object.assign(C, { pos: c.length > 5 ? add(p, M.ejes(c[3], c[4])[2], c[5]) : p, yaw: c[3], yawT: c[3], pit: c[4], pitT: c[4], f: C.fT }); C.r = len(rel(C.pos)); C.F = C.FT = c[5] || .5 * C.r; S.free = true; }
    return !isNaN(s) || S.free;
  }
  async function share() {
    const url = link(), say = s => tip(s, 2200); history.replaceState(null, '', location.pathname + '?debug#' + url.split('#')[1]);
    if (coarse && navigator.share) { try { await navigator.share({ title: 'Velador', url }); } catch (e) { if (e.name !== 'AbortError') say('The link is in the address bar'); } return; }
    try { await navigator.clipboard.writeText(url); say('Link copied'); } catch (e) { say('The link is in the address bar'); }
  }

  // ---- controls
  $('.close').onclick = () => close(); $('.share').onclick = share; $('.compare').onclick = toggleCompare; $('.fly').onclick = () => setFree(!S.free); $('.play').onclick = () => { M.pausa = !M.pausa; playIcon(); }; $('.stats').onclick = e => e.currentTarget.classList.toggle('brief');
  $('.open').onclick = e => { const c = $('.layers'); c.hidden = !c.hidden; e.currentTarget.setAttribute('aria-expanded', !c.hidden); $('.dock').classList.toggle('inlayers', !c.hidden); };
  $$('[data-view]').forEach(b => b.onclick = () => setView(b.dataset.view)); $$('[data-layer]').forEach(b => b.onclick = () => { const k = b.dataset.layer; S.off.has(k) ? S.off.delete(k) : S.off.add(k); paint(); }); $$('[data-t]').forEach(b => b.onclick = () => { M.T = +b.dataset.t; });
  box.addEventListener('click', e => { if (e.detail && document.activeElement && box.contains(document.activeElement)) document.activeElement.blur(); }); // so the space bar keeps pausing
  const drag = (el, move, end) => el.addEventListener('pointerdown', e => { if (e.button) return; e.preventDefault(); e.stopPropagation(); el.setPointerCapture(e.pointerId); move(e, true); const id = e.pointerId, m = v => v.pointerId === id && move(v, false), f = v => { if (v.pointerId !== id) return; el.removeEventListener('pointermove', m); el.removeEventListener('lostpointercapture', f); end && end(); }; el.addEventListener('pointermove', m); el.addEventListener('lostpointercapture', f); });
  drag($('.split'), e => { cancelAnimationFrame(intro); S.split = clamp(e.clientX / box.clientWidth, .03, .97); paint(); });
  let was = false; drag(line, (e, first) => { if (first) { was = !M.pausa; M.pausa = true; } const r = line.getBoundingClientRect(); M.T = clamp((e.clientX - r.left) / r.width, 0, .9999) * LOOP; }, () => { if (was) M.pausa = false; });
  drag(pad, e => { const b = pad.getBoundingClientRect(), R = b.width * .32, x = (e.clientX - b.left - b.width / 2) / R, y = (e.clientY - b.top - b.height / 2) / R, m = Math.hypot(x, y), k = m > 1 ? 1 / m : 1, fast = m > 2; stick.splice(0, 3, ...(m < .12 ? [0, 0, 1] : [x * k, y * k, fast ? 2.6 : 1])); knob(x * k * R, y * k * R, fast); hideTip(); M.repinta(); }, () => { stick.splice(0, 3, 0, 0, 1); knob(0, 0, false); });
  $$('[data-lift]').forEach(b => drag(b, (e, first) => { if (first) { lift = +b.dataset.lift; b.classList.add('on'); hideTip(); M.repinta(); } }, () => { lift = 0; b.classList.remove('on'); }));
  $('.split').addEventListener('keydown', e => { const d = { ArrowLeft: -.02, ArrowRight: .02 }[e.key]; if (d) { S.split = clamp(S.split + d, .03, .97); paint(); e.stopPropagation(); } });
  line.addEventListener('keydown', e => { const d = { ArrowLeft: -.1, ArrowRight: .1, PageDown: -2, PageUp: 2 }[e.key]; if (d) { M.T += d; e.stopPropagation(); } });
  $('.views').addEventListener('keydown', e => { const d = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (d) { const i = VIEWS.findIndex(v => v[0] === S.view), k = VIEWS[(i + d + VIEWS.length) % VIEWS.length][0]; setView(k); $(`[data-view=${k}]`).focus(); e.stopPropagation(); } });
  box.addEventListener('keydown', e => { if (e.key === ' ' && e.target.tagName === 'BUTTON') e.stopPropagation(); });
  canvas.addEventListener('wheel', e => { if (box.hidden || !S.free) return; e.preventDefault(); C.vel = add(C.vel, M.ejes(C.yaw, C.pit)[2], clamp(e.deltaY * (e.deltaMode ? 16 : 1), -120, 120) / 120 * .9 * C.r); hideTip(); M.repinta(); }, { passive: false });
  addEventListener('keyup', e => keys.delete(e.key.toLowerCase())); addEventListener('blur', () => keys.clear()); addEventListener('resize', () => { if (!box.hidden) { if (S.free) C.fT = M.lente(canvas.width, canvas.height) * .82; numbers(); } }); document.addEventListener('pointerlockchange', () => { if (!document.pointerLockElement) freed = performance.now(); else hideTip(); });

  let timer = 0, first = true;
  function close() { box.hidden = true; clearInterval(timer); cancelAnimationFrame(intro); if (document.pointerLockElement) document.exitPointerLock(); idle(); S.free = false; C.back = 0; before = null; unwatch(); M.activar(null); }
  function open() {
    if (!box.hidden) return; const set = first && readLink(); box.hidden = false; watch(); stale = true; M.activar(modo); paint(); numbers(); timer = setInterval(numbers, 250);
    if (first && !set && S.view !== 'final' && !media('(prefers-reduced-motion: reduce)')) { const t = performance.now(); (function enter() { const x = clamp((performance.now() - t - 300) / 1100, 0, 1), k = 1 - (1 - x) ** 3; S.split = .97 - .47 * k; paint(); if (x < 1) intro = requestAnimationFrame(enter); })(); }
    first = false;
  }
  return { open };
}
