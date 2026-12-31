// Velador por dentro: vistas, capas, cámara libre y tiempos sobre la misma escena que corre en la página.
// Se abre con ?debug en la dirección o con la tecla D.
const VISTAS = [['final', 'Final'], ['malla', 'Malla'], ['arcilla', 'Arcilla'], ['normales', 'Normales'], ['distancia', 'Distancia'], ['tandas', 'Tandas']];
const CAPAS = [['texturas', 'Texturas'], ['relieve', 'Relieve'], ['calculada', 'Luz calculada'], ['luna', 'Luz de la luna'], ['reflejos', 'Reflejos'], ['foco', 'Foco'], ['resplandor', 'Resplandor'], ['suavizado', 'Suavizado']];
const PARADAS = ['La luna', 'Los balcones', 'La puerta', 'La pieza', 'El velador', 'La maqueta', 'La ciudad', 'La plaza'];

// El recorrido y la cámara de la toma, como cintas de ancho fijo en la pantalla
const TRAZO_V = `layout(location=0) in vec4 aA; layout(location=1) in vec4 aB;
uniform mat4 uVP; uniform vec3 uCam; uniform float uEsc,uAn,uPie,uLejos; uniform vec2 uRes; out float vT,vD;
void main(){
 vec3 a=(aA.xyz-uCam)*uEsc,b=(aB.xyz-uCam)*uEsc; vec4 p=uVP*vec4(a,1.),q=uVP*vec4(b,1.);
 if(p.w<uPie&&q.w<uPie||min(length(a),length(b))<uLejos){ gl_Position=vec4(0.,0.,2.,1.); return; }
 if(p.w<uPie) p=mix(q,p,(q.w-uPie)/(q.w-p.w)); if(q.w<uPie) q=mix(p,q,(p.w-uPie)/(p.w-q.w));
 vec2 s=(q.xy/q.w-p.xy/p.w)*uRes; s/=max(length(s),1e-5); bool fin=gl_VertexID>1; vec4 r=fin?q:p;
 r.xy+=(vec2(-s.y,s.x)*(float(gl_VertexID&1)*2.-1.)+s*(fin?.6:-.6))*uAn/uRes*r.w; vT=fin?aB.w:aA.w; vD=length(fin?b:a); gl_Position=r;
}`;
const TRAZO_F = `in float vT,vD; uniform vec3 uCol; uniform float uT; out vec4 oC; void main(){ oC=vec4(uCol*(vT<=uT?1.:.20),vD); }`;

const ORO = [1, .62, .27], AZUL = [.24, .47, 1];
const PLANAS = { // color de las ventanas lejanas y del fondo en cada vista, en luz lineal
  malla: [[.012, .012, .014], [.0035, .0042, .0065]],
  normales: [[.218, .218, 1], [.010, .011, .017]],
  distancia: [[.008, .035, .12], [.004, .008, .020]],
  tandas: [[.12, .12, .13], [.008, .008, .011]],
};

const ESTILO = `
#debug{--oro:#ffcd8c;--coral:#ff8f6b;--tinta:#fbf7ee;--gris:#b8b2a6;--borde:#ffffff26;--fondo:#16130ff5;position:fixed;inset:0;pointer-events:none;color:var(--tinta);
 font:13px/1.35 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;font-variant-numeric:tabular-nums;user-select:none;-webkit-user-select:none;-webkit-tap-highlight-color:transparent}
#debug[hidden],#debug [hidden]{display:none!important}
#debug button{font:inherit;color:inherit;background:none;border:0;padding:0;display:flex;align-items:center;justify-content:center;gap:7px;cursor:pointer;touch-action:manipulation;pointer-events:auto;white-space:nowrap}
#debug svg{width:18px;height:18px;flex:none;fill:none;stroke:currentColor;stroke-width:1.6;stroke-linecap:round;stroke-linejoin:round;pointer-events:none}
#debug :focus-visible{outline:2px solid var(--oro);outline-offset:2px}
#debug .numeros{position:absolute;left:max(10px,env(safe-area-inset-left));top:max(10px,env(safe-area-inset-top));max-width:calc(100% - 118px);padding:7px 13px 8px;border-radius:14px;background:var(--fondo);border:1px solid var(--borde);font-size:12px;line-height:1.4;color:#d8d2c5}
#debug .numeros b{font-size:17px;font-weight:600;letter-spacing:-.01em;color:var(--tinta)}#debug .numeros span{white-space:nowrap}
#debug .esquina{position:absolute;right:max(10px,env(safe-area-inset-right));top:max(10px,env(safe-area-inset-top));display:flex;gap:6px}
#debug .esquina button{height:40px;min-width:40px;padding:0 11px;border-radius:20px;background:var(--fondo);border:1px solid var(--borde)}
#debug .corte{position:absolute;top:0;bottom:0;width:44px;margin-left:-22px;cursor:ew-resize;touch-action:none;pointer-events:auto}
#debug .corte:before{content:"";position:absolute;left:21.25px;top:0;bottom:0;width:1.5px;background:var(--tinta);opacity:.85}
#debug .corte u{position:absolute;left:4px;top:44%;width:36px;height:36px;border-radius:50%;background:var(--fondo);border:1.5px solid var(--tinta);display:grid;place-items:center;text-decoration:none}
#debug.libre .corte{pointer-events:none}#debug.libre .corte u{pointer-events:auto}
#debug .corte em{position:absolute;top:calc(44% + 7px);font-style:normal;padding:2px 8px;border-radius:7px;background:var(--fondo);font-size:12px;white-space:nowrap}
#debug .corte em:first-of-type{right:48px}#debug .corte em:last-of-type{left:48px}
#debug .mesa{position:absolute;left:0;right:0;bottom:max(12px,env(safe-area-inset-bottom));margin:auto;width:min(1060px,calc(100% - 24px - env(safe-area-inset-left) - env(safe-area-inset-right)));
 background:var(--fondo);border:1px solid var(--borde);border-radius:18px;pointer-events:auto;box-shadow:0 8px 28px #0005}
#debug .fila{display:flex;align-items:center;justify-content:space-between;gap:10px;padding:8px 8px 0}
#debug .vistas{display:flex;gap:2px;padding:2px;border-radius:11px;background:#ffffff0d;overflow-x:auto;scrollbar-width:none}
#debug .vistas::-webkit-scrollbar{display:none}
#debug .vistas button{height:34px;padding:0 12px;border-radius:9px;color:#ddd7ca}
#debug .vistas [aria-checked=true]{background:var(--oro);color:#1d1812;font-weight:550}
#debug .modos{display:flex;gap:4px}
#debug .modos button{height:36px;padding:0 11px;border-radius:10px;color:var(--gris)}
#debug .modos [aria-pressed=true],#debug .modos [aria-expanded=true]{color:var(--oro);background:#ffcd8c1c}
#debug .modos [aria-disabled=true]{opacity:.4}
#debug .parcial:after{content:"";width:6px;height:6px;margin-left:-2px;border-radius:50%;background:var(--oro)}
#debug .capas{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:0 6px;padding:8px 10px 6px;border-bottom:1px solid var(--borde)}
#debug .capas button{justify-content:flex-start;height:36px;gap:9px;padding:0 6px;border-radius:8px}
#debug .capas button:before{content:"";flex:none;width:14px;height:14px;border:1px solid #ffffff66;border-radius:4px;box-sizing:border-box}
#debug .capas [aria-pressed=true]:before{border-color:transparent;background:var(--oro) center/12px 12px no-repeat url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3E%3Cpath d='m3 8 3 3 7-7' fill='none' stroke='%231d1812' stroke-width='2.1' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E")}
#debug .capas [aria-pressed=false]{color:var(--gris)}
#debug .tiempo{display:flex;align-items:flex-start;gap:8px;padding:8px 14px 9px 6px}
#debug .tiempo>button{width:40px;height:40px;color:var(--oro);border-radius:10px}
#debug .tiempo>button svg{fill:currentColor;stroke:none}
#debug .linea{position:relative;flex:1;height:40px;cursor:pointer;touch-action:none;min-width:0}
#debug .linea canvas{position:static;width:100%;height:40px;opacity:1;transition:none;cursor:inherit}
#debug .linea s{position:absolute;top:0;height:40px;width:2px;margin-left:-1px;background:var(--tinta);border-radius:1px;pointer-events:none}
#debug .reloj{width:62px;padding-top:4px;text-align:right;line-height:1.25;color:var(--tinta)}
#debug .reloj small{display:block;font-size:11px;color:var(--gris)}
#debug .paradas{position:relative;height:17px;margin:-4px 84px 8px 54px;font-size:11px}
#debug .paradas button{position:absolute;color:var(--gris);transform:translateX(-50%);height:17px}
#debug .ayuda{position:absolute;left:50%;transform:translateX(-50%);bottom:100%;margin-bottom:10px;padding:7px 13px;border-radius:12px;background:var(--fondo);border:1px solid var(--borde);width:max-content;max-width:100%;text-align:center;transition:opacity .5s}
@media(hover:hover){#debug .vistas button:not([aria-checked=true]):hover,#debug .modos button:hover,#debug .capas button:hover,#debug .tiempo>button:hover{background:#ffffff14}#debug .paradas button:hover{color:var(--tinta)}}
@media(max-width:819px){
 #debug .fila{flex-direction:column;align-items:stretch;gap:4px;padding:6px 6px 0}#debug .vistas button{height:38px;flex:1 0 auto;padding:0 7px}
 #debug .modos button{flex:1;height:40px}#debug .capas{grid-template-columns:repeat(2,minmax(0,1fr))}#debug .capas button{height:40px}
 #debug .paradas{display:none}#debug .tiempo{padding:4px 12px 8px 4px}#debug .comparte span{display:none}#debug .comparte{padding:0!important}
}
@media(max-height:480px){#debug .fila{flex-direction:row}#debug .modos button{flex:none}#debug .paradas{display:none}#debug .capas{grid-template-columns:repeat(4,minmax(0,1fr))}#debug .capas button{height:34px}}`;

const icono = d => `<svg viewBox="0 0 20 20" aria-hidden="true"><path d="${d}"/></svg>`;
const PLANTILLA = `
<div class="numeros" aria-live="off"></div>
<div class="esquina"><button class="comparte" title="Copiar un enlace a lo que se ve ahora">${icono('M10 12.5V3m0 0L6.8 6.2M10 3l3.2 3.2M5 9.5H4v7h12v-7h-1')}<span>Compartir</span></button><button class="cierra" aria-label="Cerrar el modo debug" title="Cerrar · D">${icono('m5 5 10 10M5 15 15 5')}</button></div>
<div class="corte" role="slider" tabindex="0" aria-label="Comparar" aria-valuemin="0" aria-valuemax="100"><em>Final</em><u>${icono('M7.5 6.5 4 10l3.5 3.5M12.5 6.5 16 10l-3.5 3.5')}</u><em></em></div>
<section class="mesa" aria-label="Modo debug"><div class="ayuda" hidden></div>
 <div class="capas" role="group" aria-label="Capas" hidden>${CAPAS.map(([k, n]) => `<button data-capa="${k}" aria-pressed="true">${n}</button>`).join('')}</div>
 <div class="fila"><div class="vistas" role="radiogroup" aria-label="Vista">${VISTAS.map(([k, n], i) => `<button role="radio" data-ver="${k}" title="${n} · ${i + 1}">${n}</button>`).join('')}</div>
 <div class="modos"><button class="compara" title="Comparar con el cuadro final · C">${icono('M10 3v14M3.5 5h13v10h-13z')}Comparar</button><button class="suelta" title="Soltar la cámara · F">${icono('M3 7h9.5v7H3zM12.5 9.8 17 7.5v6l-4.5-2.3')}Cámara libre</button><button class="abre" aria-expanded="false">${icono('m10 3.5 7 3.8-7 3.8-7-3.8zM3 11l7 3.8 7-3.8')}Capas</button></div></div>
 <div class="tiempo"><button class="pausa"></button><div class="linea" role="slider" tabindex="0" aria-label="Momento de la toma" aria-valuemin="0"><canvas></canvas><s></s></div><div class="reloj"></div></div>
 <div class="paradas"></div>
</section>`;

export default async function (M) {
  const { gl, canvas, usa, atar, hacia, todo, aM, deM, LOOP, KE, FIJO } = M;
  const S = { ver: 'malla', comparar: true, corte: .5, sin: new Set(), libre: false };
  const lim = (v, a, b) => Math.min(b, Math.max(a, v)), sumar = (a, b, k) => a.map((v, i) => v + b[i] * k), largo = v => Math.hypot(...v);

  // ---- los mismos programas de la escena, con las vistas adentro
  const pr = {}; M.VARS.forEach(k => M.variante(k, pr, '#define VER\n'));
  const VISTA = M.prog(M.PV, '#define VER\n' + M.src('final_f'), 'vista'), TRAZO = M.prog(TRAZO_V, TRAZO_F, 'recorrido');
  const espera = gl.getExtension('KHR_parallel_shader_compile'), nuevos = [...Object.values(pr), VISTA, TRAZO];
  while (espera && nuevos.some(o => !gl.getProgramParameter(o.p, espera.COMPLETION_STATUS_KHR))) await new Promise(requestAnimationFrame);
  nuevos.forEach(M.lista);

  // ---- la malla: cada arista una sola vez, a partir de los triángulos que ya están en la placa
  function hilar(l) {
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
  const caras = (l, g) => g === 'ramas' ? gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 6, l.n) : gl.drawElements(gl.TRIANGLES, l.n, l.t, 0);
  const tono = i => { // colores parejos en brillo, uno por tanda (OKLCH a RGB lineal)
    const h = i * 2.39996, l = .60 + .10 * (i * 7 % 3), a = .105 * Math.cos(h), b = .105 * Math.sin(h), L = (l + .3963 * a + .2158 * b) ** 3, m = (l - .1056 * a - .0639 * b) ** 3, s = (l - .0895 * a - 1.2915 * b) ** 3;
    return [4.0767 * L - 3.3077 * m + .2310 * s, -1.2685 * L + 2.6098 * m - .3413 * s, -.0042 * L - .7034 * m + 1.7076 * s].map(v => lim(v, .01, 1)).concat(1);
  };
  const LOTE = {
    malla(o, l, g) { // primero la cara, oscura, para que tape lo de atrás
      gl.uniform4fv(o.u.uCol[0], [...(g === 'pieza' || g === 'aspas' ? ORO : AZUL), 1]); gl.uniform1i(o.u.uVer[0], 1);
      gl.enable(gl.POLYGON_OFFSET_FILL); gl.polygonOffset(1, 1); caras(l, g); gl.disable(gl.POLYGON_OFFSET_FILL); gl.uniform1i(o.u.uVer[0], 5);
      if (g === 'ramas') return gl.drawArraysInstanced(gl.LINE_STRIP, 0, 6, l.n);
      const h = l.hilos = l.hilos || hilar(l); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, h.b); gl.drawElements(gl.LINES, h.n, l.t, 0); gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, l.ib);
    },
    tandas(o, l, g) { l.tono = l.tono || tono(g === 'ramas' ? 5.3 : M.LOT.indexOf(l) + 1); gl.uniform4fv(o.u.uCol[0], l.tono); caras(l, g); },
  };

  // ---- cuánto se dibuja por cuadro
  const cuenta = { on: false, tandas: 0, caras: 0 };
  const CONTAR = { drawElements: (m, n) => m === gl.TRIANGLES ? n / 3 : 0, drawArrays: (m, a, n) => m === gl.TRIANGLES ? n / 3 : m === gl.TRIANGLE_STRIP ? n - 2 : 0, drawArraysInstanced: (m, a, n, i) => m === gl.TRIANGLE_STRIP ? (n - 2) * i : 0 };
  const espiar = () => { for (const k in CONTAR) { const f = gl[k]; gl[k] = (...a) => { if (cuenta.on) { cuenta.tandas++; cuenta.caras += CONTAR[k](...a); } f.apply(gl, a); }; } }, dejar = () => { for (const k in CONTAR) delete gl[k]; };

  // ---- cámara libre: gira alrededor de lo que está en foco. Al alejarse o acercarse cien veces, pasa a la escala vecina
  const L = { piv: [0, 0, 0], pivT: [0, 0, 0], yaw: 0, yawT: 0, pit: 0, pitT: 0, D: 1, DT: 1, f: 1, u0: 0, r0: 1, t: 0, vuelve: 0, ult: null }, teclas = new Set(), dedos = new Map(); let sigue = null, toque = null;
  const fijo = c => sumar(c, FIJO, -1);
  function soltar(e) {
    const [, , atr] = M.ejes(L.yaw = L.yawT = e.yaw + (e.look ? e.look[0] : 0), L.pit = L.pitT = e.pit + (e.look ? e.look[1] : 0));
    L.D = L.DT = e.F; L.piv = sumar(e.cam, atr, -e.F); L.pivT = L.piv.slice(); L.f = e.f; L.u0 = e.T / LOOP; L.r0 = largo(fijo(e.cam)); L.t = performance.now(); L.vuelve = 0; M.mira[0] = M.mira[1] = 0;
  }
  function camaraLibre(e) {
    const y = performance.now(), dt = Math.min(.1, (y - L.t) / 1000), k = 1 - Math.exp(-dt * 13); L.t = y;
    const [der, , atr] = M.ejes(L.yawT, L.pitT), va = (a, b) => (teclas.has(a) ? 1 : 0) - (teclas.has(b) ? 1 : 0), paso = L.DT * dt * .9;
    if (teclas.size) { L.pivT = sumar(sumar(sumar(L.pivT, der, va('d', 'a') * paso), atr, va('s', 'w') * paso), [0, 1, 0], va('e', 'q') * paso); M.repinta(); }
    L.yaw += (L.yawT - L.yaw) * k; L.pit += (L.pitT - L.pit) * k; L.D *= (L.DT / L.D) ** k; L.piv = L.piv.map((v, i) => v + (L.pivT[i] - v) * k);
    let cam = sumar(L.piv, M.ejes(L.yaw, L.pit)[2], L.D), r = largo(fijo(cam));
    if (r > 60 || r < .25) { // la escala vecina es igual a esta
      const g = r > 60 ? deM : aM, z = r > 60 ? 1 / KE : KE; L.piv = g(L.piv); L.pivT = g(L.pivT); L.D *= z; L.DT *= z; cam = g(cam); r *= z;
      for (const s of [M.PRI, SEG]) if (s.antes) s.antes.cam = g(s.antes.cam);
    }
    const u = ((L.u0 - Math.log(r / L.r0) / Math.log(KE)) % 1 + 1) % 1, b = M.estado(u * LOOP, L.f);
    return L.ult = { ...e, libre: true, cam, yaw: L.yaw, pit: L.pit, look: [0, 0], f: L.f, F: L.D, Ap: L.D * b.Ap / b.F, x: b.x, real: b.real };
  }
  function volver(e) { // un segundo para volver al recorrido
    const y = performance.now(); L.vuelve = Math.max(0, L.vuelve - Math.min(.1, (y - L.t) / 1000) / .9); L.t = y; const a = L.ult, w = L.vuelve * L.vuelve * (3 - 2 * L.vuelve), mz = (p, q) => q + (p - q) * w, ml = (p, q) => Math.exp(mz(Math.log(p), Math.log(q)));
    const p = fijo(a.cam), q = fijo(e.cam), rp = largo(p), rq = largo(q), d = p.map((v, i) => mz(v / rp, q[i] / rq)), n = largo(d), r = ml(rp, rq); M.repinta();
    return { ...e, libre: true, cam: d.map((v, i) => FIJO[i] + v / n * r), yaw: mz(a.yaw, e.yaw), pit: mz(a.pit, e.pit), f: mz(a.f, e.f), F: ml(a.F, e.F), Ap: mz(a.Ap, e.Ap), x: mz(a.x, e.x), real: mz(a.real, e.real) };
  }
  const acercar = z => {
    L.DT *= z; const r = largo(fijo(sumar(L.pivT, M.ejes(L.yawT, L.pitT)[2], L.DT))), m = .05 * r; // si ya está encima, sigue de largo
    if (L.DT < m) { L.pivT = sumar(L.pivT, M.ejes(L.yawT, L.pitT)[2], L.DT - m); L.DT = m; } M.repinta();
  };
  const correr = (dx, dy) => { const [d, a] = M.ejes(L.yawT, L.pitT), k = L.DT / (L.f * Math.sqrt(canvas.clientWidth * canvas.clientHeight)); L.pivT = sumar(sumar(L.pivT, d, -dx * k), a, dy * k); M.repinta(); };
  const pareja = () => { const [a, b] = [...dedos.values()]; return { d: Math.hypot(a[0] - b[0], a[1] - b[1]), x: (a[0] + b[0]) / 2, y: (a[1] + b[1]) / 2 }; };
  function toma(e) { // los gestos, cuando la cámara está suelta
    if (!S.libre) return false; const t = e.type;
    if (t === 'pointerdown') { canvas.setPointerCapture(e.pointerId); dedos.set(e.pointerId, [e.clientX, e.clientY]); sigue = dedos.size > 1 ? pareja() : null; toque = dedos.size === 1 && e.button === 0 ? { x: e.clientX, y: e.clientY, t: e.timeStamp } : null; esconder(); return true; }
    if (!dedos.has(e.pointerId)) return true;
    if (t !== 'pointermove') { dedos.delete(e.pointerId); sigue = dedos.size > 1 ? pareja() : null; if (toque && t === 'pointerup' && e.timeStamp - toque.t < 280) { M.pausa = !M.pausa; } toque = null; return true; }
    if (toque && Math.hypot(e.clientX - toque.x, e.clientY - toque.y) > 7) toque = null;
    const v = dedos.get(e.pointerId), dx = e.clientX - v[0], dy = e.clientY - v[1]; dedos.set(e.pointerId, [e.clientX, e.clientY]); if (toque) return true;
    if (dedos.size > 1) { const c = pareja(); if (sigue) { acercar(sigue.d / Math.max(20, c.d)); correr(c.x - sigue.x, c.y - sigue.y); } sigue = c; }
    else if (e.buttons & 6 || e.shiftKey) correr(dx, dy);
    else { const k = 3.4 / Math.min(canvas.clientWidth, canvas.clientHeight); L.yawT -= dx * k; L.pitT = lim(L.pitT - dy * k, -1.5, 1.5); M.repinta(); }
    return true;
  }

  // ---- el recorrido de la toma: una curva que entra en la maqueta y ahí sigue igual, cien veces más chica
  const N = 520, curva = gl.createVertexArray(), camarita = gl.createVertexArray(), bufer = gl.createBuffer(); let toma0 = null;
  {
    const P = new Float32Array((N + 1) * 4); for (let i = 0; i <= N; i++) P.set([...M.estado(i / N * LOOP, 1).cam, i / N], i * 4);
    const arma = (v, b, d, paso) => { gl.bindVertexArray(v); gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.bufferData(gl.ARRAY_BUFFER, d, gl.DYNAMIC_DRAW); for (const i of [0, 1]) { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, 4, gl.FLOAT, false, paso, 16 * i); gl.vertexAttribDivisor(i, 1); } gl.bindVertexArray(null); };
    arma(curva, gl.createBuffer(), P, 16); arma(camarita, bufer, new Float32Array(8 * 8), 32);
  }
  function traza(v) {
    if (!S.libre && !L.vuelve || !toma0) return; const e = toma0, [d, a, t] = M.ejes(e.yaw, e.pit), z = .085 * largo(fijo(e.cam)), W = canvas.width, H = canvas.height, f = e.f / (1 + (W / H + H / W) / (64 * e.f * e.f)), x = .5 * Math.sqrt(W / H) / f * z, y = .5 * Math.sqrt(H / W) / f * z;
    const c = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([i, j]) => sumar(sumar(sumar(e.cam, t, -z), d, i * x), a, j * y)), s = []; for (let i = 0; i < 4; i++) s.push(...e.cam, 0, ...c[i], 0, ...c[i], 0, ...c[(i + 1) % 4], 0);
    gl.bindBuffer(gl.ARRAY_BUFFER, bufer); gl.bufferSubData(gl.ARRAY_BUFFER, 0, new Float32Array(s));
    const luz = modo.liso ? 1 : 1.5 / L.ult.x, w = (S.libre ? 1 : L.vuelve) * luz;
    for (const j of [-1, 0, 1]) {
      const n = M.vistaEn(v, j); usa(TRAZO, { uVP: v.vp, uCam: n.cam, uEsc: n.esc, uRes: [v.W, v.H], uAn: Math.max(1.1, .0011 * Math.sqrt(v.W * v.H)), uPie: Math.min(.3, .012 + .02 * L.D), uLejos: .16 * L.D, uT: e.T / LOOP, uCol: ORO.map(q => q * w) });
      gl.bindVertexArray(curva); gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, N); gl.bindVertexArray(camarita); usa(TRAZO, { uCol: [1, .86, .62].map(q => q * w) }); gl.drawArraysInstanced(gl.TRIANGLE_STRIP, 0, 4, 8);
    }
  }

  // ---- lo que la página llama en cada cuadro
  const SEG = M.serie(); let limpiar = true;
  const capas = () => { const s = S.sin, op = {}; if (s.has('luna')) { op.luna = [.012, .011, .010]; op.lam = [0, 0, 0]; } if (s.has('reflejos')) op.cub = 0; if (s.has('relieve')) op.nor = 0; return { op, uni: { uVer: 0, uCap: [s.has('texturas') ? 0 : 1, s.has('calculada') ? 0 : 1], uFoc: 1 } }; };
  const modo = {
    pr, uni: {}, op: {}, lote: null, liso: null, traza, toma,
    limpia() { const c = PLANAS[S.ver][1]; gl.disable(gl.DEPTH_TEST); gl.disable(gl.BLEND); gl.clearColor(...c, 4e4); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT); },
    entero: () => S.ver === 'final' || S.comparar,
    antes(e) {
      Object.assign(modo, capas()); toma0 = e; Object.assign(cuenta, { on: true, tandas: 0, caras: 0 });
      let r = S.libre ? camaraLibre(e) : L.vuelve > 0 && L.ult ? volver(e) : { ...e }; if (S.sin.has('foco')) r.Ap = 0; if (S.sin.has('resplandor')) r.niebla = 0; if (S.sin.has('suavizado')) r.fijo = true; return r;
    },
    encima(e, W, H, nuevo) {
      if (S.ver !== 'final') {
        if (S.ver !== 'arcilla') { W = canvas.width; H = canvas.height; } // casi no cuestan: van siempre a tamaño completo
        if (S.comparar) cuenta.on = false; const c = S.comparar ? S.corte : 0, cw = canvas.width, ch = canvas.height, f = e.f / (1 + (W / H + H / W) / (64 * e.f * e.f)), tan = [.5 * Math.sqrt(W / H) / f, .5 * Math.sqrt(H / W) / f];
        const x0 = Math.max(0, Math.floor((c > .5 ? .5 + (c - .5) / (1 + .125 * (tan[0] ** 2 + tan[1] ** 2)) : c) * W) - 4), arcilla = S.ver === 'arcilla';
        modo.uni = { uVer: { arcilla: 0, normales: 2, distancia: 3 }[S.ver] ?? 4, uCap: arcilla ? [0, 1] : [1, 1], uFoc: e.F }; if (arcilla) modo.op = { ...modo.op, nor: 0, cub: 0 }; modo.lote = LOTE[S.ver] || null; modo.liso = arcilla ? null : PLANAS[S.ver][0];
        gl.enable(gl.SCISSOR_TEST); gl.scissor(x0, 0, W - x0, H); const { a } = M.escena({ ...e, Ap: 0, desde: x0 }, W, H, nuevo || limpiar || e.fijo, SEG); limpiar = false;
        const x = Math.round(c * cw); gl.scissor(x, 0, cw - x, ch); hacia(null, cw, ch); usa(VISTA, { iLuz: 0, uUso: [W, H], uRes: [cw, ch], uTan: tan, iExp: e.x, iTono: arcilla ? 1 : 0 }); atar(0, a.tex); todo(); gl.disable(gl.SCISSOR_TEST); modo.lote = modo.liso = null;
      }
      cuenta.on = false; pasos.push(performance.now()); if (!M.reloj && !M.pausa) modo.midio(e.T, M.tardo); aguja();
    },
    midio(T, ms) { const i = Math.floor(T / LOOP * BARRAS) % BARRAS; medidas[i] = medidas[i] ? medidas[i] + (ms - medidas[i]) * .35 : ms; ultimoMs = ultimoMs ? ultimoMs + (ms - ultimoMs) * .12 : ms; },
  };

  // ---- panel
  const caja = document.createElement('div'); caja.id = 'debug'; caja.hidden = true; caja.innerHTML = PLANTILLA; const css = document.createElement('style'); css.textContent = ESTILO; document.head.append(css); document.body.append(caja);
  const $ = q => caja.querySelector(q), $$ = q => [...caja.querySelectorAll(q)], coma = (v, d) => v.toLocaleString('es-AR', { minimumFractionDigits: d, maximumFractionDigits: d });
  const BARRAS = 220, medidas = new Float32Array(BARRAS), pasos = []; let ultimoMs = 0, tapa = 0, adentro = 0;
  const placa = (() => { const x = gl.getExtension('WEBGL_debug_renderer_info'); return String(gl.getParameter(x ? x.UNMASKED_RENDERER_WEBGL : gl.RENDERER)).replace(/^ANGLE \([^,]+, /, '').replace(/ANGLE Metal Renderer: /, '').replace(/\((R|TM)\)/g, '').replace(/ ?\(0x.*$/, '').replace(/ Direct3D.*$| OpenGL.*$|, .*$/, '').replace(/\s+/g, ' ').trim(); })();
  const linea = $('.linea'), lienzo = linea.querySelector('canvas'), g2 = lienzo.getContext('2d'), regla = linea.querySelector('s');
  $('.paradas').innerHTML = M.MOMENTOS.map((t, i) => `<button data-t="${t}" style="left:${100 * t / LOOP}%">${PARADAS[i] || ''}</button>`).join('');

  function aguja() { regla.style.left = 100 * M.T / LOOP + '%'; }
  function barras() {
    const w = linea.clientWidth, h = 40, r = Math.min(3, devicePixelRatio || 1); if (!w) return; if (lienzo.width !== Math.round(w * r)) { lienzo.width = Math.round(w * r); lienzo.height = h * r; }
    const orden = [...medidas].filter(v => v).sort((a, b) => a - b), tope = Math.max(20, (orden[Math.floor(orden.length * .97)] || 0) * 1.15), y = v => h - 1 - (h - 4) * Math.min(1, v / tope); g2.setTransform(r, 0, 0, r, 0, 0); g2.clearRect(0, 0, w, h);
    const paso = w / BARRAS; for (let i = 0; i < BARRAS; i++) { const v = medidas[i]; g2.fillStyle = !v ? '#ffffff2e' : v > 16.9 ? '#ff8f6b' : '#ffcd8cb0'; const a = v ? y(v) : h - 2.5; g2.fillRect(i * paso, a, Math.max(.8, paso - .7), h - a); }
    g2.fillStyle = '#ffffff40'; g2.fillRect(0, Math.round(y(16.67)), w, 1 / r * 1.5); g2.fillStyle = '#c9c2b4'; g2.font = '10px -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif'; g2.fillText('16,7 ms', 2, Math.max(9, y(16.67) - 3));
  }
  function numeros() {
    const y = performance.now(); while (pasos.length && y - pasos[0] > 1000) pasos.shift(); const n = pasos.length > 1 ? (pasos.length - 1) * 1000 / (pasos[pasos.length - 1] - pasos[0]) : 0, quieta = M.pausa && n < 5;
    $('.numeros').innerHTML = `<b>${quieta ? 'En pausa' : Math.round(n) + ' fps'}</b> <span>${ultimoMs ? coma(ultimoMs, 1) + (M.reloj ? ' ms de GPU' : ' ms') : ''}</span><br><span>${Math.round(cuenta.caras).toLocaleString('es-AR')} triángulos</span> <span>en ${cuenta.tandas} tandas</span><br><span>${placa}</span>, <span>${canvas.width}×${canvas.height} al ${Math.round(100 * M.ancho / canvas.width)}%</span>`;
    $('.reloj').innerHTML = `${coma(M.T, 1)} s<small>de ${LOOP} s</small>`; linea.setAttribute('aria-valuemax', LOOP); linea.setAttribute('aria-valuenow', M.T.toFixed(1)); linea.setAttribute('aria-valuetext', coma(M.T, 1) + ' segundos'); aguja(); barras(); botonPausa();
  }
  let eraPausa = null; const botonPausa = () => { if (eraPausa === M.pausa) return; eraPausa = M.pausa; const b = $('.pausa'); b.innerHTML = icono(M.pausa ? 'M6.5 4v12l10-6z' : 'M5.5 4h3v12h-3zM11.5 4h3v12h-3z'); b.setAttribute('aria-label', M.pausa ? 'Seguir' : 'Pausar'); };
  function pintar() {
    $$('[data-ver]').forEach(b => { const v = b.dataset.ver === S.ver; b.setAttribute('aria-checked', v); b.tabIndex = v ? 0 : -1; }); $$('[data-capa]').forEach(b => b.setAttribute('aria-pressed', !S.sin.has(b.dataset.capa)));
    const c = S.comparar && S.ver !== 'final'; $('.compara').setAttribute('aria-pressed', c); $('.compara').setAttribute('aria-disabled', S.ver === 'final'); $('.suelta').setAttribute('aria-pressed', S.libre); $('.abre').classList.toggle('parcial', S.sin.size > 0); caja.classList.toggle('libre', S.libre); const x = $('.corte'); x.hidden = !c; x.style.left = 100 * S.corte + '%'; x.setAttribute('aria-valuenow', Math.round(100 * S.corte)); x.querySelector('em:last-of-type').textContent = VISTAS.find(v => v[0] === S.ver)[1]; M.repinta();
  }
  const esconder = () => { const a = $('.ayuda'); a.style.opacity = 0; clearTimeout(tapa); tapa = setTimeout(() => a.hidden = true, 500); }, avisar = (t, ms = 6000) => { const a = $('.ayuda'); clearTimeout(tapa); a.textContent = t; a.hidden = false; a.style.opacity = 1; tapa = setTimeout(esconder, ms); };
  const elegir = k => { if (S.ver !== k) { S.ver = k; limpiar = true; const b = $(`[data-ver=${k}]`); b.scrollIntoView({ block: 'nearest', inline: 'center', behavior: 'smooth' }); } pintar(); };
  const comparar = () => { if (S.ver === 'final') S.ver = 'malla', S.comparar = true; else S.comparar = !S.comparar; limpiar = true; pintar(); };
  const liberar = (si = !S.libre) => { if (si === S.libre) return; if (si) { soltar(L.vuelve ? L.ult : { ...toma0, look: M.mira.slice() }); S.libre = true; avisar(matchMedia('(pointer: coarse)').matches ? 'Un dedo gira, dos dedos acercan y mueven' : 'Arrastrá para girar, rueda para acercarte, W A S D para moverte'); } else { S.libre = false; L.vuelve = 1; L.t = performance.now(); dedos.clear(); teclas.clear(); esconder(); } pintar(); };

  // ---- el enlace guarda el momento, la vista, las capas y la cámara
  function enlace() {
    const n = v => +v.toPrecision(6), h = ['t=' + M.T.toFixed(1), M.pausa && 'pausa', 'ver=' + S.ver, S.ver !== 'final' && 'corte=' + (S.comparar ? S.corte.toFixed(2) : 0), S.sin.size && 'sin=' + [...S.sin].join(','), S.libre && 'cam=' + [...L.piv, L.yaw, L.pit, L.D].map(n).join(',')].filter(Boolean).join('&');
    return location.origin + location.pathname.replace(/[^/]*$/, '') + 'debug/#' + h;
  }
  function leer() {
    const q = new URLSearchParams(location.hash.slice(1)); if (q.has('t')) M.T = parseFloat(q.get('t')) || 0; if (q.has('pausa')) M.pausa = true; if (VISTAS.some(v => v[0] === q.get('ver'))) S.ver = q.get('ver'); if (q.has('corte')) { const c = parseFloat(q.get('corte')); S.comparar = c > 0; if (c > 0) S.corte = lim(c, .03, .97); }
    (q.get('sin') || '').split(',').forEach(k => CAPAS.some(c => c[0] === k) && S.sin.add(k)); const c = (q.get('cam') || '').split(',').map(Number);
    if (c.length === 6 && c.every(isFinite) && c[5] > 0) { soltar(M.estado(M.T, M.lente(canvas.width, canvas.height))); Object.assign(L, { piv: c.slice(0, 3), pivT: c.slice(0, 3), yaw: c[3], yawT: c[3], pit: c[4], pitT: c[4], D: c[5], DT: c[5] }); S.libre = true; }
    return q.has('corte');
  }
  async function compartir() {
    const url = enlace(), t = $('.comparte'), dice = s => { avisar(s, 2200); }; history.replaceState(null, '', location.pathname + '?debug#' + url.split('#')[1]);
    if (matchMedia('(pointer: coarse)').matches && navigator.share) { try { await navigator.share({ title: 'Velador', url }); } catch (e) { if (e.name !== 'AbortError') dice('El enlace quedó en la barra de direcciones'); } return; }
    try { await navigator.clipboard.writeText(url); dice('Enlace copiado'); } catch (e) { dice('El enlace quedó en la barra de direcciones'); }
  }

  // ---- controles
  $('.cierra').onclick = () => cerrar(); $('.comparte').onclick = compartir; $('.compara').onclick = comparar; $('.suelta').onclick = () => liberar(); $('.pausa').onclick = () => { M.pausa = !M.pausa; botonPausa(); };
  $('.abre').onclick = e => { const c = $('.capas'); c.hidden = !c.hidden; e.currentTarget.setAttribute('aria-expanded', !c.hidden); };
  $$('[data-ver]').forEach(b => b.onclick = () => elegir(b.dataset.ver)); $$('[data-capa]').forEach(b => b.onclick = () => { const k = b.dataset.capa; S.sin.has(k) ? S.sin.delete(k) : S.sin.add(k); pintar(); }); $$('[data-t]').forEach(b => b.onclick = () => { M.T = +b.dataset.t; });
  const arrastre = (el, mueve, fin) => { el.addEventListener('pointerdown', e => { if (!e.isPrimary || e.button) return; e.preventDefault(); el.setPointerCapture(e.pointerId); el.focus({ preventScroll: true }); mueve(e, true); const m = v => mueve(v, false), f = () => { el.removeEventListener('pointermove', m); fin && fin(); }; el.addEventListener('pointermove', m); el.addEventListener('lostpointercapture', f, { once: true }); }); };
  arrastre($('.corte'), e => { cancelAnimationFrame(adentro); S.corte = lim(e.clientX / caja.clientWidth, .03, .97); pintar(); });
  let andaba = false; arrastre(linea, (e, primero) => { if (primero) { andaba = !M.pausa; M.pausa = true; } const r = linea.getBoundingClientRect(); M.T = lim((e.clientX - r.left) / r.width, 0, .9999) * LOOP; }, () => { if (andaba) M.pausa = false; });
  $('.corte').addEventListener('keydown', e => { const d = { ArrowLeft: -.02, ArrowRight: .02 }[e.key]; if (d) { S.corte = lim(S.corte + d, .03, .97); pintar(); e.stopPropagation(); } });
  linea.addEventListener('keydown', e => { const d = { ArrowLeft: -.1, ArrowRight: .1, PageDown: -2, PageUp: 2 }[e.key]; if (d) { M.T += d; e.stopPropagation(); } });
  $('.vistas').addEventListener('keydown', e => { const d = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (d) { const i = VISTAS.findIndex(v => v[0] === S.ver), k = VISTAS[(i + d + VISTAS.length) % VISTAS.length][0]; elegir(k); $(`[data-ver=${k}]`).focus(); e.stopPropagation(); } });
  caja.addEventListener('keydown', e => { if (e.key === ' ' && e.target.tagName === 'BUTTON') e.stopPropagation(); });
  canvas.addEventListener('wheel', e => { if (caja.hidden || !S.libre) return; e.preventDefault(); acercar(Math.exp(lim(e.deltaY * (e.deltaMode ? 16 : 1), -120, 120) * .0016)); esconder(); }, { passive: false }); canvas.addEventListener('contextmenu', e => { if (S.libre) e.preventDefault(); });
  addEventListener('keydown', e => {
    if (caja.hidden || e.ctrlKey || e.metaKey || e.altKey) return; const k = e.key.toLowerCase();
    if (S.libre && 'wasdqe'.includes(k)) { teclas.add(k); esconder(); M.repinta(); return; }
    if (k === 'd' || k === 'escape') { if (!recien) cerrar(); } else if (k === 'c') comparar(); else if (k === 'f') liberar(); else if (VISTAS[+k - 1]) elegir(VISTAS[+k - 1][0]);
  });
  addEventListener('keyup', e => teclas.delete(e.key.toLowerCase())); addEventListener('blur', () => teclas.clear()); addEventListener('resize', () => { if (!caja.hidden) numeros(); });

  let reloj = 0, primera = true, recien = false;
  function cerrar() { caja.hidden = true; clearInterval(reloj); cancelAnimationFrame(adentro); S.libre = false; L.vuelve = 0; dejar(); M.activar(null); }
  function abrir() {
    if (!caja.hidden) return; const puesto = primera && leer(); caja.hidden = false; recien = true; setTimeout(() => recien = false); espiar(); limpiar = true; M.activar(modo); pintar(); numeros(); reloj = setInterval(numeros, 250);
    if (primera && !puesto && S.ver !== 'final' && !matchMedia('(prefers-reduced-motion: reduce)').matches) { const t = performance.now(); (function entra() { const x = lim((performance.now() - t - 300) / 1100, 0, 1), k = 1 - (1 - x) ** 3; S.corte = .97 - .47 * k; pintar(); if (x < 1) adentro = requestAnimationFrame(entra); })(); }
    primera = false;
  }
  return { abrir };
}
