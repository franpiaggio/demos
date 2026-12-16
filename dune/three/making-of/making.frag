#version 300 es
precision highp float;
precision highp int;
// Dune. All scene intersections, animation, lighting and compositing in one pass.
// uTime in seconds, uResolution in physical pixels, uLook in [-1,1] (optional).
uniform float uTime;
uniform vec2 uResolution, uLook;
#define size uResolution
mat4 cam;
mat4 packets[15];
float clockTime;
#define t clockTime
#define S smoothstep
#define sat(a) clamp(a,0.,1.)
#define eye cam[3].xyz
#define R cam[0].xyz
#define U cam[1].xyz
#define F cam[2].xyz
#define frameScale min(size.y,size.x*mix(mix(.496,.79,S(9.05,14.,t)),mix(.456,.574,S(1.25,1.95,size.x/size.y)),S(30.45,33.35,t)*(1.-S(37.55,39.64,t))))
#define lens (cam[3].w*frameScale)
float sq(float x){return x*x;}
float bell(float x){return exp(-x*x);}
const vec3 gold=vec3(1.,.47,.13),ion=vec3(.25,.7,1.);
const vec3 light=normalize(vec3(.25,.22,.96142));
const float PI=3.14159265;
float hash(vec2 q){
 vec3 p=fract(q.xyx*vec3(.1031,.103,.0973));
 p+=dot(p,p.yzx+33.33);
 return fract((p.x+p.y)*p.z);
}
float noise(vec2 q){
 vec2 i=floor(q),f=fract(q);f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float fb(vec2 q){
 float a=.51,n=0.;
 for(int i=0;i<6;i++){n+=a*noise(q);q=mat2(1.68,1.174,-1.174,1.68)*q+93.12;a*=.49;}
 return n;
}
// Dune, from a UV gradient to the final frame. Each debug view uses the
// quantities computed by the actual intersections in this fragment shader.
float playhead;
const float opening=4.;
const float finishedHull=10.84;
const float runtime=opening+43.6;
float integralS(float x, float span){
 float y=sat(x/span);
 return max(0.,x-span)+span*y*y*y*(1.-.5*y);
}
float sequence(float s){
 float base=269./30.+s-.925*(s-integralS(s-5.9,4.2));
 return base-.475*(integralS(base-31.,1.)-integralS(base-37.6666667,1.));
}
float platesAt(float s){
 return S(0.,64.,530.*S(32.36,34.56,t)-clamp(s,0.,466.));
}
float surface=0.;
vec3 normalWS=vec3(0.);
vec3 parameter=vec3(0.);
vec3 shellLight=vec3(0.);

float shipID=0.,materialID=0.,layer=0.;
float planetEdge=2.;
vec3 planetData=vec3(0.);
float progressCity=1.;

float partIndex=0.;

float swell(float a,float b,float c,float d,float tm){
 return S(a,b,tm)*(1.-S(c,d,tm));
}
float ribbon(float d,float width){
 float v=abs(d)/width;
 return .99*bell(v)+.19*bell(v*.25)+.068*bell(v*.065);
}
vec3 uvSpectrum(vec3 n){
 // View-space normal map.
 return .5+.5*vec3(dot(n,R), dot(n,U),-dot(n,F));
}

vec3 castRay(vec2 uv){return normalize(F+((uv.x-.5)*R*size.x+(uv.y-.5)*U*size.y)/lens);}
vec3 haze(vec3 d){
 float v=pow(sat(dot(d,light)),12.);
 return vec3(.64,.224,.067)*(.79+1.09*v)+vec3(.16,.085,.058);
}
vec3 air(vec3 c,vec3 d,float z,vec3 p){
 if(t<6.4){
   vec3 mist=vec3(.01,.023,.047)+gold*.021;
   return mix(c,mist,1.-exp(-.0026*z));
 }
 if(t<25.2)return c;
 if(t<30.)return mix(c,vec3(.83,.30,.062),min(.74,(1.-exp(-.0027*z))*S(25.2,29.9,t)));
 vec3 sky=haze(d);
 return mix(c,sky*(.69+.31*S(-265.,-188.,p.y)),1.-exp(-.00246*z));
}
vec2 uv;
out vec4 color;
vec3 desert(vec3 d){
 float h=max(0.,d.y);
 float sep=length(d-light);
 vec3 c=mix(haze(d),vec3(.186,.119,.109),S(-.04,.53,h));
 vec2 q=d.xz/(.24+h)*1.68;
 float sky=fb(q+vec2(.01*t,0.));
 float a=fb(q*vec2(3.,13.)+sky*1.47+t*.005);
 c+=vec3(.36,.163,.054)*S(.21,.81,sky)*(.3+a)*S(0.,.23,d.y);
 float cloud=fb(vec2(d.x*7.,d.y*41.)+2.47*a+.041*t);
 c+=gold*(.012/(.004+sep*sep)+(4.1+4.*cloud)*(1.-S(.078,.0798,sep))*(.39+.66*S(.3,.63,cloud)));
 for(int j=0;j<3;j++){
   float k=float(j);
   float p=atan(d.x,d.z)+.005*t*(1.+k);
   float r=fb(vec2(p*4.,7.34*k+4.));
   float m=.025+.013*k+.25*pow(r,2.)+.084*bell((p+.43)*6.)+.18*bell((p-.68)*7.)-.052*k;
   float lit=fb(vec2(p*68.,h*36.)+r*5.);
   float mask=1.-S(m-.002,m+.002,d.y);
   c=mix(c,vec3(.89,.31,.077)*(.5-.14*k+.31*lit)+haze(d)*(.13-.04*k),mask);
 }
 return c;
}
vec3 stars(vec3 d){
 vec2 p=d.xy/(.61+.39*abs(d.z));
 float lane=dot(d,vec3(.41,.63,-.235));
 float h=fb(p*4.1+49.87);
 float f=fb(p*8.43+1.61*h);
 float n=fb(p*39.+2.45*f);
 float band=bell((lane+.122*(h-.5))*6.7);
 vec3 c=vec3(.001,.002,.006);
 vec3 pigment=mix(vec3(.045,.12,.28),vec3(.41,.123,.035),S(.32,.71,h));
 c+=pigment*(.047+band)*pow(sat(f-.18),2.33)*(.25+2.1*n);
 c+=vec3(.34,.32,.42)*band*pow(sat(.7*n+f-.615),3.);
 for(int j=0;j<4;j++){
   vec2 q=p*(37.+float(j)*106.);
   vec2 k=floor(q);
   float a=hash(k+57.);
   vec2 g=fract(q)-.5-.65*(vec2(a,hash(k))-.5);
   float w=max(.046,.54*(37.+float(j)*106.)/lens);
   float point=bell(length(g)/w)*.007/sq(w)+.03*bell(length(g)*4.);
   c+=mix(vec3(.61,.86,1.),vec3(1.,.68,.35),hash(k+1.))*point*S(.918-.19*band,1.,hash(k+32.17));
 }
 return c;
}
vec3 arrakis(vec3 d){
 float approach=S(17.,30.85,t);
 vec3 base=vec3(-8700.,-26500.,17800.)-eye;
 vec3 v=mix(base,vec3(-1450.,-23212.,-2012.),approach);
 float rad=23100.;
 // The final approach is a descent above a fixed latitude.
 float drop=S(21.6,24.35,t);
 float height=4240.*exp(-.447*(t-25.55));
 v=mix(v,vec3(0.,-rad-height,0.),drop);
 if(playhead<4.60){
   // Project the initial disc onto the sphere, then move into orbit.
   float travel=S(2.62,4.6,playhead);
   float radius=mix(.215,.255,S(1.15,2.68,playhead));
   float start=atan(size.y*radius,lens);
   float angle=mix(start,asin(rad/length(v)),travel);
   v=normalize(mix(F,normalize(v),travel))*(rad/sin(angle));
 }
 float hit=dot(v,d);
 float edge=length(cross(v,d))/rad-1.;
 planetEdge=edge;
 vec3 key=normalize(mix(vec3(-.87,.29,-.07),vec3(-.64,.32,-.51),approach));
 vec3 col=vec3(.002,.003,.005);
 if(edge<0.&&hit>0.){
    float z=hit-sqrt(max(0.,sq(rad)-dot(v,v)+hit*hit));
    vec3 n=normalize(d*z-v);
    normalWS=n;
    surface=1.;
    float rim=1.-sat(dot(-d,n));
    vec2 uv=(n.xz+.62*n.y)*vec2(6.,8.)+vec2(.05,.28)*approach;
    // Project the ray onto the moving suborbital track, in ground units.
    float bearing=1.38*exp(-.59*max(t-25.,0.))-.26;
    vec2 lateral=vec2(cos(bearing),sin(bearing));
    vec2 forward=vec2(lateral.y,-lateral.x);
    vec2 ground=vec2(dot(d.xz,lateral),-dot(d.xz,forward))*z;
    float advance=2.83*(height-2000.)-450.*(t-27.)+1.07*max(height-2250.,0.)*S(1950.,3350.,height);
    uv=mix(uv,vec2(.91,3.74)+(ground+vec2(0.,advance))/3990.,drop);
    float f=fb(uv*1.16);
    float g=fb(uv*8.+2.9*f);
    float m=fb(uv*41.+4.85*g);
    float r=fb(uv*vec2(2.,9.)+f*2.1+m);
    planetData=vec3(f,g,m);
    float shade=sat(.092+dot(n,key));
    float sea=S(.44,.58,.57*f+.25*m+.18*g);
    vec3 rock=mix(vec3(.36,.087,.022),vec3(.67,.372,.167),sea)*(.47+.79*g);
    float dunes=.57+.43*sin(231.*f+13.*g);
    rock*=.7+.62*m+.096*dunes;
    float dune=S(.48,.76,r)*.85;
    col=mix(rock,vec3(.95,.72,.47)*(.52+.75*m),dune)*(.046+1.23*shade);
    float grazing=1.-rim;
    vec3 trans=exp(-vec3(.053,.093,.192)/(.065+grazing));
    vec3 scatter=vec3(.99,.56,.29)*(.23+1.56*shade);
    col=mix(scatter,col,trans);
    col+=vec3(.71,.39,.153)*pow(rim,3.)*(.14+.95*shade);
    col+=vec3(1.33,1.05,.73)*pow(rim,7.)*(.12+1.55*shade);
 }else{
    vec3 distant=normalize(vec3(-.827,.145,.55));
    float sep=length(d-distant);
    col=stars(d)*.26+vec3(.003,.005,.009)+vec3(.188,.169,.158)*exp(-5.*sep);
    col+=vec3(1.,.76,.54)*(.0015/(.00063+sep*sep)+9.*(1.-S(.012,.014,sep)));
    if(hit>.0){
     float skyFade=S(0.,.125,hit/rad);
     col+=skyFade*vec3(.51,.254,.113)*exp(-abs(edge)*60.)*.69;
     col+=skyFade*vec3(1.4,1.,.67)*exp(-abs(edge)*462.)*.99;
    }
    vec3 moon=normalize(vec3(-.024,.148,1.));
    vec3 lateral=d-moon*dot(d,moon);
    float h=length(lateral)/.073;
    if(h<1.&&d.z>0.){
      vec3 n=lateral/.073-sqrt(1.-sq(h))*moon;
      col=vec3(.85,.64,.45)*(.021+pow(sat(dot(n,normalize(vec3(-.88,.48,.44)))),.7)*(.24+fb(n.xy*4.+n.z*3.)));
    }
 }
 return col;
}

// The camera path and the fleet are evaluated in the fragment stage.
const vec3 lane[14] = vec3[](
  vec3(0,0,0),
  vec3(-17,-20,-54),
  vec3(31,10,-78),
  vec3(-30,-17,-103),
  vec3(12,27,26),
  vec3(22,-18,60),
  vec3(-23,16,91),
  vec3(6,25,-41),
  vec3(-35,9,137),
  vec3(27,-5,-132),
  vec3(-10,-31,165),
  vec3(18,5,114),
  vec3(-17,24,198),
  vec3(26,-21,192)
);
const vec3 formation[14] = vec3[](
  vec3(0,0,0),
  vec3(-42,-7,30),
  vec3(40,-4,17),
  vec3(-98,21,158),
  vec3(103,41,136),
  vec3(78,34,249),
  vec3(-53,36,205),
  vec3(160,23,185),
  vec3(-132,19,97),
  vec3(58,48,303),
  vec3(-166,59,311),
  vec3(-79,4,90),
  vec3(131,60,334),
  vec3(184,15,53)
);
const vec4 orbitA[20] = vec4[](
  vec4(-55,5.55,522,10),
  vec4(-47,6.12,441,7.4),
  vec4(-39,6.5,366,4.4),
  vec4(-31,6.88,299,2.1),
  vec4(-23.4,7.35,232,0.9),
  vec4(-16.5,8.04,171,-0.45),
  vec4(-9.2,9.25,112,-2.1),
  vec4(-0.7,10.34,69,-2.6),
  vec4(10.1,10.12,46.4,-0.9),
  vec4(23.6,9.45,32.7,1.4),
  vec4(39.8,8.1,26.2,3),
  vec4(58.8,5.79,23.1,3.7),
  vec4(80.3,1.33,21.2,3.5),
  vec4(103.6,-6.5,19.9,2.7),
  vec4(128.3,-19.7,19.1,1.5),
  vec4(152.5,-33.6,21.4,-0.4),
  vec4(173.7,-37.7,26.1,-1.8),
  vec4(185.9,-38.4,29.7,-2.5),
  vec4(194.8,-36,32.1,-2.6),
  vec4(200,-33,35.1,-2.7)
);
const vec3 orbitB[20] = vec3[](
  vec3(-6.1,6.0,1.72),
  vec3(-6.0,5.1,1.7),
  vec3(-5.7,4.1,1.68),
  vec3(-5.1,2.9,1.63),
  vec3(-4.2,1.5,1.55),
  vec3(-2.78,0.2,1.45),
  vec3(-0.5,-1.1,1.33),
  vec3(2.5,-2.3,1.25),
  vec3(4.25,-3.4,1.21),
  vec3(4.6,-4.1,1.19),
  vec3(3.6,-4.0,1.19),
  vec3(3.13,-3.1,1.2),
  vec3(3.21,-1.9,1.19),
  vec3(3.98,0.1,1.17),
  vec3(5.1,2.6,1.16),
  vec3(4.9,5.4,1.15),
  vec3(3.8,6.3,1.14),
  vec3(3.8,6.0,1.13),
  vec3(4.1,5.4,1.12),
  vec3(4.3,3.6,1.1)
);
const vec4 pathA[18] = vec4[](
  vec4(6.4,788,-38,-893),
  vec4(10,508,-62,-891),
  vec4(13.4,210,-81,-924),
  vec4(15.4,90,-93,-897),
  vec4(17.6,34,-111,-853),
  vec4(19.7,27,-135,-873),
  vec4(22,9,-166,-913),
  vec4(24,10,-190,-926),
  vec4(26,46,-194,-940),
  vec4(28,80,-208,-974),
  vec4(30,101,-241,-1018),
  vec4(30,-6,34,-58),
  vec4(33,-9,13,-48),
  vec4(35,3,1,-44),
  vec4(37,13,-11,-37),
  vec4(39,17,-16,-24),
  vec4(41,15,-19,10),
  vec4(42,13,-19,23)
);
const vec4 pathB[18] = vec4[](
  vec4(-12,-65,-219,0.168),
  vec4(-18,-72,-379,0.12),
  vec4(-2,-73,-590,0.064),
  vec4(10,-77,-664,0.016),
  vec4(19,-91,-751,-0.031),
  vec4(34,-114,-814,-0.075),
  vec4(57,-147,-876,-0.061),
  vec4(77,-184,-940,0.001),
  vec4(85,-207,-999,0.093),
  vec4(89,-239,-1051,0.103),
  vec4(108,-266,-1118,0.062),
  vec4(7,-18,20,0.06),
  vec4(6,-4,22,0.012),
  vec4(3,0,21,-0.019),
  vec4(-7,2,31,-0.031),
  vec4(-13,6,54,-0.029),
  vec4(-15,6,102,-0.01),
  vec4(-16,4,126,0.0)
);
const float zoom[] = float[](1.69,1.73,1.66,1.51,1.28,1.19,1.2,1.17,1.15,1.13,1.1,1.1,1.14,1.1,1.04,0.98,0.99,1.02);

const float craftScale[] = float[](1.,.31,.34,.54,.25,.61,.49,.81,.35,.51,.58,.36,.64,.29);
bool isTransport(int i){return i%5==0||i%7==0||i%3==0;}
mat4 orient(vec3 p,float yaw,float pitch,float roll,float scale,float focus){
 float u=cos(yaw),v=sin(yaw),h=cos(pitch),w=sin(pitch),s=sin(roll),c=cos(roll);
 return mat4(vec4(vec3(c*u-s*w*v,s*h,-c*v-s*w*u)*scale,0.),
             vec4(vec3(-s*u-c*w*v,c*h,s*v-c*w*u)*scale,0.),
             vec4(vec3(h*v,w,h*u)*scale,0.),vec4(p,focus));
}
vec3 flight(int i,float time){
 if(t<30.){
   vec3 v=lane[i];
   float z=-469.-26.*(time-6.4)+v.z;
   float d=max(0.,-z-510.);
   float s=d*d/(d+130.);
   float sink=S(16.,28.,time);
   float drift=s*(1.-.76*sink);
   return vec3(v.x*(1.+.009*drift)+s*.18,v.y*(1.+.006*drift)-s*.57-14.*sink,z);
 }
 float u=(time-30.)*.835;
 vec3 p=formation[i];
 float z=-485.+43.*u+p.z*(1.-.81*S(0.,10.4,u));
 if(!isTransport(i)){
   z+=9.*u;
   p.xy+=vec2(sin(float(i)+u*.46)*14.,sin(u*.69+float(i)*4.1)*5.);
 }
 if(p.x<0.&&i!=1){
   float dodge=S(30.,33.,time)*(1.-S(36.,39.,time));
   p.xy+=dodge*(i==10?vec2(-103,35):vec2(85,13));
 }
 return vec3(-895.+p.x+19.*sin(u*.37)+2.2*u,-229.+32.*(1.-S(0.,5.,u))+6.*sin(u*.56+.4)+p.y,z);
}
void animate(){
 vec3 lead=flight(0,t);
 int lo=t<30.?0:11,hi=t<30.?10:17;
 int k=lo;
 for(int j=1;j<10;j++){
   if(lo+j<hi&&t>pathA[lo+j].x)k=lo+j;
 }
 int a=max(lo,k-1),d=min(hi,k+2);
 float span=pathA[k+1].x-pathA[k].x;
 float s=sat((t-pathA[k].x)/span);
 float left=s*sq(1.-s)*span/(pathA[k+1].x-pathA[a].x);
 float right=s*s*(1.-s)*span/(pathA[d].x-pathA[k].x);
 float f=S(0.,1.,s);
 vec4 w=vec4(-left,1.-f+right,f+left,-right);
 vec3 from=(mat4(pathA[a],pathA[k],pathA[k+1],pathA[d])*w).yzw;
 vec4 target=mat4(pathB[a],pathB[k],pathB[k+1],pathB[d])*w;
 float focus=dot(w,vec4(zoom[a],zoom[k],zoom[k+1],zoom[d]));
 vec3 at=target.xyz;
 if(t<30.){
   float scale=mix(1.,.415,S(15.6,22.4,t));
   from=mix(lead,from,scale);
   at=mix(lead,mix(at,lead+vec3(2,3,-3),S(14.7,21.6,t)),scale);
 }else{
   float breach=S(30.65,33.45,t)*(1.-S(36.9,39.74,t));
   from+=lead;
   at+=lead+breach*vec3(-34,10,0);
   target.w+=.046*breach;
   focus-=.205*breach;
 }
 vec3 dir=at-from;
 float yaw=atan(dir.x,dir.z)+uLook.x*.28;
 float pitch=atan(dir.y,length(dir.xz))+uLook.y*.23;
 if(t>12.&&t<28.){
   int n=clamp(int(floor(t))-12,0,16);
   float u=fract(t),v=1.-u;
   vec4 m=vec4(v*v*v,4.-6.*u*u+3.*u*u*u,4.-6.*v*v+3.*v*v*v,u*u*u)/6.;
   vec4 orb=vec4(0.);
   vec3 angle=vec3(0.);
   for(int j=0;j<4;j++){
     vec4 track=orbitA[n+j];
     track.z=log(track.z);
     orb+=track*m[j];
     angle+=orbitB[n+j]*m[j];
   }
   float weight=S(12.,14.5,t)*(1.-S(26.,28.,t));
   vec2 r=radians(orb.xy);
   from=mix(from,lead-exp(orb.z)*vec3(sin(r.x)*cos(r.y),sin(r.y),cos(r.x)*cos(r.y)),weight);
   float delta=r.x+radians(orb.w)-yaw;
   yaw+=weight*(atan(sin(delta),cos(delta))+.28*uLook.x);
   pitch=mix(pitch,r.y+radians(angle.x)+.23*uLook.y,weight);
   target.w=mix(target.w,radians(angle.y),weight);
   focus=mix(focus,angle.z,weight);
 }
 cam=orient(from,yaw,pitch,target.w,1.,focus);
 packets[0]=cam;
 for(int i=0;i<14;i++){
   vec3 pos=flight(i,t),delta=flight(i,t+.02)-pos;
   bool heavy=isTransport(i);
   float bank=(heavy?.016:.124)*sin(t*(heavy?.74:1.21)+float(i)*31.21);
   if(t>=30.)bank+=(heavy?.013:.15)*sin((t-30.)*.4+float(i));
   else pos=mix(lead,pos,mix(1.,.415,S(17.5,23.9,t)));
   float sc=craftScale[i]*(t<30.?.415:heavy?1.:1.65);
   packets[i+1]=orient(pos,atan(delta.x,delta.z),atan(delta.y,length(delta.xz))*(heavy?.35:1.),bank,sc,1.);
 }
}

vec3 carrier(vec3 ray,float dist,vec3 world,vec3 curveNormal,vec2 local){
 vec3 shadow=vec3(.00038,.00054,.0008);
 if(local.x<.0001)return shadow;
 vec3 n=normalize(curveNormal);
 vec3 p=world;
 vec3 sun=normalize(vec3(-.32,.78,-.22));
 float theta=atan(p.y/.84,p.x/1.09);
 float z=p.z;
 float edge=1.-sat(dot(n,-ray));
 float lip=1.-S(-537.,-490.,z);
 vec2 q=vec2(z,p.y+.3*p.x);
 vec2 uv=mix(q,p.xy,lip);
 float dust=fb(uv*.075);
 float rough=fb(uv*.72+.7*dust);
 float weather=fb(vec2(.017*z+.003*p.x,p.y*.065-p.x*.03)+dust*.35);
 float plates=fb(q*vec2(.036,.49)+dust*.24);
 float etch=.5+.5*cos(802.*theta+.38*dust);
 float scars=S(.41,.65,.55*rough+.45*plates);
 float patina=.18+.275*weather+.185*dust+.18*rough;
 vec3 metal=mix(vec3(.031,.035,.04),vec3(.245,.226,.192),S(.13,.87,patina));
 metal*=.74+.28*rough+.19*scars+.042*etch;
 // Low-relief strakes follow the curvature at grazing angles.
 float band=fb(vec2(theta*34.,z*.0045)+.061*dust);
 float bevel=bell((z+502.-6.*sin(theta)-4.*cos(2.*theta))*.55);
 metal*=(.91+.17*band)*(1.-.15*bevel);
 float wrap=dot(n,sun)+.115*(rough-.5)+.038*(dust-.5);
 float key=sat(wrap+.065);
 vec3 sky=vec3(.061,.067,.088)+vec3(.123,.078,.039)*sat(-n.y);
 vec3 c=metal*(sky+vec3(1.,.88,.77)*key*1.55);
 c+=vec3(.23,.21,.18)*pow(sat(dot(reflect(ray,n),sun)),18.)*(.19+.35*rough);
 c+=vec3(1.,.82,.66)*pow(edge,4.)*(.008+.26*key)*(.32+dust);
 c+=vec3(.007,.009,.013)*S(360.,1210.,dist);
 // Recessed galleries cut into the flanks; stagger the runs along the keel.
 float strip=theta*11.459156;
 float row=floor(strip+.5);
 float d=abs(fract(strip+.5)-.5);
 float u=(z+row*27.)/89.;
 float run=hash(vec2(floor(u),row));
 float lateral=S(-519.,-452.,z)*(1.-S(490.,585.,z));
 float activeRun=S(.42,.65,run)*lateral*S(.02,.15,fract(u))*(1.-S(.81,.94,fract(u)));
 float slot=1.-S(.016,.068,d);
 float glint=bell((d-.059)*83.);
 c*=1.-activeRun*slot*.62;
 c+=vec3(.083,.055,.033)*glint*activeRun*(.11+key);
 float lights=hash(vec2(row,floor(z*1.34)));
 c+=vec3(.65,.34,.115)*slot*activeRun*step(.83,lights)*.21;
 return mix(shadow,c*(1.-.18*lip),local.x);
}

// Hollow carrier. The profile is measured along the central spine, then
// slightly sheared and rolled. Its inside receives almost no sunlight.
vec2 hullProfile(vec3 p){
 float bow=1.-S(-519.,-285.,p.z), aft=S(230.,590.,p.z);
 float slope=.075+.038*bow;
 vec2 q=mat2(cos(slope),-sin(slope),sin(slope),cos(slope))*p.xy;
 float z=p.z-bow*(.125*q.y-.043*q.x);
 q.y-=1.9*bow-1.95*aft;
 q/=vec2(1.071-.038*bow*clamp(q.y*.013,-1.,1.),.852-.012*bow);
 float r=length(q);
 vec2 cs=q/max(1.,r);
 float s2=2.*cs.x*cs.y;
 float s3=cs.y*(3.-4.*cs.y*cs.y);
 float c3=cs.x*(4.*cs.x*cs.x-3.);
 r/=1.+.030*s2*s2-.018*(.97*s3+.247*c3)+.009*s2;
 z-=bow*1.15*s3;
 float radius=108.-10.*(1.-S(-530.,-130.,z))-16.*S(85.,580.,z);
 float outside=r-radius;
 if(z< -498.){
   vec2 a=vec2(max(0.,r-80.),(-z-498.)*.36);
   outside=max(outside,length(a)-18.15);
 }
 if(z>523.){
   vec2 a=vec2(max(0.,r-62.),(z-523.)*.373);
   outside=max(outside,length(a)-30.1);
 }
 float inside=64.5-r;
 if(z< -531.){
   vec2 a=vec2(max(0.,79.6-r),(-z-531.)*.864);
   inside=length(a)-15.1;
 }
 float closed=max(-inside,z+482.);
 if(playhead<7.15){
   float cap=mix(-533.,619.,S(4.26,6.04,playhead));
   float growing=mix(-2.,118.,S(3.72,4.66,playhead));
   outside=max(outside,r-growing);
   outside=max(outside,z-cap);
   closed=max(closed,r-mix(-5.,104.,S(5.43,7.14,playhead)));
 }
 return vec2(max(outside,-closed),S(63.7,91.1,r)*S(-.05,5.,-inside+4.9));
}
void carrierHit(vec3 rd,inout float dep,inout vec3 col){
 vec3 inv=sign(rd)/max(abs(rd),vec3(.000001));
 vec3 a=(vec3(-125,-101,-570)-eye)*inv;
 vec3 b=(vec3(125,101,611)-eye)*inv;
 vec3 lo=min(a,b),hi=max(a,b);
 float start=max(.11,max(lo.x,max(lo.y,lo.z)));
 float end=min(dep,min(hi.x,min(hi.y,hi.z)));
 if(start>=end)return;
 float z=start;
 for(int i=0;i<96;i++){
   vec3 p=eye+z*rd;
   vec2 hit=hullProfile(p);
   // Seal the dark interior before a grazing ray can stall on the inner lip.
   if(playhead>6.56&&p.z> -530.&&p.z< -484.&&length(p.xy/vec2(1.08,.85))<66.){
     dep=z; col=vec3(.00038,.00054,.0008);
     surface=2.; normalWS=vec3(0.,0.,-1.); parameter=p; return;
   }
   if(hit.x<.003+.056*z/lens){
     vec2 e=vec2(.09,0);
     vec3 n=vec3(hullProfile(p+e.xyy).x-hullProfile(p-e.xyy).x,
                 hullProfile(p+e.yxy).x-hullProfile(p-e.yxy).x,
                 hullProfile(p+e.yyx).x-hullProfile(p-e.yyx).x);
     dep=z;
     col=carrier(rd,z,p,n,vec2(hit.y,0.));
     surface=2.; normalWS=normalize(n+vec3(.0000001)); parameter=p; layer=hit.y;
     return;
   }
   z+=hit.x*.76;
   if(z>end)break;
 }
}

// Distances in the local ray parameter, measured from closest approach.
// Keep the gradient unnormalised until the winning surface is known.
void fleetShell(vec3 o, vec3 d, vec3 center, vec3 radius, int part,
                inout float nearHit, inout vec3 grad, inout int piece) {
  float growth=1.;
  bool inspectShip=shipID==1.&&t>16.&&t<24.;
  if(inspectShip){
    partIndex+=1.;
    float n=partIndex;
    float onset=n<=1.?0.:n==2.?1.:n==3.?2.:n<6.?3.:(n==6.||n==8.)?4.:5.;
    growth=n<=1.?1.:1.-swell(16.45,18.1,18.52+onset*.33,19.33+onset*.33,t);
    if(growth<.005)return;
    radius*=growth;
  }
  vec3 a=(o-center)/radius, b=d/radius;
  float k=dot(b,b), h=dot(a,b), disc=h*h-k*(dot(a,a)-1.);
  if(disc<0.)return;
  if(inspectShip){
    // Each quadratic contributes its actual chord length and grazing contour.
    float chord=sqrt(disc/k);
    vec3 dye=part==7?vec3(.18,.67,1.):part==14?vec3(1.,.42,.1):
       abs(center.x)>6.?vec3(.15,.99,.86):vec3(1.,.66,.26);
    float border=exp(-10.*chord);
    float bone=exp(-4.*chord);
    float wave=bell((chord-.48)*63.)+bell((chord-.79)*42.);
    shellLight+=dye*(.145*chord+.42*bone+1.66*border+.135*wave)*S(0.,.25,growth);
  }
  float u=(-h-sqrt(disc))/k;
  if(u>=nearHit || ((part==7||part==14) && o.z+d.z*u < -13.))return;
  nearHit=u; grad=(a+b*u)/radius; piece=part;
}

// Three swept blades per side. Shearing the ray instead of the wing keeps
// each intersection quadratic even when the roots fold against the fuselage.
void fleetWings(vec3 o, vec3 d, float id, inout float z, inout vec3 n, inout int m){
  float open=S(29.2,31.7,t);
  for(int j=0;j<3;j++){
    float k=float(j), sweep=(1.-open)*1.17+.045*(1.+k);
    float pitch=.07+.045*k+open*sin(t*36.+id*2.7-.67*k+.46)*(.26-.033*k);
    float reach=13.*cos(sweep)*cos(pitch);
    vec2 drag=vec2(13.*sin(pitch),-3.-3.*k-10.4*sin(sweep));
    for(int s=-1;s<=1;s+=2){
      float f=float(s)/reach;
      vec3 a=o,b=d;
      a.x=o.x*f-1.27/reach; b.x*=f;
      a.yz-=a.x*drag; b.yz-=b.x*drag;
      float old=z;
      fleetShell(a,b,vec3(.5,.81+.21*k,3.15-2.95*k),vec3(.515,.164,.94),20,z,n,m);
      if(z<old){
        n.x=(n.x-dot(n.yz,drag))*f;
        if(a.z+b.z*z>3.68-2.95*k)m=23;
      }
    }
  }
}

vec3 fleetFinish(vec3 p,vec3 n,vec3 rd,int m,float px,float worldZ){
  vec3 hot=vec3(1.,.69,.39);
  vec3 sun=t>=30.?light:normalize(mix(vec3(-.78,.42,.48),vec3(-.71,.62,-.20),S(19.,27.,t)));
  float d=dot(n,sun),key=max(0.,d),wrap=.51+.49*n.y;
  float rim=1.-sat(dot(n,-rd)), shine=pow(sat(dot(reflect(rd,n),sun)),18.);
  float a=9.*atan(p.x,p.z), y=p.y, x=abs(p.x);
  float fine=1.-S(.034,.29,px);
  vec2 k=vec2(a*.456,y*1.26)+.5;
  k.x+=.43*mod(floor(k.y),2.);
  vec2 cell=abs(fract(k)-.5), small=fract(k*vec2(2.,6.));
  float plate=hash(floor(k)),sub=hash(floor(k*vec2(3.,7.)));
  float line=S(.455,.496,max(cell.x,cell.y));
  float ribs=step(.85,plate)*(1.-S(.03,.17,small.y));
  float mark=S(.68,.79,plate)*S(.3,.37,small.x)*S(.74,.87,small.y);
  float tone=mix(.78,.63+.35*plate+.15*sub-.22*line-.31*ribs,fine);
  float seam=abs(y-.09),mid=1.-S(.47,.56,seam);
  float cuts=bell((y+2.83)*9.)+.65*bell((seam-1.18)*13.);
  float grooves=bell((abs(a)-2.4)*14.)+.6*bell((abs(a)-3.1)*19.);
  float vent=(1.-S(.36,.45,abs(y+1.89)))*S(4.8,5.3,x)*S(.27,.36,fract(5.*a));
  float slots=step(.54,hash(floor(vec2(a*3.,y*9.))))*(1.-S(.29,.43,abs(fract(a*3.)-.5)));
  float lamps=slots*(1.-S(.022,.064+px*.32,abs(y-.23)));
  vec3 coat=m==7 ? vec3(.149,.141,.132):vec3(.105,.083,.068);
  if(m==8||m==10)coat=vec3(.016,.012,.01);
  if(m>=20)coat=m==23?vec3(.52,.33,.12):vec3(.082,.06,.043);
  vec3 c=coat*(.068+.17*wrap+hot*key*1.83);
  c+=hot*(.015+.069*rim*rim*rim)*(.4+wrap);
  c+=hot*(.009+.04*step(.94,sub)*fine+.37*shine)*(.21+key)*.73;
  if(t<30.){
    c+=vec3(.043,.094,.164)*sq(rim)*sat(dot(n,vec3(.1,.2,1.)))*(1.-S(18.,26.,t));
    c+=vec3(.16,.047,.006)*S(21.,27.,t)*(.2+.8*rim)*sat(-n.y);
    c+=vec3(.81,.49,.25)*pow(rim,5.)*sat(.31+d);
  }
  c*=tone*(1.-.83*mid)*(1.-.84*cuts)*(1.-.69*vent*fine)*(1.-.67*grooves)*(.5+.5*S(-3.4,-3.25,y));
  c+=gold*(.026*mark*fine+.022*bell((x-2.6)*26.)+lamps*.27)*fine;
  c+=hot*(.026+.051*plate)*bell((y+.58)*21.);
  if(m==12&&x>9.6){
    float slat=abs(fract((p.z+4.6)/.92+.5)-.5);
    float grate=(1.-S(.30,.41,slat))*(1.-S(.49,.63,abs(y+.99)))*(1.-S(3.48,3.76,abs(p.z+1.38)));
    c*=1.-.92*grate;
    c+=hot*.04*grate*S(.23,.32,slat)*(.22+key);
  }
  if(m==15)c*=.27;
  if(m==14){
    float rib=abs(fract(atan(p.x*1.36,p.z)*8.14)-.5);
    c+=vec3(.14,.093,.074)*(.18+step(.41,sub))*bell((y-.33)*9.);
    c+=hot*(.01+.045*key)*S(.30,.44,rib);
  }
  if(m==10){
    float vents=step(x,2.97)*step(abs(fract(x*2.)-.5),.42);
    float fin=abs(fract((x-.204)/.63)-.5);
    float port=step(x,2.72)*step(.2,x)*step(fin,.399);
    c*=.30;
    c+=vec3(.72,.38,.16)*vents*(1.-S(.09,.16+px*.21,abs(y+1.10)));
    c+=hot*port*(.01+.122*S(.29,.39,fin)+.12*bell((y-.94)*16.))*step(abs(y-.51),.49);
    c+=gold*.072*lamps;
  }
  if(t<17.)c=mix(vec3(.00038,.00054,.0008),c,1.-S(-558.,-525.,worldZ));
  if(t>25.38 && t<30.){
    float heat=S(25.38,27.61,t),flow=noise(vec2(a*1.6,p.z*.35+t*5.));
    c+=vec3(1.,.19,.014)*heat*sq(rim)*(1.75+1.5*flow);
    c+=vec3(1.,.49,.096)*heat*pow(rim,5.)*(.46+1.27*flow);
  }
  return c;
}

void fleet(vec3 rd,inout float dep,inout vec3 col){
  int mat=0; vec3 point=vec3(0.),normal=point; float pixel=0.;
  for(int i=1;i<15;i++){
    shipID=float(i);
    if(i>1 && t>18.1 && t<22.95)break;
    mat4 pose=packets[i];
    vec3 v=pose[3].xyz-eye;
    float along=dot(v,rd), scale2=dot(pose[0].xyz,pose[0].xyz);
    int j=i-1;
    bool big=j%5==0||j%3==0||j%7==0;
    float rad2=(big?225.:576.)*scale2;
    vec3 offset=rd*along-v;
    if(dot(offset,offset)>rad2 || sq(max(0.,max(-along,along-dep)))>rad2)continue;
    float inv=inversesqrt(scale2);
    mat3 basis=mat3(pose)*inv;
    vec3 stretch=vec3(1.);
    if(j%5==0)stretch=vec3(1.04,1.25,.85);
    if(j==7)stretch.yz*=vec2(1.23,.73);
    if(j>0&&j%3==0)stretch.xy*=vec2(1.25,.86);
    if(big&&i>1)stretch.y*=.88+.27*hash(vec2(float(i),4.));
    vec3 o=(offset*basis)*inv/stretch,b=(rd*basis)/stretch;
    float z=(dep-along)*inv;
    int m=0; vec3 n=vec3(0.);
    if(big){
      o.y+=.066*o.z; b.y+=.066*b.z;
      fleetShell(o,b,vec3(0.,0.,-.81),vec3(9.58,6.82,13.92),7,z,n,m);
      fleetShell(o,b,vec3(0.,-3.67,.9),vec3(7.88,4.12,10.),12,z,n,m);
      fleetShell(o,b,vec3(0.,6.58,-2.1),vec3(1.23,1.66,6.84),12,z,n,m);
      fleetShell(o,b,vec3(0.,.07,-.16),vec3(9.92,.72,13.65),14,z,n,m);
      fleetShell(o,b,vec3(0.,.13,10.42),vec3(5.43,.53,3.03),8,z,n,m);
      for(int s=-1;s<=1;s+=2){
        fleetShell(o,b,vec3(8.61*float(s),-.49,-1.45),vec3(2.1,2.84,8.23),12,z,n,m);
        fleetShell(o,b,vec3(5.81*float(s),-6.26,-.86),vec3(.26,.59,5.25),15,z,n,m);
      }
      if(b.z>.00001){
        float back=(-13.-o.z)/b.z;
        vec2 q=(o.xy+back*b.xy)/vec2(4.63,3.29);
        if(back<z&&dot(q,q)<1.){z=back;n=vec3(0.,0.,-1.);m=10;}
      }
    }else{
      fleetShell(o,b,vec3(0.),vec3(2.28,1.74,7.8),12,z,n,m);
      fleetShell(o,b,vec3(0.,.6,4.6),vec3(1.8,1.23,3.88),8,z,n,m);
      fleetWings(o,b,float(i),z,n,m);
    }
    float hit=along+z/inv;
    if(m==0||hit<=.11||hit>=dep)continue;
    surface=3.; layer=float(i); materialID=float(m);
    dep=hit; mat=m; point=o+z*b; pixel=hit*inv/lens;
    if(big)n.z+=.066*n.y;
    normal=basis*(n/stretch);
  }
  if(mat!=0){
    normalWS=normalize(normal); parameter=point;
    col=fleetFinish(point,normalWS,rd,mat,pixel,eye.z+dep*rd.z);
  }
}

// Invert the moving spine in its orbital plane.  p.z is the lateral axis.
// The return value is in world units, and skin follows the travelling shell.
float wormShell(vec3 p, float travel, out vec4 skin, out float dip) {
    const vec2 axes = vec2(130.25,143.);
    vec2 cs = normalize(p.xy * axes.yx);
    vec2 v = p.xy - axes*cs;
    vec2 tangent = axes * vec2(-cs.y,cs.x);
    float correction = dot(v,tangent) / (dot(tangent,tangent)+dot(v,cs*axes));
    cs = normalize(cs + correction*vec2(-cs.y,cs.x));
    float phase = atan(cs.y,cs.x);
    if(phase < -1.57) phase += 2.*PI;
    // Inverse of phase = arc - .023 sin(2 arc), to <.005 ground units.
    float arc = phase + .046*cs.x*cs.y / (1.-.046*(cs.x*cs.x-cs.y*cs.y));
    float s = travel-136.*arc;
    vec2 q = vec2(p.z-8.*cs.x*cs.y*cs.y,
                  dot(p.xy-axes*cs,normalize(axes.yx*cs)));
    float roll = .19*sin(2.*phase+.022*s);
    vec2 rot = vec2(cos(roll),sin(roll));
    float armor=platesAt(s);
    float head = (1.-S(5.,28.,s))*armor;
    if(s<28.){
        // Wide, low shovel at the leading end. Flare its lateral lobes.
        q.y /= 1.-.51*head;
        vec2 est = normalize(vec2(q.x/(1.+.56*head),q.y)+vec2(1.e-6));
        float x2 = sq(dot(est,rot));
        q.x /= 1.+head*(.56+.52*sq(sq(x2))*x2);
    }
    float rho = max(.00001,length(q));
    vec2 a = vec2(dot(q,rot), dot(q,vec2(-rot.y,rot.x)))/rho;
    float co2 = 2.*a.x*a.x-1.;
    float co4 = 2.*co2*co2-1.;
    float co8 = 2.*co4*co4-1.;
    float flank = sq(sq(sq(sq(a.x))));
    float spine = sq(sq(sq(sq(max(0.,a.y)))))*sq(sq(a.y));
    float point = 1.25*co8 + 3.35*spine + 2.2*flank;
    float flute = .025*(2.*co8*co8-1.) + .018*sin(.1*s)*a.y;
    float r, relief;
    if(s < 21.){
        // Successive ridges on the spade, separated by a recessed collar.
        float x = s - point*.16*S(1.,16.,s);
        r = .39*sqrt(sat(x/.6)) + .35*sat((x-.6)/2.4) + .28*sat((x-3.)/3.);
        r += -.09*sat(x-6.) + .18*sat((x-7.)/6.) + .08*sat((x-13.)/6.);
        r = mix(r,.93,sat((s-19.)*.5));
        relief = .15*S(2.,6.,x)+.75*S(7.,19.,x)*(1.-S(19.,21.,s));
        dip = 1.-.75*max(S(5.8,6.2,x)*(1.-S(7.,7.4,x)),S(18.95,19.45,s));
    } else {
        // 59 overlapping scutes. The trailing tips sweep farther back along
        // the dorsal keel and flanks, exposing dark skin in the valleys.
        float u = mod(s-27.65-point,7.5);
        float gap = max(.72,1.7-.68*point);
        float end = max(3.6,5.5-.66*point);
        float lip = 1.-S(0.,gap,u);
        float climb = sat((u-gap)/(end-gap));
        float ridge = sat((u-end)/(7.5-end));
        r = .89+.122*sqrt(climb)+.055*ridge+.177*lip;
        relief = lip+.34*climb+.66*ridge;
        dip = 1.-.75*S(0.,.38*gap,u)*(1.-S(gap,gap+.56,u));
        float blend = S(21.,24.,s);
        r = mix(.93,r,blend);
        relief *= blend;
        dip = mix(.25,dip,blend);
        r *= 1.-S(342.,466.,s);
    }
    r *= 1.+flute+relief*(.12*spine+.11*flank);
    float base=.97*sqrt(S(0.,7.,s))*(1.-S(342.,466.,s));
    r=mix(base,r,armor);
    dip=mix(1.,dip,armor);
    skin = vec4(s,a,r);
    return max(max(-s,s-466.),rho-20.5*r);
}

void worm(vec3 rd, inout float dep, inout vec3 col) {
    float travel = 110.*(t-31.28);
    if(travel < -30. || travel > 921.) return;
    const vec3 axis = normalize(vec3(129.,0.,18.));
    const vec3 lateral = vec3(axis.z,0.,-axis.x);
    vec3 delta = eye - vec3(-958.,-278.,-161.);
    vec3 orig = vec3(dot(delta,axis)+130.25,delta.y,dot(delta,lateral));
    vec3 dir = vec3(dot(rd,axis),rd.y,dot(rd,lateral));

    // Clip to the air side of the sand and a thin slab around the ellipse.
    // Only rays near the broad head need the full width of that slab.
    float angle = (travel-11.)/136.;
    angle -= .023*sin(2.*angle);
    vec3 h = orig-vec3(130.25*cos(angle),143.*sin(angle),0.);
    float width = dot(h,h)-sq(dot(h,dir)) < 55.*55. ? 54. : 30.;
    vec3 bounds = vec3(159.,97.,width);
    vec3 inv = 1./(dir+vec3(1.e-8));
    vec3 mid = (vec3(0.,73.,0.)-orig)*inv;
    vec3 span = abs(inv)*bounds;
    vec3 lo = mid-span, hi = mid+span;
    float z = max(max(lo.x,lo.y),max(lo.z,0.));
    float stop = min(min(hi.x,hi.y),min(hi.z,dep));
    if(z >= stop) return;
    vec2 scale = vec2(1.,130.25/143.);
    vec2 start = (orig.xy + z*dir.xy)*scale;
    vec2 seg = (stop-z)*dir.xy*scale;
    vec2 nearAxis = start+seg*sat(-dot(start,seg)/max(1.e-8,dot(seg,seg)));
    if(dot(nearAxis,nearAxis)>sq(158.) || max(dot(start,start),dot(start+seg,start+seg))<sq(103.)) return;

    // While surfacing or diving, discard the empty part of the arch by
    // clipping against the instantaneous plane of the nose or tail.
    if(travel<383. || travel>510.){
        float phi = (travel-(travel>510. ? 466. : 0.))/136.;
        phi -= .023*sin(2.*phi);
        vec2 cs = vec2(cos(phi),sin(phi));
        vec2 tip = vec2(130.25,143.)*cs;
        vec2 outward = normalize(vec2(-130.25,143.)*cs.yx);
        if(travel>510.) outward = -outward;
        float d0 = dot(orig.xy+z*dir.xy-tip,outward)-.08;
        float d1 = dot(orig.xy+stop*dir.xy-tip,outward)-.08;
        if(min(d0,d1)>0.) return;
        if(d0>0.) z = mix(z,stop,d0/(d0-d1));
        else if(d1>0.) stop = mix(z,stop,d0/(d0-d1));
    }

    vec4 skin;
    float dip;
    float eps = clamp(.16*z/lens,.018,.105);
    float prevZ = z, prevD = 0.;
    bool found = false;
    for(int i=0; i<85; ++i){
        vec3 q = orig+dir*z;
        float d = wormShell(q,travel,skin,dip);
        if(d < eps){
            if(d<0. && prevD>0.){
                z = mix(prevZ,z,prevD/(prevD-d));
                wormShell(orig+dir*z,travel,skin,dip);
            }
            found = true;
            break;
        }
        prevZ = z; prevD = d;
        float stride = max(.195*d,.78*(d+20.5*skin.w-26.));
        if(skin.x<0.) stride = .75*max(-skin.x,.48*abs(q.z)-20.);
        else if(skin.x<28.) stride = min(.47*d,2.4);
        else stride = max(stride,.89*(abs(q.z)-28.));
        z += max(.08,stride);
        if(z >= stop) return;
    }
    if(!found || z >= dep) return;

    vec3 p = orig+dir*z;
    float e = clamp(.31*z/lens,.075,.26);
    vec2 k = vec2(1.,-1.);
    vec4 scratch;
    float unused;
    vec3 n = k.xyy*wormShell(p+e*k.xyy,travel,scratch,unused)
           + k.yyx*wormShell(p+e*k.yyx,travel,scratch,unused)
           + k.yxy*wormShell(p+e*k.yxy,travel,scratch,unused)
           + k.xxx*wormShell(p+e*k.xxx,travel,scratch,unused);
    n = normalize(axis*n.x+vec3(0.,n.y,0.)+lateral*n.z);
    if(dot(n,rd)>0.) n = -n;

    surface=4.; normalWS=n; parameter=skin.xyz; layer=dip;
    float az = atan(skin.z,skin.y);
    vec2 st = vec2(skin.x,20.*az);
    float grain = fb(st*vec2(.56,1.3));
    float fleck = noise(st*4.);
    float flutes = sin(97.*az+grain*4.3+skin.x*.16);
    float veins = 1.-S(.036,.096,abs(grain-.58));
    float stone = .44+.64*grain+.14*flutes+.35*fleck+.21*veins;
    vec3 bone = mix(vec3(.123,.064,.036),vec3(.46,.272,.104),S(.81,1.14,skin.w));
    if(skin.x<21.){
        float groove = abs(sin(20.*az+skin.x*.065+.17*grain));
        stone *= .57+.43*S(.035,.38,groove);
        bone = mix(bone,vec3(.67,.415,.207),.47);
    }
    float edge = pow(1.-sat(dot(n,-rd)),3.);
    float crest = sat(dot(light,n));
    col = bone*(vec3(.084,.077,.088)+vec3(1.,.64,.29)*(crest*1.26+.09*max(0.,n.y)))*stone*dip;
    col += vec3(.75,.37,.11)*(.22*edge+.45*pow(sat(dot(light,reflect(rd,n))),11.))*stone;
    col += vec3(.42,.18,.052)*(1.-S(13.,55.,p.y))*.29;
    dep = z;
}

// Wind-carved dunes. Moving annular ridges follow the two sand impacts.
float gDunes(vec2 q){
 float x=q.x,z=q.y;
 float bend=17.*sin(.032*z+.007*x)+11.*sin(.051*x+.012*z)+38.*sin(.013*z);
 float v=.028*(x+.32*z+bend);
 float crest=1.-sqrt(.008+sq(sin(v+.37*sin(v))));
 float rip=1.-sqrt(.044+sq(sin(.073*(x+.43*z)+1.29*sin(z*.042)+.053*bend)));
 float h=-278.+(1.-.75*S(-86.,95.,z))*((13.+5.*cos(x*.023+z*.006))*crest+3.*rip+3.34*sin(.024*z+x*.017)+4.*sin(.012*x-.018*z));
 if(t<33.8)h+=11.*bell((length(q+vec2(958.,161.))-21.-20.*(t-31.36))/15.)*bell((t-31.42)*1.29);
 if(t>33.1&&t<37.6)h+=13.*bell((length(q+vec2(1216.,197.))-15.-23.*(t-35.17))/15.)*bell((t-35.23)*1.42);
 return h;
}
vec3 gSand(vec2 q,float dist,vec3 rd){
 vec2 e=vec2(1.,0.);
 vec2 slope=.5*vec2(gDunes(q+e)-gDunes(q-e),gDunes(q+e.yx)-gDunes(q-e.yx));
 vec3 n=normalize(vec3(-slope.x,1.,-slope.y));
 normalWS=n;
 float drift=fb(q*.063);
 float ridge=sin(3.13*q.x+2.23*q.y+drift*8.);
 float dust=mix(.61,1.14,drift)+.053*ridge*(1.-S(19.,81.,dist));
 float sun=sat(.013+dot(n,normalize(vec3(.8,.22,.54))));
 float side=sat(dot(n,normalize(vec3(.94,.13,.314))));
 float u=(t-30.)*.835;
 vec2 track=vec2(-895.+19.*sin(u*.37)+u*2.2,-485.+43.*u);
 vec2 sw=q-track+vec2(11.,30.);
 float shade=mix(.19,1.,S(.79,1.49,length(sw/vec2(11.,17.))));
 float fall=1.-S(-188.,65.,q.y+19.*drift);
 float strip=S(.02,.25,abs(fract((q.x-.25*q.y)*.045)-.5));
 shade*=mix(.27+.18*strip,1.,fall);
 vec3 c=dust*(vec3(.68,.259,.066)*pow(sun,.84)*1.98*shade+vec3(.091,.034,.016)*(.61+.59*shade));
 c+=vec3(.3,.103,.028)*pow(side,8.)*shade;
 vec2 d=(q+vec2(1071.,157.))/vec2(164.,111.);
 c*=1.-.77*bell(dot(d,d))*S(31.,32.8,t)*(1.-S(37.15,39.,t));
 float mist=fb(q*vec2(.008,.046)+vec2(.39*t,0.));
 return mix(c,haze(rd)*.67,S(.38,.86,mist)*S(16.,220.,dist)*.61);
}

// A court is a rectangle tapering linearly up to a flat roof.
// Clip all four sloping walls together, then intersect the roof interval.
struct GCourtHit{float z;vec3 n;float mat;};
void gCourt(inout GCourtHit hit,vec3 ro,vec3 rd,vec2 base,vec2 radius,float height,float cut,float mat){
 height*=progressCity;
 vec2 k=radius*((1.-cut)/height);
 vec2 a=ro.xz-base;
 vec4 o=vec4(a,-a)+(ro.y*k-radius).xyxy;
 vec4 d=vec4(rd.xz,-rd.xz)+(rd.y*k).xyxy;
 vec4 ss=step(vec4(0.),d);
 vec4 ds=-o/(mix(vec4(-1.),vec4(1.),ss)*max(abs(d),vec4(.000001)));
 vec4 front=mix(ds,vec4(-1.e6),ss);
 vec4 back=mix(vec4(1.e6),ds,ss);
 float nearZ=max(max(front.x,front.y),max(front.z,front.w));
 float farZ=min(min(back.x,back.y),min(back.z,back.w));
 float top=(height-ro.y)/(abs(rd.y)<.000001?.000001:rd.y);
 float z=max(nearZ,rd.y<0.?top:0.);
 if(z<=0.||z>=hit.z||z>farZ||ro.y+rd.y*z<0.||(rd.y>=0.&&z>top))return;
 vec3 normal=z>nearZ?vec3(0.,1.,0.):
   (nearZ==front.x?vec3(1.,k.x,0.):nearZ==front.z?vec3(-1.,k.x,0.):
    vec3(0.,k.y,nearZ==front.y?1.:-1.));
 hit=GCourtHit(z,normalize(normal),mat);
}
// Intersect one tread and its riser directly at the first possible step.
void gStairs(inout GCourtHit hit,vec3 ro,vec3 rd,vec3 first,vec3 delta,float count,float mat){
 first.y*=progressCity;delta.y*=progressCity;
 vec3 p=ro+rd*((first.z-ro.z)/rd.z);
 float rise=delta.y-rd.y/rd.z*delta.z;
 float row=0.;
 if(p.y>first.y){
   if(rise<=0.)return;
   row=floor((p.y-first.y)/rise);
 }
 for(int j=0;j<3;j++,row+=1.){
   if(row>=count)return;
   vec3 g=first+delta*row;
   float z=(g.z-ro.z)/rd.z;
   if(z>=hit.z)return;
   float y=ro.y+rd.y*z;
   bool top=y>g.y;
   if(top){
     if(rd.y>=0.)continue;
     z=(g.y-ro.y)/rd.y;
     if(z>=hit.z||ro.z+rd.z*z>g.z+delta.z)continue;
   }
   if(abs(ro.x+rd.x*z)>g.x)continue;
   hit=GCourtHit(z,top?vec3(0.,1.,0.):vec3(0.,0.,-1.),mat);
   return;
 }
}
void gCity(inout GCourtHit hit,vec3 rd){
 if(rd.z<=.001)return;
 vec3 ro=eye+vec3(930.,293.,0.);
 float z0=(54.-ro.z)/rd.z,z1=min(hit.z,(320.-ro.z)/rd.z);
 if(z0>=z1)return;
 vec2 slope=rd.xy/rd.z;
 vec2 offset=ro.xy-slope*ro.z;
 vec2 p=offset+slope*54.,s=ro.xy+z1*rd.xy;
 if(max(p.x,s.x)<-349.||min(p.x,s.x)>329.||min(p.y,s.y)>195.||max(p.y,s.y)<0.)return;
 vec2 dir=abs(slope);
 vec2 gate=offset+115.*slope;
 if(abs(gate.x)<62.+56.*dir.x&&gate.y<121.+56.*dir.y){
   gStairs(hit,ro,rd,vec3(51.,23.48,60.52),vec3(-.62,.86,1.64),33.,16.);
   if(abs(gate.x)<32.+8.*dir.x)
     gCourt(hit,ro,rd,vec2(0.,118.),vec2(30.,9.),103.,1.,19.);
   for(int i=0;i<2;i++){
     float side=2.*float(i)-1.;
     if(abs(gate.x-side*41.)>19.+23.*dir.x)continue;
     gCourt(hit,ro,rd,vec2(side*41.,123.),vec2(17.,14.),119.,.79,16.);
     gCourt(hit,ro,rd,vec2(side*34.,114.),vec2(6.,12.),110.,.91,17.);
     float a=(offset.x+101.*slope.x)*side;
     float k=clamp(floor((a-30.)*.5),0.,5.);
     gCourt(hit,ro,rd,vec2(side*(31.+2.*k),101.),vec2(.62,2.),111.-k,.88,16.);
     k=clamp(floor((a-32.5)/3.),0.,5.);
     gCourt(hit,ro,rd,vec2(side*(34.+3.*k),95.),vec2(.54,10.),39.-.8*k,.76,17.);
   }
   // Survey parties and four pairs of pennants along the landing stairs.
   if(progressCity>=1.&&abs(gate.x)<51.+53.*dir.x&&gate.y<69.+53.*dir.y){
     for(int i=0;i<4;i++){
       float stair=i==0?3.:4.+8.*float(i);
       float z=(114.1-stair*1.64-ro.z)/rd.z;
       if(z>=hit.z)continue;
       vec2 v=ro.xy+z*rd.xy;
       float y=v.y-51.+.86*stair;
       float x=abs(v.x);
       float u=(x-10.6)/1.67;
       bool figure=u>-.45&&u<8.45&&abs(fract(u+.5)-.5)<.18-.07*y&&y>0.&&y<1.58;
       float a=v.x-sign(v.x)*(26.+stair*.42);
       if(figure||(abs(a)<.116&&y>0.&&y<10.))hit=GCourtHit(z,vec3(0.,0.,-1.),26.);
       else if(a>=0.&&a<6.66){
         y-=.068*a*sin(a*1.85-4.54*t+ro.z+z*rd.z);
         if(y>6.7+a*.19&&y<9.)hit=GCourtHit(z,vec3(0.,0.,-1.),27.);
       }
     }
   }
 }
 // Two receding rows of pylons. Skip everything outside a projected footprint.
 for(int i=0;i<9;i++){
   float j=float(i),z=80.+j*5.;
   vec2 v=offset+slope*z;
   float x=69.+21.*j;
   if(abs(abs(v.x)-x)>8.5+18.*dir.x||v.y>135.+18.*dir.y)continue;
   float side=sign(v.x);
   float h=i==0?134.:i==1?97.:71.+21.*hash(vec2(j,side));
   x*=side;
   gCourt(hit,ro,rd,vec2(x,z),vec2(7.,15.),h,.64,17.);
   gCourt(hit,ro,rd,vec2(x,z-9.),vec2(4.4,7.),h-5.,.54,16.);
   gCourt(hit,ro,rd,vec2(x+side*4.,z-16.),vec2(.76,2.),h-8.,.54,17.);
   gCourt(hit,ro,rd,vec2(x+side*3.,z+11.),vec2(5.4,3.6),h-6.,.58,16.);
 }
 if(hit.z*rd.z+ro.z<=117.)return;
 if(abs(offset.x+205.*slope.x)<=102.+88.*dir.x){
   gCourt(hit,ro,rd,vec2(0.,205.),vec2(102.,88.),172.,.33,16.);
   gCourt(hit,ro,rd,vec2(0.,205.),vec2(48.,39.),183.,.86,17.);
   gCourt(hit,ro,rd,vec2(0.,205.),vec2(41.,35.),195.,.86,16.);
   gStairs(hit,ro,rd,vec3(69.,79.,135.),vec3(-1.46,4.92,1.49),18.,17.);
   float r=clamp(floor((offset.x+170.*slope.x+47.)/6.),0.,15.);
   gCourt(hit,ro,rd,vec2(-44.+6.*r,170.),vec2(1.3,8.),168.+6.*sin(r*.23),.94,17.);
 }
 for(int i=-2;i<=2;i++){
   float j=float(i),x=-12.+118.*j,z=213.+22.*abs(j);
   vec2 p=offset+z*slope;
   if(abs(p.x-x)>103.+81.*dir.x||p.y>111.+81.*dir.y)continue;
   gCourt(hit,ro,rd,vec2(x,z),vec2(99.,61.),110.-abs(j)*19.,.74,16.);
   float k=clamp(floor((offset.x+(z-69.)*slope.x-x+91.)/12.),0.,14.);
   float a=hash(vec2(k,j));
   gCourt(hit,ro,rd,vec2(x-85.+12.*k,z-69.+8.*a),vec2(6.,6.),49.+38.*a,.79,17.);
 }
}
vec3 gStone(vec3 w,vec3 n,float mat,float dist){
 if(mat==26.)return vec3(.005,.0025,.001);
 if(mat==27.)return vec3(.36,.035,.007)*(.27+.73*abs(dot(n,light)));
 float x=abs(w.x+930.);
 vec3 c;
 if(mat==19.){
   float line=bell((w.y+192.)*2.);
   float ribs=.49+.51*S(.1,.27,fract(x*.42));
   c=vec3(.013,.008,.005)*ribs+gold*(.41*line+.22*bell((x-1.14)*3.)*step(-242.,w.y));
 }else{
   vec2 p=vec2(w.x+w.z,w.y);
   float pattern=noise(p*.62)*.36+noise(p*vec2(.05,.97))*.13;
   float buttress=1.-S(.02,.085,abs(fract(p.x*.19)-.5));
   float panel=step(.047,fract(p.y*.15))*(1.-.51*buttress);
   c=vec3(.162,.077,.029)*(.56+pattern)*(.3+panel)*(.25+1.52*sat(dot(n,vec3(.77,.46,.15))));
   if(mat==17.)c*=.42;
   if(abs(fract(p.y*.11)-.5)<.022&&hash(floor(p))>.63)c=gold*.37;
 }
 float opening=S(37.2,42.4,t);
 float gap=.01+opening*6.2;
 float slit=1.-S(gap,gap+.21,x);
 float lit=S(-244.,-242.,w.y)*(1.-S(-195.,-191.,w.y))*S(105.,108.,w.z)*(1.-S(126.,132.,w.z));
 float leak=exp(-max(0.,x-gap)*.17);
 float floorLight=S(56.,101.,w.z)*(1.-S(113.,118.,w.z))*S(-276.,-241.,w.y);
 float spread=1.-S(gap+2.,gap+16.,x);
 float shadow=.78+.18*cos(w.x*1.81)+.04*sin(w.x*12.);
 c+=vec3(1.,.48,.12)*opening*(lit*.28*leak+spread*shadow*floorLight*(.21+.74*sat(n.y)));
 c+=vec3(4.2,2.7,1.4)*slit*lit*opening*(.83+.12*noise(w.xy*.22+t*.034));
 float sand=1.-S(-272.,-216.,w.y);
 float layer=fb(w.xz*.027+w.y*.04+vec2(.127*t,.031*t));
 vec3 dust=vec3(.62,.31,.119)*(.56+.44*noise(w.xz*.024))*(.49+1.24*pow(sat(dot(normalize(w-eye),light)),17.));
 return mix(c,dust,sand*S(.16,.79,layer)*S(20.,220.,dist)*.51);
}
float groundAir=1.;
void ground(vec3 rd,inout float dep,inout vec3 col){
 GCourtHit hit=GCourtHit(dep,vec3(0.),-1.);
 gCity(hit,rd);
 if(rd.y<-.001){
   float lo=max(0.,(eye.y+241.)/-rd.y),z=lo;
   float stop=min(min(1650.,hit.z),(eye.y+289.)/-rd.y);
   for(int i=0;i<52;i++){
     if(z>=stop)break;
     vec3 w=eye+rd*z;
     float h=w.y-gDunes(w.xz);
     if(h<=0.){
       for(int j=0;j<5;j++){
         float mid=.5*(lo+z);
         vec3 p=eye+rd*mid;
         if(p.y<gDunes(p.xz))z=mid;else lo=mid;
       }
       hit=GCourtHit(z,vec3(0.),0.);
       break;
     }
     lo=z;
     z+=max(.8+.006*z,h/(.84-rd.y));
   }
 }
 if(hit.mat<0.)return;
 dep=hit.z;
 vec3 w=eye+rd*dep;
 parameter=w; surface=hit.mat==0.?5.:6.; materialID=hit.mat;
 normalWS=hit.n;
 if(hit.mat==0.)col=gSand(w.xz,dep,rd);
 else{
   col=gStone(w,hit.n,hit.mat,dep);
   groundAir=.25+.37*(1.-S(-272.,-216.,w.y));
 }
}

vec3 sandInAir(vec3 c,vec3 ray,float dep){
   float trans=1.;
   vec3 dust=vec3(0.);
   float stepLen=min(dep,410.)*.125;
   float offset=.46+.08*hash(floor(gl_FragCoord.xy));
   for(int j=0;j<8;j++){
      vec3 p=eye+ray*stepLen*(float(j)+offset);
      float layer=bell((p.y+251.)/25.);
      vec2 plane=p.xz*vec2(.013,.026)+vec2(t*.38,.093*p.y);
      float cell=noise(plane)*.58+.28*noise(plane*2.34)+.14*noise(plane*6.1);
      float density=.0055*layer*S(.28,.85,cell);
      float scat=1.-exp(-density*stepLen);
      float shadow=noise(vec2((p.x-p.z*.253)*.064,.1));
      vec3 radiant=vec3(.63,.335,.157)*(.54+.68*pow(sat(dot(ray,light)),12.))*(.5+.5*shadow);
      dust+=radiant*scat*trans;
      trans*=1.-scat;
   }
   c=c*trans+dust;
   for(int j=0;j<2;j++){
     float age=t-(j==0?30.94:34.58);
     vec3 base=j==0?vec3(-958.,-274.,-161.):vec3(-1216.,-275.,-197.);
     vec3 v=base-eye;
     float along=dot(v,ray);
     float span=80.+8.*age;
     float strength=S(.0,.74,age)*(1.-S(4.15,6.05,age));
     if(strength>0.&&along+span>0.&&along-span<dep&&length(ray*along-v)<span*1.6){


       float endPos=min(dep,along+span);
       float dt=(endPos-(along-span))*.1;
       for(int k=0;k<10;k++){
         vec3 p=ray*(endPos-(float(k)+offset)*dt)-v;
         float h=max(0.,p.y);
         p.x+=age*3.+h*.22;
         vec2 loc=vec2(p.x+.33*p.z,p.y+.21*p.z)*.092;
         float f=fb(loc+vec2(.32,-.66)*age+noise(p.xz*.09-.64*age)*1.76);
         float r=length(p.xz);
         float rim=exp(-sq((r-21.-h*.39-age*2.)/(11.+3.*age)));
         float rise=(30.+26.*bell((age-.9)*1.54))*S(.03,.94,age);
         float cover=S(.21,.68,f+.19*rim-h/rise*.46)*rim;
         float rho=cover*strength*(1.-S(.36*rise,1.55*rise,h));
         float alpha=1.-exp(-.16*rho*dt*(1.-S(.62*span,span,length(p))));
         vec3 ochre=vec3(.69,.283,.092)*(.28+.56*S(.43,.78,f)+.52*S(1.,33.,h));
         c=mix(c,ochre,alpha);
       }
     }
   }
  return c;
}

// Forward scattering and re-entry are evaluated in the viewing ray. There is
// no separate bright-pass texture or feedback from earlier frames.
vec3 plume(vec3 rd,float dep){
 vec3 v=packets[1][3].xyz-eye;
 float front=dot(v,rd);
 vec3 offset=rd*front-v;
 if(front<.1||dep<front-8.)return vec3(0.);
 float r=length(offset);
 vec2 p=vec2(dot(offset,R),dot(offset,U));
 float angle=atan(p.y,p.x);
 float f=fb(p*.55+.3*noise(p*.2+.23*t)+.42*t);
 float halo=bell((r-4.05-.65*f)*.95);
 float plasma=S(.18,.86,f)*halo;
 float trail=fb(vec2(angle*7.+1.4*f,r*.31+4.*t));
 plasma+=1.7*sq(trail)*bell((r-5.)*.39);
 float edge=S(3.05,4.68,r);
 return (vec3(1.,.36,.054)*(plasma+.21*halo)*edge+vec3(.21,.032,.009)*bell(r*.142))*S(24.4,26.5,t);
}

// All of the following views are evaluated along the original camera ray.
vec3 studio(vec3 n,vec3 ray){
 vec3 key=normalize(.88*U-.46*R-.29*F);
 vec3 rim=normalize(-.13*U+.75*R+.57*F);
 float nl=dot(n,key), back=dot(n,rim);
 float f=1.-sat(dot(n,-ray));
 float v=.16+.63*pow(sat(nl),.8)+.075*sat(.5+.5*n.y);
 float spot=pow(sat(dot(n,normalize(key-ray))),30.);
 return vec3(.044,.079,.144)+vec3(1.,.902,.748)*(v+.085*spot)+
    vec3(.22,.38,.456)*pow(sat(back),1.2)+vec3(.19,.164,.128)*f*f*f;
}
vec3 uvGradient(float seconds){return vec3(uv,.5+.5*sin(seconds*1.84));}
vec3 makeFilm(vec3 c,vec3 ray,float dep,float grain){
 float s=playhead;
 vec2 ps=uv-.5;
 ps.x*=size.x/size.y;
 float r2=dot(ps,ps);
 vec3 glow=vec3(1.,.68,.32), ice=vec3(.21,.82,1.);
 float dither=.009*(grain-.5);
 vec3 ink=vec3(.018,.029,.060)+vec3(.055,.109,.137)*exp(-2.57*r2+1.4*ps.y);
 vec3 n=normalWS;
 vec3 mat=studio(n,ray);
 vec3 polar=uvSpectrum(n);
 if(s<finishedHull){
   // The B channel of the initial UV gradient oscillates with time.
   vec3 gradient=uvGradient(s);
   float cut=planetEdge;
   float curve=S(1.38,2.6,s);
   float mute=S(1.1,3.35,s);
   vec3 image=mix(gradient,ink,mute);
   float discWeight=S(1.03,1.54,s);
   vec3 disc=mix(vec3(.985,.85,.53),polar,curve);
   if(surface==1.){
     float k=S(4.3,6.85,s);
     float detail=S(5.1,7.42,s);
     float land=dot(planetData,vec3(.65,.24,.11));
     vec3 chalk=mat*mix(1.,.46+1.24*land,detail);
     disc=mix(disc,chalk,k);
     image=mix(image,disc,discWeight);
   }
   if(surface<=1.&&s>1.&&s<4.18){
     float iso=abs(fract(cut*7.+.5)-.5);
     float rings=bell(iso*12.)*exp(-abs(cut)*2.3);
     float amount=swell(1.04,1.78,2.65,4.18,s);
     image+=amount*(glow*.9*ribbon(cut,.0065)+ice*.39*rings);
   }
   if(surface==2.){
     float cap=mix(-533.,619.,S(4.26,6.04,s));
     float ring=parameter.z-cap;
     float hole=1.-sat(layer+.09);
     vec3 middle=mix(polar,mat,S(5.26,6.92,s));
     middle*=1.-.89*hole*S(5.7,6.77,s);
     float z=parameter.z;

     float radial=length(parameter.xy/vec2(1.07,.842));
     float k=(radial+z*.036)*.167;
     float edge=bell((fract(k+.5)-.5)*13.);
     middle+=glow*(.83*ribbon(ring,1.2)+.049*edge)*(1.-S(5.97,6.2,s));
     float l=radial-mix(-5.,104.,S(5.43,7.14,s));
     middle+=glow*ribbon(l,1.15)*.83*(1.-S(-512.,-462.,z));
     image=middle;
   }
   if(surface==3.)image=mix(ink,mat,S(6.72,7.31,s));
   // Let the final skin travel from the mouth down the spine.
   float weight=S(7.85,10.58,s);
   float tweak=0.;
   if(surface==2.){
     float along=sat((parameter.z+548.4)/1151.);
     float mask=along-mix(-.19,1.19,S(7.21,9.96,s));
     tweak=ribbon(mask,.0024)*.61;
     weight=1.-S(-.083,.083,mask);
   }
   if(surface==1.)weight=S(6.96,8.96,s);
   if(surface==3.)weight=S(7.61,9.33,s);
   if(surface==0.)weight=S(6.61,9.97,s);
   return mix(image+glow*tweak,c,weight)+dither*(1.-weight);
 }
 if(t>=16.12&&t<24.58){
   float amount=swell(16.15,18.08,23.09,24.46,t);
   vec3 image=ink;
   if(surface==3.&&layer==1.){
     vec3 radiation=1.-exp(-3.54*shellLight);
     radiation+=.064*ice+.065*pow(1.-sat(dot(n,-ray)),3.);
     float strip=parameter.y-mix(-9.6,9.6,S(20.03,21.92,t));
     float lightbar=ribbon(strip,.057);
     vec3 body=mat;
     if(materialID==8.||materialID==14.||materialID==10.)body*=.48;
     body*=.81+.17*sat(.5+.5*parameter.y);
     image=mix(radiation,body,1.-S(-.42,.42,strip))+lightbar*glow*.85;
     float panel=parameter.z-mix(-15.2,15.2,S(21.71,23.58,t));
     image=mix(image,c,1.-S(-.62,.62,panel));
     image+=ribbon(panel,.073)*glow*.83;
   }
   return mix(c,image+dither,amount);
 }
 if(t>=24.55&&t<28.33){
   // First octave, domain warp, fine erosion, then the atmosphere.
   float multi=swell(24.55,25.42,26.45,28.27,t);
   float broad=planetData.r;
   float erosion=dot(planetData,vec3(.57,.18,.25));
   float value=mix(broad,erosion,S(25.06,26.29,t));
   if(surface==1.){
     vec3 image=vec3(.063,.133,.215)+vec3(.717,.785,.81)*sat((value-.18)*1.69);
     float contour=abs(fract(broad*12.+.5)-.5);
     image+=vec3(.17,.22,.21)*bell(contour*8.)*(1.-S(25.64,26.58,t));
     float shore=value-mix(.03,.99,S(25.92,27.64,t));
     image=mix(image,c,1.-S(-.096,.096,shore));
     c=mix(c,image+dither,multi);
   }
   return c;
 }
 if(t>=30.08&&t<35.76){
   // Contour lines are isovalues of the actual height field.
   float strength=S(30.14,31.3,t);
   vec3 pale=vec3(.26,.35,.46)+vec3(.56,.49,.365)*exp(-3.4*abs(ray.y));
   vec3 base=ink+.093*ice*exp(-5.1*abs(ray.y));
   float shade=S(31.79,33.29,t);
   float paint=S(33.28,34.86,t);
   vec3 image=mix(base,pale,shade);
   if(surface==5.){
     float height=(parameter.y+278.)*.43;
     float d=abs(fract(height+.5)-.5);
     float wd=clamp(dep/lens*.11,.027,.31);
     float iso=(1.-S(.33*wd,1.6*wd,d))*(1.-S(.12,.30,wd));
     float thick=1.-S(.09,.21,abs(fract(height*.2+.5)-.5));
     vec3 line=mix(ice,vec3(.77,.968,1.),thick);
     vec3 chart=vec3(.015,.053,.108)+ice*(.066+.14*sat(.41+height*.088))*mat+
        line*iso*(.37+.36*thick)*(.38+.63*mat);
     image=mix(chart,.81*mat,shade);
     image=mix(image,mix(base,pale,shade),.86*(1.-exp(-.0026*dep)));
   }
   if(surface==6.){
     float stack=abs(fract(parameter.y*.124+.5)-.5);
     float h=exp(-.0017*dep);
     vec3 raw=vec3(.06,.17,.244)*mat+ice*.44*bell(stack*15.);
     image=mix(mix(base,pale,shade),mix(raw,mat,shade),h);
   }
   if(surface==3.){
     vec3 shell=mat*(materialID==14.||materialID==10.?.31:.97);
     image=mix(vec3(.12,.145,.16)*shell+vec3(.06,.10,.151),shell,shade);
     image=mix(image,mix(base,pale,shade),.63*(1.-exp(-.002*dep)));
     paint=S(32.9,34.33,t);
   }
   if(surface==4.){
     float a=platesAt(parameter.x);
     float ring=abs(fract(parameter.x/7.5+.5)-.5);
     float v=1.-sat(dot(n,-ray));
     vec3 tube=vec3(.15,.055,.021)+glow*(.18+.52*pow(v,2.4)+.42*mat);
     tube+=glow*(.54+.31*v)*bell(ring*14.);
     vec3 shell=mat*(.24+.76*layer)*.87;
     float front=530.*S(32.36,34.56,t)-parameter.x-32.;
     image=mix(tube,shell,a)+glow*.74*bell(front*.078);
     paint=S(33.78,34.91,t-parameter.x*.0016);
   }
   if(surface==0.)paint=S(32.86,34.52,t);
   return mix(c,image+dither,strength*(1.-paint));
 }
 return c;
}

// Start on the finished shot. A wave from the sun exposes the view-space
// normals used for shading, then leaves only the screen coordinates.
vec3 stripToUV(vec3 beauty, float seconds, vec3 sun, float grain){
 if(seconds<=2.42)return beauty;
 vec2 origin=.5+vec2(dot(sun,R),dot(sun,U))*lens/(size*max(.001,dot(sun,F)));
 vec2 aspect=vec2(size.x/size.y,1.);
 float farEdge=length(max(origin,1.-origin)*aspect);
 float radius=length((uv-origin)*aspect)/farEdge;
 float phase=seconds-2.42;
 float arc=radius-(phase*1.49-.055);
 vec3 paper=vec3(.014,.023,.054)+.046*vec3(.2,.73,1.)*(1.-radius);
 vec3 raw=surface>0.?uvSpectrum(normalWS):paper;
 if(surface==2.)raw*=.09+.91*layer;
 vec3 exposure=mix(beauty,raw,1.-S(-.082,.077,arc));
 exposure+=vec3(1.,.736,.454)*.48*ribbon(arc,.0043);
 float flatten=S(2.97,3.98,seconds)-.22*(radius-.5);
 vec3 gradient=uvGradient(seconds-opening);
 return mix(exposure,gradient,S(.11,.88,flatten))+.009*(grain-.5);
}

void main(){
 float elapsed=mod(uTime,runtime);
 bool preview=elapsed<opening;
 // Evaluate the full scene during the opening. The build starts at zero.
 playhead=preview?finishedHull:elapsed-opening;
 clockTime=preview?7.60+elapsed:sequence(playhead);
 progressCity=mix(.014,1.,S(31.15,32.99,t));
 uv=gl_FragCoord.xy/size;
 vec2 q=uv-.5;
 animate();
 if(preview)cam[3].w*=1.-.145*S(.65,3.35,elapsed);
 cam[3].w*=1.+.38*swell(16.82,19.5,22.,24.4,t)+.92*swell(16.6,18.47,18.48,21.25,t);
 vec3 ray=castRay(uv);
 float dep=1.e5;
 vec3 c=vec3(0.);
 if(t<25.2&&playhead>3.72)carrierHit(ray,dep,c);
 if(playhead>6.72)fleet(ray,dep,c);
 float airWeight=t>=30.?.80:1.;
 if(t>=30.){
   float before=dep;
   worm(ray,dep,c);
   if(dep<before)airWeight=.34;
   before=dep;
   ground(ray,dep,c);
   if(dep<before)airWeight=groundAir;
 }
 bool sky=dep>90000.;
 if(sky){
   dep=2400.;
   c=t>=30.?desert(ray):arrakis(ray);
 }else c=mix(c,air(c,ray,dep,eye+ray*dep),airWeight);
 if(t>=30.)c=sandInAir(c,ray,dep);
 if(t>=24.4&&t<30.)c+=plume(ray,dep);
 vec3 source=t>=30.?light:normalize(vec3(-.827,.145,.55));
 float sunZ=dot(source,F);
 if(sunZ>.28){
   vec2 sp=q-vec2(dot(source,R),dot(source,U))*lens/size/sunZ;
   float da=length(sp*size/size.y);
   vec3 tint=t>=30.?vec3(1.,.53,.21):vec3(1.,.82,.59);
   float vis=(sky?1.:.018)*S(.28,.83,sunZ)*(t<30.?S(10.,10.64,t):.56);
   c+=tint*vis*(.27*bell(da*5.)+.044*exp(-da*2.4)+.24*bell(sp.y*385.)*exp(-abs(sp.x)*4.9));
 }
 if(t>37.2){
   vec3 door=vec3(-930.,-220.,115.)-eye;
   vec2 e=q-vec2(dot(door,R),dot(door,U))*lens/(size*max(1.,dot(door,F)));
   float width=S(37.2,42.4,t);
   c+=vec3(1.,.52,.138)*width*(.36*bell(e.x*17.)*bell(e.y*5.8)+.19*bell(e.x*6.)*bell(e.y*4.));
 }
 c*=mix(1.16,.747,S(27.6,31.,t));

if(t>27.2&&t<34.){
  float k=bell((t-30.)*1.54);
  vec2 drift=q*size*(2./size.y);
  float lapse=t-30.;
  vec2 coord=drift*exp(-.83*lapse)+vec2(9.3+.046*lapse,.81*lapse);
  float close=fb(drift*(4.4*exp(-1.27*lapse))+vec2(66.3+.23*lapse,-23.7+2.11*lapse));
  float v=fb(coord*2.+vec2(10.8+.094*lapse,-16.5+.47*lapse));
  float u=fb(coord*6.+v*3.4-t*.21);
  float opacity=S(.1,.73,k*1.53+.53*(u-.67)+.52*(v-.59)+.22*(1.-S(30.,34.,t)))*S(27.2,28.25,t)*(1.-S(32.6,34.,t));
  vec3 storm=mix(vec3(.5,.179,.054),vec3(1.47,.84,.32),sat(v+u-.49));
  storm*=.81+.43*close;
  c=mix(c,storm,max(opacity,1.-S(.037,.21,abs(lapse))));
  c=mix(c,storm*.72,S(.44,.89,close)*S(28.6,29.81,t)*(1.-S(30.2,31.32,t)));
 }

c*=1.-S(41.19,41.99,t);
 vec2 gate=q*size/lens;
 c*=.97*mix(1.,1./sq(1.+dot(gate,gate)*.48),.62);


 c=clamp((c*(2.51*c+.03))/(c*(2.43*c+.59)+.14),0.,1.);
 c=c*vec3(.997,.994,.994)+vec3(.002,.004,.007)*bell(c.r*8.);
 c=pow(c,vec3(.4545));
 c=mix(c,vec3(dot(c,vec3(.25,.67,.08))),.29);
 c=smoothstep(vec3(.035),vec3(1.095),c)*.51+.49*c;
 float grain=fract(52.982*fract(dot(gl_FragCoord.xy+floor(t*30.)*4.1,vec2(.06711056,.00583715))));
 c+=vec3(.0,.009,.027)*(1.-c.r)+.016*(grain-.5);
 c=preview?stripToUV(c,elapsed,source,grain):makeFilm(c,ray,dep,grain);
 color=vec4(c*(1.-S(41.62,41.998,t)),1.);
}
