import {views, grow, uniforms, colors, palette} from './tree.js?v=4';
import {passes} from './shaders.js?v=4';
import {controls} from './controls.js?v=5';
import {backup} from './backup.js?v=5';

const canvas=document.querySelector('#scene');
const error=document.querySelector('#error');
const query=new URL(location.href).searchParams;
function selection(items,key,initial){
  const requested=query.get(key);
  const found=items.findIndex(item=>item.id===requested);
  return found<0 ? items.findIndex(item=>item.id===initial) : found;
}
let index=selection(views,'vista','radial');
let color=selection(colors,'color','rosa');
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;
let playing=query.get('demo')==='1' && query.get('pausa')!=='1';
let breeze=playing||(!reduced&&query.get('pausa')!=='1');
let elapsed=Math.min(3600,Math.max(0,Number(query.get('t'))||0));
let time=elapsed, speed=playing?1:0, fallbackPlayer;
let tint=palette(color), transition;
let layer=0, camera=[0,0,1], target=[...camera];
let last=0, tick=0, sample=0, frames=0, quality=1, geometry, renderer;
const gl=canvas.getContext('webgl2',{
  antialias:false, alpha:false, depth:false, stencil:false, preserveDrawingBuffer:false
});

function createRenderer() {
  const quad=gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER,quad);
  gl.bufferData(gl.ARRAY_BUFFER,Float32Array.from({length:48},(_,i)=>i),gl.STATIC_DRAW);
  function compile({name,vert,frag,instanced,depth,blend,count=6}){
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
    return {name,program,vao,buffer,depth,blend,count};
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
      if(name!=='uImage' && name!=='uJoints')p.uniforms[name]=gl.getUniformLocation(p.program,name);
    }
  }
  // Vertex data for the rig is independent of screen resolution. The
  // instance passes read unit 0, then post reuses it for the color image.
  const atlas=gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D,atlas);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.NEAREST);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.NEAREST);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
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
    const rig=geometry.rig;
    gl.bindTexture(gl.TEXTURE_2D,atlas);
    if(geometry!==cached)gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA32F,rig.width,rig.height,0,gl.RGBA,gl.FLOAT,null);
    gl.texSubImage2D(gl.TEXTURE_2D,0,0,0,rig.width,rig.height,gl.RGBA,gl.FLOAT,rig.pose(time));
    gl.depthMask(true);
    gl.clear(gl.DEPTH_BUFFER_BIT);
    const values=uniforms(index,width,height,time,...camera,elapsed,tint);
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
      if(p.buffer)gl.drawArraysInstanced(gl.TRIANGLES,0,p.count,p.instances);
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
  const dt=last ? Math.min(now-last,120) : 0;
  last=now;
  if(breeze)time+=dt/1000;
  if(playing){
    speed+= (1-speed)*(1-Math.exp(-dt/260));
    elapsed+=dt*speed/1000;
  }
  const f=1-Math.exp(-Math.max(8,dt)/74);
  camera=camera.map((x,i)=>Math.abs(x-target[i])<.0004?target[i]:x+(target[i]-x)*f);
  if(transition){
    transition.progress=Math.min(1,transition.progress+dt/550);
    const {from,to,progress:t}=transition;
    const w=t*t*(3-2*t);
    for(const k in tint)tint[k]=from[k].map((v,i)=>v+(to[k][i]-v)*w);
    if(t===1)transition=null;
  }
  const moving=!!transition || camera.some((v,i)=>v!==target[i]);
  if(breeze && dt>0){
    sample+=dt; frames++;
    if(frames===50){
      if(sample/frames>39)quality=Math.max(.60,quality*.87);
      else if(sample/frames<20)quality=Math.min(1,quality*1.06);
      sample=frames=0;
    }
  }else if(!breeze&&!moving)quality=1;
  try{renderer();}catch(e){fallback(e);return;}
  if(breeze||moving)request();
  else last=0;
}

function fallback(e){
  if(e)console.error(e);
  renderer=null;
  fallbackPlayer?.destroy();
  fallbackPlayer=backup({
    views,colors,index,color,playing,time:elapsed,
    onBlocked(){playing=breeze=false;ui.setPlaying(false);}
  });
}
function init(){
  try{
    if(!gl)return fallback();
    renderer=createRenderer();
    geometry=grow(index);
    fallbackPlayer?.destroy();
    fallbackPlayer=null;
    document.body.classList.remove('fallback');
    error.hidden=true;
    request();
  }catch(e){fallback(e);}
}

function updateLink(){
  const url=new URL(location.href);
  url.searchParams.set('vista',views[index].id);
  url.searchParams.set('color',colors[color].id);
  for(const key of ['t','pausa','demo'])url.searchParams.delete(key);
  if(playing)url.searchParams.set('demo','1');
  else if(renderer && !breeze && elapsed>0){
    url.searchParams.set('pausa','1');
    url.searchParams.set('t',elapsed.toFixed(3));
  }
  history.replaceState(null,'',url);
}
const ui=controls({
  names:views.map(v=>v.name),initial:index,playing,colors,initialColor:color,
  onSelect(i){
    index=i;
    camera=target=[0,0,1]; sample=frames=last=elapsed=time=0;
    if(renderer)geometry=grow(i);
    else {
      playing=breeze=false;
      ui.setPlaying(false);
      fallbackPlayer.select(i);
    }
    updateLink();
    request();
  },
  onCamera(x,y,zoom){
    target=[x,y,zoom];
    if(renderer)request();
    else fallbackPlayer.camera(x,y,zoom);
  },
  onPlay(value){
    playing=breeze=value;
    last=sample=frames=speed=0;
    if(renderer)request();
    else fallbackPlayer.play(value);
    updateLink();
  },
  onRestart(){
    playing=false;
    breeze=!reduced;
    camera=target=[0,0,1];
    elapsed=time=last=speed=0;
    if(renderer)request();
    else fallbackPlayer.reset();
    updateLink();
  },
  onColor(i){
    color=i;
    if(!reduced && renderer)transition={from:{...tint},to:palette(i),progress:0};
    else {tint=palette(i);transition=null;}
    updateLink();
    if(renderer)request();
    else fallbackPlayer.setColor(i);
  },
  onLayer(i){layer=i;request();}
});
canvas.addEventListener('webglcontextlost',e=>{
  e.preventDefault();
  cancelAnimationFrame(tick);tick=last=0;
  fallback();
});
canvas.addEventListener('webglcontextrestored',init);
document.addEventListener('visibilitychange',()=>{
  cancelAnimationFrame(tick); tick=last=0;
  request();
});
addEventListener('resize',()=>renderer?request():fallbackPlayer.resize());
init();
