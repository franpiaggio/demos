import {germinate} from "./sap.js";
import {rebirth} from "./rebirth.js";
import {drift,scatter,lens} from './air.js';
import {lapacho} from './arbol.js';
import {uniforms,palette} from '../tree.js?v=4';
import {passes as original} from '../shaders.js?v=4';
import {ranges} from './ranges.js';
import {construct, valley, common} from './delta.js';
import {woodland} from './grove.js';
import {refine} from './close.js';
const rad=Math.PI/180, sin=Math.sin,cos=Math.cos,min=Math.min,max=Math.max;
const pink=palette(1);
// A single C1 path. First shoot straight up the trunk, then level
// off above the crown. The second act orbits the confluence as the new lapacho flowers.
// t, azimuth, elevation, distance, height, forward, sideways, focal length
const path=[
  [0,-94,78, .78,.28, 0,0,.642],
  [2.7,-59,76, .84,2.13, 0,0,.674],
  [4.8,-25,69,1.13,4.16,.06,.23,.673],
  [6.2,-8,63,1.46,5.87,.23,.71,.69],
  [7.55,3,46,1.45,8.03,.54,.8,.705],
  [8.85,7,16,1.2,10.15,1.40,.9,.74],
  [10.3,4,-3,.5,12.6,4.65,.14,.78],
  [11.65,1,-9,0,15.4,9.3,-.82,.794],
  [13.4,-4,-14,0,23,21,-3.3,.822],
  [15.2,-6,-23,0,41,44,-7.68,.82],
  [17.0,1,-33,0,83,78,-13.2,.811],
  [19.1,7,-49,0,184,136,-16.8,.792],
  [21.7,3,-76,0,383,245,-7.4,.765],
  [24,0,-90,0,505,319,0,.756],
  [25.8,-3,-90,2,493,324,1,.761],
  [27.6,-9,-87,17,403,327,3,.779],
  [29.3,-16,-78,46,232,327,3,.805],
  [30.8,-22,-59,52,95,327,3,.793],
  [32.2,-23,-31,42,30,327,3,.77],
  [33.65,-17,-13,31,10.8,327,3,.783],
  [35.,-6,-8,26,6.7,327,3,.793],
  [37.,13,-2.35,26.7,5.8,327,3,.802],
  [39.7,34,-.4,28.7,5.15,327,3,.803],
  [42.,47,-1.3,30.1,5.1,327,3,.812],
  [44.,51,-2.3,31.1,5.25,327,3,.823]
];
function at(t){
  let i=0;
  while(i<path.length-2&&path[i+1][0]<t)i++;
  const a=path[i],b=path[i+1],prev=path[max(0,i-1)],next=path[min(i+2,path.length-1)];
  const h=b[0]-a[0],s=max(0,min(1,(t-a[0])/h));
  return a.map((v,k)=>{
    const m=i===13?0:(b[k]-prev[k])/(b[0]-prev[0]);
    const n=i===12||i===path.length-2?0:(next[k]-v)/(next[0]-a[0]);
    return v+(b[k]-v)*(3-2*s)*s*s+h*s*(1-s)*((1-s)*m-s*n);
  });
}
export function frame(t,w,h){
  const u=uniforms(2,w,h,t,0,0,1,0,pink);
  const a=w/h, [_,az,el,r,z,y,x,f]=at(t), p=el*rad,theta=az*rad;
  const S=sin(theta),C=cos(theta),scale=max(.854,a*.72,min(1.34,Math.pow(a/.5625,.44)));
  const uRise=max(0,min(1,(t-29)/6)), ease=uRise*uRise*(3-2*uRise);
  const lens=f*(scale+ease*(min(1.28,scale)-scale));
  u.uEye=[x-S*r,y-C*r,z];
  u.uLook=[S*cos(p),C*cos(p),sin(p)];
  u.uUp=[-S*sin(p),-C*sin(p),cos(p)];
  u.uRight=[C,-S,0];
  u.uView=[w,h,lens,0];u.uCam=[u.uEye[0],-u.uEye[1],0,-theta];
  u.uRay=[-.49,.18,z];
  const sun=[-.185,1,.21];
  const dot=q=>q[0]*sun[0]+q[1]*sun[1]+q[2]*sun[2];
  const k=lens/max(.001,dot(u.uLook));
  u.uSun=[k*dot(u.uRight),k*dot(u.uUp),t<=24?.92:0];
  return u;
}
export function model(){
  const m=lapacho();
  construct(m);
  scatter(m);
  germinate(m);
  return m;
}

const [sky,flowers,branches,leaves,trunk,oldPost]=original;
const camera=`
uniform vec3 uEye,uLook,uUp,uRight;
vec3 camSpace(vec3 p){
  vec3 q=p-uEye;
  return vec3(dot(q,uRight),dot(q,uUp),dot(q,uLook));
}
vec3 treeSpace(vec3 p){return camSpace(p*vec3(1.,-1.,1.));}
vec2 project(vec3 p){
  vec3 q=treeSpace(p);
  return q.xy*uView.z/max(.12,q.z);
}
vec3 ray(vec2 uvCoord){
  return uLook+uRight*(uvCoord.x/uView.z)+uUp*(uvCoord.y/uView.z);
}
float noise(vec2 p);
float cloudBase(vec3 r){
  float v=noise(vec2(r.x*7.6,1.17));
  float d=noise(vec2(r.x*19.,3.4));
  return .008+.023*v+.014*d+.005*noise(vec2(r.x*82.,1.6));
}
float depthFor(float z){return 1.-.08/max(.08,z);}
vec4 positionOf(vec3 v){
  return vec4(2.*v.xy*uView.z*vec2(uView.y/uView.x,1.),v.z-.16,v.z);
}
`;
function optics(s){
  const i=s.indexOf('vec2 frame()'),j=s.indexOf('float hash(');
  return (s.slice(0,i)+camera+s.slice(j)).replace('z*.1-1.','2.*depthFor(z)-1.');
}
const frag=optics(sky.frag.split('void main()')[0]);
const vertex=optics(flowers.vert.split('out vec2 st;')[0]);
const surface={...sky,frag:frag+ranges+valley};
const treeShots={skip:t=>t>13.1};
const bloom={...flowers,...treeShots,vert:optics(flowers.vert).replace('float z=p.z-uRay.z;',`
    float z=treeSpace(p).z;
    if(z<.16){gl_Position=vec4(3.,3.,3.,1.);return;}`)
  .replace('float tilt=.72+.26*b.z+.066*q.y;','float tilt=.56+.41*b.z+.066*q.y;')
  .replace('float r=a.w*uView.z/z;','float r=a.w*uView.z/z*smoothstep(.16,.41,z);')
  .replace('params=vec4(b.x+.13*glow,b.y,r*uView.y,glow);','params=vec4(b.x+.26*glow+.078*step(.84,b.z),b.y,r*uView.y,glow);'),
  frag:flowers.frag.replace('color=vec4(c,min',`
    float large=smoothstep(7.,22.,params.z);
    c=mix(c,c*(.89+.096*cos(a*9.+4.*r)+.13*r),large);
    c+=vec3(1.,.52,.1)*large*(1.-smoothstep(.06,.21,r))*.43;
    c+=vec3(.21,.109,.015)*params.w;
    color=vec4(c,min`)};
const timber={...branches,...treeShots,vert:optics(branches.vert)
  .replace('vec2 depth=vec2(p0.z,p1.z)-uRay.z;',`vec2 depth=vec2(treeSpace(p0).z,treeSpace(p1).z);
    if(max(depth.x,depth.y)<.12){gl_Position=vec4(3.,3.,3.,1.);return;}
    if(depth.x<.12){
      x=project(mix(p0,p1,(.12-depth.x)/(depth.y-depth.x)));
      depth.x=.12;
    }
    if(depth.y<.12){
      y=project(mix(p1,p0,(.12-depth.y)/(depth.x-depth.y)));
      depth.y=.12;
    }
    line=vec4(x,y);`),
  frag:optics(branches.frag).replace('color=vec4(c,alpha);','color=vec4(c+vec3(.089,.043,.017)*exp(-6.*length(uv()-uSun.xy)),alpha);').replace('gl_FragDepth=(z-r*nz*z/uView.z)/20.;','gl_FragDepth=depthFor(z-r*nz*z/uView.z);')};
const green={...leaves,...treeShots,vert:optics(leaves.vert)
  .replace('gl_Position=clip(project(pos),pos.z-uRay.z);',`
    vec3 at=treeSpace(pos);
    gl_Position=positionOf(at);`)};
const base={...trunk,skip:t=>t>7.6,frag:optics(trunk.frag)
  .replace('vec2 dir=rot(-uCam.w)*(uv()-frame())/uView.z;',`
    vec3 rd=ray(uv());
    if(rd.z<=.005)discard;
    vec2 dir=rd.xy*vec2(1.,-1.)/rd.z;`)
  .replace('float light=(.30+.032','float light=(.385+.028')
  .replace('gl_FragDepth=z/20.;','gl_FragDepth=depthFor(z/rd.z);')};
export const passes=[surface,...woodland(vertex,frag,common),...refine(bloom,timber,green,base),drift(vertex,frag),...rebirth(vertex,frag),lens(oldPost,frag)];
