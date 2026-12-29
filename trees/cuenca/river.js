// x,y and wetted half-width, in metres. Each run joins a parent channel
// at a shared point. Narrow rills branch again near the edge of the basin.
const paths=[
 [[-12,-112,23],[7,-43,17],[-17,3,12],[-5,28,10],[16,63,13],[15,85,10],[-18,121,12],[-24,141,10],[-11,169,9],[9,195,12],[8,224,13],[-8,264,12],[-9,295,11],[3,327,10],[-11,374,9],[-7,422,7],[14,458,5],[19,512,5],[12,546,3.4],[43,594,2.8],[39,677,1.5],[68,724,.3]],
 [[8,224,9],[-25,252,9],[-69,266,7],[-92,300,6.3],[-127,326,4.5],[-150,374,3.6],[-185,390,3],[-221,456,2.2],[-287,468,.6]],
 [[-69,266,5],[-102,271,4.6],[-145,258,3.4],[-194,276,2.4],[-218,262,2],[-288,286,.5]],
 [[-127,326,3.6],[-126,357,3.1],[-134,418,2.2],[-121,462,2],[-138,511,.7]],
 [[-92,300,3.5],[-86,349,3],[-98,396,3],[-91,425,2.3],[-95,482,1.6],[-68,525,1.25],[-72,586,.39]],
 [[3,327,7],[-22,339,6.9],[-55,369,6.2],[-61,423,4.9],[-47,471,3.1],[-53,540,2.3],[-32,579,1.9],[-36,630,.9],[-9,747,.1]],
 [[-55,369,3],[-39,404,2.8],[-45,435,2],[-47,471,1.8]],
 [[-7,422,3],[-14,466,2.65],[-5,502,2.35],[-9,559,1.73],[-23,584,1],[-12,641,.55]],
 [[19,512,2.75],[57,549,2.74],[76,621,1.35],[119,678,.42]],
 [[3,327,7.4],[32,353,6.8],[68,362,5.5],[107,405,4.4],[128,454,3.2],[157,479,2.7],[184,570,1.1],[235,599,.1]],
 [[32,353,4.2],[34,398,3.7],[60,457,3.4],[58,501,2.5],[92,540,2.2],[119,618,1.22],[147,643,.48]],
 [[60,457,2.5],[85,471,2.3],[101,496,1.75],[133,505,1.4],[175,545,.5]],
 [[68,362,4],[123,371,3.1],[181,406,2.8],[258,409,1.7],[331,453,.5]],
 [[8,224,7.6],[51,255,7],[64,289,5.4],[108,317,5.3],[153,315,3.8],[183,346,3.1],[227,334,1.75],[300,362,.45]],
 [[51,255,5.1],[87,259,4.3],[134,243,3.35],[196,264,2.66],[230,243,1.67],[311,235,.55]],
 [[9,195,5],[51,217,4.1],[96,193,2.8],[152,201,1.4],[173,177,.78]],
 [[-11,169,3.7],[-53,195,3.65],[-101,182,2.6],[-126,207,1.6],[-202,210,.62]],
 [[-18,121,4.6],[-6,149,3.85],[-11,169,2.31]],
 [[15,85,4.6],[18,97,4],[4,119,2.7],[-6,149,2.1]],
 [[-24,141,2.9],[-58,150,2.52],[-79,132,1.3],[-116,164,.5]],
 [[-61,423,3.5],[-87,450,1.94],[-95,482,1.25]],
 [[107,405,3.1],[143,414,2.36],[185,448,1.22],[206,444,.6]],
 [[108,317,2.25],[127,298,2.1],[172,296,1.2],[207,282,.5]],
 [[-150,374,2.7],[-168,417,2.31],[-156,447,1.4],[-176,494,.56]],
 [[14,458,3.1],[9,482,2.8],[19,512,2.4]],
 [[-9,295,2.3],[8,286,1.7],[28,278,.75],[39,292,.23]],
 [[-69,266,2.4],[-49,290,1.91],[-56,322,1.05],[-39,329,.3]],
 [[-134,418,1.45],[-111,449,1.1],[-110,504,.42]],
 [[153,315,2.45],[202,293,2.11],[258,292,1]],
 [[-11,374,2.3],[2,408,1.65],[-7,422,1.12]]
];
const {min,max,sin,cos,sqrt,floor,ceil}=Math;
const S=2048,F=2,ox=512,oy=100;
function spline(chain){
  const v=[];
  let length=0;
  for(let i=1;i<chain.length;i++){
    const a=chain[max(i-2,0)],b=chain[i-1],c=chain[i],d=chain[min(chain.length-1,i+1)];
    const N=ceil(Math.hypot(c[0]-b[0],c[1]-b[1])/1.82);
    for(let k=0;k<=N;k++){
      if(i>1&&!k)continue;
      const t=k/N,u=1-t;
      const p=b.map((x,m)=>x+(c[m]-x)*t*t*(3-2*t)+.5*t*u*((c[m]-a[m])*u-(d[m]-x)*t));
      if(v.length){
        const prev=v[v.length-1];
        length+=Math.hypot(p[0]-prev[0],p[1]-prev[1]);
      }
      v.push(p);
    }
  }
  let l=0;
  return v.map((p,i)=>{
    const b=v[min(i+1,v.length-1)],a=v[max(i-1,0)];
    const dx=b[0]-a[0],dy=b[1]-a[1],d=Math.hypot(dx,dy)+.0001;
    l+=d*.5;
    const w=min(1,min(i,v.length-1-i)*.13);
    const bend=(sin(l*.112+p[1]*.013)*2.12+cos(l*.224+p[0]*.072)*.82+sin(l*.37+p[0]*.136)*.44)*w;
    const r=p[2]*(1+.128*sin(l*.145)+.084*cos(p[0]*.107-l*.15)+.059*sin(.593*l));
    return [(p[0]+ox+bend*dy/d)*F,(p[1]+oy-bend*dx/d)*F,max(.13,r)*F];
  });
}

export function build(){
  let seed=7913;
  function rand(){seed=(Math.imul(1664525,seed)+1013904223)>>>0;return seed/4294967296}
  const D=new Float32Array(S*S).fill(25),A=new Uint8Array(S*S*4);
  const G=Float32Array.from({length:65536},rand);
  function noise(x,y){
    let i=floor(x),j=floor(y),u=x-i,v=y-j;
    const x0=i&255,x1=(i+1)&255,y0=(j&255)<<8,y1=((j+1)&255)<<8;
    u=u*u*(3-2*u);v=v*v*(3-2*v);
    return (G[x0+y0]*(1-u)+G[x1+y0]*u)*(1-v)+(G[x0+y1]*(1-u)+G[x1+y1]*u)*v;
  }
  for(const path of paths){
    const pts=spline(path);
    for(let i=1;i<pts.length;i++){
      const [x,y,r]=pts[i-1],[X,Y,R]=pts[i];
      const dx=X-x,dy=Y-y,dr=R-r,inv=1/(dx*dx+dy*dy+.0001),m=r+48;
      for(let py=max(0,floor(y-m));py<=min(S-1,y+m);py++)for(let px=max(0,floor(x-m));px<=min(S-1,x+m);px++){
        const a=px-x,b=py-y,t=max(0,min(1,(a*dx+b*dy)*inv));
        const l=a-t*dx,h=b-t*dy;
        const d=(sqrt(l*l+h*h)-r-t*dr)*.5;
        const q=py*S+px;
        if(d<D[q])D[q]=d;
      }
    }
  }
  // A backwater at the meeting of three streams.
  for(let j=780;j<930;j++)for(let i=940;i<1110;i++){
    const x=i/F-ox-3,y=j/F-oy-327;
    const r=Math.hypot(.99*x,.94*y);
    const margin=23.+5.8*(noise(i*.031,j*.031)-.5)+3.8*(noise(i*.076,j*.076)-.5);
    D[j*S+i]=min(D[j*S+i],r-margin);
  }
  for(let j=0;j<S;j++)for(let i=0;i<S;i++){
    const q=j*S+i;
    const d=D[q];
    const field=.44*noise(i*.0054,j*.0054)+.31*noise(j*.014,i*.014)+.16*noise(i*.035,j*.035)+.09*noise(i*.087,j*.087);
    D[q]=d<22?d+1.09*(noise(i*.105,j*.105)-.5)+.41*(rand()-.5):d;
    A[4*q]=max(0,min(255,Math.round(128+D[q]*6)));
    A[4*q+1]=field*255;
    A[4*q+2]=255;
    A[4*q+3]=255*noise(i*.004+31,j*.004);
  }
  const crowns=[];
  const add=(x,y,pass)=>{
    if(x<-505||x>505||y<-95||y>907)return;
    const ix=floor((x+ox)*F),iy=floor((y+oy)*F),k=iy*S+ix;
    const d=D[k],v=A[4*k+1]/255,flock=A[4*k+3]/255;
    if(d<.8 || x*x+y*y<24)return;
    const near=d<13+9*sin(17*v);
    let bloom=near&&rand()<.84 || noise(.021*x+31,.021*y)*.89+.22*rand()>.81;
    const grove=noise(x/13.5,y/13.5);
    if(y<68&&Math.abs(x)<55&&!near)bloom=rand()<.74;
    if(pass&&!near&&grove<.57)return;
    if(!near&&rand()>(.55*(v-.39)+.34*grove+.68*flock+.34)*1.11)return;
    if(!bloom&&(!near&&v<.305&&grove<.55))return;
    let r=(1.12+1.43*rand()+.77*v)*(pass?.61:1);
    r=min(r,d*.89+.34);
    const h=r*(1.52+.52*rand())+1.17*v;
    const spec=bloom?.58+rand()*.42:.025+.46*rand();
    const light=.65+.48*rand();
    crowns.push([x,y,h,r,spec,light,rand(),flock]);
    // Project each crown's penumbra along the same afternoon light vector.
    const xr=r*F*1.36,yr=r*F*2.14;
    const cx=ix+.45*xr,cy=iy-yr*.69;
    for(let row=max(0,floor(cy-yr));row<=min(S-1,cy+yr);row++){
      const Y=(row-cy)/yr;
      for(let col=max(0,floor(cx-xr));col<=min(S-1,cx+xr);col++){
        const X=(col-cx)/xr,l=1-X*X-Y*Y;
        if(l<=0)continue;
        const idx=(row*S+col)*4+2;
        A[idx]=max(28,A[idx]*(1.-.77*min(1,1.66*l)));
      }
    }
  };
  // Jittered strata keep the cover dense without a regular planting grid.
  for(let k=0;k<2;k++)for(let y=-89;y<906;y+=3.48)for(let x=-502;x<502;x+=3.48)
    add(x+rand()*3.45,y+rand()*3.45,k);
  crowns.sort((a,b)=>a[1]-b[1]);
  const grove=new Float32Array(8*crowns.length);
  for(let i=0;i<crowns.length;i++)grove.set(crowns[i],i*8);
  return {field:{w:S,h:S,pixels:A},grove};
}
