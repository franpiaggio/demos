function metropolis(){
  const data=[];
  let key=645655;
  function rand(){ key=(Math.imul(key,1664525)+1013904223)>>>0;return key/4294967296; }
  // x along the axle, y altitude and s distance along the ring
  function block(x,y,s,w,h,d,mat=0,id=rand()){
    data.push(x,y,s,id,w*.5,h*.5,d*.5,mat);
  }
  function spire(x,s,w,h,d,lod){
    const id=rand(),a=rand();
    block(x,h*.47-.25,s,w,h*.94+.5,d,0,id);
    if(lod>0 || h>8){
      block(x,h*.958,s,w*.78,.086*h,d*.83,0,id);
      if(a<.56||h>12)block(x,h*.934,s,w*1.01,.065,d*1.01,1,id);
      if(h>10)block(x+w*.15,h*1.06,s,.06,h*.26,.06,3,id);
    }
    if(lod===0)return;
    if(h>7||lod===2){
      const cols=1+Math.floor(rand()*3);
      for(let i=0;i<cols;i++){
        const k=rand()*.48+.52;
        block(x+w*((i+.5)/cols-.5),.47*h*k,s-d*.49,.093*w,.97*h*k,.12*d,2);
        if(k>.88)block(x+w*((i+.5)/cols-.5),.81*h*k,s-d*.555,.021*w,.26*h*k,.04,1);
      }
      block(x+Math.sign(-x)*w*.48,.385*h,s,w*.24,h*.79,d*.52,0);
    }
    if(lod===2){
      for(let j=0;j<3;j++){
        let k=rand()*.72+.17;
        block(x,h*k,s,w*1.06,.11,d*1.06,2);
        if(h>8)block(x,h*k+.07,s,w*1.053,.025,d*1.053,1);
      }
      if(h>10){
        block(x,.61*h,s,w*1.05,.12*h,d*.93,2);
        block(x,.61*h,s,w*1.055,.027*h,d*.95,1);
      }
    }
  }
  const ring=119*2*Math.PI;
  for(let j=-5;j<116;j++){
    let s=ring*j/121;
    for(const side of [-1,1]){
      let x=4.5;
      for(let i=0;x<82;i++){
        const span=(i===0?3.2:3.8)+rand()*(i<4?3:5);
        const near=s<178&&x<21,mid=s<265&&x<41;
        const k=rand();
        let h=1.4+rand()*3.4+Math.pow(k,4)*(i===0&&s<88?21:14);
        if(i===0&&s<100)h+=j%4===0?17:4;
        if(i>0&&rand()<.056)h+=12+rand()*16;
        const at=(x+span*.5)*side;
        spire(at,s,span-.42,h,4.75+rand()*.98,near?2:mid?1:0);
        if(mid&&i>0) {
          const z=s+2.88;
          block(at,h*.24,z,span*.63,h*.48,.58,2);
        }
        x+=span;
      }
    }
    for(let side of [-1,1]){
      block(side*3.94,.08,s,1.38,.74,6.4,2);
      if(s<200){
        block(side*3.24,.26,s,.085,.16,6.2,1);
        block(side*4.3,.56,s,.36,.33,6.2,0);
        block(side*3.57,.7,s,.14,.12,6.13,1);
      }
    }
  }
  // Viaducts and power substations
  for(const [s,h,d] of [[8,7,2.2],[19,10,2],[27,5.4,1.9],[43,12,3],[47,12,1.2],[61,7.3,2.7],[74,13,3.6],[94,8,2.3],[122,9,2],[181,10,3],[201,9,2]]){
    block(0,h,s,23,1.5,d,2);
    for(const side of [-1,1]){
      block(0,h-.46,s+side*d*.5,22,.12,.08,1);
      block(0,h+.63,s+side*d*.5,22,.08,.11,1);
      for(let i=0;i<12;i++)block(side*(i+.5)*.68,h,s-d*.51,.14,1.67,.18,2);
      block(side*4.25,h*.5,s,.94,h,d*1.46,2);
      block(side*3.79,h*.5,s-.06,.076,h,d*.71,1);
    }
  }
  for(let j=0;j<21;j++){
    const s=16+j*34.8;
    for(let side of [-1,1]){
      const x=side*(16+rand()*16);
      for(let k=0;k<4;k++){
        const h=16+rand()*17;
        spire(x+side*3.9*k,s,3.6,h,5.52,1);
      }
      block(x+5*side,16,s,26,.92,1.2,2);
      block(x+5*side,15.58,s-.6,26,.19,.23,1);
    }
  }
  // Subdivide the tops of the major blocks into stepped terraces.
  function crown(x,y,z,w,d,level){
    const height=(w+d)*(.072+.2*rand());
    block(x,y+height*.49,z,w*.944,height,d*.937,2);
    if(level>0){
      if(rand()<.78)crown(x,y+height,z,w*.72,d*.72,level-1);
      else for(let a of [-1,1])for(let b of [-1,1])
        crown(x+a*w*.23,y+height,z+b*d*.23,w*.42,d*.42,level-1);
    }else{
      if(rand()<.26)block(x,y+height,z,w*.86,.082,d*.86,1);
      if(rand()<.19)block(x,y+height+.59,z,.072,1.3,.072,3);
    }
  }
  const n=data.length;
  for(let i=0;i<n;i+=8){
    const [x,y,z,id,dx,dy,dz,mat]=data.slice(i,i+8);
    if(mat!==0||dx<1.35||dz<1.34||dy<1.61||Math.abs(x)<11)continue;
    if(dy>3.6||rand()<.28)crown(x,y+dy*1.1,z,dx*1.49,dz*1.49,dy>4.3?2:1);
  }
  // Segmented shell, recessed docks and external power rails.
  for(let j=0;j<144;j++){
    const at=ring*j/144;
    block(0,-4.05,at,170,7.98,5.74,4);
    for(const side of [-1,1]){
      block(side*85,-3,at,4,11.6,5.72,4);
      block(side*87.07,-1.2,at,.29,1.23,5.26,5);
      block(side*86.41,2.72,at,2.7,.52,5.19,4);
      if(j%3===0)block(side*85.7,-2.1,at,6.65,13,1.44,4);
      if(j%6===0){
        block(side*86.,-3.7,at,12.,20.,3.8,4);
        block(side*92.08,-4.5,at,.18,11.3,1.3,5);
      }
      for(const u of [13,44,72]){
        block(u*side,-9.51,at,12,3.8,5.85,4);
        block(u*side,-11.49,at,3.,.58,5.66,5);
      }
      if(j%4===0)block(side*45,-11,at,82,7.2,2.85,4);
    }
  }
  // A chain of habitats following the orbital gap.
  for(let i=-26;i<=26;i++){
    if(!i)continue;
    const sections=42;
    for(let j=0;j<sections;j++){
      let u=2*Math.PI*j/sections;
      block(i,u,0,104,13,19.3,6);
      block(i,u,8+rand()*13,54,9+rand()*12,14,7);
      block(i,u,-4,111,3,18,8);
      block(i,u,15+rand()*18,28,9+rand()*12,8,7);
      if(j%4===0)block(i,u,3,120,32,5,6);
    }
  }
  // Shards in the Cassini-like gaps, with a sparse halo above the plane.
  for(let i=0;i<9300;i++){
    const x=rand()*4900-3800;
    const y=rand()*4100-2300;
    const z=-79-.095*x+.24*y+(rand()+rand()-1)*408;
    const r=Math.hypot(x-6600,y-6700,z-900);
    if(Math.abs(r-9330)<254||Math.hypot(x,y-119,z)<411)continue;
    const w=2.1+19*Math.pow(rand(),5);
    block(x,y,z,w,w,w,9);
  }
  return new Float32Array(data);
}
