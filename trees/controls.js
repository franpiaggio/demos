export function controls({names, initial, playing, onSelect, onPlay, onCamera, onLayer}) {
  const byId = id => document.getElementById(id);
  const canvas = byId('scene'), nav = document.querySelector('nav');
  const play = byId('play'), layers = byId('layers'), full = byId('full');
  let index = initial, layer = 0, x = 0, y = 0, zoom = 1, timer;
  const hidden = () => document.body.classList.contains('quiet');
  function hide() {
    clearTimeout(timer);
    document.body.classList.add('quiet');
  }
  function show() {
    clearTimeout(timer);
    document.body.classList.remove('quiet');
    timer = setTimeout(() => {
      if (!nav.querySelector(':focus-visible')) hide();
    }, 3200);
  }

  function label(button, action, key) {
    button.setAttribute('aria-label', action);
    button.title = action + ' (' + key + ')';
  }
  function update() {
    byId('name').textContent = names[index];
    byId('layer').textContent = ['', 'Ramas', 'Flores'][layer];
    label(layers, ['Ver ramas', 'Ver flores', 'Ver árbol completo'][layer], 'M');
    play.classList.toggle('paused', !playing);
    label(play, playing ? 'Pausar' : 'Reproducir', 'espacio');
    show();
  }
  function reset() {
    x = y = 0;
    zoom = 1;
    onCamera(x, y, zoom);
  }
  function select(i) {
    index = (i + names.length) % names.length;
    layer = 0;
    reset();
    onLayer(layer);
    onSelect(index);
    update();
  }
  byId('prev').onclick = () => select(index - 1);
  byId('next').onclick = () => select(index + 1);
  play.onclick = () => { playing = !playing; onPlay(playing); update(); };
  layers.onclick = () => { layer = (layer + 1) % 3; onLayer(layer); update(); };

  const root = document.documentElement;
  const enter = root.requestFullscreen || root.webkitRequestFullscreen;
  const exit = document.exitFullscreen || document.webkitExitFullscreen;
  const expanded = () => !!(document.fullscreenElement || document.webkitFullscreenElement);
  full.hidden = !(enter && exit && (document.fullscreenEnabled || document.webkitFullscreenEnabled));
  function syncFull() {
    full.classList.toggle('expanded', expanded());
    label(full, expanded() ? 'Salir de pantalla completa' : 'Pantalla completa', 'F');
    show();
  }
  full.onclick = async () => {
    try {
      if (expanded()) await exit.call(document);
      else await enter.call(root);
    } catch { syncFull(); }
  };
  document.addEventListener('fullscreenchange', syncFull);
  document.addEventListener('webkitfullscreenchange', syncFull);

  addEventListener('keydown', e => {
    if (e.ctrlKey || e.altKey || e.metaKey) return;
    const key = e.key.toLowerCase();
    if (key === 'arrowleft') select(index - 1);
    else if (key === 'arrowright') select(index + 1);
    else if (/^[1-9]$/.test(key) && +key <= names.length) select(+key - 1);
    else if (key === ' ' && !document.body.classList.contains('fallback') && !nav.querySelector('button:focus-visible')) play.click();
    else if (key === 'r') { reset(); show(); }
    else if (key === 'm' && !document.body.classList.contains('fallback')) layers.click();
    else if (key === 'f' && !full.hidden) full.click();
    else if (key === 'h') hidden() ? show() : hide();
    else return;
    e.preventDefault();
  });
  nav.addEventListener('focusin', show);
  nav.addEventListener('focusout', show);

  const pointers = new Map();
  const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
  const distance = (a, b) => Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY);
  let tap, lastTap;
  function scale(factor) {
    zoom = clamp(zoom * factor, document.body.classList.contains('fallback') ? 1 : .8, 2);
    onCamera(x, y, zoom);
  }
  canvas.addEventListener('wheel', e => {
    e.preventDefault();
    scale(Math.exp(-e.deltaY * (e.deltaMode ? .04 : .0015)));
    show();
  }, {passive:false});
  canvas.addEventListener('pointerdown', e => {
    if (e.button !== 0) return;
    canvas.setPointerCapture(e.pointerId);
    pointers.set(e.pointerId, e);
    tap = pointers.size === 1 ? e : null;
    clearTimeout(timer);
  });
  addEventListener('pointermove', e => {
    const prev = pointers.get(e.pointerId);
    if (!prev) {
      if (!pointers.size && e.pointerType === 'mouse') show();
      return;
    }
    if (tap && distance(e, tap) < 4) return;
    tap = lastTap = null;
    if (!hidden()) hide();
    const before = pointers.size === 2 && distance(...pointers.values());
    pointers.set(e.pointerId, e);
    if (pointers.size === 2 && before > 0) scale(distance(...pointers.values()) / before);
    if (pointers.size !== 1) return;
    const speed = 2 / Math.min(innerWidth, innerHeight);
    x = clamp(x + (e.clientX - prev.clientX) * speed, -1, 1);
    y = clamp(y - (e.clientY - prev.clientY) * speed, -1, 1);
    onCamera(x, y, zoom);
  });
  canvas.addEventListener('pointerup', e => {
    pointers.delete(e.pointerId);
    if (tap && e.timeStamp - tap.timeStamp < 500) {
      if (lastTap && e.timeStamp - lastTap.timeStamp < 340 && distance(e, lastTap) < 25) {
        reset();
        lastTap = null;
        show();
      } else {
        lastTap = e;
        hidden() ? show() : hide();
      }
    } else if (!pointers.size) show();
    tap = null;
  });
  canvas.addEventListener('pointercancel', e => {
    pointers.delete(e.pointerId);
    tap = lastTap = null;
    show();
  });
  syncFull();
  update();
}
