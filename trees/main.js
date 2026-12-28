import {views, grow, uniforms} from './tree.js';
import {passes} from './shaders.js';
import {controls} from './controls.js?v=2';

const canvas=document.querySelector('#scene');
const error=document.querySelector('#error');
const query=new URL(location.href).searchParams;
let index=Math.max(0, views.findIndex(v=>v.id===query.get('vista')));
let playing=query.has('pausa') ? query.get('pausa')!=='1' : !matchMedia('(prefers-reduced-motion: reduce)').matches;
let time=Math.min(3600,Math.max(0,Number(query.get('t'))||0));
let layer=0, camera=[0,0,1], target=[...camera];
let last=0, tick=0, sample=0, frames=0, quality=1, geometry, renderer;
const gl=canvas.getContext('webgl2',{
  antialias:false, alpha:false, depth:false, stencil:false, preserveDrawingBuffer:false
});

function createRenderer() {
  const quad=gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER,quad);
  gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([0,1,2,3,4,5]),gl.STATIC_DRAW);
  function compile({name,vert,frag,instanced,depth,blend}){
    const program=gl.createProgram();
    for(const [type,source] of [[gl.VERTEX_SHADER,vert],[gl.FRAGMENT_SHADER,frag]]) {
      const shader=gl.createShader(type);
      gl.shaderSource(shader,source);
      gl.compileShader(shader);
      gl.attachShader(program,shader);
      gl.deleteShader(shader);
    }
    gl.linkProgram(program);
    const vao=gl.createVertexArray();
    gl.bindVertexArray(vao);
    let buffer;
    if(instanced) {
      gl.bindBuffer(gl.ARRAY_BUFFER,quad);
      gl.enableVertexAttribArray(2);
      gl.vertexAttribPointer(2,1,gl.FLOAT,false,4,0);
      buffer=gl.createBuffer();
      gl.bindBuffer(gl.ARRAY_BUFFER,buffer);
      for(let i=0;i<2;i++){
        gl.enableVertexAttribArray(i);
        gl.vertexAttribPointer(i,4,gl.FLOAT,false,32,i*16);
        gl.vertexAttribDivisor(i,1);
      }
    }
    return {name,program,vao,buffer,depth,blend};
  }
  const programs=passes.map(compile);
  for(const p of programs) {
    if(!gl.getProgramParameter(p.program,gl.LINK_STATUS)){
      const logs=gl.getAttachedShaders(p.program).map(s=>gl.getShaderInfoLog(s));
      throw new Error([p.name,...logs,gl.getProgramInfoLog(p.program)].join('\n'));
    }
    p.uniforms={};
    for(let k=0;k<gl.getProgramParameter(p.program,gl.ACTIVE_UNIFORMS);k++){
      const {name}=gl.getActiveUniform(p.program,k);
      if(name!=='uImage')p.uniforms[name]=gl.getUniformLocation(p.program,name);
    }
  }
  const texture=gl.createTexture(), buffer=gl.createFramebuffer(), depth=gl.createRenderbuffer();
  gl.bindTexture(gl.TEXTURE_2D,texture);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
  gl.depthFunc(gl.LEQUAL);
  gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA);
  let width=0,height=0,cached=null;
  function draw(){
    const w=Math.max(1,canvas.clientWidth),h=Math.max(1,canvas.clientHeight);
    const scale=Math.min(devicePixelRatio,Math.sqrt(2400000/(w*h)))*quality;
    const W=Math.max(1,Math.round(w*scale)),H=Math.max(1,Math.round(h*scale));
    gl.bindFramebuffer(gl.FRAMEBUFFER,buffer);
    if(width!==W||height!==H){
      canvas.width=width=W;
      canvas.height=height=H;
      gl.viewport(0,0,width,height);
      gl.bindTexture(gl.TEXTURE_2D,texture);
      gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA8,width,height,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
      gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,texture,0);
      gl.bindRenderbuffer(gl.RENDERBUFFER,depth);
      gl.renderbufferStorage(gl.RENDERBUFFER,gl.DEPTH_COMPONENT24,width,height);
      gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,depth);
      if(gl.checkFramebufferStatus(gl.FRAMEBUFFER)!==gl.FRAMEBUFFER_COMPLETE)throw new Error('Framebuffer incompleto');
    }
    gl.bindTexture(gl.TEXTURE_2D,null);
    gl.depthMask(true);
    gl.clear(gl.DEPTH_BUFFER_BIT);
    const values=uniforms(index,width,height,time,...camera);
    for(const p of programs){
      if(p.buffer && geometry!==cached){
        const data=geometry[p.name];
        gl.bindBuffer(gl.ARRAY_BUFFER,p.buffer);
        gl.bufferData(gl.ARRAY_BUFFER,data,gl.STATIC_DRAW);
        p.instances=data.length/8;
      }
      if(p.instances===0) continue;
      if(layer===1 && (p.name==='flowers'||p.name==='leaves'))continue;
      if(layer===2 && (p.name==='branches'||p.name==='trunk'))continue;
      if(p.name==='post'){
        gl.bindFramebuffer(gl.FRAMEBUFFER,null);
        gl.bindTexture(gl.TEXTURE_2D,texture);
      }
      gl.useProgram(p.program);
      gl.bindVertexArray(p.vao);
      for(const [name,loc] of Object.entries(p.uniforms)){
        const value=values[name];
        gl['uniform'+value.length+'fv'](loc,value);
      }
      if(p.depth)gl.enable(gl.DEPTH_TEST);else gl.disable(gl.DEPTH_TEST);
      if(p.blend)gl.enable(gl.BLEND);else gl.disable(gl.BLEND);
      if(p.buffer)gl.drawArraysInstanced(gl.TRIANGLES,0,6,p.instances);
      else gl.drawArrays(gl.TRIANGLES,0,3);
    }
    cached=geometry;
  }
  return draw;
}

function request(){
  if(!tick&&!document.hidden&&renderer&&!gl.isContextLost())tick=requestAnimationFrame(frame);
}
function frame(now){
  tick=0;
  const dt=last?now-last:0;
  last=now;
  if(playing) time+=Math.min(dt,85)/1000;
  const f=1-Math.exp(-Math.max(8,dt)/68);
  camera=camera.map((x,i)=>Math.abs(x-target[i])<.0004?target[i]:x+(target[i]-x)*f);
  const moving=camera.some((v,i)=>v!==target[i]);
  if(playing && dt>0 && dt<250){
    sample+=dt; frames++;
    if(frames===50){
      if(sample/frames>39)quality=Math.max(.57,quality*.87);
      else if(sample/frames<20)quality=Math.min(1,quality*1.06);
      sample=frames=0;
    }
  } else if(!moving) quality=1;
  try{renderer();}catch(e){fallback(e);return;}
  if(playing||moving)request();
  else last=0;
}

// Low bandwidth fallback. Only fetch a render if WebGL 2 is unavailable.
const still=document.querySelector('#still');
function showFrame(){
  const aspect=innerWidth/Math.max(1,innerHeight);
  const wide=aspect>=.97;
  const src='./stills/'+views[index].id+(wide?'-wide':'-tall')+'.webp';
  if(still.getAttribute('src')!==src) {
    error.hidden=true;
    still.src=src;
  }
  const [x,y,zoom]=target;
  const scale=Math.max(1,zoom);
  const sourceAspect=wide?5/3:9/16;
  const dx=(Math.max(1,sourceAspect/aspect)*scale-1)*.5;
  const dy=(Math.max(1,aspect/sourceAspect)*scale-1)*.5;
  still.style.transform='translate('+(100*x*dx)+'%,'+(-100*y*dy)+'%) scale('+scale+')';
}
still.onerror=()=>{error.hidden=false;error.textContent='No se pudo cargar esta vista.';};
function fallback(e){
  if(e)console.error(e);
  renderer=null;
  document.body.classList.add('fallback');
  still.hidden=false;
  showFrame();
}
function init(){
  try{
    if(!gl)return fallback();
    renderer=createRenderer();
    geometry=grow(index);
    document.body.classList.remove('fallback');
    error.hidden=still.hidden=true;
    request();
  }catch(e){fallback(e);}
}

controls({
  names:views.map(v=>v.name),initial:index,playing,
  onSelect(i){
    index=i;
    camera=target=[0,0,1]; sample=frames=last=time=0;
    if(renderer) geometry=grow(i);
    else showFrame();
    const url=new URL(location.href);
    url.searchParams.set('vista',views[i].id);
    url.searchParams.delete('t');
    history.replaceState(null,'',url);
    request();
  },
  onCamera(x,y,zoom){target=[x,y,zoom];if(renderer)request();else showFrame();},
  onPlay(value){playing=value;last=sample=frames=0;request();},
  onLayer(i){layer=i;request();}
});
canvas.addEventListener('webglcontextlost',e=>{
  e.preventDefault();cancelAnimationFrame(tick);tick=0;
});
canvas.addEventListener('webglcontextrestored',init);
document.addEventListener('visibilitychange',()=>{
  cancelAnimationFrame(tick); tick=last=0;
  request();
});
addEventListener('resize',()=>renderer?request():showFrame());
init();
