import {createRig} from '../wind.js?v=4';

// Real distances in metres. The trunk is shared with the close bark pass.
// A fork is an existing joint, so a gust cannot open a gap in the wood.
export function lapacho() {
  const {max,min,hypot,sin,cos,atan2,sqrt,floor}=Math;
  let seed=22613;
  const unit=()=>((seed=(Math.imul(seed,1664525)+1013904223)>>>0)/4294967296);
  const rnd=(a,b)=>a+(b-a)*unit();
  const mix=(a,b,t)=>a+t*(b-a);
  const pos=(p,a,reach,lift)=>[p[0]+cos(a)*reach,p[1]+sin(a)*reach,p[2]+lift];
  const len=(a,b)=>hypot(a[0]-b[0],a[1]-b[1],a[2]-b[2]);
  const bearing=(p,q)=>atan2(q[1]-p[1],q[0]-p[0]);
  const between=(p,q,k)=>[mix(p[0],q[0],k),mix(p[1],q[1],k),mix(p[2],q[2],k)];
  const bones=[],wood=[],leaves=[],florets=[],shoots=[];
  const base=[0,0,6];base.id=0;
  function join(p,q,r,s,visible=true) {
    if(q.id!==undefined||p.id===undefined)throw Error('Invalid tree joint');
    q.id=1+bones.length/8;
    bones.push(p.id,q[0],-q[1],q[2],p[0],-p[1],p[2],.5*(r+s));
    if(visible)wood.push(p.id,p[0],-p[1],r,q.id,q[0],-q[1],s);
    return q;
  }
  function collar(z) {
    return join(base,[.008*sin(z*3)-.008,.016*sin(2.1*z),z],.29,.241,false);
  }
  // Preserve the cambium at each bifurcation. The transverse bulge fades
  // into a thinner daughter limb rather than repeating a constant cylinder.
  function crook(p,q,r,s,depth=1,bend=.066) {
    if(!depth) { join(p,q,r,s);return q; }
    const u=rnd(.37,.64),m=between(p,q,u);
    const j=len(p,q)*bend;
    for(let k=0;k<3;k++)m[k]+=j*rnd(-1,1);
    const w=mix(r,s,u)*rnd(.975,1.026);
    crook(p,m,r,w,depth-1,bend*.61);
    crook(m,q,w,s,depth-1,bend*.61);
    return m;
  }
  // Centripetal tangent lengths give old wood a sweep through its knots.
  function bough(root,width,points) {
    const all=[root,...points];
    for(let i=1;i<all.length;i++){
      const a=all[i-1],b=all[i],prev=all[max(0,i-2)],next=all[min(all.length-1,i+1)];
      const length=len(a,b);
      const left=.69*length/max(.01,len(prev,b)),right=.69*length/max(.01,len(a,next));
      const w=i===1?width:a[3];
      let p=a,r=w;
      const n=max(3,Math.ceil(length/.233));
      for(let k=1;k<=n;k++){
        const t=k/n,u=1-t,v=t*t*(3-2*t);
        const q=k===n ? b : [0,1,2].map(d=>mix(a[d],b[d],v)+u*t*(
          u*left*(b[d]-prev[d])-t*right*(next[d]-a[d]))+rnd(-.009,.009)*length);
        const s=mix(w,b[3],t)+.012*Math.min(1,w*10)*sin(6.283*t)*u;
        join(p,q,r,s);p=q;r=s;
      }
    }
    return all;
  }

  // Several low scaffolds and a sinuous leader. The long eastern arm
  // forks again under the high, open side of the crown.
  const west=bough(collar(2.86),.166,[
    [-.44,-.07,3.34,.132],[-1.13,-.31,3.81,.104],[-1.65,-.80,4.06,.083],
    [-2.64,-1.11,4.69,.058],[-3.48,-1.32,5.69,.029]]);
  const east=bough(collar(3.73),.153,[
    [.31,.38,4.15,.126],[.92,.73,4.66,.113],[1.73,.87,5.41,.087],
    [2.67,.86,5.74,.062],[3.22,.66,6.48,.041],[3.89,.77,7.28,.024]]);
  const back=bough(collar(4.62),.141,[
    [-.15,-.44,5.33,.118],[-.23,-1.09,5.84,.092],[-.16,-1.94,6.55,.078],
    [.19,-2.53,7.29,.047],[.19,-3.07,8.26,.025]]);
  const front=bough(collar(5.27),.158,[
    [-.19,.61,5.98,.137],[-.24,1.11,6.56,.117],[-.04,1.96,7.22,.085],
    [-.39,2.84,7.76,.068],[-.65,3.56,8.60,.042],[-.47,4.12,9.11,.021]]);
  const stream=seed;
  const foot=collar(4.18);
  const fork=[0,.002,6,.233];
  bough(foot,.24,[[-.004,.008,4.98,.24],[-.012,.009,5.55,.23],fork]);
  seed=stream;
  const trunk=bough(fork,.233,[
    [-.17,.02,6.51,.20],[-.42,-.16,7.14,.161],[-.85,-.08,7.77,.128],
    [-.99,.38,8.64,.099],[-.77,.65,9.29,.078],[-.9,.65,10.19,.047],
    [-1.38,.74,11.14,.023]]);
  const branches=[west,east,back,front,trunk,
    bough(west[2],.071,[[-1.69,.52,4.54,.056],[-2.63,.88,5.30,.042],[-3.04,1.56,6.36,.023]]),
    bough(west[4],.045,[[-2.84,-1.97,5.04,.032],[-2.74,-2.92,5.54,.021]]),
    bough(east[2],.059,[[1.37,1.58,5.64,.047],[1.87,2.13,6.56,.032],[2.14,3.33,6.99,.019]]),
    bough(east[4],.05,[[2.97,-.03,6.24,.042],[2.74,-.83,7.39,.023]]),
    bough(back[2],.068,[[-.84,-1.71,6.36,.057],[-1.54,-2.52,6.84,.04],[-1.78,-3.05,7.41,.022]]),
    bough(back[3],.055,[[.69,-2.49,7.17,.047],[1.54,-2.98,7.6,.03],[2.62,-3.25,8.18,.022]]),
    bough(front[2],.082,[[-1.03,1.79,7.13,.062],[-1.52,2.61,7.51,.043],[-2.59,3.05,8.4,.025]]),
    bough(front[4],.062,[[.5,3.30,8.03,.047],[1.29,3.72,8.74,.038],[2.21,4.03,9.11,.021]]),
    bough(trunk[1],.137,[[-.99,-.14,7.23,.111],[-1.73,.08,7.65,.094],[-2.53,-.06,8.29,.062],[-3.35,-.4,8.58,.044],[-3.87,-.18,9.45,.023]]),
    bough(trunk[2],.09,[[-.88,-.91,7.92,.071],[-.85,-1.49,8.69,.046],[-1.29,-2.11,9.51,.023]]),
    bough(trunk[3],.086,[[-.38,.68,8.34,.072],[.23,1.41,8.84,.059],[1.31,1.77,9.41,.045],[2.14,1.94,10.26,.032],[2.83,2.14,11.33,.019]]),
    bough(trunk[4],.074,[[-1.87,.14,9.33,.058],[-2.13,.8,10.03,.039],[-2.78,1.78,10.47,.019]]),
    bough(trunk[5],.052,[[-1.01,1.38,10.04,.046],[-1.59,2.37,10.84,.033],[-1.73,2.8,12.01,.019]]),
    bough(trunk[6],.041,[[-.55,.05,11.02,.032],[-.54,-.52,11.85,.018]])];

  // At the rim of the crown sprays curve upward. Interior shoots are
  // shorter and some hang below their parent under the flowers' weight.
  function spray(p,a,len,rise,r,depth,exposure) {
    const q=pos(p,a,len,rise),s=max(.0026,r*rnd(.38,.64));
    const m=crook(p,q,r,s,depth>0?2:1,.115);
    if(!depth){shoots.push([q,a,exposure]);return;}
    const side=unit()<.5?1:-1;
    const count=unit()<.74?3:2;
    for(let i=0;i<count;i++){
      const anchor=(i===2||i===1&&unit()<.27)?m:q;
      const b=a+(i===0?rnd(-.55,.55):side*(i===1?1:-1)*rnd(.56,1.54));
      const extent=len*rnd(.42,.76);
      spray(anchor,b,extent,rise*rnd(.3,.65)+rnd(-.14,.29),s*rnd(.76,1.12),depth-1,exposure+rnd(-.071,.08));
    }
  }
  function sprays(limb,start){
    const n=limb.length-1;
    const sun=rnd(-.12,.1);
    const side=unit()<.5?1:-1;
    for(let k=start;k<=n;k++){
      const q=limb[k],a=bearing(limb[k-1],q);
      const last=k===n;
      const count=last?3:(k===n-1?2:1);
      for(let j=0;j<count;j++){
        const dir=a+(j===0&&last?rnd(-.26,.34):rnd(.54,1.37)*((k+j)%2?side:-side));
        const reach=rnd(.48,1.01)*(last?1:.86);
        const lift=rnd(-.19,.92)+(last?.14:.25);
        const width=min(.032,q[3]*(last?.76:.57));
        const exposure=sun+.023*(q[2]-7)+rnd(-.087,.056);
        spray(q,dir,reach,lift,width,2,exposure);
      }
    }
  }
  branches.forEach((limb,i)=>sprays(limb,i<5?3:1));
  // An offset second leader leaves room between the two crowns.
  // Isolate its growth from the random stream for the lower scaffolds.
  const lowerSeed=seed;
  const high=bough(fork,.164,[
    [.31,.12,6.48,.139],[.74,.07,7.18,.107],[1.38,.23,7.84,.091],
    [2.08,.36,8.81,.069],[2.32,.04,9.58,.046],[2.66,-.26,10.27,.023]]);
  const inner=bough(high[3],.065,[
    [2.05,-.37,8.35,.052],[2.57,-.84,9.18,.039],[2.49,-1.61,9.98,.021]]);
  const top=bough(high[5],.039,[
    [1.94,.31,10.43,.032],[2.10,.66,11.21,.023],[1.88,.48,12.26,.016]]);
  sprays(high,4);sprays(inner,2);sprays(top,2);
  const spur=bough(branches[15][2],.036,[
    [.29,1.21,9.21,.028],[.14,1.09,9.51,.019],[.08,1.05,9.88,.012]]);
  spray(spur[2],2.78,.35,.27,.012,1,.07);
  spray(spur[3],1.68,.42,.29,.009,2,.09);
  seed=lowerSeed;
  for(const [p,a,sun] of shoots){
    const count=floor(rnd(4,7));
    const spread=rnd(.119,.236);
    const value=.52+sun+rnd(-.109,.13);
    for(let i=0;i<count;i++){
      const b=a+2.4*i+rnd(-.26,.26);
      const q=pos(p,b,spread*rnd(.31,1.04),rnd(-.11,.22));
      join(p,q,.004,.0022);
      const size=spread*rnd(.61,.94),k=unit();
      const n=floor(rnd(13,21));
      for(let j=0;j<n;j++){
        const u=rnd(-1,1),v=sqrt(1.-u*u)*rnd(.46,1.08);
        const phi=2.39996*j+rnd(-.36,.36);
        const x=v*cos(phi),y=v*sin(phi);
        const l=value+.171*u+.18*(-.74*x+.41*y)+rnd(-.091,.086);
        florets.push(size*x,-size*y,size*u*.85,size*rnd(.33,.541),l,unit(),k,q.id);
      }
    }
    if(unit()<.88){
      const q=pos(p,a+1.1,.082,rnd(-.14,.034));
      join(p,q,.0048,.0027);
      const tilt=rnd(-.82,.34),dir=a+rnd(-1.97,1.97),scale=rnd(.108,.231);
      for(let j=0;j<5;j++){
        const t=j/4-.5,b=dir+t*3.06+rnd(-.15,.15);
        const span=scale*(1-.65*Math.abs(t))*rnd(.93,1.09);
        leaves.push(q.id,t,-dir,unit(),span*cos(b),-span*sin(b),span*(tilt+rnd(-.31,.37)),span*rnd(.142,.215));
      }
    }
  }
  const rig=createRig(bones);
  const neutral=rig.pose(0);
  const Z=i=>neutral[8*florets[8*i+7]+2]+florets[8*i+2];
  // Filter sunlight through overlapping racemes in the resting crown.
  // Keep the shade on the petals as the camera and branches move.
  const side=400,map=new Float32Array(side*side);
  function cell(i){
    const j=8*florets[8*i+7],h=Z(i)-9;
    return Math.round(200+14*(neutral[j]+florets[8*i]+.34*h))+
      side*Math.round(200+14*(neutral[j+1]+florets[8*i+1]+.20*h));
  }
  for(let i=0;i<florets.length/8;i++){
    const k=cell(i);
    map[k]=max(map[k],Z(i));
  }
  for(let i=0;i<florets.length/8;i++){
    const k=cell(i),z=Z(i);
    let shade=0;
    for(let row=k-2*side;row<=k+2*side;row+=side)
      for(let col=row-2;col<=row+2;col++)shade+=min(1,max(0,(map[col]-z)*1.54));
    florets[8*i+4]+=.056-.0188*shade;
  }
  const order=Uint32Array.from({length:florets.length/8},(_,i)=>i);
  order.sort((i,j)=>Z(j)-Z(i));
  const flowers=new Float32Array(florets.length);
  for(let i=0;i<order.length;i++){
    for(let k=0;k<8;k++)flowers[8*i+k]=florets[8*order[i]+k];
  }
  return {rig,flowers,branches:new Float32Array(wood),leaves:new Float32Array(leaves)};
}
