'use strict';

const screenCanvas = document.querySelector('canvas');
const film = document.querySelector('video');
const g = screenCanvas.getContext('webgl2', {
  alpha: false, depth: false, stencil: false, antialias: false,
  powerPreference: 'high-performance'
});
let useVideo = false, playing = true, seconds = 0, previous = 0;
let lookX = 0, lookY = 0, targetX = 0, targetY = 0, drag = null;
const duration=43;
let ticket = 0;
function locate(){
  const anchor = globalThis.location?.hash;
  seconds = anchor === '#final' ? 31.8 : anchor === '#orbita' ? 16.5 : 0;
  previous = targetX = targetY = lookX = lookY = 0;
  if(useVideo && film.readyState) film.currentTime = seconds;
}
locate();
addEventListener('hashchange', locate);

async function loadFilm(folder) {
  const media = 'https://franpiaggio.github.io/anillos/ceniza/' + folder + '/';
  const playlist = media + 'index.m3u8';
  if (film.canPlayType('application/vnd.apple.mpegurl')) {
    film.src = playlist;
    return;
  }

  // Browsers without native HLS can read the same fragments as one MP4.
  const response = await fetch(playlist);
  if (!response.ok) throw Error(playlist);
  const lines = (await response.text()).split(/\r?\n/);
  const parts = ['init.mp4', ...lines.filter(line => line.endsWith('.m4s'))];
  const data = await Promise.all(parts.map(async part => {
    const res = await fetch(media + part);
    if (!res.ok) throw Error(part);
    return res.arrayBuffer();
  }));
  film.src = URL.createObjectURL(new Blob(data, {type: 'video/mp4'}));
}

async function useFilm() {
  if (useVideo) return;
  useVideo = true;
  cancelAnimationFrame(ticket);
  screenCanvas.hidden = true;
  film.hidden = false;
  film.muted = true;
  const portrait=innerHeight>innerWidth;
  function frameFilm(){
    const relative=(innerWidth/innerHeight)/(portrait ? .8 : 16/9);
    if(film.style)film.style.objectFit=relative<.88||relative>1.13 ? 'contain':'cover';
  }
  addEventListener('resize',frameFilm);
  frameFilm();
  film.addEventListener('loadedmetadata', () => {
    if (seconds > 0) film.currentTime = seconds;
  }, {once:true});
  try {
    await loadFilm(portrait ? 'tall' : 'wide');
  } catch (error) {
    console.warn(error);
    film.controls = true;
    film.onclick = () => location.reload();
    return;
  }
  if (playing) film.play().catch(() => {film.controls = true});
}
function toggle() {
  if (useVideo) {
    if (film.paused) film.play(); else film.pause();
    return;
  }
  playing = !playing;
  screenCanvas.setAttribute('aria-label',playing ? 'Pausar Anillo de ceniza' : 'Reanudar Anillo de ceniza');
}
screenCanvas.onpointerdown = e => {
  if (drag) return;
  drag = {id:e.pointerId, x:e.clientX, y:e.clientY, ax:targetX, ay:targetY, moved:false};
  screenCanvas.setPointerCapture(e.pointerId);
};
screenCanvas.onpointermove = e => {
  if (e.pointerId !== drag?.id) return;
  const dx=e.clientX-drag.x, dy=e.clientY-drag.y;
  if (Math.hypot(dx,dy)>5) drag.moved=true;
  if (!drag.moved) return;
  targetX=Math.max(-1.18,Math.min(1.18,drag.ax+dx*1.86/innerWidth));
  targetY=Math.max(-.96,Math.min(.96,drag.ay-dy*1.68/innerHeight));
};
screenCanvas.onpointerup = e => {
  if (drag?.id!==e.pointerId) return;
  if (!drag.moved) toggle();
  drag=null;
};
screenCanvas.onpointercancel = () => {drag=null};
film.onclick = () => {if (!film.controls) toggle()};
addEventListener('keydown', e=>{
  if (e.key===' ' || e.key==='Enter') {e.preventDefault();toggle()}
  if (e.key==='ArrowLeft'||e.key==='ArrowRight') {
    const delta=e.key==='ArrowLeft'?-1:1;
    if (useVideo) film.currentTime=(film.currentTime+delta+duration)%duration;
    else seconds=(seconds+delta+duration)%duration;
  }
  if (e.key.toLowerCase()==='r') {
    targetX=targetY=0;
    if (useVideo) film.currentTime=0;
    else seconds=0;
  }
});
document.addEventListener('visibilitychange',()=>{previous=0});
screenCanvas.addEventListener('webglcontextlost',e=>{e.preventDefault();useFilm()});

function link(frag, vertex=full) {
  const program = g.createProgram();
  for (const [stage,code] of [[g.VERTEX_SHADER,vertex],[g.FRAGMENT_SHADER,frag]]) {
    const shader=g.createShader(stage);
    g.shaderSource(shader,code);g.compileShader(shader);
    if (!g.getShaderParameter(shader,g.COMPILE_STATUS)) throw Error(g.getShaderInfoLog(shader));
    g.attachShader(program,shader);g.deleteShader(shader);
  }
  g.linkProgram(program);
  if (!g.getProgramParameter(program,g.LINK_STATUS)) throw Error(g.getProgramInfoLog(program));
  const obj={program};
  for(const name of ['clockTime','orbit','size','src']) obj[name]=g.getUniformLocation(program,name);
  return obj;
}

function start() {
  if (!g || (!g.getExtension('EXT_color_buffer_float')&&!g.getExtension('EXT_color_buffer_half_float'))) return useFilm();
  const world=link(field), reduce=link(blurSource), grade=link(post);
  const mobile=matchMedia('(pointer:coarse)').matches;
  const architecture=link(facade, shape), light=link(ember, jet);
  const depth=g.createRenderbuffer();
  g.depthFunc(g.LEQUAL);
  const district=metropolis();
  const section=kind=>Math.floor(district.findIndex((v,i)=>i%8===7 && v>=kind)/8);
  const shell=section(4), stations=section(6);
  const geometry=g.createVertexArray();
  g.bindVertexArray(geometry);
  g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());
  g.bufferData(g.ARRAY_BUFFER,district,g.STATIC_DRAW);
  for(let i=0;i<2;i++){
    g.enableVertexAttribArray(i);
    g.vertexAttribPointer(i,4,g.FLOAT,false,32,16*i);
    g.vertexAttribDivisor(i,1);
  }
  const sequence=[];
  for(let face=0;face<6;face++){
    const i=face*4;
    sequence.push(i,i+1,i+2,i+1,i+3,i+2);
  }
  g.bindBuffer(g.ELEMENT_ARRAY_BUFFER,g.createBuffer());
  g.bufferData(g.ELEMENT_ARRAY_BUFFER,new Uint16Array(sequence),g.STATIC_DRAW);
  g.bindBuffer(g.ARRAY_BUFFER,g.createBuffer());
  g.bufferData(g.ARRAY_BUFFER,Float32Array.from({length:24},(_,k)=>k),g.STATIC_DRAW);
  g.enableVertexAttribArray(2);
  g.vertexAttribPointer(2,1,g.FLOAT,false,0,0);
  g.bindVertexArray(null);
  const textures=[],buffers=[];
  g.blendFunc(g.ONE,g.ONE);
  g.useProgram(grade.program);
  for(let i=0;i<6;i++){
    g.uniform1i(g.getUniformLocation(grade.program,'t'+i),i);
    textures.push(g.createTexture());
    buffers.push(g.createFramebuffer());
  }
  let w,h,quality=mobile ? .81 : 1,resizeNeeded=true;
  addEventListener('resize',()=>{resizeNeeded=true});
  function resize(){
    const scale=quality*Math.min(devicePixelRatio,Math.sqrt((mobile?910000:2020000)/(innerWidth*innerHeight)));
    w=screenCanvas.width=Math.max(64,Math.round(innerWidth*scale));
    h=screenCanvas.height=Math.max(64,Math.round(innerHeight*scale));
    textures.forEach((tex,i)=>{
      g.activeTexture(g.TEXTURE0+i);g.bindTexture(g.TEXTURE_2D,tex);
      g.texImage2D(g.TEXTURE_2D,0,g.RGBA16F,w>>i,h>>i,0,g.RGBA,g.HALF_FLOAT,null);
      for(const key of [g.TEXTURE_MAG_FILTER,g.TEXTURE_MIN_FILTER])g.texParameteri(g.TEXTURE_2D,key,g.LINEAR);
      for(const key of [g.TEXTURE_WRAP_S,g.TEXTURE_WRAP_T])g.texParameteri(g.TEXTURE_2D,key,g.CLAMP_TO_EDGE);
      g.bindFramebuffer(g.FRAMEBUFFER,buffers[i]);
      g.framebufferTexture2D(g.FRAMEBUFFER,g.COLOR_ATTACHMENT0,g.TEXTURE_2D,tex,0);
      if(i===0){
        g.bindRenderbuffer(g.RENDERBUFFER,depth);
        g.renderbufferStorage(g.RENDERBUFFER,g.DEPTH_COMPONENT24,w,h);
        g.framebufferRenderbuffer(g.FRAMEBUFFER,g.DEPTH_ATTACHMENT,g.RENDERBUFFER,depth);
      }
      if(g.checkFramebufferStatus(g.FRAMEBUFFER)!==g.FRAMEBUFFER_COMPLETE)throw Error('Framebuffer');
    });
    resizeNeeded=false;
  }
  let samples=0, elapsed=0, prior='', checked=false, streak=0;
  function bind(pass){
    g.useProgram(pass.program);
    g.uniform1f(pass.clockTime,seconds);
    g.uniform2f(pass.size,w,h);
    g.uniform2f(pass.orbit,lookX,lookY);
  }
  // Hold the resolution during small frame-time fluctuations.
  function budget(dt){
    samples++;
    elapsed+=dt;
    if(samples<36 && elapsed<.79)return;
    const avg=elapsed/samples;
    let next=quality;
    streak=avg<.0186 ? streak+1 : 0;
    if(avg>.030)next=Math.max(.48,quality*.81);
    else if(streak>=3){next=Math.min(1,quality*1.08);streak=0}
    if(next!==quality){quality=next;resizeNeeded=true}
    samples=elapsed=0;
  }
  function draw(now){
    if(useVideo)return;
    ticket=requestAnimationFrame(draw);
    const dt=previous?Math.min(.11,(now-previous)*.001):0;
    previous=now;
    if(playing)seconds=(seconds+dt)%duration;
    if(!drag&&playing){targetX*=Math.exp(-dt*3.16);targetY*=Math.exp(-dt*3.16)}
    const k=1-Math.exp(-dt*(drag?13:9));
    lookX+=(targetX-lookX)*k;lookY+=(targetY-lookY)*k;
    if(playing&&dt>0&&!drag)budget(dt);
    if(resizeNeeded){try{resize()}catch(e){useFilm();return}prior=''}
    const key=playing ? seconds : [seconds,lookX.toFixed(5),lookY.toFixed(5)].join('/');
    if(prior===key)return;
    prior=key;
    g.bindFramebuffer(g.FRAMEBUFFER,buffers[0]);g.viewport(0,0,w,h);
    g.clear(g.DEPTH_BUFFER_BIT);
    g.enable(g.DEPTH_TEST);
    bind(world);
    g.drawArrays(g.TRIANGLES,0,3);
    bind(architecture);
    g.bindVertexArray(geometry);
    const visible=seconds<16.6 ? shell : seconds<18 ? stations : district.length/8;
    if(seconds<37.1)g.drawElementsInstanced(g.TRIANGLES,36,g.UNSIGNED_SHORT,0,visible);
    g.bindVertexArray(null);
    if(seconds<22 || (seconds>37.21 && seconds<41.29)){
      g.enable(g.BLEND);
      g.depthMask(false);
      bind(light);
      g.drawArrays(g.POINTS,0,34000);
      g.depthMask(true);
      g.disable(g.BLEND);
    }
    g.disable(g.DEPTH_TEST);
    g.useProgram(reduce.program);
    for(let i=1;i<6;i++){
      g.bindFramebuffer(g.FRAMEBUFFER,buffers[i]);g.viewport(0,0,w>>i,h>>i);
      g.uniform1i(reduce.src,i-1);g.drawArrays(g.TRIANGLES,0,3);
    }
    g.bindFramebuffer(g.FRAMEBUFFER,null);g.viewport(0,0,w,h);
    bind(grade);
    g.drawArrays(g.TRIANGLES,0,3);
    if(!checked){checked=true;if(g.getError()!==g.NO_ERROR)useFilm()}
  }
  draw(performance.now());
  previous=0;
}
try{start()}catch(err){console.warn(err);useFilm()}

