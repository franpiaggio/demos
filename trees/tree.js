// El eje Z sube por el tronco. Se proyectan los puntos de control del
// encuadre de referencia sobre planos de distinta profundidad.
export const views = [
  // nombre, enlace, semilla, altura del punto de fuga, distancia, tamaño de flor,
  // radio del tronco, relieve, sol, colores del cielo y abertura de las ramas
  {name:'Oro', id:'oro', seed:6454, van:.073, eye:.75, size:1.075, width:.939, relief:1,
   light:[.32,.59,.18], sky:[.031,.23,.444], spread:.895},
  {name:'Bóveda', id:'boveda', seed:571, van:.112, eye:.79, size:1.38, width:1.05, relief:.82,
   light:[-.44,.4,.33], sky:[.017,.292,.575], spread:1.22},
  {name:'Radial', id:'radial', seed:515, van:.14, eye:.72, size:.97, width:1.02, relief:.18,
   light:[-.48,.14,.74], sky:[.044,.171,.273], spread:1},
  {name:'Racimos', id:'racimos', seed:144, van:-.107, eye:1.04, size:1, width:1.28, relief:.37,
   light:[-.35,.42,.68], sky:[.018,.316,.525], spread:1},
  {name:'Contraluz', id:'contraluz', seed:101, van:.069, eye:.82, size:.92, width:.93, relief:.72,
   light:[.211,.107,1], sky:[.006,.118,.215], spread:1.32},
  {name:'Brote', id:'brote', seed:929, van:.059, eye:.76, size:1.38, width:1.24, relief:.95,
   light:[-.32,.29,.81], sky:[.032,.232,.381], spread:1.11}
];

// Each branch follows a short series of bends, ending in a fan of flowers.
// Coordinates in thousandths of the portrait frame, with Y pointing up.
const scaffolds = [
  [[-22,54],[-73,87],[-132,153],[-180,251],[-199,338]],
  [[-73,87],[-118,107],[-204,126],[-277,176]],
  [[-132,153],[-142,220],[-114,269]],
  [[-204,126],[-229,152],[-234,211]],
  [[-22,54],[-28,102],[-9,177],[-13,252],[-27,362]],
  [[-13,252],[-73,281],[-102,368]],
  [[-9,177],[22,243],[32,331]],
  [[27,55],[61,106],[45,168],[63,246],[56,355]],
  [[63,246],[109,320],[111,368]],
  [[61,106],[104,150],[151,202],[202,279],[235,321]],
  [[151,202],[211,231],[286,250]],
  [[104,150],[113,209],[104,222]],
  [[44,-19],[98,9],[151,12],[193,52],[269,89]],
  [[151,12],[183,77],[185,126]],
  [[193,52],[268,61],[294,23]],
  [[44,-19],[96,-39],[146,-79],[205,-96],[275,-59]],
  [[146,-79],[171,-136],[231,-151]],
  [[96,-39],[108,-116],[132,-179]],
  [[-53,-47],[-113,-45],[-172,-33],[-251,-25],[-287,-10]],
  [[-113,-45],[-157,-96],[-231,-114],[-271,-98]],
  [[-157,-96],[-140,-141],[-166,-177]],
  [[-172,-33],[-176,8],[-232,41]],
  [[-251,-25],[-272,-74],[-301,-69]]
];

const tau=Math.PI*2;
const mix=(a,b,t)=>a+(b-a)*t;

export function grow(index) {
  const v=views[index];
  let seed=v.seed;
  function unit() {
    seed ^= seed<<13; seed ^= seed>>>17; seed ^= seed<<5;
    return (seed>>>0)/4294967296;
  }
  const rand=(min,max)=>mix(min,max,unit());
  const rootY=(v.van-.8*v.eye/6)*1000;
  const branches=[], flowers=[], leaves=[];
  const world=([x,y,z])=>[x*z/800,v.eye+(y/1000-v.van)*z/.8,z];
  const polar=(p,a,len,dz)=>[p[0]+Math.cos(a)*len,p[1]+Math.sin(a)*len,p[2]+dz];
  const scale=(p,r)=>r*p[2]/800;
  const between=(p,q,t)=>p.map((x,k)=>mix(x,q[k],t));
  function stick(p,q,r,s,jag=0,level=0) {
    if (level>0) {
      const m=between(p,q,rand(.38,.62));
      m[0]+=rand(-jag,jag); m[1]+=rand(-jag,jag);
      const w=(r+s)*rand(.44,.55);
      const left=stick(p,m,r,w,jag*.51,level-1);
      const right=stick(m,q,w,s,jag*.51,level-1);
      return [left,m,right];
    } else {
      branches.push(...world(p),scale(p,r),...world(q),scale(q,s));
    }
  }

  function bouquet(p,r,a) {
    const shade=rand(-.09,.10);
    const seed=unit();
    const count=Math.floor(rand(14,23));
    const lean=rand(.66,1);
    // A raceme is a set of overlapping, five-lobed corollas in depth.
    for(let k=0;k<count;k++) {
      const b=k*2.39996+rand(-.34,.34);
      const h=rand(-1,1);
      const d=Math.sqrt(1-h*h)*rand(.5,1.03);
      const x=d*Math.cos(b), y=d*Math.sin(b);
      const dx=x*Math.cos(a)-y*lean*Math.sin(a);
      const dy=x*Math.sin(a)+y*lean*Math.cos(a);
      const q=[p[0]+r*dx,p[1]+r*dy,p[2]+scale(p,r)*h];
      const radius=r*rand(.358,.584);
      const sun=(dx*v.light[0]+dy*v.light[1])/.61;
      const light=.118*Math.sin(p[0]*.049+p[1]*.033)*Math.cos(p[1]*.051)+
                  .085*Math.sin(p[1]*.108-p[0]*.038);
      const value=.511+shade+sun*.265+h*.10+rand(-.064,.064)+.19*(p[1]/460)+light;
      flowers.push(...world(q),scale(q,radius),value,unit(),seed,a);
    }
  }

  function truss(p,angle,r) {
    const count=index===3?8:Math.floor(rand(4,7));
    for(let i=0;i<count;i++) {
      const a=angle+rand(-2.45,2.45), len=r*rand(.25,1.45);
      const q=polar(p,a,len,rand(.015,.28));
      stick(p,q,.43,.18);
      bouquet(q,r*rand(.52,.94),a);
    }
  }

  function fan(p,angle,len,w,depth,full) {
    const end=polar(p,angle,len,rand(.16,.51));
    const s=w*rand(.47,.71);
    const joints=stick(p,end,w,s,len*.085,depth>0?2:1);
    if (depth===0) {
      truss(end,angle,rand(8,14)*v.size);
      return;
    }
    const n=full && depth===1?4:3;
    const side=unit()<.5?-1:1;
    for(let i=0;i<n;i++) {
      let t=i===0?1:rand(.36,.95);
      let a=angle+(i===0?rand(-.29,.29):side*(i%2?1:-1)*rand(.44,1.35));
      const base=i===0?end:(t>.64?joints[2][1]:joints[1]);
      fan(base,a,len*rand(.43,.81),mix(w,s,t)*.66,depth-1,full);
    }
  }

  const start=[0,rootY,6];
  if(index===0 || index===1 || index===5) {
    const nodes=new Map();
    // Store fork coordinates once, so the joints stay closed in the wind.
    for (const [i,path] of scaffolds.entries()) {
      const child=nodes.has(path[0].join());
      let p=child?nodes.get(path[0].join()):start;
      let w=child?rand(2.4,4.8):[0,4,7,12,15,18].includes(i)?rand(10,15.5):rand(6.5,9);
      const n=path.length;
      for(let j=child?1:0;j<n;j++){
        const [x,y]=path[j];
        const jitter=index===0?2:12;
        const q=[x*v.spread+rand(-jitter,jitter),
                 rootY+(y+27)*(index===0?1.008:v.spread)+rand(-jitter,jitter),
                 p[2]+rand(.38,1.24)];
        nodes.set(path[j].join(),q);
        let angle=Math.atan2(q[1]-p[1],q[0]-p[0]);
        const s=j===n-1?1.13:Math.max(1.7,w*rand(.51,.81));
        stick(p,q,w,s,Math.hypot(q[0]-p[0],q[1]-p[1])*.089,3);
        if (j===n-1) {
          for(let k=-1;k<=1;k++)fan(q,angle+k*.86+rand(-.21,.21),rand(25,40)*v.spread,1.18,2,true);
        } else if(j>0 || child) {
          for (let k of [-1,1]) fan(q,angle+k*rand(.49,1.26),rand(19,38)*v.spread,Math.min(2.7,s*.63),1,true);
        }
        p=q; w=s;
      }
    }
    // Secondary flowering wood higher up the axis, seen through gaps.
    const inner=[[64,124],[-87,44],[-150,-60],[66,-94],[-18,194],[130,10],[-106,122],[37,52],[-66,-72],[108,106]];
    for(const [x,y] of inner) {
      const p=[x*v.spread,rootY+y*v.spread,rand(10,13)];
      const mid=between(start,p,.47);
      stick(start,mid,4,1.9,10,3);
      stick(mid,p,1.9,.9,9,3);
      for(let j=0;j<(index===1?5:3);j++)fan(p,rand(0,tau),rand(17,42),1,1,true);
    }
  } else if(index===3) {
    // Long bare stems ending in discrete pompons against open sky.
    const heads=[[-386,117],[-303,110],[-292,224],[-188,104],[-136,150],
      [-89,253],[4,295],[66,165],[169,257],[212,330],[263,138],[333,189],
      [402,55],[-386,-119],[-253,-136],[236,-102],[394,-151],[331,-227],
      [-313,-292],[159,-253]];
    for(const [x,y] of heads) {
      let p=start;
      let end=[x,y,rand(8.6,11.2)];
      let angle=Math.atan2(y-rootY,x);
      let w=rand(3.,8.);
      for(let k=1;k<=4;k++){
        const q=between(start,end,k/4);
        q[0]+=rand(-18,18); q[1]+=rand(-14,14);
        const r=w*.52;
        stick(p,q,w,r,6,3);
        if(k>1) {
          for(let j of [-1,1]) {
            const a=angle+j*rand(.48,1.41);
            const b=polar(q,a,rand(33,78),rand(.16,.7));
            stick(q,b,Math.max(1,r),.5,3,2);
            truss(b,a,rand(12,22));
            if(unit()>.44) {
              const f=polar(b,a+rand(-.8,.8),rand(23,51),.22);
              stick(b,f,.7,.44,2,1);
              truss(f,a,rand(10,20));
            }
          }
        }
        p=q; w=r;
      }
      truss(p,angle,rand(16,25));
    }
  } else {
    const amount=index===2?15:10;
    for(let i=0;i<amount;i++) {
      const a=tau*(i+rand(-.2,.2))/amount;
      const len=rand(305,386)*v.spread;
      let p=start;
      let radius=index===2?rand(5,9):rand(10,16);
      const turn=rand(-.4,.4);
      for(let j=1;j<=5;j++) {
        const t=j/5;
        const dir=a+turn*t+rand(-.11,.11);
        const q=polar(p,dir,len*.2,rand(.26,.96));
        const end=radius*(j===5?.41:rand(.60,.79));
        stick(p,q,radius,end,index===2?1.7:5,3);
        if(j>1) {
          for(let side of [-1,1]) {
            fan(q,dir+side*rand(.39,1.22),rand(32,75)*v.spread,end*.74,2,false);
          }
        }
        p=q; radius=end;
      }
      fan(p,a,rand(24,60),1,2,true);
    }
  }
  if(index===5) {
    for (const [x,y,r] of [[104,178,95],[181,71,78],[83,56,44],[221,158,52]]) {
      const p=[x,y,6.37];
      stick(start,p,3,1,9,2);
      for(let i=0;i<7;i++) {
        const a=i*tau/7+rand(-.15,.15);
        const q=polar(p,a,r*rand(.70,1.22),rand(-.3,.25));
        leaves.push(...world(p),unit(),...world(q),scale(p,r*rand(.141,.246)));
      }
    }
  }
  scatterLight(flowers,v.light);
  return {branches:new Float32Array(branches),flowers:new Float32Array(flowers),leaves:new Float32Array(leaves)};
}

export function uniforms(index,width,height,time,x=0,y=0,zoom=1) {
  const v=views[index];
  const aspect=width/height;
  const fit=Math.min(1,Math.pow(aspect/.747,1.035));
  const wide=Math.min(1,Math.max(0,(aspect-1)/.6));
  const fill=[.18,.43,.18,.24,.48,.28][index];
  const focal=.8*fit*(1+wide*fill)*zoom;
  const pan=-x*.213+.018*Math.sin(time*.254);
  const tilt=-y*.084+.009*Math.sin(time*.188);
  const roll=-x*.16+.009*Math.sin(time*.28);
  return {
    uCam:[pan,v.eye+tilt,v.van*fit-(index===3?.015:.055)*wide+.33*(1-fit)+.1*y,roll],
    uView:[width,height,focal,pan*.125+x*.094],
    uSun:v.light, uSky:v.sky, uWood:[v.width,v.relief,index],uTime:[time]
  };
}

// Project the live crown toward the sun. A shallow depth deficit warms
// transmitted light, while flowers under several branches fall into umber.
function scatterLight(flowers,[lx,ly,backlight]) {
  const side=320, map=new Float32Array(side*side);
  const idx=(x,y,z)=>Math.round(160+11*(x-lx*(z-9)))+
                      Math.round(160+11*(y-ly*(z-9)))*side;
  for(let i=0;i<flowers.length;i+=8){
    const k=idx(flowers[i],flowers[i+1],flowers[i+2]);
    map[k]=Math.max(map[k],flowers[i+2]);
  }
  for(let i=0;i<flowers.length;i+=8){
    const z=flowers[i+2], k=idx(flowers[i],flowers[i+1],z);
    let amount=0;
    for(let row=k-2*side;row<=k+2*side;row+=side){
      for(let j=row-2;j<=row+2;j++){
        amount+=Math.min(1,Math.max(0,(map[j]-z)*1.38));
      }
    }
    flowers[i+4]+=.177-amount*.0145*(.74+.72*backlight);
  }
}
