// S I M A  ·  36 s
// Paste in the Image pass. No channels or external data are needed.
// iResolution is the target size and iTime is measured in seconds.
// The interactive player adds a camera offset through uniform vec2 uLook.
//
// A periodic passage. One turn of the clock traverses five bays.
// The paired slabs, folds, eclipses and dust all live in camera-relative space.
const float PI=3.14159265359, TAU=6.28318530718;
const vec3 gold=vec3(1.,.552,.257);
const vec3 bone=vec3(1.,.852,.683);
const vec3 steel=vec3(.345,.552,.716);
float sat(float x){return clamp(x,0.,1.);}
float st(float a,float b,float x){return smoothstep(a,b,x);}
float sq(float x){return x*x;}
float pow4(float x){return sq(sq(x));}
float bell(float x){return exp(-x*x);}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
vec3 hash33(vec3 p){
 p=fract(p*vec3(.1031,.1030,.0973));
 p+=dot(p,p.yxz+33.33);
 return fract((p.xxy+p.yxx)*p.zyx);
}
float hash21(vec2 x){
 vec3 a=fract(x.xyx*vec3(.1031,.1030,.0973));
 a+=dot(a,a.yzx+33.33);
 return fract((a.x+a.y)*a.z);
}
float valueNoise(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+1.),f.x),f.y);
}
float fbm(vec2 p){
 mat2 m=mat2(1.723,1.273,-1.273,1.723);
 float v=.51*valueNoise(p);p=m*p+6.38;
 v+=.263*valueNoise(p);p=m*p-27.1;
 v+=.137*valueNoise(p);p=m*p+132.6;
 v+=.07*valueNoise(p);p=m*p-27.;
 return v+.02*valueNoise(p);
}
vec3 trap=vec3(0.);
float phase=0.,when=0.,road=0.,drift=0.,width=0.,twist=0.,spin=0.;
float lumen=0.,peak=0.,part=0.,iris=0.,after=0.,disrupt=0.;
vec2 mirror=vec2(0.);
mat2 roll1=mat2(1.),roll2=mat2(1.),axis=mat2(1.);
void prepare(){
 when=mod(iTime,36.);
 phase=when*TAU/36.;
 float t=when;
 // 16 units over five identical cells. The pi rotation returns the
 // reflected cross section to its original position and velocity.
 float open=st(2.,15.,t)*(1.-st(22.,34.,t));
 iris=st(7.,17.4,t)*(1.-st(22.,32.,t));
 peak=st(14.,21.8,t)*(1.-st(22.6,28.,t));
 part=st(16.1,21.7,t)*(1.-st(25.,31.,t));
 road=.238*t+7.432*st(10.,29.,t);
 drift=sin(phase);
 after=st(19.1,24.1,t)*(1.-st(26.1,34.,t));
 disrupt=st(19.37,24.52,t)*(1.-st(27.,34.,t));
 spin=.016+.081*sin(phase+.46)-.426*open-1.26*st(13.,25.,t)-1.88159265*st(22.,35.,t);
 twist=.096+.349*iris-.04*drift-.414*after;
 width=2.57+.142*cos(phase+.6)+.19*open+.38*peak-.12*after;
 float angle=mix(PI*.5,PI*.169,iris-.56*after);
 mirror=vec2(-sin(angle),cos(angle));
 roll1=rot(-.643+.35*sin(phase-.42)+.631*open-.44*peak+1.174*after);
 roll2=rot(.053+.283*iris+.122*cos(phase+.8)-.227*after);
 lumen=.15+.85*st(7.,21.,t)*(1.-st(23.,32.,t));
 axis=rot(.14+.18*drift);
}
// Seven local folds form the stone. The closest approach in the orbit
// controls the patina. Two intermediate planes mark the copper seams.
// @approx The final step is damped for the twist around the optical axis.
float cathedral(vec3 p){
 // The normal to this mirror turns through a sixth of a circle.
 // In the middle of the passage one bay becomes six.
 vec2 p2=abs(rot(spin+twist*p.z)*p.xy);
 p2-=2.*max(.0,dot(p2,mirror))*mirror;
 vec3 q=vec3(p2.x-width,mod(abs(p2.y)+3.,6.)-3.,mod(p.z-road+1.6,3.2)-1.6);
 q.y*=.59-.313*disrupt;
 float occ=4.,vein=1.,groove=1.;
 float amp=1.;
 for(int j=0;j<7;j++){
    q=abs(q);
    if(q.x<q.z)q.xz=q.zx;
    if(q.y<q.z)q.yz=q.zy;
    q.z=abs(q.z-.41);
    q=2.15*q-vec3(1.247+.204*after,1.23-.4*disrupt,.53-.144*disrupt);
    q.xz=roll1*q.xz;
    q.xy=roll2*q.xy;
    amp*=.465116279;
    if(j==2)groove=abs(q.z);
    if(j==3)vein=abs(q.x);
    occ=min(occ,dot(q,q));
 }
 trap=vec3(occ,vein,groove);
 return (length(q)-1.30)*amp;
}
vec3 normalAt(vec3 p,float e){
 const vec2 u=vec2(1.,-1.);
 vec3 n=u.xyy*cathedral(p+u.xyy*e)+u.yyx*cathedral(p+u.yyx*e)+
        u.yxy*cathedral(p+u.yxy*e)+u.xxx*cathedral(p+u.xxx*e);
 return normalize(n+vec3(.0000003));
}
// Worn iron in grazing light. Measurements at increasing scales protect
// the cavities while the ridges pick up the cold sky.
vec3 mineral(vec3 p,vec3 rd,vec3 mt,float eps){
 vec3 n=normalAt(p,.00033+eps*.83);
 float occ=.0;
 float sa=.0;
 vec3 light=vec3(.0,.48,p.z-2.98)-p;
 vec3 l=normalize(light);
 for(int j=0;j<5;j++){
   float d=(.0031+eps*.94)*exp2(float(j)*1.87);
   occ+=sat(cathedral(p+d*n)/d)*.20;
   sa+=sat(cathedral(p+(l+.16*n)*d*2.5)/d)*.20;
 }
 float ao=sat(occ*1.04);
 float al=sat(dot(n,normalize(vec3(-.71,.86,.341))));
 float eye=sat(dot(-rd,n));
 float rim=pow4(1.-eye);
 float silver=smoothstep(.13,.94,mt.x);
 vec3 mat=mix(steel*.83,bone*.94,silver);
 float spec=sat(dot(n,normalize(l-rd)));
 float sun=sat(dot(l,n));
 vec3 refl=reflect(rd,n);
 float sheen=bell((refl.y-.31)/.11)*st(.4,.97,-refl.x);
 vec3 col=mat*sq(ao)*(.0041+.029*al+.22*rim*sq(al));
 col+=steel*ao*(.14+rim)*(.23*sheen+.092*pow4(sat(refl.y)));
 vec3 warm=mix(bone,gold,.31+.54*peak);
 float cut=st(.087,.73,sa);
 col+=warm*(.081+.75*cut)*(.031+ao*ao)*(.09*sun+.086*rim+1.28*pow(sat(spec),27.)*(.163+rim));
 float soft=st(.0011,.0051,eps);
 float seam=exp(-mt.y*mix(51.,22.,soft))*(1.-.86*soft);
 float inlay=exp(-mt.z*mix(54.,18.,soft))*(1.-.81*soft);
 float gild=(.016+.129*sq(silver))*st(.001,.12,mt.x);
 vec3 fil=gold*seam+vec3(1.,.228,.043)*inlay;
 col+=fil*gild*mix(.06,1.,st(.2,.85,ao));
 float charge=bell((p.z+3.+3.*sin(phase*2.))/.8)*lumen;
 col+=fil*vec3(1.,.607,.181)*sq(1.-ao)*(.01+3.5*charge);
 float oxid=fbm(p.xy*2.7+p.z*.6);
 col*=.36+1.15*oxid;
 float sparkle=st(.18,.8,sa)*st(.31,.78,occ);
 col+=gold*.16*bell((mt.x-.341)*79.)*sparkle*(1.-soft);
 col*=.76+.24*st(.16,.8,sa);
 return col;
}
vec3 veil(vec3 rd){
 vec2 a=rd.xy;
 float d=length(a);
 float n=fbm(a*6.7+vec2(sin(phase),cos(phase))*.28);
 float dust=fbm(a*vec2(10.,5.4)+n*2.6+drift*.2);
 vec3 c=vec3(.003,.006,.011);
 c+=steel*(.10+.234*dust)*exp(-d*3.73);
 c+=mix(gold,bone,.78-.67*peak)*((.17+dust)*exp(-d*11.1)+.81*exp(-d*23.));
 c=mix(c,vec3(.744,.103,.031)*(.29+1.2*dust)*exp(-d*5.16),.71*after);
 return c;
}
// The two halves are analytic half-balls. Trace the tangent, the outer
// surface and the inner cut independently so the camera can pass between them.
vec3 eclipse(vec3 rgb,vec3 ro,vec3 rd,float dist,float pixel,float path,float slit,float force){
  if(path<-.98||rd.z>-.03)return rgb;
  vec3 orig=vec3(axis*ro.xy,path);
  vec3 ray=vec3(axis*rd.xy,rd.z);
  float radius=.866;
  float tPlane=-path/ray.z;
  float radius2=radius*radius;
  float f=max(.00025,pixel*max(.24,tPlane));
  vec3 centreRay=orig-dot(orig,ray)*ray;
  float tFront=-dot(orig,ray)-sqrt(max(.0,radius2-dot(centreRay,centreRay)));
  float side=sign(orig.x+ray.x*mix(tFront,tPlane,st(.0,.74,slit)));
  if(side==.0)side=1.;
  orig.x=orig.x*side-slit;
  ray.x*=side;
  float app=-dot(orig,ray);
  vec3 nearPt=orig+app*ray;
  float r=length(nearPt);
  vec3 edge=vec3(.0);
  float hit=app-sqrt(max(.0,radius2-r*r));
  vec3 shell=orig+ray*hit;

  float circle=r-radius;
  float facing=slit==.0?1.:st(-f,f,shell.x);
  float tangent=1.-st(-f*.83,f*.83,circle);
  float reach=mix(dist,max(35.,dist),st(15.2,18.98,dist));
  float nearMask=st(-.09,.09,reach-hit)*st(.0,.19,hit);
  float cover=facing*tangent*nearMask;
  vec3 capColor=rgb;
  float capAlpha=.0;
  vec3 warm=mix(vec3(1.,.536,.236),vec3(1.,.286,.086),peak*.86);
  vec3 halo=mix(warm,bone,.48);
  float live=st(9.,16.6,when)*(1.-st(21.,24.,when));
  float beam=force*live+.015;
  if(slit>.00001&&orig.x<0.&&ray.x>.0001){
    float t=-orig.x/ray.x;
    vec3 s=orig+t*ray;
    vec2 q=s.yz;
    float d=length(q);
    capAlpha=(1.-st(radius-f,radius+f,d))*st(-.003,.003,dist-t)*st(.0,.075,t);
    if(capAlpha>0.){
      float a=atan(q.x,q.y);
      float ruffles=fbm(q*14.5);
      float grooves=abs(fract(27.*d+.127*ruffles)-.5);
      float relief=abs(fract(a*TAU*4.5085+11.*d+ruffles*.13)-.5);
      float patina=st(.26,.69,ruffles);
      float carve=(.08+.79*patina)*(.19+.81*relief);
      capColor=warm*(.061*carve+.166*bell((d-.582)/.006)+.015*exp(-grooves*18.));
      capColor+=bone*.037*bell((d-.6)/.087)*patina;
      capColor+=warm*exp(-sq((d-radius)/.019))*.89;
      capColor+=warm*.61*exp(-d*8.6);
      capColor+=warm*pow(sat(.89*sin(65.*a)-grooves),4.)*.76*patina;
    }
  }
  float rimWidth=max(f*.91,.0019);
  float haloDist=abs(circle);
  float occult=st(-.068,.028,nearPt.x)*nearMask;
  float amount=0.;
  if(r>.0001) {
    vec2 norm=normalize(nearPt.xy+vec2(.00001));
    vec2 orbit=norm*vec2(side,1.);
    float fog=fbm(4.4*orbit+.5*vec2(drift,cos(phase)));
    float flame=fbm(orbit*16.4+2.*fog+vec2(sin(phase),cos(phase)));
    float eclipseLight=.5+.5*dot(orbit,vec2(cos(phase+.7),sin(phase+.7)));
    float limb=.43+1.26*eclipseLight;
    float uneven=.36+fog*flame*3.47;
    amount=uneven*limb;
    float spread=exp(-haloDist*9.)+.27*exp(-haloDist*2.9);
    edge+=halo*occult*amount*(.42*spread+.381*exp(-haloDist*23.));
    edge+=warm*occult*sq(uneven)*.17*exp(-haloDist*(22.-flame*16.));
    edge+=halo*occult*limb*(2.11*exp(-haloDist/rimWidth));
    edge+=warm*occult*limb*(.095*exp(-abs(circle-.044)/(.0027+f*.31)));
    edge+=halo*occult*bell((eclipseLight-.976)/.022)*(.18+.58*force*st(.0,1.,when))*exp(-abs(circle)*11.);
  }
  vec3 n=shell/radius;
  float grain=fbm(n.xy*17.2+n.z*9.6+sin(phase));
  float ns=pow4(1.-sat(dot(n,-ray)));
  float ridge=abs(fract(25.*n.x+.039*grain)-.5);
  float foil=.34+.66*st(.1,.7,grain);
  vec3 face=vec3(.0011,.00163,.0025)*(.29+foil);
  face+=steel*(.003+.026*ns)*foil*(.67+.33*n.y);
  face+=warm*min(1.,.43*ns)*(.17+.83*grain)*foil;
  face+=steel*exp(-ridge*12.)*(.036*ns+.009*foil);
  face+=warm*(.002+.023*ns)*bell((n.x-.29)/.024);
  face+=halo*(.057+.47*ns)*exp(-haloDist*51.)*occult*amount;
  vec3 outc=mix(rgb+edge,capColor,capAlpha);
  outc=mix(outc,face,cover);
  outc+=edge*(.033+.02*force)*(1.-.81*capAlpha);
  // A thin seam gradually opens, always confined to the great circle.
  float gate=abs(shell.x);
  float seam=(1.-st(.84,.94,abs(nearPt.y)))*nearMask;
  float bridge=exp(-gate/max(.0021,f*.91));
  outc+=warm*beam*seam*(bridge*1.56+.32*exp(-gate*47.)+.082*exp(-gate*9.));
  float split=exp(-abs(nearPt.y)*66.);
  outc+=warm*split*beam*.052*exp(-gate*4.)*nearMask;
  return outc;
}
// Sparse flakes, in perspective. Each layer travels by a full period
// and returns behind the far plane, so a loop needs no crossfade.
vec3 ash(vec3 ro,vec3 rd,float pixel,float closest){
 vec3 sum=vec3(.0);
 for(int j=0;j<10;j++){
   float h=float(j);
   float salt=h*17.341;
   float z=mod(1.60*h+.137-road,16.);
   float t=z/max(.04,-rd.z);
   if(t>=closest||t>10.||z<.13)continue;
   vec3 p=ro+rd*t;
   vec2 move=vec2(.15*sin(phase+h*1.23),.25*cos(phase*2.+salt));
   vec2 q=(p.xy-move)*1.24;
   vec2 cell=floor(q);
   vec3 key=hash33(vec3(cell+9.14,salt+.472));
   vec2 u=.15+key.xy*.70+.084*vec2(cos(phase*3.+key.x*38.),sin(phase*2.+key.z*17.3));
   vec2 delta=(fract(q)-u)/1.24;
   float d=dot(delta,delta);
   float size=.00085+.0025*pow4(key.z);
   float bokeh=.0015*max(.0,1.92-z);
   float blur=sq(t*pixel*.55)+sq(bokeh)+sq(size);
   float dz=1.-st(4.,9.,z);
   float power=(.07+1.42*pow4(key.z))*dz*st(.13,1.6,z)*st(.0,.12,closest-t);
   float halo=.05*exp(-d/(15.*blur));
   float air=exp(-d/(blur))+halo;
   sum+=mix(steel,gold,st(.12,.79,key.z))*power*air*sq(size)/blur;
 }
 return sum;
}

vec3 frame(vec3 ro,vec3 rd,float pixel){
 float dist=.025;
 float eps=.001;
 for(int i=0;i<112;i++){
   vec3 p=ro+rd*dist;
   float h=cathedral(p);
   eps=.00009+.59*pixel*dist;
   if(h<eps||dist>19.)break;
   dist+=h*(.817-.176*iris);
 }
 vec3 sky=veil(rd), c=sky;
 if(dist<19.){
   vec3 mt=trap;
   vec3 p=ro+rd*dist;
   c=mineral(p,rd,mt,eps);
   float air=fbm(rd.xy*4.51+p.xy*.253+vec2(drift,.42*cos(phase)));
   float mist=1.-exp(-(.0057+.0035*after)*dist*dist*(.57+.822*air));
   c=mix(c,sky,mist);
 }
 float origin=10.47-road;
 // The next eclipse is hidden by the near shell until the seam opens.
 if(when>16.1) c=eclipse(c,ro,rd,dist,pixel,origin+16.,.0,0.);
 c=eclipse(c,ro,rd,dist,pixel,origin,1.56*part,1.);
 float moonPlane=origin>0.?origin:origin+16.;
 float shade=length(ro.xy+rd.xy*moonPlane/max(.001,-rd.z));
 float closeLimit=mix(dist,min(dist,moonPlane),1.-st(.78,.87,shade));
 c+=ash(ro,rd,pixel,closeLimit);
 return c;
}
void mainImage(out vec4 o,in vec2 fc){
 prepare();
 vec2 xy=(fc-.5*iResolution.xy)/iResolution.y;
 float lens=(1.04+.08*drift+.07*iris-.16*after)*mix(.78,1.,st(.48,1.45,iResolution.x/iResolution.y));
 vec3 ro=vec3(0.);
 ro.xy=vec2(.257*sin(phase+.56),-.276*cos(phase*2.+.47))+after*vec2(.29,.35);
 float target=10.47-road;
 vec2 aim=-ro.xy/mix(max(2.,target),target+16.,st(19.,24.,when))*(.65-.51*part);
 aim+=vec2(.09*cos(phase+.9),.066*sin(phase-.49));
 vec3 fw=normalize(vec3(aim+after*vec2(-.14,-.12),-1.));
 vec3 rt=normalize(cross(fw,vec3(.0,1.,.0))),up=cross(rt,fw);
 vec3 rd=normalize(fw*lens+xy.x*rt+xy.y*up);
#ifdef SIMA_CAMERA
 rd.xz=rot(uLook.x)*rd.xz;
 rd.yz=rot(uLook.y)*rd.yz;
#endif
 vec3 col=frame(ro,rd,1./(iResolution.y*lens));
 col*=exp(-.77*dot(xy,xy));
 // A soft rolloff in the highlights keeps the halo from bleaching.
 col*=vec3(1.01,1.,.98);
 col+=vec3(.00049,.0007,.00092);

 col=max(col,vec3(.0));
 col=col/(.468+col);
 col=pow(col,vec3(.539));
 col=smoothstep(vec3(-.037),vec3(1.067),col)*.24+.76*col;
 col+=.011*(hash21(fc)-.5);
 o=vec4(col,1.);
}
