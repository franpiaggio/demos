// S I M A   I I I   ·   Vorágine   /   36 s
// Image pass. Uses iTime (seconds) and iResolution. No channels.
// The WebGL player can add a view offset via SIMA_CAMERA and uLook.
//
// A double logarithmic spiral, a smaller spiral on each turn,
// nine mirror folds inside each scale. A conformal deformation
// bends both arms around a second pole, then releases them.

const float PI=3.14159265359, TAU=6.28318530718;
const vec3 gold=vec3(1.,.552,.257);
const vec3 bone=vec3(1.,.852,.683);
const vec3 steel=vec3(.234,.479,.69);
float sat(float x){return clamp(x,0.,1.);}
float st(float a,float b,float x){return smoothstep(a,b,x);}
float sq(float x){return x*x;}
float pow4(float x){return sq(sq(x));}
float bell(float x){return exp(-x*x);}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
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
float phase,s,c,scaleF,wind,dive,torque,flame,chaos,angle,shift;
vec3 key;
vec3 lightTint;
float pulse(float t,float a,float b,float u,float v){return st(a,b,t)*(1.-st(u,v,t));}
mat3 fold;
vec3 offset;
void prepare(){
 phase=TAU*mod(iTime,36.)/36.;s=sin(phase);c=cos(phase);
 float t=36.*phase/TAU;
 dive=pulse(t,2.,11.,12.,19.)-.77*pulse(t,17.,25.,26.,32.);
 torque=pulse(t,7.,13.,14.8,17.8);
 flame=pulse(t,11.,16.,17.,25.)+.67*pulse(t,26.,30.,30.,34.);
 chaos=pulse(t,14.,21.,22.,28.);
 angle=.23+.64*dive+.18*s;
 shift=phase+.47*s+1.16*torque-1.49*chaos;
 lightTint=mix(steel,gold,.38+.56*flame);
 key=normalize(vec3(.39+.57*c,.53+.31*s,-.95));
 mat2 R1=rot(.58+.32*s);mat2 R2=rot(.31+.22*c);mat2 R3=rot(.31+.17*sin(2.*phase));
 scaleF=1.91-.123*s+.093*torque;
 mat3 M1=mat3(vec3(R1[0],0.),vec3(R1[1],0.),vec3(0,0,1));
 mat3 M2=mat3(vec3(1,0,0),vec3(0.,R2[0]),vec3(0.,R2[1]));
 mat3 M3=mat3(vec3(R3[0].x,0.,R3[0].y),vec3(0,1,0),vec3(R3[1].x,0.,R3[1].y));
 fold=scaleF*M3*M2*M1;
 offset=fold*vec3(.62,.36,.42);
 wind=.225+.04*c-.033*chaos;
}
vec4 trap;
vec3 warp=vec3(0.);
float warpCap=0., warp2=0.;
float tendon=0.,wire=100.;
mat2 roll=mat2(1.),tilt=mat2(1.);

// Approximate distance in world units. The reciprocal of the local
// magnification is den. Cap each step by the distance to the pole.
float surface(vec3 p){
 float pp=dot(p,p);
 float den=max(.000002,1.+2.*dot(warp,p)+pp*warp2);
 p=(p+warp*pp)/den;
 p.xz=roll*p.xz;
 p.yz=tilt*p.yz;
 tendon=0.;
 wire=100.;
 float r=length(p.xy)+1.e-5;
 float pz=p.z;
 if(abs(pz)>.467*r+.001)return min(warpCap*sqrt(den),den*.77*(abs(pz)-.46*r));
 float th=atan(p.y,p.x+1.e-7);
 float lg=log(r);
 vec3 q=vec3(lg-wind*(th+shift),th+shift+lg*(.045+.57*torque-.64*chaos),p.z/r);
 q.xy=mod(q.xy+vec2(wind*PI*.5,PI/19.),vec2(wind*PI,TAU/19.))-vec2(wind*PI*.5,PI/19.);
 q.z+=(.086+.074*torque)*cos(lg*4.41+2.*phase)+.057*cos(4.*th+phase);
 // A continuous pair of fine spun filaments runs through all cells.
 vec2 cables=q.xz;
 float spin=5.*th+4.63*lg+phase*4.;
 float widen=.152+.027*cos(th*4.+1.84*lg+phase)+.122*wind-.016*chaos;
 cables=rot(spin)*cables;

 cables.x=abs(cables.x);
 cables-=vec2(widen,.051);
 cables=rot(th*13.+7.7*lg+phase*8.)*cables;
 cables.x=abs(cables.x)-(.014+.02*torque);
 wire=length(cables)-.0024;
 float thread=r*.47*wire;
 // Round off the individual shells just inside the angular cell.
 float wall=length(q.xy*vec2(.78,1.27));
 float rim=max(abs(q.x)-wind*1.52,abs(q.y)-.160);
 q.yz=rot(.16+.41*s+.93*torque+cos(4.*th+phase)*.34)*q.yz;
 q.xy=rot(q.y*.87+2.*phase+lg*.57)*q.xy;
 float d2=length(q.xy)+1.e-6;
 float a2=atan(q.y,q.x+1.e-6);
 float l2=log(d2);
 float w2=.24+.062*s;
 // The second log-polar map resolves each shell into smaller turns.
 vec3 shape=vec3(l2+w2*a2,a2-.27*l2,q.z/d2);
 vec2 tab=vec2(w2*PI,TAU/16.);
 shape.xy=mod(shape.xy+.5*tab,tab)-.5*tab;
 float k=r*d2*.203;
 p=shape/.203;
 trap=vec4(100.);
 for(int i=0;i<9;i++){
   p=fold*abs(p)-offset;
   k/=scaleF;
   if(i==2)trap.xy=abs(p.xy);
   if(i>2)trap.z=min(trap.z,dot(p,p));
   trap.w=min(trap.w,abs(p.z));
   if(dot(p,p)>8.)break;
 }
 float de=(length(p)-.88)*k*.54;
 de=max(de,(d2-.201-.037*sin(4.*th+lg+phase))*r*.59);
 de=max(de,(wall-.216)*r*.46);
 de=max(de,rim*.49*r);
 if(thread<de)tendon=1.;
 de=min(de,thread);
 return min(warpCap*sqrt(den),den*max(de,(abs(pz)-.46*r)*.8));
}

vec3 normalAt(vec3 p,float e){
 vec2 b=vec2(1.,-1.);
 vec3 n=b.xyy*surface(p+b.xyy*e)+b.yxy*surface(p+b.yxy*e)+b.yyx*surface(p+b.yyx*e)+b.xxx*surface(p+b.xxx*e);
 return normalize(n+1.e-7);
}
vec3 fog(vec3 v){
 vec2 p=v.xy-v.z*vec2(-.11+.19*s,.15+.11*c);
 float d=length(p),a=fbm(p*3.2+.4*s),b=fbm(p*7.2+1.3*a-.3*c);
 vec3 ddir=v;
 ddir.xz=roll*ddir.xz;ddir.yz=tilt*ddir.yz;
 vec2 v2=ddir.xy/(abs(ddir.z)+.12)+.28*vec2(s,c);
 float u=log(.004+length(v2));
 float theta=atan(v2.y,v2.x+.00001);
 float wave=abs(fract(u*1.28+theta/PI+phase/PI+.16*b)-.5);
 float shadow=st(.0,.27,wave)*(.54+.46*fbm(v2*1.32+b));
 float wisp=fbm(2.31*v2+1.1*wave+1.37*a+2.5*b);
 vec3 color=mix(steel,vec3(1.,.15,.054),.09+.84*flame);
 vec3 haze=(.002+.015*b)*steel+color*(.78*b+a*.41)*exp(-5.9*d);
 haze+=bone*(1.4+flame)*exp(-11.2*d);
 return (.09+.85*shadow+1.17*sq(wisp))*haze;
}

vec3 scene(vec3 ro,vec3 rd,float pix){
 float t=.032,ep=.0005;
 vec3 bg=fog(rd);
 float glow=0.;
 bool hit=false;
 for(int j=0;j<156;j++){
   float h=surface(ro+t*rd);
   ep=.000078+pix*t*.32;
   if(t>7.)break;
   if(h<ep){hit=true;break;}
   t+=h*.96;
   glow+=.028*exp(-abs(wire)*82.);
 }
 if(!hit)return bg+gold*(.01+.23*flame)*glow;
 vec4 tr=trap;
 float vein=tendon;
 vec3 p=ro+rd*t;
 // Blend the normal at the pixel footprint with the larger contour.
 vec3 micro=normalAt(p,ep*1.3);
 vec3 macro=normalAt(p,.0006+.006*t);
 vec3 n=normalize(.48*micro+macro);
 float ao=0.,vis=0.;
 vec3 l=normalize(key);
 for(int j=0;j<5;j++){
   float k=(.0025+ep)*exp2(float(j)*1.65);
   ao+=sat(surface(p+n*k)/k)*.2;
   vis+=sat(surface(p+l*k*2.33)/(k*2.33))*.2;
 }
 float sun=sat(dot(l,n)), up=sat(dot(n,normalize(vec3(-.5,1.,.32))));
 float fres=pow4(1.-sat(dot(n,-rd)));
 float spec=pow(sat(dot(n,normalize(l-rd))),11.);
 vec3 ref=reflect(rd,n);
 float silver=.04+.88*st(.01,.42,tr.z);
 vec3 mat=mix(steel,bone,silver);
 float edge=exp(-tr.x*48.);
 float wear=fbm(p.xy*6.8+3.4*p.z);
 vec3 col=mat*(.004+.172*sq(up)+.196*fres)*sq(ao);
 col+=steel*(.054+.40*fres)*ao*bell((ref.y-.34)/.11);
 col+=mix(lightTint,bone,.54)*(.65*sun+2.63*spec+.48*fres)*vis*(.08+.92*ao);
 col*=.25+1.29*wear;
 col+=gold*edge*(.018+(.12+.58*flame)*sq(1.-ao));
 col+=vec3(1.,.247,.056)*bell(tr.y*77.)*(.009+.24*wear)*(.26+1.85*flame);
 col+=gold*.083*bell(tr.w*298.)*sq(silver)*ao;
 float energy=bell((log(length(p)+.01)*2.+.48+1.68*sin(phase*3.))*2.31);
 float plum=st(.018,.21,tr.z);
 float hatch=(.12+.88*plum)*(.26+.74*up);
 col+=gold*energy*.124*hatch*ao;
 col+=bone*ao*sun*.055;
 float grazing=pow(sat(dot(n,normalize(vec3(-.74,.61,.43)))),6.);
 col+=mix(steel,gold,.24+.65*flame)*(.17+1.46*energy)*grazing*(.05+vis);
 col+=gold*bell(tr.x*14.)*flame*.29*energy;
 col+=vec3(1.,.31,.09)*energy*(fres*.18+bell(tr.w*86.)*.31)*(.24+.86*flame);
 vec3 threadCol=(.005+.061*up+1.25*spec)*mix(steel,gold,.26)*wear;
 threadCol+=mix(vec3(.98,.218,.044),gold,.13+.52*energy)*(.017+.49*energy+.78*flame)*(.22+fres+.39*wear);
 col=mix(col,threadCol,vein);
 float depth=exp(-.109*t*t);
 col+=mix(steel,gold,flame)*(.008+.042*flame)*ao;
 return mix(bg,col,depth)+vec3(1.,.31,.076)*(.024+.83*flame)*glow;
}

void mainImage(out vec4 o,in vec2 fc){
 prepare();
 roll=rot(angle);
 tilt=rot(.48*cos(phase+.41)+.28*chaos);
 vec2 xy=(fc-.5*iResolution.xy)/iResolution.y;
 float time=phase*36./TAU;
 float split=pulse(time,.5,7.,12.4,16.)-.89*pulse(time,17.,22.,25.,34.);
 vec3 ro=vec3(.114*s,.114*c,1.+.24*c);
 warp=vec3(rot(.51+.8*sin(phase*2.4-.22))*vec2(1.88*split,.49*split),.06*split);
 warp2=dot(warp,warp);warpCap=.63/(sqrt(warp2)+.0001);
 // On narrow screens keep the axis of the whirl inside the frame.
 float wide=st(.5,1.5,iResolution.x/iResolution.y);
 vec2 aim=vec2(.18*cos(phase+.37),.117*sin(2.*phase-.4))+.15*vec2(-dive,chaos);
 aim.x*=mix(.41,1.,wide);
 vec3 fw=normalize(vec3(-ro.xy+aim,-1.));
 float lens=(1.15+.36*torque-.01*chaos)*mix(.67,1.,wide);
 vec3 rt=normalize(cross(fw,vec3(.0,1.,.0))),up=cross(rt,fw);
 vec3 rd=normalize(fw*lens+xy.x*rt+xy.y*up);
 #ifdef SIMA_CAMERA
 rd.xz=rot(uLook.x)*rd.xz;
 rd.yz=rot(uLook.y)*rd.yz;
 #endif
 vec3 col=scene(ro,rd,1./(iResolution.y*lens));
 col*=exp(-.72*dot(xy,xy));
 col+=vec3(.00035,.00042,.00057);
 col=pow(col/(.39+col),vec3(.575));
 col+=.011*(hash21(fc)-.5);
 o=vec4(col,1.);
}
