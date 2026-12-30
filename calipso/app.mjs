import {init,surface} from 'vgpu';
import {renderer} from './render.mjs';

const $=s=>document.querySelector(s);
const canvas=$('canvas'),cut=$('#cut'),play=$('#play');
const steps=[...document.querySelectorAll('nav button:not(#play)')];
const clamp=(x,min,max)=>Math.min(max,Math.max(min,x));
async function start(){
  let draw, output, gpu;
  try {
    gpu=await init();
    output=surface(gpu,canvas,{dpr:[1,1.5]});
    draw=await renderer(gpu,output,DATA.shaders,DATA.composite);
  } catch (error) {
    console.warn('WebGPU no disponible. Se muestran las capturas de la guía.', error);
    gpu?.dispose();
    canvas.hidden=play.hidden=true;
    $('#mode').textContent='Capturas · sin WebGPU';
    $('#photos').hidden=false;
    $('#final').src='stills/6.jpg';
    const stage=$('#stage');
    let current=-1;
    draw=(index,ratio)=>{
      if(index!==current){
        stage.src='stills/'+(index+1)+'.jpg';
        stage.alt=steps[index].textContent;
        current=index;
      }
      stage.style.clipPath='inset(0 calc(50% + '+((.5-ratio)*100)+'vw) 0 0)';
    };
  }
  let index=2,ratio=.48,yaw=0,tilt=0,zoom=0,time=3.5,last=0,running=false,request=0;
  function update(){
    if(!request)request=requestAnimationFrame(now=>{
      request=0;
      if(running&&last)time+=Math.min(.075,(now-last)/1000);
      last=now;
      draw(index,ratio,time,yaw,tilt,zoom);
      if(running)update();
    });
  }
  function setCut(t){
    ratio=clamp(t,0,1);
    cut.style.left=(ratio*100)+'%';
    cut.setAttribute('aria-valuenow',Math.round(ratio*100));
    cut.setAttribute('aria-valuetext',steps[index].textContent+' '+Math.round(ratio*100)+'%, final '+Math.round(100-ratio*100)+'%');
    update();
  }
  function toggle(){
    running=!running;
    play.setAttribute('aria-label',running?'Pausar':'Animar');
    play.innerHTML='<svg viewBox="0 0 24 24"><path d="'+(running?'M6 5h4v14H6zM14 5h4v14h-4z':'M6 4v16l14-8z')+'"/></svg>';
    last=0;
    update();
  }
  play.onclick=toggle;
  steps.forEach((b,i)=>b.onclick=()=>{
    index=i;
    steps.forEach((item,k)=>item.setAttribute('aria-pressed',k===i));
    setCut(ratio < .06 ? .48 : ratio);
  });
  cut.onpointerdown=e=>cut.setPointerCapture(e.pointerId);
  cut.onpointermove=e=>{if(cut.hasPointerCapture(e.pointerId))setCut(e.clientX/innerWidth)};
  cut.onkeydown=e=>{
    if(e.key==='ArrowLeft'||e.key==='ArrowRight')setCut(ratio+(e.key==='ArrowRight' ? .05 : -.05));
    if(e.key==='Home')setCut(0);
    if(e.key==='End')setCut(1);
  };
  let x,y;
  canvas.onpointerdown=e=>{canvas.setPointerCapture(e.pointerId);x=e.clientX;y=e.clientY};
  canvas.onpointermove=e=>{
    if(!canvas.hasPointerCapture(e.pointerId))return;
    yaw=clamp(yaw+(x-e.clientX)*1.5/innerWidth,-.65,.65);
    tilt=clamp(tilt+(e.clientY-y)*1.5/innerHeight,-.21,.30);
    x=e.clientX;y=e.clientY;update();
  };
  canvas.ondblclick=()=>{yaw=tilt=zoom=0;setCut(.48)};
  canvas.onwheel=e=>{e.preventDefault();zoom=clamp(zoom-e.deltaY*.001,-.35,.65);update()};
  window.addEventListener("resize", update);
  if (gpu && !canvas.hidden) output.onResize(update);
  draw(index,ratio,time,yaw,tilt,zoom);
  $('aside').hidden=true;
  $('#ui').hidden=false;
  if(!canvas.hidden){ running=true; toggle(); }
}
start().catch(err=>{
  console.error(err);
  $('aside').textContent='No se pudo iniciar el comparador. Recargá la página.';
});
