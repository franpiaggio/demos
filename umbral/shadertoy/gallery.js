const info=document.getElementById('info');
let timer;
function tell(text) {
  info.textContent=text;
  clearTimeout(timer);
  timer=setTimeout(()=>{info.textContent=''},2800);
}
for (const card of document.querySelectorAll('article')) {
  const copy=card.querySelector('.actions button');
  const details=card.querySelector('details');
  const code=card.querySelector('textarea');
  const preview = card.querySelector('.play');
  const path = card.id + '.glsl';
  async function loadSource() {
    try {
      const response = await fetch(path);
      if (!response.ok) throw new Error(path);
      const source = await response.text();
      if (!source.includes('void mainImage(')) throw new Error(path);
      code.value = source;
      for (const button of card.querySelectorAll('button')) button.disabled = false;
      preview.onclick = () => playPreview(preview, source);
    } catch {
      code.placeholder = 'No se pudo cargar ' + path + '. Abrí la galería por HTTP y recargá la página.';
      card.querySelector('summary').textContent = 'Código no disponible';
    }
  }
  loadSource();

  function selectAll() {
    details.open=true;
    code.focus({preventScroll:true});
    code.select();
    code.setSelectionRange(0,code.value.length);
  }
  card.querySelector('.select').onclick=selectAll;
  copy.onclick=async()=>{
    try {
      await navigator.clipboard.writeText(code.value);
    } catch {
      const opened=details.open;
      selectAll();
      let copied=false;
      try {copied=document.execCommand('copy')} catch {}
      if (!copied) {
        code.scrollIntoView({block:'center'});
        tell('Seleccioná Copiar en el menú de texto.');
        return;
      }
      details.open=opened;
      copy.focus({preventScroll:true});
    }
    document.querySelectorAll('.copied').forEach(b=>{b.classList.remove('copied'); b.textContent='Copiar GLSL'});
    copy.textContent='Copiado ✓';
    copy.classList.add('copied');
    tell(card.querySelector('h2 a').textContent+' en el portapapeles');
  };
}
const screenCanvas = document.createElement('canvas');
const gl = screenCanvas.getContext('webgl2',{antialias:false,alpha:false,depth:false,stencil:false});
let active=null, raf=0, program=null;
function stopPreview() {
  cancelAnimationFrame(raf);
  screenCanvas.remove();
  if (active) active.setAttribute('aria-pressed','false');
  if (program) gl.deleteProgram(program);
  active=null;
  program=null;
}
function stage(type, source) {
  const shader=gl.createShader(type);
  gl.shaderSource(shader,source);
  gl.compileShader(shader);
  if (!gl.getShaderParameter(shader,gl.COMPILE_STATUS)) {
    const error=gl.getShaderInfoLog(shader);
    gl.deleteShader(shader);
    throw new Error(error);
  }
  gl.attachShader(program,shader);
  gl.deleteShader(shader);
}
const vertexSource=`#version 300 es
void main(){
    gl_Position=vec4(gl_VertexID==1?3.0:-1.0,gl_VertexID==2?3.0:-1.0,0.0,1.0);
}`;
const fragmentHeader=`#version 300 es
precision highp float;
precision highp int;
uniform float iTime;
uniform vec3 iResolution;
out vec4 pixel;
#line 1
`;
const fragmentFooter='\nvoid main(){mainImage(pixel,gl_FragCoord.xy);}\n';
function playPreview(button,source){
  const same=active===button;
  stopPreview();
  if (same) return;
  if (!gl) { tell('Para ver el movimiento, abrí el archivo en un navegador con WebGL 2.'); return; }
  try {
    program=gl.createProgram();
    stage(gl.VERTEX_SHADER,vertexSource);
    stage(gl.FRAGMENT_SHADER,fragmentHeader+source+fragmentFooter);
    gl.linkProgram(program);
    if(!gl.getProgramParameter(program,gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(program));
    gl.useProgram(program);
    const time=gl.getUniformLocation(program,'iTime');
    const size=gl.getUniformLocation(program,'iResolution');
    screenCanvas.width=Math.min(960,Math.max(320,Math.round(button.clientWidth*devicePixelRatio/16)*16));
    screenCanvas.height=screenCanvas.width*9/16;
    gl.viewport(0,0,screenCanvas.width,screenCanvas.height);
    gl.uniform3f(size,screenCanvas.width,screenCanvas.height,1);
    active=button;
    button.setAttribute('aria-pressed','true');
    button.append(screenCanvas);
    let seconds=0,last;
    function draw(now){
      if (last!==undefined) seconds+=Math.min(now-last,90)*.001;
      last=now;
      gl.uniform1f(time,seconds);
      gl.drawArrays(gl.TRIANGLES,0,3);
      raf=requestAnimationFrame(draw);
    }
    raf=requestAnimationFrame(draw);
  } catch (error) {
    console.error(error);
    stopPreview();
    tell('No se pudo iniciar la vista previa en este navegador.');
  }
}
document.addEventListener('visibilitychange', () => {
  if (document.hidden) stopPreview();
});
document.addEventListener('keydown',e=>{if(e.key==='Escape') stopPreview()});
