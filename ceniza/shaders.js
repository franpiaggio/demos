'use strict';

const cameraGLSL = `#version 300 es
precision highp float;
precision highp int;
uniform float clockTime;
uniform vec2 orbit,size;
#define t clockTime
#define S smoothstep
#define sat(x) clamp(x,0.,1.)
const float R=119., PI=3.141592654;
const vec3 core=vec3(32.,R,0.);
const vec3 copper=vec3(1.,.17,.018),sun=vec3(1.,.54,.18);
float sq(float x){return x*x;}
float bell(float v){return exp(-v*v);}
float hash(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
 vec2 i=floor(p),a=fract(p);a=a*a*(3.-2.*a);
 return mix(mix(hash(i),hash(i+vec2(1,0)),a.x),mix(hash(i+vec2(0,1)),hash(i+1.),a.x),a.y);
}
float fbm(vec2 p){
 float h=0.,a=.52;
 for(int j=0;j<6;j++){h+=a*noise(p);a*=.496;p=mat2(1.61,1.27,-1.27,1.61)*p+7.34;}
 return h;
}
vec3 wrap(vec3 p){
 return vec3(p.x,R-(R-p.y)*cos(p.z/R),(R-p.y)*sin(p.z/R));
}
vec3 spin(vec3 p,float a){float c=cos(a),s=sin(a);return vec3(p.x,c*p.y+s*p.z,c*p.z-s*p.y);}
vec3 eye,F,A,B,L;
const vec3 giant=vec3(6600.,6700.,900.);
const float radiusG=4930.;
const vec3 centerHub=vec3(0.,R,0.);
float sink(float u){return pow(S(34.45,36.89,u),2.5);}
float drain(float u){return S(33.22,36.89,u)*(.44+.56*sink(u));}
float focal,track,rise,blast,range,departure,nearp;
float depthAt(float d){return (1.0002-.0002*departure)*d-2.*nearp;}

void frame(float u){
 float sec=u;
 u=min(18.,u);
 rise=S(5.5,15.9,u);
 blast=S(13.8,15.5,u);
 track=u*10.+11.*S(2.,6.9,u)-57.*S(8.,20.,u);
 float bank=.18*sin(u*1.04+.74)*(1.-rise)+.48*sin(.66*u+1.7)*S(6.,10.,u)*(1.-S(13.4,19.,u))-.13-.16*S(12.8,18.,u);
 float pitch=-.136+.08*S(.0,2.,u)+.409*S(4.9,9.4,u)+.573*S(10.,15.1,u)+.21*orbit.y;
 float yaw=.112*cos(u*1.19)*(1.-rise)+1.3*S(10.6,16.97,u)+.32*orbit.x;
 float tall=S(.65,1.3,size.y/size.x);
 yaw+=.174*tall*S(11.8,14.,u)*(1.-S(15.,17.9,u));
 float x=-1.21*sin(u*1.19)-13.*rise;
 float h=2.76+.55*cos(u*1.36)+48.*rise+11.*S(11.,18.,u);
 eye=wrap(vec3(x,h,track));
 F=vec3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch));
 A=vec3(cos(yaw),0.,-sin(yaw));
 B=cross(F,A);
 A=cos(bank)*A+sin(bank)*B;
 B=cross(F,A);
 F=spin(F,track/R);A=spin(A,track/R);B=spin(B,track/R);
 L=normalize(core-eye);
 focal=mix(.81,.93,S(10.,18.,u))*min(size.y,size.x*1.1);
 departure=S(17.,21.,sec);
 if(sec>16.6){
   float fly=pow(S(16.6,23.25,sec),1.48);
   float arc=S(22.3,28.,sec);
   float pull=S(24.,36.9,sec);
   float outflow=S(27.,36.,sec);
   float orbitAngle=-.23+.55*S(18.,24.,sec)-.70*outflow+.23*S(34.,43.6,sec);
   vec3 outside=vec3(-14.-367.*fly-430.*arc-9900.*pull,
      -25.+288.*S(18.1,23.5,sec)-124.*arc-3100.*pull,
      52.-149.*S(18.3,23.5,sec)+93.*arc-5890.*outflow);
   float recoil=S(37.20,38.47,sec);
   outside+=vec3(-1520.,520.,-2170.)*S(34.,43.7,sec)+vec3(-1030.,-560.,-390.)*recoil;
   eye=mix(eye,centerHub+outside,S(16.6,18.,sec));
   vec3 dest=core-vec3(32.,0,0)*S(18.,23.,sec);
   vec3 ahead=normalize(dest-eye);
   vec3 planet=normalize(giant-eye);
   float tilt=S(22.4,32.,sec);
   ahead=normalize(mix(ahead,planet,mix(tilt*(.53+.28*tall)+.037*arc,1.,S(33.8,37.97,sec))));
   vec3 across=normalize(cross(vec3(0,0,-1),ahead));
   vec3 top=cross(ahead,across);
   across=across*cos(orbitAngle)+top*sin(orbitAngle);
   float turn=S(16.6,18.98,sec);
   F=normalize(mix(F,normalize(ahead+.27*orbit.x*across+.21*orbit.y*top),turn));
   A=normalize(mix(A,across,turn));
   B=normalize(cross(F,A));A=cross(B,F);
   focal*=1.+.14*S(20.,24.,sec)-.21*S(25.3,31.,sec)+.28*S(30.,36.,sec);
   focal*=1.+.17*S(34.,37.2,sec)-.33*S(37.19,38.62,sec)+.45*S(38.62,43.7,sec);
   L=normalize(core-eye);
 }
 range=max(240.,length(core-eye)*1.65);
 nearp=.044+S(18.3,23.,sec)*1.4+S(24.,32.,sec)*8.;

}
void camera(){frame(t);}
vec4 project(vec3 p){
 vec3 v=p-eye;
 float d=dot(v,F);
 return vec4(2.*focal*vec2(dot(v,A),dot(v,B))/size,depthAt(d),d);
}
vec3 mist(vec3 col,vec3 ray,float depth,float altitude){
 float hot=pow(max(0.,dot(ray,L)),6.);
 float air=1.-exp(-depth*mix(.024,.0051,rise));
 vec3 haze=mix(vec3(.104,.026,.024),vec3(.063,.04,.042),rise);
 haze+=sun*hot*(.097+.144*blast);
 haze+=copper*.043*bell(altitude*.15)*(.7+hot);
 return mix(col,haze,air*(1.-.97*S(17.,21.4,t)));
}
`;

const full = `#version 300 es
out vec2 uv;
void main(){
 uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
 gl_Position=vec4(uv*2.-1.,0.,1.);
}
`;

const field = cameraGLSL + `const vec3 axis=vec3(.09199,-.2324,.96828);
const vec3 keylight=vec3(.504,-.727,-.465);
vec3 fabric(vec3 rd){
 vec2 p=rd.yz/(.82+.18*abs(rd.x));
 float lane=dot(rd,vec3(.24,.65,.76));
 float d=fbm(p*4.2+.45);
 float clouds=fbm(p*7.2+vec2(d*1.83,d-.72));
 float veil=fbm(p*18.+clouds*2.12);
 float band=bell((lane+.2*d-.19)*3.);
 float high=pow(sat(clouds-.31),2.);
 vec3 col=vec3(.0012,.0017,.005)+vec3(.015,.009,.024)*d;
 col+=.54*mix(vec3(.166,.23,.38),vec3(.84,.176,.06),S(.29,.66,d))*high*(.21+band*2.7)*(.17+2.1*veil);
 col+=vec3(.51,.34,.31)*band*pow(sat(veil+.5*clouds-.53),3.);
 for(int j=0;j<4;j++){
    vec2 v=p*(34.+float(j)*99.);
    float h=hash(floor(v)+74.);
    vec2 k=fract(v)-.2-.6*fract(h*vec2(13.37,48.3));
    float w=max(.044,.27*float(j)*300./focal);
    float lum=bell(length(k)/w)*.005/(w*w)+.035*bell(length(k)*3.2);
    col+=mix(vec3(.43,.64,1.),vec3(1.,.63,.35),fract(h*183.))*lum*S(.95-.065*band,1.,h);
 }
 return col;
}
float n1(float f){
 float i=floor(f),h=fract(f);
 return mix(hash(vec2(i,17)),hash(vec2(i+1.,17)),h*h*(3.-2.*h));
}
float stripes(float r){
 float g=S(1.28,1.34,r)*(1.-S(2.64,2.75,r));
 g*=1.-.94*S(1.765,1.772,r)*(1.-S(1.807,1.816,r));
 g*=1.-.92*S(1.841,1.868,r)*(1.-S(1.961,1.994,r));
 g*=1.-.75*S(2.29,2.31,r)*(1.-S(2.315,2.33,r));
 g*=1.-.91*S(2.41,2.59,r);
 return g;
}
float sphereHit(vec3 ray,vec3 to,float rad){
 float d=dot(ray,to);
 vec3 q=to-d*ray;
 float k=rad*rad-dot(q,q);
 return k>=0.&&d>0.?d-sqrt(k):1.e7;
}
vec2 cyclone(vec2 p,vec2 offset,float radius,float spin){
 vec2 a=(p-offset)*vec2(1.,1.62);
 float ang=spin*exp(-dot(a,a)/sq(radius));
 float c=cos(ang),s=sin(ang);
 return offset+mat2(c,s,-s,c)*a*vec2(1.,.61728);
}
vec3 cloudBands(vec3 n){
 vec3 east=normalize(cross(axis,vec3(1,0,0)));
 vec3 front=cross(axis,east);
 vec2 p=vec2(atan(-dot(n,east),dot(n,front))+.015*(t-28.),dot(n,axis));
 p=cyclone(p,vec2(.50,-.03),.25,5.8);
 p=cyclone(p,vec2(1.06,.226),.154,-4.8);
 p=cyclone(p,vec2(.083,-.41),.177,5.14);
 p=cyclone(p,vec2(.733,-.28),.094,-5.83);
 p=cyclone(p,vec2(1.24,-.37),.142,-4.73);
 float rough=fbm(p*13.4);
 vec2 w=p+vec2(.078,.048)*(rough-.5);
 float haze=fbm(w*vec2(14.,42.)+rough*1.55);
 w.y+=.056*(haze-.5);
 float eddy=fbm(w*vec2(39.,135.)+haze);
 float y=w.y+.021*(eddy-.5);
 float m=.52*n1(12.4*y+5.3)+.38*n1(30.6*y)+.168*n1(147.*y)+.08*n1(y*465.);
 m+=.22*(rough-.5)+.33*(haze-.5)+.28*(eddy-.45);
 vec3 clay=mix(vec3(.059,.013,.022),vec3(.48,.122,.047),S(.16,.48,m));
 vec3 cloud=mix(clay,vec3(.94,.512,.258),S(.43,.72,m));
 cloud=mix(cloud,vec3(1.04,.862,.727),S(.66,.91,m));
 cloud=mix(cloud,vec3(.145,.192,.241)*(.47+1.39*m),S(.41,.82,abs(y))*S(.21,.72,.9-haze*.63));
 return cloud*(.53+.54*eddy+.31*haze);
}
float stone(vec3 n){
 vec2 p=vec2(n.x+.87*n.z,n.y-.34*n.z);
 return .5*fbm(8.*p)+.5*fbm(11.*n.yz+6.31);
}
vec3 lunar(vec3 eyeToMoon,vec3 d,float h,float r,vec3 light){
 vec3 n=normalize(d*h-eyeToMoon);
 vec2 p=vec2(n.x+.78*n.z,n.y-.21*n.z);
 float rock=stone(n);
 float cracks=fbm(16.*p+rock*5.);
 float tiny=fbm(137.*p+1.32*cracks);
 float vein=abs(.50-cracks+.19*(rock-.5)+.046*(tiny-.5));
 float rim=1.-max(0.,dot(n,-d));
 vec3 grain=vec3(tiny-.5,fbm(n.yz*81.)-.5,cracks-.5);
 float diffuse=max(.0,dot(normalize(n+grain*.46),light));
 float dark=S(.39,.71,rock-.12*(tiny-.5));
 vec3 terrain=mix(vec3(.117,.071,.051),vec3(.79,.59,.394),dark);
 float volcanic=S(.52,.68,rock);
 vec3 magma=copper*(.93*bell(vein*91.)+.52*bell(vein*31.)+.22*bell(vein*12.));
 vec3 col=terrain*(.1+.88*tiny+.31*cracks)*(.029+1.31*diffuse);
 col+=volcanic*magma;
 col+=vec3(.12,.19,.35)*pow(rim,5.)*sat(.18-dot(n,light));
 col+=sun*pow(rim,4.)*(.049+diffuse*1.74);
 return col;
}

vec3 remnant(vec3 col,vec3 d,vec3 to,float occ);
vec3 universe(vec3 o,vec3 d){
 vec3 to=giant-o;
 float impl=sink(t);
 float collapse=drain(t);
 float radius=radiusG*(1.-.96*impl);
 float ringScale=radiusG*(1.-.956*collapse);
 float ignite=S(33.,35.42,t);
 float hush=S(35.67,36.99,t);
 float fire=S(37.14,37.52,t);
 float bang=bell((t-37.47)*3.6);
 float shock=S(38.63,40.46,t);
 float hit=sphereHit(d,to,radius);
 vec3 normal=normalize(axis);
 vec3 light=normalize(keylight);
 float edge=length(cross(d,to))/radius-1.;
 vec3 col;
 vec3 satellite=vec3(-5250.,-2990.,-1360.)+vec3(140.,1550.,760.)*S(.65,1.3,size.y/size.x)-o;
 float moonHit=sphereHit(d,satellite,(819.-115.*S(.65,1.3,size.y/size.x)));
 bool foreground=moonHit<hit;
 if(foreground){
   hit=moonHit;
   col=lunar(satellite,d,moonHit,(819.-115.*S(.65,1.3,size.y/size.x)),normalize(mix(light,normalize(to-satellite),S(34.,35.8,t))));
   vec3 m=normalize(moonHit*d-satellite);
   float side=sat(dot(m,normalize(to-satellite)));
   float rim=1.-sat(dot(-d,m));
   col=col*(1.-.93*S(33.8,36.53,t))+sun*(.27*ignite+(2.6*bang+.71*fire)*(.29+shock))*side*(.044+pow(rim,2.));
   col+=copper*shock*(.044+stone(m))*pow(side,3.);
   if(t>39.5)col=mix(col,fabric(d)*.81,S(39.5,40.54,t));
 }else if(hit<1.e6){
   vec3 n=(hit*d-to)/radius;
   float diff=dot(n,light);
   float rim=1.-sat(-dot(n,d));
   vec3 clouds=cloudBands(n);
   float u=-dot(n,normal)/dot(light,normal);
   float shadow=(u>0.)?stripes(length(n+light*u)):0.;
   col=clouds*(.014+1.02*pow(sat(.071+diff),.88)*(1.-.83*shadow));
   col+=vec3(.061,.101,.189)*pow(rim,3.)*(.24+sat(diff+.23));
   col+=vec3(1.52,.75,.27)*pow(rim,6.)*S(-.31,.66,diff);
   if(t>33.){
     float stripe=abs(dot(n,normal));
     vec2 w=vec2(dot(n,vec3(.48,-.88,.08)),dot(n,axis));
     float f=fbm(w*8.+.56*clouds.r-t*.09);
     float front=1.26*S(33.81,35.96,t);
     float seam=stripe+.28*(f-.5)+.095*(clouds.r-.38);
     float heat=S(-.14,.19,front-seam)*ignite;
     float veins=bell((f-.47)*16.)+.29*bell((clouds.r-.51)*12.);
     col*=1.-.82*ignite;
     col+=heat*(copper*(.10+1.44*veins)*(.19+.58*clouds.r)+sun*pow(rim,3.)*.8);
     col+=ignite*vec3(1.,.35,.069)*3.1*bell((seam-front)*24.);
     col+=sun*ignite*(.09+veins)*bell(stripe*59.)*7.;
     col+=vec3(1.,.35,.1)*impl*(.57+veins*4.);
     col*=1.-.93*hush;
   }
 }else{
   col=fabric(d)*(1.-.91*hush+.72*fire);
   float shine=sat(.55+dot(normalize(d*dot(d,to)-to),light)*.81);
   col+=vec3(.095,.144,.26)*exp(-abs(edge)*27.)*(.24+.88*shine);
   col+=sun*shine*(1.2*exp(-abs(edge)*149.)+.127*exp(-abs(edge)*11.));
 }
 if(!foreground)col+=vec3(1.,.177,.026)*ignite*(.09+impl)*exp(-abs(edge)*5.)*(1.-hush);
 float proj=dot(to,normal);
 float plane=proj/dot(d,normal);
 if(plane>1.&&plane<hit){
   vec3 q=(plane*d-to)/ringScale;
   float r=length(q);
   if(r<2.8&&r>1.28){
     float mask=stripes(r);
     float shadow=dot(q,light)<0.?1.-S(.93,1.028,length(cross(q,light))):0.;
     float w=plane/(focal*radius*max(.028,abs(dot(d,normal))));
     float filaments=mix(n1(1251.*r),.5,S(.00037,.0019,w));
     float fine=mix(n1(213.*r),.52,S(.0016,.007,w));
     float g=.22*n1(16.*r)+.38*n1(41.*r)+.22*fine+.19*filaments;
     vec3 grains=mix(vec3(.032,.023,.031),vec3(.918,.698,.479),S(.26,.88,g));
     grains*=.22+.84*g;
     float fade=S(225.,750.,plane)*(1.-S(29000.,95000.,plane));
     float dens=(.64+g*.39)*mask*fade*(1.-S(.044,.47,w));
     float rush=t-33.22-abs(r-1.89)*2.23;
     float heat=S(-.29,.31,rush);
     grains*=1.-.94*ignite;
     grains+=heat*vec3(1.,.225,.032)*(.12+g*g*1.85)*(.41+2.*filaments);
     grains+=sun*bell(rush*5.)*4.;
     grains*=1.-.91*hush;
     col=mix(col,grains*(1.-.938*shadow),sat(dens));
     float theta=acos(clamp(dot(normalize(q),normalize(centerHub-giant)),-1.,1.));
     float wave=t-24.8-3.025*theta;
     float ringRadius=length(centerHub-giant)/ringScale;
     float beam=bell((r-ringRadius)*192.)+.14*bell((r-ringRadius)*55.);
     col+=sun*beam*ignite*(1.-hush)*(2.65+2.*bell((t-33.67)*4.));
     col+=sun*beam*(.21*S(-.08,.12,wave)+1.51*bell(wave*3.5))*S(19.,23.,t)*fade;
     col+=copper*.21*bell(wave*4.3)*mask*fade*bell((r-ringRadius)*4.);

   }
 }
 if(t>35.7)col=remnant(col,d,to,foreground?1.:0.);
 return col;
}
vec3 remnant(vec3 col,vec3 d,vec3 to,float occ){
 vec3 z=normalize(to),x=normalize(cross(axis,z)),y=cross(z,x);
 vec2 p=vec2(dot(d,x),dot(d,y))*length(to)/radiusG;
 float r=length(p);
 vec2 u=p/max(.0001,r);
 float age=t-37.21;
 float hole=S(39.58,41.63,t);
 float horizon=.35*hole+.24*S(40.95,42.6,t)+4.9*pow(S(41.84,43.28,t),3.6);
 float gap=r-horizon;
 float bend=1.-.93*sq(horizon/max(.001,r));
 float spin=.6*hole*exp(-2.9*abs(gap));
 p=mat2(cos(spin),sin(spin),-sin(spin),cos(spin))*p*max(.12,bend);
 u=p/max(.0001,length(p));
 float pulse=bell(age*5.);
 float live=S(-.11,.18,age);
 float a=max(.0,age);
 float power=S(35.7,36.9,t);
 float light=.015*power+live*(1.+12.*exp(-a*2.6))+pulse*8.;
 light*=1.-hole;
 float cover=1.-occ*(1.-S(2.45,3.28,a));
 vec3 plasma=vec3(0.);
 if(age>0.){
   float radius=.048+2.13*log(1.+.91*a);
   vec2 q=p/radius;
   float s=length(q);
   float fade=S(0.,.21,age);
   float front=1.+.106*sin(4.*u.x+1.6*u.y)+.082*sin(10.*u.x-9.*u.y);
   float heat=1.+1.55*exp(-a*1.3);
   float eta=1.-exp(-.55*a);
   
   vec2 k=q*vec2(1.13,.95);
   float direction=fbm(11.*u+eta*.7);
   float streaks=fbm(44.*u+direction*6.+1.1*s);
   float density=.19+sq(streaks)*1.62;
   if(s<1.68){
     vec2 warp=vec2(fbm(3.*k+u*1.62+.44*eta),fbm(4.3*k+7.1-.56*eta));
     vec2 v=k+.27*(warp-.5)+.044*(direction-.5)*u;
     float m=fbm(9.6*v+warp*2.+1.6*eta);
     float curl=fbm(19.*v+vec2(2.2*m,4.*m)-2.6*eta);
     float fil=fbm(65.*v+5.5*curl+2.14*m-.46*a);
     float smoke=.35*m+.51*curl+.14*fil;
     float ridge=s-front+.52*(m-.5)+.245*(curl-.5)+.15*(fil-.5);
     float fold=abs(ridge+.28*(smoke-.5));
     float wall=bell(ridge*4.7);
     float fire=bell(fold*41.)+.39*bell(fold*11.)+.17*bell(fold*140.);
     float inner=bell((ridge+.31+.11*direction)*6.);
     float threads=pow(sat(1.-abs(smoke-.49)*7.1),4.);
     float ion=S(.23,.68,u.x*.3-u.y*.27+warp.y*.8+.19*sin(4.*u.y+3.*u.x));
     vec3 gold=mix(vec3(.44,.012,.006),vec3(1.42,.32,.044),S(.31,.65,smoke));
     vec3 ice=mix(vec3(.012,.053,.18),vec3(.04,.84,1.24),S(.27,.67,smoke));
     vec3 c=mix(gold,ice,ion*.91);
     vec3 white=mix(vec3(2.3,.93,.32),vec3(.48,1.25,1.64),ion);
     float g=pow(max(.0,smoke*2.-.43),3.);
     float turbulence=.15+g*3.;
     plasma+=c*(wall*.86+inner*.39)*(turbulence+threads*.43)*density;
     plasma+=white*fire*(.058+.93*g)*density;
     plasma+=mix(vec3(.73,.036,.011),vec3(.096,.16,.58),warp.x)*inner*threads*.48*density;
     plasma+=vec3(.26,.035,.071)*pow(sat(1.-s*.89),.82)*turbulence;
     float debris=bell((ridge+.56+.24*curl)*7.)*(.052+.37*threads+.52*g);
     plasma+=mix(vec3(1.,.162,.024),vec3(.065,.41,1.05),warp.y)*debris;
     plasma*=fade*heat;
     col*=1.-.9*wall*fade*cover;
   }
   float cone=pow(abs(u.y),28.);
   float jets=bell((q.x+.05*sin(q.y*5.)*q.y)/(.024+.118*s));
   float j=fbm(vec2(165.*q.x,4.*q.y-.8*sign(q.y)*a)+u*6.);
   plasma+=vec3(.19,.61,1.)*jets*(.11+pow(j,3.)*3.25)*(1.-.94*hole)*exp(-1.71*s)*fade;
   vec2 w=vec2(p.x,p.y*3.48);
   float rad=length(w);
   float wave=rad-(.03+2.59*a);
   float n=fbm((w/max(rad,.01))*12.+a*.16);
   float halo=exp(-abs(wave)*3.46)+1.72*exp(-abs(wave)*31.);
   plasma+=vec3(1.,.447,.103)*halo*(.21+.91*n*n)*fade;
   float spill=.025+1.17*exp(-s*2.6);
   plasma+=mix(vec3(.83,.174,.064),vec3(.39,.54,1.),direction)*pow(streaks,4.)*spill*fade*(1.+3.5*cone);
   float line=exp(-abs(q.y)*27.)*(.05+.69*exp(-abs(q.x)*1.97));
   plasma+=vec3(1.,.36,.089)*line*fade;
   plasma+=vec3(1.,.64,.26)*exp(-a*3.4)*bell(s*.87)*5.;
 }
 vec3 flame=mix(vec3(1.,.55,.18),vec3(.56,.83,1.),S(.07,1.69,age));
 plasma+=flame*light*(.009/(.00046+r*r)+.12*exp(-4.*r));
 vec2 gl=vec2(dot(d,A)-dot(z,A),dot(d,B)-dot(z,B))*length(to)/radiusG;
 plasma+=flame*(.52*light+2.6*pulse)*(.52*exp(-abs(gl.y)*89.)+.06*exp(-abs(gl.y)*9.4))*exp(-abs(gl.x)*1.16);
 col+=plasma*cover*(1.-.68*hole);
 if(hole>0.){
   vec2 v=vec2(dot(d,x),dot(d,y))*length(to)/radiusG;
   vec2 dir=v/max(.0001,r);
   float w=1./max(.02,horizon);
   float delta=gap*w;
   float a1=fbm(dir*4.8+vec2(age*.51,delta*2.4));
   float a2=fbm(dir*12.7+vec2(age*1.2,a1*3.+delta*4.3));
   float corona=exp(-5.53*abs(delta));
   float beam=pow(sat(.51+.47*dir.x-.18*dir.y),3.);
   float f=delta+.023*(a1-.5)+.017*(a2-.5);
   float edge=exp(-abs(f)*108.)+.28*exp(-abs(f)*33.);
   float arcs=bell((f-.105-.084*(a2-.5))*36.);
   col=mix(col,vec3(.0002,.0002,.0005),1.-S(-.021,.005,delta));
   col+=hole*vec3(1.,.227,.026)*corona*(.21+5.*pow(a2,3.))*(.32+1.8*beam)*S(-.08,.016,delta);
   col+=hole*vec3(1.,.59,.218)*(.4+1.6*beam)*((2.+a1)*edge+.51*arcs);
   col+=hole*vec3(.21,.42,.94)*bell((f-.046)*72.)*(1.-beam);
 }
 col+=pulse*vec3(.52,.35,.17)*exp(-.76*r);
 return col;
}
in vec2 uv;
out vec4 color;
void main(){
 camera();
 vec2 p=(uv-.5)*size/focal;
 vec3 ray=normalize(F+A*p.x+B*p.y);
 vec2 v=eye.yz-vec2(R,0.);
 float a=dot(ray.yz,ray.yz);
 float b=dot(v,ray.yz);
 float det=b*b-a*(dot(v,v)-R*R);
 float d=det>=0.?(-b+sqrt(max(0.,det)))/max(.00001,a):-1.;
 vec3 pos=eye+ray*d;
 vec2 q=vec2(pos.x,atan(pos.z,R-pos.y)*R);
 float x=abs(pos.x);
 vec3 col;
 if(x<84.98&&d>0.&&t<33.58){
   vec2 k=q*.32;
   vec2 e=abs(fract(k)-.5);
   float light=1.-S(.002,.016+min(.06,d/focal),min(e.x,e.y));
   col=vec3(.017,.012,.013)+copper*light*(.1+hash(floor(k))*1.8);
   if(x<3.34){
     float f=fbm(q*vec2(.74,.28)-vec2(0.,t*1.78));
     float g=fbm(q*vec2(1.4,.4)+vec2(f*3.,-t*2.5));
     float vein=abs(pos.x+1.35*sin(q.y*.38)+2.8*(f-.5)+1.15*(g-.5));
     float flow=1./(.25+sq(vein*3.));
     col=vec3(.009,.006,.011);
     col+=copper*(.038+flow*.61)*(.16+.89*g);
     col+=sun*(.21+.98*flow)*bell((g-.46)*34.);
     col+=vec3(1.,.72,.28)*flow*flow*.22;
     col+=vec3(1.,.26,.015)*.18*bell((x-2.95)*14.);
   }
   col=mist(col,ray,d,0.);
 }else{
   vec2 k=ray.zy/(.4+.6*abs(ray.x));
   float n=fbm(k*4.2);
   float haze=fbm(k*7.+n);
   float sky=pow(max(dot(ray,L),0.),4.);
   col=vec3(.003,.002,.008)+vec3(.166,.032,.023)*sq(haze)*n+sun*.077*sky;
   for(int j=0;j<3;j++){
     vec2 cell=k*(62.+float(j)*92.);
     float seed=hash(floor(cell));
     float value=bell(length(fract(cell)-.5)*6.3);
     col+=mix(sun,vec3(.67,.76,.92),haze)*S(.957,1.,seed)*value*.66;
   }
   col+=vec3(.196,.103,.097)*sq(sat((fbm(k*9.+n*3.)-.32)*2.1))*bell((k.x+.45*k.y-.16)*2.3);
   if(t>16.6)col=mix(col,universe(eye,ray),S(16.6,19.8,t));
   d=1e6;
 }
 color=vec4(col,min(1.,d/range));
 gl_FragDepth=d>1e5?1.:.5+.5*depthAt(d)/d;
}
`;

const shape = cameraGLSL + `layout(location=2) in float vertex;
layout(location=0) in vec4 center;
layout(location=1) in vec4 dims;
out vec3 pos;
out vec2 st;
flat out vec2 extent;
flat out vec3 N;
flat out vec4 tag;
const vec3 axes[3]=vec3[3](vec3(1,0,0),vec3(0,1,0),vec3(0,0,1));
void main(){
 camera();
 int id=int(vertex),face=id/4,axis=face/2;
 int corner=id%4;
 vec3 normal=axes[axis]*(face%2==0?1.:-1.);
 vec3 U=axis==0?axes[2]:axes[0];
 vec3 V=axis==1?axes[2]:axes[1];
 vec2 k=vec2((corner==1||corner==3)?1.:-1.,(corner==2||corner==3)?1.:-1.);
 vec3 shift=(normal+k.x*U+k.y*V)*dims.xyz;
 vec3 base=wrap(center.xyz);
 pos=base+spin(shift,center.z/R);
 N=spin(normal,center.z/R);
 extent=vec2(dot(dims.xyz,U),dot(dims.xyz,V));
 st=k*extent;
 tag=vec4(center.w,dims.w,center.y+dims.y,center.z);
 if(dims.w>8.5){
   vec3 c=center.xyz+vec3(1.,-1.,-.13)*(t-23.)*(1.+2.*center.w);
   float depth=dot(F,c-eye);
   float scale=S(18.,20.,t)*S(69.,183.,depth)*(1.-S(5800.,10500.,depth));
   pos=c+dims.x*scale*(A*k.x+B*k.y);
   st=k;
   gl_Position=project(pos);
   if(face>0||scale<.001)gl_Position=vec4(2,0,0,1);
   return;
 }
 if(dims.w>5.5){
   float angle=center.x*.081;
   vec3 axis=normalize(vec3(.092,-.2324,.96828));
   vec3 u=normalize(centerHub-giant);
   vec3 v=normalize(cross(axis,u));
   vec3 lateral=cos(angle)*u+sin(angle)*v;
   vec3 direction=cos(angle)*v-sin(angle)*u;
   vec3 radius=normalize(cross(direction,axis));
   vec3 nr=radius*cos(center.y)+axis*sin(center.y);
   vec3 tangent=axis*cos(center.y)-radius*sin(center.y);
   float scale=.47+.27*fract(abs(center.x)*.347);
   vec3 origin=giant+length(centerHub-giant)*lateral;
   base=origin+nr*(119.-center.z)*scale;
   pos=base+scale*(direction*shift.x-nr*shift.y+tangent*shift.z);
   N=direction*normal.x-nr*normal.y+tangent*normal.z;
   tag.w=center.x;
 }
 if(t>33.22){
   float contraction=1.-.956*drain(t);
   pos=giant+(pos-giant)*contraction;
   base=giant+(base-giant)*contraction;
 }
 gl_Position=project(pos);
 if(dot(N,eye-base)<dot(abs(normal),dims.xyz)||(dims.w>3.5&&t<16.6)||(dims.w>5.5&&t<18.))gl_Position=vec4(2,0,0,1);
}
`;

const facade = cameraGLSL + `in vec3 pos;
in vec2 st;
flat in vec2 extent;
flat in vec3 N;
flat in vec4 tag;
out vec4 color;
void main(){
 camera();
 vec3 ray=normalize(pos-eye);
 float dist=length(pos-eye),alt=R-length(pos.yz-vec2(R,0.));
 vec3 light=normalize(core-pos);
 float id=tag.x,mat=tag.y;
 if(mat>8.5){
    vec2 pt=st;
    float twist=6.*id+t*(id-.5)*.29;
    float c=cos(twist),a=sin(twist);
    vec2 uv=mat2(c,a,-a,c)*pt;
    uv.x*=1.14+.38*id;
    float grain=fbm(uv*2.9+id*73.);
    float l=length(uv)+.43*(grain-.5);
    if(l>.84)discard;
    vec3 n=normalize(A*pt.x+B*pt.y-F*sqrt(max(.0,.706-l*l)));
    vec3 key=normalize(vec3(.19,-.79,-.56));
    float rim=pow(sat(l/.84),8.);
    float face=sat(dot(n,key)+.83*(grain-.5));
    vec3 rock=vec3(.014,.009,.016)+vec3(.49,.34,.22)*face*(.28+grain)*(.44+.7*id);
    rock+=sun*rim*(face+.014);
    color=vec4(rock,min(1.,dist/range));
    return;
 }
 vec2 q=st+extent;
 vec2 edge=extent-abs(st);
 float w=max(.001,dist/focal);
 float rim=1.-S(.006,.014+w,min(edge.x,edge.y));
 float incidence=max(0.,dot(N,light));
 float sky=max(0.,dot(N,normalize(vec3(0,R,0)-vec3(0.,pos.yz))));
 float shade=.16+.84*S(.0,22.,alt);
 vec2 grid=q*vec2(6.8,8.8);
 vec2 px=abs(fract(grid)-.5);
 vec2 cell=floor(grid);
 float r=hash(cell+floor(472.*id));
 float f=hash(floor(cell/vec2(5,6))+id*18.);
 float metal=.31+.6*hash(floor(grid*vec2(.48,.25))+vec2(57.3*id));
 float band=1.-S(.27,.38,px.y);
 float window=(1.-S(.25,.4,px.x))*band;
 float activeLight=S(.74,.77,r*.45+f*.55);
 float glaze=pow(1.-abs(dot(ray,N)),4.);
 vec3 col=mix(vec3(.005,.008,.018),vec3(.025,.018,.024),id);
 col+=(.012+.083*incidence*incidence+.051*sky)*vec3(.68,.55,.49)*(1.+blast);
 col*=metal*shade;
 col+=sun*pow(max(.0,dot(reflect(ray,N),light)),14.)*shade*(.33+1.23*metal);
 col+=vec3(.25,.125,.046)*(rim*.58+glaze*.53)*(.18+incidence)*shade;
 vec3 lamp=mix(vec3(1.,.132,.014),vec3(1.,.74,.39),f);
 float phase=abs(pos.x)*.012+abs(pos.z)*.003;
 float wake=S(14.36+phase,14.95+phase,t);
 float power=.24+.68*S(tag.w-11.,tag.w+2.,track+22.+rise*242.)+wake;
 float streak=1.-S(.022,.075,abs(fract(q.x*1.25)-.5));
 float floorRow=S(.72,.76,fract(q.y*.67));
 col+=vec3(.023,.03,.042)*shade*(.44+.73*streak)*(1.-floorRow)*(.3+incidence);
 if(mat<.5){
   col+=lamp*power*mix(activeLight*window,.034,S(.047,.35,w))*(.17+1.67*id)*(.48+.81*wake);
   col+=copper*power*(1.-S(.012,.037+w,abs(edge.x-.11)))*step(.73,id)*(.45+band);
 }else if(mat<1.5){
   col+=mix(copper,sun,id*id)*(.46+.88*band)*power*(.28+.44*wake);
 }else if(mat<2.5){
   col*=.42+.27*band;
   col+=lamp*.29*rim*(.21+.7*id);
 }else col+=copper*3.*S(.0,.17,.26-edge.y);
 col+=copper*.31*exp(min(4.,-.58*alt-.21*abs(pos.x)))*(.3+metal);
 vec2 unit=q/(extent*2.);
 if(sky>.96||mat==2.){
   vec2 panel=unit;
   float frameLine=.0;
   float varnish=.0;
   for(int j=0;j<4;j++){
     panel=fract(panel*2.);
     vec2 edgePanel=min(panel,1.-panel);
     float fade=1.-S(.083,.48,w*exp2(float(j))+.01);
     frameLine+=fade*(1.-S(.012,.044,min(edgePanel.x,edgePanel.y)));
     varnish+=fade*hash(floor(unit*exp2(float(j+1)))+id*82.3)*.17;
   }
   col*=clamp(.47+varnish-.32*frameLine,.08,1.48);
   col+=copper*.075*frameLine*step(.71,id);
 }
 vec2 tile=abs(fract(q*vec2(1.61,.72))-.5);
 float seam=S(.462,.493,max(tile.x,tile.y))*(1.-S(.016,.1,w));
 col*=1.-seam*.66;
 float wire=(1.-S(.015,.042+w,abs(edge.x-.048)))*(1.-S(.03,.23,w));
 col+=vec3(.25,.127,.054)*wire*(.36+.64*metal)*shade;
 vec2 strut=abs(fract(q*vec2(5.,.667))-.5);
 col*=1.-.42*S(.41,.49,strut.x)*step(.02,strut.y)*(1.-S(.009,.06,w));
 col+=vec3(.43,.19,.1)*pow(max(.0,dot(reflect(ray,N),light)),7.)*(.15+.85*streak)*metal;
 float fins=1.-S(.035,.08+w,abs(fract(q.x*.97)-.5));
 col*=1.-fins*.55*(1.-S(.03,.14,w));
 float antenna=min(edge.x,edge.y);
 col+=sun*sky*step(.79,id)*bell((antenna-.14)*16.)*.64;
 if(mat>3.5){
    vec2 tile=st*vec2(.43,.63);
    float m=hash(floor(tile)+id*16.);
    vec2 v=abs(fract(tile)-.5);
    float line=S(.43,.494,max(v.x,v.y));
    vec3 key=normalize(vec3(-.34,-.81,-.45));
    float keylight=max(.0,dot(N,key));
    float spec=pow(max(0.,dot(key,reflect(ray,N))),19.);
    col=vec3(.004,.006,.013)+vec3(.223,.132,.072)*keylight*(.14+.52*id+.27*m)+vec3(.036,.04,.06)*sky;
    col*=1.-.67*line;
    col+=sun*spec*.94+rim*vec3(.32,.21,.11)*(.28+keylight);
    col+=sun*.51*step(.86,r)*band;
    if(mat>4.5)col+=mix(copper,sun,id*id)*(.59+1.9*m)*(.72+.28*sin(t*2.9+tag.w*.044));
 }
 if(mat>5.5){
    float signal=t-24.8-.245*abs(tag.w);
    float on=S(-.12,.23,signal);
    col=vec3(.008,.006,.011)+vec3(.098,.074,.053)*(.44+id)*max(.0,dot(N,normalize(vec3(.48,-.71,-.5))));
    vec2 panel=q*vec2(.27,.73);
    float seed=hash(floor(panel)+id);
    float rib=bell((fract(q.x*.12)-.48)*6.);
    float gap=bell((fract(q.y*.072)-.5)*10.);
    float lit=seed*seed*seed;
    float rail=mat>7.5?.67+.51*lit:.019+.57*lit+.14*rib+.21*gap;
    vec3 amber=mix(copper,sun,seed);
    col+=amber*rail*(.19+.71*id)*(on+bell(signal*3.)*3.);
    col+=vec3(.12,.084,.05)*rim;
    col+=sun*.04*rib;
    col*=S(18.,21.,t);
 }
 color=vec4(mist(col,ray,dist,alt),min(dist/range,1.));
}
`;

const jet = cameraGLSL + `out vec3 glow;
vec3 route(float sec){
 float z=sec*10.+11.*S(2.,6.9,sec)-57.*S(8.,20.,sec)+7.5+82.*S(7.,14.,sec);
 float x=.93*sin(sec*1.65+.4);
 float h=1.78+.34*cos(sec*1.5)+57.*S(5.56,13.,sec);
 vec3 q=wrap(vec3(x,h,z));
 return mix(q,core,S(10.8,16.44,sec));
}
void main(){
 camera();
 float i=float(gl_VertexID);
 float a=hash(vec2(i,13)),b=hash(vec2(i,249)),c=hash(vec2(i,91)),d=hash(vec2(i,7));
 vec3 p;
 float w;
 if(t>37.21){
   float age=t-37.21;
   float phase=max(.0,age-.25*c-.34*b);
   float theta=6.2831853*a;
   float zz=2.*b-1.;
   vec3 dir=vec3(cos(theta)*sqrt(1.-zz*zz),sin(theta)*sqrt(1.-zz*zz),zz);
   float distance=radiusG*(.36+1.47*d)*log(1.+1.8*phase);
   vec3 place=giant+dir*distance;
   float depth=dot(place-eye,F);
   gl_Position=project(place);
   float amount= S(0.,.29,phase)*(1.-S(39.82,41.29,t))*S(1200.,6400.,depth);
   float dia=(8.+21.*c*c)*focal/max(100.,depth);
   gl_PointSize=clamp(2.4*dia,1.27,12.);
   float intensity=amount*pow(c,5.)*min(1.,sq(dia));
   glow=mix(vec3(.24,.58,1.),vec3(1.,.49,.15),step(.38,dir.y+.5))*(3.+5.*d)*intensity;
   return;
 }
 if(i>=24200.){
   float life=.53+1.31*S(6.,12.,t);
   float u=a*a;
   float age=life*u;
   float tube=mod(i,11.);
   float ang=tube*2.4+age*5.+t*2.67+sin(age*3.+t);
   float radius=(.052+.27*u+.13*cos(tube*4.)*u)*(1.+3.6*S(6.,12.,t));
   p=route(t-age);
   vec3 side=normalize(cross(normalize(route(t-age+.025)-p+vec3(.0001,0.,0.)),B));
   p+=radius*(side*cos(ang)+B*sin(ang));
   p+=(vec3(b,c,d)-.5)*(.063+u*u*(tube<3.?.92:.075))*(1.+1.7*rise);
   gl_Position=project(p);
   float dia=(.026+.053*sq(1.-a))*(1.+5.*rise)*focal/max(gl_Position.w,.1);
   gl_PointSize=clamp(dia,1.68,28.);
   glow=mix(vec3(1.,.012,.002),vec3(.89,.9,.94),tube*.087)*(.098+.205*d)*sq(1.-u)*min(1.,sq(dia/gl_PointSize))*S(1.6,4.3,gl_Position.w)*(1.-S(14.3,15.18,t-age));
   return;
 }
 if(i<18000.){
   float age=fract(a+t*(.14+.17*c));
   p=vec3((b-.5)*(5.3+age*3.),.07+age*age*(2.+9.*d),c*184.+age*6.);
   p.x+=sin(t*.9+d*72.+age)*age;
   w=.016+.022*d;
   glow=mix(sun,copper,b)*pow(1.-age,1.6)*1.85;
 }else{
   p=vec3((a-.5)*157.,28.+b*36.,c*466.+t*(d-.5)*3.);
   w=.055;
   glow=sun*.7;
 }
 gl_Position=project(wrap(p));
 float radius=w*focal/max(.1,gl_Position.w);
 gl_PointSize=clamp(radius,1.65,14.);
 glow*=min(1.,sq(radius/gl_PointSize))*S(.6,2.8,gl_Position.w)*(1.-S(34.,84.,gl_Position.w));
}
`;

const ember = `#version 300 es
precision highp float;
in vec3 glow;
out vec4 color;
void main(){
 vec2 v=gl_PointCoord-.5;
 color=vec4(glow*exp(-11.*dot(v,v)),0.);
}
`;

const blurSource = `#version 300 es
precision highp float;
in vec2 uv;
uniform sampler2D src;
out vec4 color;
void main(){
 vec2 d=1./vec2(textureSize(src,0));
 vec2 a=d*vec2(.765,.765),b=vec2(a.x,-a.y);
 color=texture(src,uv)*.20+.20*(texture(src,uv+a)+texture(src,uv-a)+texture(src,uv+b)+texture(src,uv-b));
}
`;

const post = cameraGLSL + `in vec2 uv;
uniform highp sampler2D t0,t1,t2,t3,t4,t5;
out vec4 color;
void main(){
 camera();
 vec2 p=uv-.5;
 vec3 ray=normalize(F+(A*p.x+B*p.y)*size.y/focal+A*p.x*(size.x-size.y)/focal);
 vec4 scene=texture(t0,uv);
 vec3 col=scene.rgb;
 if(scene.a<.57 && t<12.){
   vec3 loc=eye+range*scene.a*ray;
   frame(t-.009);
   vec4 pr=project(loc);
   vec2 velocity=pr.xy/max(.32,pr.w)*.5-p;
   velocity*=min(1.,.044/max(.001,length(velocity)))*(1.-S(7.8,12.,t));
   for(int i=1;i<7;i++){
     float u=float(i)/6.;
     col+=texture(t0,uv+velocity*u).rgb;
   }
   col/=7.;
   camera();
 }
 col=mix(col,texture(t1,uv).rgb,.123);

 vec3 bloom=texture(t1,uv).rgb*.09+texture(t2,uv).rgb*.15+texture(t3,uv).rgb*.19+texture(t4,uv).rgb*.23+texture(t5,uv).rgb*.33;
 float dist=length(eye-core);
 float cosL=dot(ray,L);
 float r=length(cross(ray,L))*dist;
 if(cosL>0.&&r<54.){
   float gap=r-15.;
   vec3 q=(eye-core)+ray*(cosL*dist);
   vec2 v=vec2(dot(q,A),dot(q,B));
   float n=fbm(v*.174+vec2(.21*t,.056*t));
   float f=fbm(normalize(v)*8.2+vec2(.033*r-.31*t,n*1.13));
   float e=gap+(.5-n)*.42;
   float open=S(dist-17.,dist-5.,scene.a*range)*(1.-S(2450.,4200.,dist));
   float pulse=bell((t-15.16)*1.55);
   float burn=.17+1.53*blast+1.4*pulse;
   float heat=exp(-abs(e)*.163)*(1.-S(38.,53.,r));
   col=mix(col,vec3(.0004,.0004,.0015)+vec3(.037,.004,.002)*pow(sat(r/15.),5.)*n,open*(1.-S(-.12,.05,e)));
   float arc=.74+.58*sin(atan(v.y,v.x)+2.4);
   col+=open*burn*(.36+arc)*sun*(.08+.68*n)*(.08+.87*f)*heat*S(-1.,.6,gap);
   col+=open*burn*(1.2+arc)*copper*exp(-abs(e)*.62)*(.2+2.*n);
   col+=open*burn*vec3(1.,.72,.33)*exp(-abs(e)*3.)*(.52+1.8*f);
   col+=open*burn*copper*heat*.009;
   col+=sun*open*.29*exp(-abs(e)*1.4)*pow(max(.0,cos(atan(v.y,v.x)-t*1.23)),34.);
   
   float rays=fbm(normalize(v)*21.+vec2(.35*t,-.67*t)+vec2(.17*gap,f));
   float threads=abs(sin(2.46*gap+f*27.+n*15.+rays*1.3-3.*t));
   col+=open*burn*S(-.5,2.5,gap)*heat*(copper*(.16+.84*rays)*sq(f+.18)*(.31+.79*bell(threads*5.)));
   float front=34.*(t-14.77)-gap;
   col+=open*(1.-S(30.,52.,r))*S(.01,.3,t-14.77)*sun*(.58*bell(front*.69)+.19*bell(front*.17))*S(-.3,2.,gap);
   bloom*=mix(1.,.12,open*(1.-S(-4.,0.,gap)));
 }
 col+=bloom*vec3(.4,.29,.24);
 vec3 glint=vec3(0.);
 for(int i=-4;i<=4;i++){
   float k=float(i)*.25;
   glint+=max(vec3(.0),texture(t3,uv+vec2(k*.21*size.y/size.x,0.)).rgb-.64)*(1.-abs(k)*.85);
 }
 col+=glint*.026;
 float flash=bell((t-14.85)*3.31);
 col+=flash*vec3(1.,.54,.23)*.29*pow(max(0.,cosL),8.);
 if(cosL>.54){
   vec2 spot=vec2(dot(L,A),dot(L,B))/dot(F,L);
   vec2 co=p*size/focal-spot-vec2(.17,.085);
   col+=vec3(1.,.51,.16)*(.37*flash+.067*blast*(1.-S(17.4,20.,t)))*bell(co.y*162.)*exp(-abs(co.x)*2.9);
 }
 
 col*=.946/(1.+1.84*dot(p,p));
 col=clamp((col*(2.51*col+.03))/(col*(2.43*col+.59)+.14),0.,1.);
 col=pow(col,vec3(.4545));
 col=mix(col,vec3(dot(col,vec3(.25,.67,.08))),.09);
 col=smoothstep(vec3(.016),vec3(1.115),col)*.44+.56*col;
 float grain=fract(52.982*fract(dot(gl_FragCoord.xy+floor(t*30.)*4.1,vec2(.06711056,.00583715))));
 color=vec4((col+vec3(.0,.005,.015)+.02*(grain-.5))*S(-.03,.32,t)*(1.-S(42.48,42.99,t)),1.);
}
`;

