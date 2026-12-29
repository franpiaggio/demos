// A second lapacho. Every split shares its parent's exact position and
// arrival time. Each tree ring adds a little wood after the tip has passed.
export function germinate(m){
  let st=3905;
  const random=()=>((st=(Math.imul(1664525,st)+1013904223)>>>0)/4294967296);
  const rnd=(a,b)=>a+(b-a)*random();
  const {min,max,sqrt,cos,sin,hypot,pow,floor}=Math;
  const wood=[],sprays=[],pollen=[];
  const point=(p,theta,len,dz)=>[p[0]+len*cos(theta),p[1]+len*sin(theta),p[2]+dz];
  const dist=(a,b)=>hypot(a[0]-b[0],a[1]-b[1],a[2]-b[2]);
  const mid=(p,b,u)=>p.slice(0,3).map((x,i)=>x+(b[i]-x)*u);
  // Radius uses the fractional part. Arrival time shares the integer part
  // so two fully attributed endpoints fit into two instanced vec4s.
  const endpoint=(p,r)=>[...p.slice(0,3),floor(1000*(p[3]-30))+.99*r];
  function limb(p,q,rr,r,dt,jag=.075,depth=2){
    if(depth>0){
      const len=dist(p,q),k=rnd(.39,.61),v=mid(p,q,k);
      for(let i=0;i<3;i++)v[i]+=len*jag*rnd(-1,1)*(i===2?.78:1);
      const rad=(rr*(1-k)+k*r)*rnd(.948,1.049);
      limb(p,v,rr,rad,dt*k,jag*.845,depth-1);
      limb(v,q,rad,r,dt*(1-k),jag*.845,depth-1);
      return v;
    }
    q[3]=p[3]+dt;
    wood.push(...endpoint(p,rr),...endpoint(q,r));
    if(r>.014||random()<.12) {
      for(let j=0;j<3;j++)pollen.push(...q.slice(0,3),q[3]+rnd(-.14,.37),random(),random(),random(),random());
    }
    return q;
  }
  function bunch(p,size,light,k){
    const time=p[3]+rnd(.18,.85), v=rnd(-.15,.15);
    const count=floor(15+size*32.);
    for(let j=0;j<count;j++){
      const a=j*2.39996+v,u=rnd(-.99,.99),edge=sqrt(1-u*u)*rnd(.53,1.14);
      const dx=edge*cos(a),dy=edge*sin(a);
      let tint=.37*u+.09*dx-.134*dy+v+light+rnd(-.143,.143);
      sprays.push(p[0]+size*dx,p[1]+size*dy,p[2]+size*u*.79,size*rnd(.224,.49),
                  time+.215*u+random()*.42, tint,random(),k);
    }
  }
  function shoot(p,angle,l,dz,r,level,hue) {
    const q=point(p,angle,l,dz);
    const S=max(.008,r*rnd(.39,.65));
    let half=limb(p,q,r,S,.226*dist(p,q),.107,level>0?2:1);
    if(level===0){
      const k=random();
      for(let j=0;j<4;j++){
        let theta=angle+j*1.63+rnd(-.66,.66);
        let tip=point(j?q:half,theta,rnd(.09,.37),rnd(-.11,.35));
        limb(j?q:half,tip,.011,.004,.095,.15,0);
        bunch(tip,rnd(.211,.391),hue,k);
      }
      return;
    }
    const sign=random()<.5?1:-1;
    for(let j=0;j<3;j++){
      const base=j===2?half:q;
      const theta=angle+(j?(j===1?1:-1)*sign*rnd(.5,1.48):rnd(-.41,.41));
      shoot(base,theta,l*rnd(.49,.722),dz*rnd(.24,.66)+rnd(-.27,.46),S*(j?.85:1.),level-1,hue+rnd(-.06,.11));
    }
  }
  const spine=[[0,0,-.12,.59,31.64],[-.35,.14,.96,.48,32.35],[-.25,.2,1.91,.437,32.84],
    [.32,-.16,2.94,.41,33.31],[.54,-.25,3.95,.347,33.68],[.02,.28,4.81,.297,34.03],
    [-.91,.47,5.94,.225,34.4],[-.87,.12,7.11,.138,34.78],[.05,.3,8.43,.092,35.26],[.25,.82,9.61,.056,35.63]];
  const axis=spine.map(([x,y,z,r,t])=>[x,y,z,t]);
  for(let j=1;j<axis.length;j++){
    const start=axis[j-1],end=axis[j];
    limb(start,end,spine[j-1][3],spine[j][3],end[3]-start[3],.034,3);
  }
  // Fold roots back into the water.
  for(let k=0;k<12;k++){
    const angle=k*2.39996;
    const p=[-.27,.14,rnd(.59,1.2),32+rnd(0,.4)];
    const q=point([0,0,0],angle,rnd(.52,.98),rnd(.22,.49));
    limb(p,q,.242,.129,.29,.096,2);
    const tip=point(q,angle+rnd(-.96,.96),rnd(.74,1.91),-.57);
    limb(q,tip,.129,.031,.51,.149,3);
  }
  // The asymmetry of the older limbs remains legible while the camera turns.
  // Anchor, bearing, sweep, rise, radius, drift.
  const arms=[
    [3,2.96,4.82,2.24,.214,-.41],[3,-.32,4.51,2.73,.191,.15],
    [4,-1.73,4.13,2.45,.17,-.43],[4,1.33,4.48,2.31,.162,.28],
    [5,.55,4.51,3.88,.20,.45],[5,3.74,3.69,3.25,.143,-.34],
    [6,2.17,3.09,2.44,.138,-.35],[6,-.68,3.81,2.67,.152,.43],
    [7,3.54,2.32,2.12,.084,.18],[7,1.47,2.94,2.14,.086,-.28],
    [8,-1.85,2.08,1.92,.079,.3],[8,.24,2.33,1.13,.075,-.48],
    [9,2.57,1.29,.85,.051,-.22],[9,-.68,.95,1.14,.037,.59]];
  for(const [anchor,ang,reach,rise,r0,bend] of arms){
    let p=axis[anchor],r=r0;
    let light=rnd(.13,.58)+.032*anchor;
    for(let i=0;i<4;i++){
      const theta=ang+bend*i*.58+rnd(-.215,.215);
      const q=point(p,theta,reach*[.216,.224,.312,.248][i],rise*[.355,.181,.157,.307][i]+rnd(-.22,.23));
      const s=r0*[.814,.566,.34,.22][i];
      const b=limb(p,q,r,s,.303*dist(p,q),.107,3);
      if(i>0) {
        const sign=(i%2?1:-1);
        const a=theta+sign*rnd(.57,1.43);
        shoot(i===2?b:q,a,rnd(.58,1.38),rnd(.35,1.14),r*.5,2,light);
        if(i===3||i===2)shoot(q,theta-sign*rnd(.45,1.14),rnd(.67,1.17),rnd(-.11,1.17),s*.87,2,light);
      }
      p=q;r=s;
    }
    shoot(p,ang+bend,rnd(.78,1.24),rnd(.14,.71),r,2,light);
  }
  // Motes are emitted once. Their life is evaluated from absolute time.
  for(let i=0;i<1900;i++){
    const a=random()*6.283,r=rnd(.31,15.);
    pollen.push(cos(a)*r,sin(a)*r,rnd(-.18,.05),rnd(30.7,43.7),random(),random(),random(),random());
  }
  m.sap=Float32Array.from(wood);
  m.lantern=Float32Array.from(sprays);
  m.motes=Float32Array.from(pollen);
}
