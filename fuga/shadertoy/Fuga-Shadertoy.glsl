// ALJIBE II / FUGA
// A study of the Di-Octo kinetic sculpture by Anthony Howe.
// Fragment edition for Shadertoy. 36 seconds, Image only, no channels.
#define S smoothstep
const float PI=3.14159265359, TAU=6.28318530718, WATER=-2.3;
vec2 res;
vec2 cs(float a){return vec2(cos(a),sin(a));}
float sat(float a){return clamp(a,0.,1.);}
float sq(float v){return v*v;}
float pow4(float v){return sq(v*v);}
float minRes(){return min(res.x,res.y);}

mat3 gimbal(float yaw,float tilt,float bank){
 vec2 a=cs(yaw),e=cs(tilt),b=cs(bank);
 vec3 z=vec3(a.y*e.x,e.y,a.x*e.x),x=vec3(a.x,0,-a.y);
 vec3 y=cross(z,x);
 return mat3(x*b.x-y*b.y,y*b.x+x*b.y,z);
}
float bell(float x,float spread){return exp(-sq(x/spread));}

float hash12(vec2 v){
 vec3 p=fract(v.xyx*vec3(.1031,.11369,.13787));
 p+=dot(p,p.yzx+19.19);
 return fract((p.x+p.y)*p.z);
}

float noise2(vec2 p){
 vec2 a=floor(p),t=fract(p);
 t=t*t*(3.-2.*t);
 return mix(mix(hash12(a),hash12(a+vec2(1,0)),t.x),
 mix(hash12(a+vec2(0,1)),hash12(a+1.),t.x),t.y);
}

float fbm(vec2 p){
 mat2 m=mat2(1.66,1.22,-1.22,1.66);
 float v=.53*noise2(p);
 p=m*p;v+=.264*noise2(p);
 p=m*p;v+=.132*noise2(p);
 return v+.072*noise2(m*p);
}

// Monotone Hermite track. The first and last 0.45 s are a single orbit.
vec3 cmSlope(vec3 x,vec3 y){
 return 2.*x*y/mix(vec3(1.),x+y,greaterThan(x*y,vec3(0.)))*step(vec3(0.),x*y);
}

vec3 cmCurve(float t,vec4 a,vec4 b,vec4 c,vec4 d){
 float h=c.x-b.x,u=sat((t-b.x)/h),v=1.-u;
 vec3 m=(c.yzw-b.yzw)/h;
 vec3 l=cmSlope(m,(b.yzw-a.yzw)/max(.01,b.x-a.x));
 vec3 r=cmSlope(m,(d.yzw-c.yzw)/max(.01,d.x-c.x));
 return mix(b.yzw,c.yzw,u*u*(3.-2.*u))+h*u*v*(v*l-u*r);
}

vec3 cmFlight(float t){
 vec4 b=vec4(7.2,-5.46,0.,1.249),a=b,c=vec4(7.85,-5.25,0.,1.23),d=vec4(8.6,-4.43,-.017,1.204);
 if(t>=7.85){a=b;b=c;c=d;d=vec4(9.39,-2.81,-.075,1.065);}
 if(t>=8.6){a=b;b=c;c=d;d=vec4(10.12,0.,-.112,.84);}
 if(t>=9.39){a=b;b=c;c=d;d=vec4(11.48,5.32,.36,.782);}
 if(t>=10.12){a=b;b=c;c=d;d=vec4(13.36,15.55,1.5,.682);}
 if(t>=11.48){a=b;b=c;c=d;d=vec4(15.8,31.,1.27,.76);}
 if(t>=13.36){a=b;b=c;c=d;d=vec4(17.95,37.6,-.109,.825);}
 if(t>=15.8){a=b;b=c;c=d;d=vec4(19.1,39.44,-.21,.946);}
 if(t>=17.95){a=b;b=c;c=d;d=vec4(20.63,40.63,-.018,1.004);}
 if(t>=19.1){a=b;b=c;c=d;d=vec4(21.94,41.13,0.,1.02);}
 if(t>=20.63){a=b;b=c;c=d;d=vec4(23.1,41.65,.002,.94);}
 if(t>=21.94){a=b;b=c;c=d;d=vec4(23.88,42.57,.169,.86);}
 if(t>=23.1){a=b;b=c;c=d;d=vec4(25.04,46.,.488,.718);}
 if(t>=23.88){a=b;b=c;c=d;d=vec4(26.52,53.86,.07,.643);}
 if(t>=25.04){a=b;b=c;c=d;d=vec4(28.45,69.,-1.61,.618);}
 if(t>=26.52){a=b;b=c;c=d;d=vec4(29.,65.7,-1.28,.632);}
 if(t>=28.45){a=b;b=c;c=d;d=vec4(30.,53.8,-.42,.71);}
 if(t>=29.){a=b;b=c;c=d;d=vec4(30.65,47.84,-.05,.82);}
 if(t>=30.){a=b;b=c;c=d;d=vec4(31.05,46.,0.,.885);}
 if(t>=30.65){a=b;b=c;c=d;d=vec4(31.6,43.78,0.,.941);}
 if(t>=31.05){a=b;b=c;c=d;d=vec4(32.4,40.88,0.,1.047);}
 if(t>=31.6){a=b;b=c;c=d;d=vec4(33.28,38.4,0.,1.1);}
 if(t>=32.4){a=b;b=c;c=d;d=vec4(34.34,36.25,0.,1.166);}
 if(t>=33.28){a=b;b=c;c=d;d=vec4(35.55,36.,0.,1.2);}
 if(t>=34.34){a=b;b=c;c=d;d=vec4(35.55,36.,0.,1.2);}
 return cmCurve(t,a,b,c,d);
}

vec3 cmOrbit(float t){
 vec4 a=vec4(-1.65,-83.,10.364,-2.097),b=vec4(0.,-48.,10.54,-2.108),c=vec4(2.6,-13.,8.4,-1.842),d=vec4(5.,0.,6.35,-.685);
 if(t>=2.6){a=b;b=c;c=d;d=vec4(7.8,0.,5.28,.05);}
 if(t>=5.){a=b;b=c;c=d;d=vec4(9.2,3.,4.72,.2);}
 if(t>=7.8){a=b;b=c;c=d;d=vec4(11.,16.,2.88,.235);}
 return cmCurve(t,a,b,c,d);
}

vec3 cmFocus(float t){
 vec4 a=vec4(-1.65,0.,-2.24,1.275),b=vec4(0.,0.,-1.77,1.24),c=vec4(2.6,0.,-1.29,1.31),d=vec4(5.,0.,-.22,1.32);
 if(t>=2.6){a=b;b=c;c=d;d=vec4(7.8,0.,0.,1.23);}
 if(t>=5.){a=b;b=c;c=d;d=vec4(9.2,.075,.02,1.21);}
 if(t>=7.8){a=b;b=c;c=d;d=vec4(11.,.54,.115,1.12);}
 return cmCurve(t,a,b,c,d);
}

float cmEase(float x){
 x=sat(x);
 return x*x*x*(10.+x*(-15.+6.*x));
}

void cameraAt(float t,float aspect,out vec4 cam,out vec4 lens,out vec4 trip,out int mode){
 float a=(TAU/12.)*(t-1.);
 float phase=-2.69-2.*a-.096*sin(a)+.046*sin(4.*a)+.04*(1.-cos(a));
 float wide=sat((aspect-.65)/.35);
 vec3 f=vec3(0.);
 if(t>=7.38&&t<35.55)f=cmFlight(t);
 float s=f.x,fl=f.z*(1.-.06*wide);
 mode=t<7.38||t>=32.65?0:t<10.53?1:t<30.83?2:3;
 lens=vec4(fl,0.,f.y,phase);
 trip=mode==0?vec4(0.,0.,0.,1.):vec4(s,0.,f.y,fl);
 if(mode==1){
  trip.y=(.936*S(7.38,8.64,t)+1.34*S(9.83,10.04,t))*fl/max(-s,.35);
  cam=vec4(0.,0.,-s,0.);
  if(t>=8.12)return;
 }else if(mode==2){
  float drift=S(10.6,13.,t)*(1.-S(15.6,17.8,t));
  float arc=S(15.27,18.21,t)*(1.-S(18.21,20.91,t));
  float last=S(25.14,26.62,t)*(1.-S(29.32,30.34,t));
  vec2 xy=vec2(.43*sin((t-10.)*1.51),.25*cos((t-10.)*1.44))*drift;
  xy+=vec2(2.4,1.08)*arc+vec2(-.38,.38)*last*cs(1.92*t);
  float z=46.-s;
  cam=vec4(xy,z,atan(2.17*arc,max(4.,z)));
  lens.y=atan(arc,max(4.,z));
  return;
 }else if(mode==3){
  trip.y=.934*(1.-S(31.52,32.58,t));
  if(t<=31.6){
   cam=vec4(0.,0.,s-46.,-PI);
   lens.x=f.z*(1.-wide*(.06+.003*S(31.05,31.6,t)));
   trip.w=lens.x;
   return;
  }
 }
 float u=t>30.?t-36.:t;
 vec3 orbit=vec3(-48.+14.6*u-.145*u*u,9.88-.342*u-.035*u*u,
 -2.072+.038*sq(u+.18)+1.26*cmEase((-u-1.5)/4.3));
 vec3 focus=vec3(0.,-1.773+.065*sq(u+.23)+.38*cmEase((-u-1.2)/3.4),
 1.267+.019*u-.067*cmEase((-u-.3)/3.4));
 if(t<8.12){
  float w=cmEase((u-.1)/2.85);
  orbit=mix(orbit,cmOrbit(t),w);
  focus=mix(focus,cmFocus(t),w);
 }else if(t<35.55){
  float v=sat((t-31.6)/3.95),w=cmEase(v);
  orbit=mix(vec3(-180.,46.-s,0.),orbit,w);
  focus=mix(vec3(0.,0.,f.z),focus,w);
  orbit.x=-180.+125.4006375*v*v*(3.-2.*v)-14.7305*3.95*v*v*(1.-v);
 }
 a=radians(orbit.x);
 vec2 xz=cs(a).yx*orbit.y;
 vec2 aim=xz-vec2(focus.x,0.);
 float yaw=focus.x==0.?a:atan(aim.x,aim.y);
 cam=vec4(xz.x,orbit.z,xz.y,yaw);
 lens.x=focus.z*(1.-wide*(.063+.127*sat(-focus.y/1.65)));
 lens.y=atan(orbit.z-focus.y,length(aim));
 if(mode==1){
  float w=S(7.38,8.12,t);
  cam=mix(cam,vec4(0.,0.,-s,0.),w);
  lens.xy=mix(lens.xy,vec2(fl,0.),w);
 }else if(mode==3)trip.w=lens.x;
}

// Spherical caps on paired 2.18-radian arcs. The table stores radial and
// axial offsets from a pivot, followed by the two components of the cap axis.
const vec4 bowls[16]=vec4[16](
vec4(.21093142,-.08770618,.70099828,.71316296),
vec4(.31808944,-.02342126,.58509429,.81096527),
vec4(.40283859,.05358538,.46452338,.88556085),
vec4(.46002969,.13178836,.35320652,.93554538),
vec4(.49981449,.20946483,.24623753,.96920951),
vec4(.5250999,.28337276,.14597289,.98928859),
vec4(.54029717,.36106651,.04088493,.99916386),
vec4(.54602686,.43610093,-.06136509,.99811539),
vec4(.54177968,.50421956,-.15482832,.98794139),
vec4(.53075194,.56698007,-.2421233,.97024549),
vec4(.51380956,.62278337,-.32125428,.94699297),
vec4(.49407277,.6707297,-.39061877,.92055254),
vec4(.47376248,.71030858,-.44900697,.89352825),
vec4(.45397801,.74328656,-.49840124,.86694648),
vec4(.43437375,.77076403,-.54068709,.84122379),
vec4(.41767894,.79042888,-.57221457,.82010395));

// Radius, attachment site and strip width for each stamping.
const vec4 seats[16]=vec4[16](
vec4(.114,.12365651,.01556431,.02640865),
vec4(.103,.22583737,.0540298,.02157317),
vec4(.093,.31095918,.10873677,.01758048),
vec4(.082,.37415475,.16883455,.01451674),
vec4(.072,.42180714,.23239217,.01202935),
vec4(.063,.45571623,.29571765,.0100289),
vec4(.054,.48063438,.36486724,.00822605),
vec4(.047,.49472156,.43379588,.00673188),
vec4(.04,.49899906,.49803275,.00556297),
vec4(.034,.49544363,.55846941,.00463661),
vec4(.028,.48570606,.61341425,.00393115),
vec4(.023,.47184051,.66138083,.00342054),
vec4(.019,.45608022,.70146439,.00307158),
vec4(.016,.43963352,.73505797,.00283727),
vec4(.013,.42311233,.76353158,.0026839),
vec4(.01,.40923187,.78453507,.0026));
const float INF=10000.;
struct Hit {float d; vec3 n; float lip; float mat; float ao;};
void rod(vec3 o,vec3 d,vec3 a,vec3 b,float r,float m,inout Hit h){
 vec3 e=b-a,u=o-a;
 float de=dot(d,e),ee=dot(e,e),do0=dot(d,u);
 float f=sat((dot(e,u)-de*do0)/max(.00000001,ee-de*de));
 vec3 q=u-f*e;
 float t=de*f-do0;
 vec3 p=q+t*d;
 float g=r*r-dot(p,p);
 if(g>0.){
  float k=sqrt(g);
  t-=k;
  if(t>.026&&t<h.d)h=Hit(t,(p-k*d)/r,0.,m,1.);
 }
}

// Reject whole bearing assemblies before testing the 18 x 2 x 16 cups.
Hit octo(vec3 eye,vec3 ray,float phase,bool stand,float limit){
 Hit h=Hit(min(limit,INF),vec3(0.,1.,0.),0.,-1.,1.);
 float t=clamp(-dot(eye,ray),0.,h.d);
 vec3 p=eye+ray*t;
 if(dot(p,p)>5.64)return h;
 if(stand){
  for(int i=0;i<7;i++){
   float a=float(i)/7.,b=a+1./7.;
   vec3 s=vec3(0.,-.963-1.28*a,.21*sin(1.71*a));
   vec3 e=vec3(0.,-.963-1.28*b,.21*sin(1.71*b));
   rod(eye,ray,s,e,.046+.084*b*b,2.,h);
  }
 }
 if(dot(p,p)>3.88)return h;
 vec2 spin=cs(phase);
 mat2 wheel=mat2(spin,vec2(-spin.y,spin.x));
 for(int k=0;k<18;k++){
  vec3 R=vec3(cs(float(k)*TAU/18.),0.),T=vec3(-R.y,R.x,0.);
  vec3 op=eye-R;
  float b=-dot(op,ray);
  if(b<-.951||b>h.d+.951)continue;
  vec3 nearP=op+ray*b;
  float r2=dot(nearP,nearP);
  if(r2>.903)continue;
  float slope=dot(ray,T), offset=abs(dot(nearP,T));
  if(offset>.173+abs(slope)*sqrt(.903-r2))continue;
  if(r2<.054){
   rod(eye,ray,R-.149*T,R+.149*T,.032,1.,h);
   rod(eye,ray,R-.024*T,R+.024*T,.044,1.,h);
   for(int j=-1;j<=1;j+=2){
    vec3 m=float(j)*T;
    rod(eye,ray,R+.104*m,R+.131*m,.046,1.,h);
    rod(eye,ray,R+.132*m,.985*R+.176*m,.024,1.,h);
    rod(eye,ray,.936*R+.121*m,.912*R+.176*m,.015,1.,h);
   }
  }
  if(offset>.116+abs(slope)*sqrt(.903-r2))continue;
  mat3 frame=mat3(R,vec3(0.,0.,1.),T);
  vec3 u=op*frame,v=ray*frame;
  u.xy=u.xy*wheel; v.xy=v.xy*wheel;
  for(int j=0;j<2;j++){
   vec3 o=u*(j==0?1.:-1.),d=v*(j==0?1.:-1.);
   vec3 inv=1./(d+vec3(1.e-9));
   vec3 halfBox=vec3(.371,.56,.115)*abs(inv);
   vec3 at=(vec3(.327,.34,0.)-o)*inv;
   vec3 lo=at-halfBox,hi=at+halfBox;
   if(max(max(lo.x,lo.y),max(.026,lo.z))>min(min(hi.x,hi.y),min(h.d,hi.z)))continue;
   vec3 prev=vec3(0.); float old=h.d;
   for(int i=0;i<16;i++){
    vec4 pad=seats[i],plate=bowls[i];
    float rad=pad.x;
    vec3 weld=vec3(pad.yz,0.);
    float c0=dot(weld-o,d);
    if(abs(o.z+c0*d.z)<.142+.22*abs(d.z)){
     rod(o,d,prev,weld,max(.0034,.58*pad.w),1.,h);
     vec3 ax=vec3(plate.zw,0.);
     vec3 l=o-vec3(plate.xy,0.)-ax*(1.6155494*rad);
     float z=-dot(d,l);
     vec3 q=l+z*d;
     float g=3.61*rad*rad-dot(q,q);
     if(g>=0.){
      // Keep the nearer valid root on the clipped spherical surface.
      float k0=sqrt(g);
      float w=dot(q,ax),m=dot(d,ax)*k0;
      float side=w-m<=-1.6155494*rad?-1.:1.;
      float depth=z+side*k0;
      float l0=-(w+side*m)/rad;
      if(depth>.026&&depth<h.d&&l0>=1.615548){
       vec3 N=(q+side*k0*d)/(1.9*rad);
       float rr=sqrt(max(0.,3.61-l0*l0));
       h=Hit(depth,N,S(.91,1.,rr),0.,(.72+.28*float(i)/15.)*(.76+.24*rr));
      }
     }
    }
    prev=weld;
   }
   if(h.d<old){
    h.n.xy=wheel*h.n.xy;
    h.n=frame*(h.n*(j==0?1.:-1.));
   }
  }
 }
 return h;
}

vec3 steel(Hit h,vec3 eye,vec3 d,float tm,bool inFlight){
 vec3 p=eye+d*h.d, n=normalize(h.n);
 float face=dot(n,-d);
 n*=face<0.?-1.:1.;
 vec3 r=reflect(d,n);
 float fres=pow4(1.-abs(face));
 vec3 key=normalize(vec3(-.66,.847,.40));
 vec3 ice=vec3(.582,.765,.94),gold=vec3(1.,.599,.288);
 float a=atan(r.x,r.z),high=S(.23,.84,r.y);
 float hot=pow4(sat(r.z));
 float slot=pow4(.5+.5*cos(24.*a));
 vec3 sky=mix(vec3(.014,.031,.051),vec3(.21,.38,.57),high);
 sky+=vec3(1.,1.31,1.48)*S(.61,.88,r.y)*2.82;
 sky+=mix(ice,gold,hot)*(.22+.95*slot)*(.16+1.12*bell(r.y-.16,.121)+.47*bell(r.y+.035,.043));
 sky+=gold*(.22+slot)*hot*(.47+1.93*bell(r.y-.12,.18));
 sky+=ice*pow4(sat(-r.y))*.47;
 sky+=vec3(1.,.82,.54)*pow(sat(dot(r,normalize(vec3(-.61,.09,.812)))),55.)*3.;
 float ao=h.ao*(.55+.45*S(.10,.52,length(p.xy)));
 float sun=sat(dot(n,key)),vis=.22+.78*sun;
 float room=.35+.65*S(-1.65,.72,p.y+.62*sun);
 vec3 c=(sky*vec3(.59,.67,.74)*(.29+.71*vis)*room+.058*ice+sun*.131*gold)*ao;
 c+=ice*(.038+.035*n.y)+ice*fres*(.23+.47*vis);
 c+=.24*gold*hot*sat(d.z)+.06*ice*sat(n.y);
 if(h.mat==0.)c+=h.lip*(.13+.31*sun)*mix(ice,gold,sun);
 if(h.mat==1.)c*=vec3(.72,.68,.57);
 if(h.mat==2.)c=.005+vec3(.015,.034,.041)*(.13+.49*sun+.2*n.y)+sky*.008;
 if(inFlight){
  vec3 ink=.5+.5*cos(.65*tm+vec3(1.,3.,5.)+5.2*abs(face)+r.z*2.);
  c=(c*(.76+ink*.54)+.27*ink*fres)*exp(-.0068*sq(max(0.,eye.z-7.)))+vec3(.001,.005,.011);
  float fog=S(11.,30.,eye.z);
  c=mix(c,vec3(.012,.033,.068),fog)+mix(vec3(.24,.69,.88),vec3(.96,.18,.32),.5+.5*sin(4.7*p.y+1.8*p.x-1.7*tm))*(.065+.17*fres)*fog*(1.-fog)*3.2;
 }
 return c;
}
const vec3 ciGold=vec3(1.,.37,.08),ciIce=vec3(.51,.81,1.);
float ciRep(float x,float d){return abs(fract(x/d+.5)-.5)*d;}
float ciLine(float x,float r,float aa){return sat((abs(r)+aa*.5-abs(x))/aa)*min(1.,2.*r/aa);}

float ciFar(vec2 o,vec2 d,float r){
 float k=max(dot(d,d),1e-6),b=dot(o,d);
 return (sqrt(max(0.,b*b+k*(r*r-dot(o,o))))-b)/k;
}

void ciBox(vec3 o,vec3 d,vec3 b,vec2 u,float id,inout vec4 hit){
 mat2 rot=mat2(u.x,-u.y,u.y,u.x);
 o.xz*=rot;d.xz*=rot;
 vec3 inv=1./(d+vec3(1e-8)),c=-o*inv,h=b*abs(inv);
 vec3 lo=c-h,hi=c+h;
 float t=max(max(lo.x,lo.y),lo.z);
 if(t>0. && t<min(hit.x,min(hi.x,min(hi.y,hi.z)))){
  vec2 n=rot*(step(t,lo.xz)*(-sign(d.xz)));
  hit=vec4(t,n,id);
 }
}

vec3 ciRoom(vec3 o,vec3 d,inout vec4 hit){
 const vec3 tier[11]=vec3[11](vec3(14.28,3.75,1.8),vec3(13.4,7.48,2.05),vec3(12.45,10.7,1.05),vec3(6.2,12.5,1.2),vec3(5.8,11.32,4.48),vec3(11.2,-2.31,.31),vec3(15.37,-1.24,2.59),vec3(14.13,1.28,.37),vec3(15.06,2.84,.37),vec3(15.14,5.28,1.32),vec3(17.74,8.91,2.99));
 for(int i=0;i<15;i++){
  vec3 g=tier[min(i,10)];
  if(i>=11)g=vec3(11.7,-2.,.19)+vec3(.51,.19,0)*float(i-11);
  float t=ciFar(o.xz,d.xz,g.x);
  float a=(g.y-o.y)/(d.y+1e-8),b=a+g.z/(d.y+1e-8);
  float f=max(t,min(a,b));
  if(f<min(hit.x,max(a,b)) && f>0. && length(o.xz+f*d.xz)<(i==4?6.65:18.)){
   hit=vec4(f,f>t?vec2(0):-(o.xz+d.xz*f)/g.x,float(i));
  }
 }
 for(int i=0;i<5;i++){
  float n=i<2?24.:i==2?72.:i==3?50.:48.;
  float r=i<2?13.6:i==2?16.55:i==3?25.:11.;
  vec2 p=o.xz+ciFar(o.xz,d.xz,r)*d.xz;
  float q=atan(p.x,p.y)*n/TAU;
  float k=floor(q)+(i==1?sign(fract(q)-.5):0.);
  vec2 u=cs((k+.5)*TAU/n);
  float h=mod(k,3.)==1.?1.:0.;
  vec3 b=vec3(.58+.31*h,7.18,2.15+.33*h);
  r=14.2-.58*h;
  if(i==2){b=vec3(.145,6.52,.835); r=16.55;}
  if(i==3){b=vec3(1.21,6.+5.*hash12(u),2.3); r=25.;}
  if(i==4){b=vec3(.111,.72,4.45);r=10.33;}
  ciBox(o-vec3(u.y*r,i==3?b.y+WATER:i==4?11.78:4.903,u.x*r),d,b,u,20.+float(i),hit);
 }
 if(hit.w<0.)return vec3(.65,1.3,1.8)+vec3(4.,1.37,.2)*pow4(sat(d.z));
 vec3 p=o+hit.x*d;
 float h=p.y-WATER,r=length(p.xz),a=atan(p.x,p.z),aa=max(.001,hit.x/minRes());
 vec2 e=p.xz/r,f=hit.yz;
 float up=1.-step(.5,dot(f,f));
 vec3 n=vec3(f.x,-sign(d.y)*up,f.y);
 vec2 uv=up>.5?p.xz:vec2(dot(p.xz,vec2(f.y,-f.x))+a*step(hit.w,19.)*14.,h);
 float sun=pow4(sat(e.y)),strata=.34+.3*hash12(floor(uv*vec2(2.,3.5)))+.51*fbm(uv*vec2(7.,2.2))+.14*noise2(uv*vec2(48.,1.8));
 float face=sat(-dot(f,e)),lit=sat(dot(n,vec3(.48,.39,.91)));
 vec3 c=vec3(.011,.018,.022)*(.47+abs(f.x)*.33);
 c+=vec3(.027,.047,.053)*face*(1.-S(9.3,14.,r));
 c+=vec3(.025,.043,.066)*(.34+sat(dot(n,vec3(-.52,.79,.32))))*S(3.7,13.2,p.y);
 c+=ciIce*.064*lit*lit*S(.2,5.,h);
 c+=vec3(.14,.19,.21)*sat(n.y)*.56;
 c*=mix(.12,1.,S(.4,2.,h))*(.42+.58*S(.01,.6,abs(dot(n,vec3(.84,.49,-.24)))));
 c+=vec3(.94,.33,.077)*sun*(.58*S(.21,.95,dot(n,vec3(-.71,.17,.67)))+.04*S(1.,6.4,p.y+3.*sin(5.*a))+.13*S(.72,.99,cos(24.*a-.047*p.y+.2)));
 c*=strata*(.61+.72*fbm(uv*vec2(3.5,.4)));
 if(hit.w<20.){
  float ix=ciRep(a+.041,TAU/216.),v=.5+.5*cos(4.*a+.69);
  if(hit.w==0.)c=c*.40+vec3(.039,.01,.006)*up;
  if(hit.w==1.)c+=vec3(.031,.011,.006)*up;
  if(up<.5)c+=vec3(1.,.51,.26)*(ciLine(p.y-1.38,.024,aa)+ciLine(p.y-4.08,.014,aa)+(hit.w==1.?ciLine(p.y-7.517,.011,aa):0.))*(.25+2.65*step(ix,.003))*(.215+v);
  if(hit.w==6. && up<.5)c+=vec3(.98,.54,.24)*.91*ciLine(length(vec2(ix*5.4,ciRep(h,.108))),.013,aa)*step(.66,hash12(floor(vec2(a*34.377+.5,h/.108+.5))));
  if(h<1.06 && hit.w!=4.)c+=ciGold*(.135*ciLine(ciRep(a,TAU/144.)*12.,.013,aa)+.12*ciLine(ciRep(h-.109,.19),.009,aa)*S(.44,.78,sin(24.*a)));
 }else if(face>.9 && r<13.){
  float x=abs(uv.x);
  c*=.66+.32*S(.12,.62,x);
  c+=ciGold*.91*ciLine(x,.006,aa)*bell(h-.67,.48);
 }
 float hot=pow(sat(dot(d,normalize(vec3(-.29,.02,1.)))),6.);
 c=mix(c,mix(vec3(.033,.067,.096),vec3(.58,.189,.025),hot),1.-exp(-.003*hit.x));
 c+=vec3(.086,.035,.012)*(pow(hot,6.)+.22*hot);
 vec2 q=o.xz-o.y*vec2(.315,-.19),v=d.xz-d.y*vec2(.315,-.19);
 float k=clamp(-dot(q,v)/(dot(v,v)+.001),0.,hit.x);
 c+=vec3(.013,.025,.035)*exp(-dot(q+v*k,q+v*k)*.213)*S(-3.5,2.2,o.y+d.y*k);
 c+=vec3(.007,.012,.014)*S(1.2,5.,h)*(.4+.6*face);
 return c;
}

vec3 ciDeck(vec3 o,vec3 d,inout vec4 hit){
 vec2 u=normalize(vec2(1.,.145));
 ciBox(o-vec3(0,WATER+.026,0),d,vec3(11.9,.026,.109),u,31.,hit);
 float k=dot(d.xz,d.xz)+1e-8,b=dot(o.xz,d.xz),q=b*b-k*dot(o.xz,o.xz);
 const vec2 ring[5]=vec2[5](vec2(.858,.027),vec2(.815,.057),vec2(.65,.084),vec2(.42,.11),vec2(.288,.171));
 for(int i=0;i<5;i++){
  vec2 r=ring[i];
  float f=q+k*r.x*r.x;
  if(f<0.)continue;
  float t=(-b-sqrt(f))/k,y=(WATER+r.y-o.y)/(d.y+1e-8);
  float z=d.y>0.?t:max(t,y);
  if(z>0. && z<hit.x && (d.y>0.?z<y:z<(-b+sqrt(f))/k))hit=vec4(z,0,z==t?1.:0.,30.);
 }
 // Silhouettes along the causeway.
 if(d.y<0. && b*b-k*(dot(o.xz,o.xz)-18.)>0.){
  const vec2 group[8]=vec2[8](vec2(.945,.02),vec2(-1.018,-.052),vec2(-1.058,-.05),vec2(1.83,.01),vec2(-2.46,.02),vec2(3.18,-.03),vec2(-3.84,.04),vec2(3.22,-.028));
  for(int i=0;i<8;i++){
   vec2 m=mat2(u.x,-u.y,u.y,u.x)*group[i]-o.xz;
   float t=dot(m,d.xz)/k;
   if(t<=0. || t>=hit.x)continue;
   float v=(o.y+t*d.y-WATER-.052)/.05;
   float x=length(m-t*d.xz)/.05;
   if(v<0. || v>1.)continue;
   float shape=v<.43?.063-abs(x-(.11-.11*v)):v<.85?.163-x:.077-length(vec2(x,v-.923));
   if(shape>0.){
    hit=vec4(t,0.,0.,32.);
    return vec3(.008,.014,.017)+.02*ciIce*exp(-shape*22.)+vec3(.52,.053,.007)*float(i==0 && v>.34 && v<.84);
   }
  }
 }
 if(hit.w<0.)return vec3(0.);
 vec3 p=o+d*hit.x;
 float r=length(p.xz),a=atan(p.x,p.z),aa=max(.001,hit.x/minRes());
 vec3 c=vec3(.031,.062,.067)*(.72+.4*noise2(p.xz*19.));
 c*=mix(.085,1.,S(.25,.4,r))*(.21+.79*step(length(hit.yz),.1));
 if(hit.w==30.){
  c+=vec3(1.,.55,.24)*(.41*ciLine(r-.631,.003,aa)+.41*ciLine(r-.778,.004,aa)+.31*ciLine(r-.381,.002,aa)+.57*ciLine(r-.586,.026,aa)*ciLine(ciRep(a,TAU/180.)*r,.0022,aa));
 }else{
  float x=abs(dot(u.yx,p.xz));
  float stud=ciRep(r-.913,.313);
  c+=ciGold*(ciLine(p.y-WATER-.042,.0025,aa)*step(.096,x)*.65
  +ciLine(length(vec2(stud,x-.102)),.006,aa)*3.6);
  c+=vec3(.72,.14,.006)*bell(stud,.045)*bell(x-.102,.035)*.1;
  c+=ciGold*ciLine(x-.1,.0026,aa)*step(.18,fract(r*3.195))*(.68+2.5*ciLine(ciRep(r-.913,.313),.005,aa));
 }
 return c;
}

vec3 cistern(vec3 ro,vec3 rd,out float depth,out vec3 mr,out float fr){
 mr=rd;fr=0.;
 float t=(ro.y-WATER)/max(-rd.y,1e-6);
 vec4 hit=vec4(min(t,100.),0.,0.,-1.);
 vec3 c=vec3(0);
 if(rd.y<0.)c=ciDeck(ro,rd,hit);
 vec2 w=ro.xz+rd.xz*t;
 float r=length(w);
 bool wet=rd.y<0. && r<11.2 && hit.w<0.;
 float aa=max(.001,t/minRes()),eps=aa/max(-rd.y,.001),rough=0.;
 vec3 origin=ro;
 if(wet){
  depth=t;
  rough=.28+.72*S(.32,.74,fbm(w*vec2(.36,.85)));
  vec2 slope=vec2(noise2(w*vec2(32.,18.)),noise2(w*vec2(9.,36.)))-.5;
  slope+=vec2(.24,.09)*cos(dot(w,vec2(28.,18.)))+vec2(.08,.33)*cos(dot(w,vec2(8.,57.)));
  slope*=.022*rough*S(.8,1.7,r)*(1.-.78*S(.03,.60,eps));
  mr=normalize(vec3(rd.x+.41*rd.z*slope.x,abs(rd.y+slope.y),rd.z-.41*rd.x*slope.x));
  fr=.185+.775*pow4(1.+rd.y);
  origin=vec3(w.x,WATER+.00001,w.y);
  hit=vec4(100.,0.,0.,-1.);
  c=ciDeck(origin,mr,hit);
 }
 if(hit.w<0.)c=ciRoom(origin,mr,hit);
 if(wet){
  c=c*vec3(.77,.89,.91)*fr+vec3(.007,.019,.021)*(.62+.82*rough);
  if(hit.w>=30. && hit.x<r-.28)fr=0.;
  float a=atan(w.y,w.x);
  float marks=ciLine(r-2.257,.073,aa)*ciLine(ciRep(a,TAU/360.)*r,.0028,aa)
  +ciLine(r-2.341,.154,aa)*ciLine(ciRep(a,TAU/72.)*r,.0047,aa)
  +ciLine(r-2.473,.289,aa)*ciLine(ciRep(a,TAU/18.)*r,.0057,aa)
  +.42*(ciLine(r-2.162,.006,aa)+ciLine(r-2.119,.0027,aa)+ciLine(r-2.901,.0088,aa));
  float x=ciRep(a,TAU/18.)*r;
  marks+=ciLine(length(vec2(x,r-3.237))-.082,.005,aa)+.24*ciLine(x,.005,aa)*ciLine(r-3.61,.53,aa);
  return c+(vec3(.44,.19,.046)*marks+vec3(.12,.32,.37)*ciLine(r-1.132,.004,aa))*(1.-S(.058,.51,eps));
 }
 depth=hit.x;
 return c;
}

// Two curved, variable-radius passages meeting at the crown.
vec2 axis(float z){
 float u=S(1.,9.,z)*(1.-S(22.,34.,z));
 float v=S(47.,56.,z)*(1.-S(84.,96.,z));
 return u*vec2(1.52*sin(z*.305),1.05*cos(z*.254+.2))+
 v*vec2(1.24*sin(z*.29-.4)+.7*cos(z*.36),1.28*cos(.308*z));
}

vec3 psInk(float h){
 vec3 k=.5+.5*cos(TAU*(h+vec3(.295,.685,.018)));
 return vec3(.029,.019,.036)+k*k*vec3(.98,.72,.92);
}

vec3 psStudio(vec3 r,vec3 c,float h,float t){
 float a=atan(r.y,r.x), l=pow4(.5+.5*sin(4.*a+.21*t+3.*r.z));
 vec3 ice=vec3(.52,.83,1.),sun=vec3(1.,.81,.59);
 vec3 m=mix(c,ice,S(.21,.88,r.y)*.61);
 float e=r.z-.22*cos(3.*a+h);
 return m*((.067+.39*l)*(.42+.48*r.z)+2.57*bell(e,.13)*(.19+l))
 +mix(sun,m,.42)*.71*bell(e-.185,.036)
 +mix(ice,m,.83)*4.6*bell(r.z+.74,.073)*(.27+l)
 +ice*3.*pow4(pow4(sat(dot(r,normalize(vec3(-.56,.84,.36))))))
 +sun*2.9*pow4(pow4(sat(dot(r,normalize(vec3(.36,-.32,.96))))));
}
float psArc(float x){return fract(x+.5)-.5;}

// Overlapping, counter-rotating fans with lenticular scales on each rib.
vec3 psCrown(vec3 o,vec3 d,float t,float stopT,vec3 bg){
 float tm=t-10.,at=TAU*(t-1.)/12.;
 float phase=-2.69-2.*at-.096*sin(at)+.046*sin(4.*at)+.04*(1.-cos(at));
 vec3 c=bg;
 float dist=(47.+o.z)/max(-d.z,.001);
 if(dist>0.&&dist<stopT){
  vec2 q=o.xy+d.xy*dist;
  float r=length(q),a=atan(q.y,q.x);
  float h=r+.43*cos(.79*t+2.04*r)+.29*sin(6.*a+.73*t+1.64*r);
  float k=abs(psArc((h-2.7)*2.97));
  float fog=S(3.,8.,r)*(1.-S(10.,37.,r));
  c+=fog*psInk(.3+.106*t+.36*sin(a*3.+t*.7+r*.23))*(.018+.043*pow4(.5+.5*cos(a*12.+.767*r-.588*t)));
  float ridge=r+.84*sin(3.*a+t-.347*r);
  c+=fog*(.15+psInk(.074*r+.117*t))*.121*bell(psArc(ridge*.61),.036);
  if(r>.91&&r<4.9){
   float b=log(r)*1.27;
   float v=18./TAU*(a+.72*b+.14*sin(3.*a+.7*t)+.26*t);
   float sl=2.*psArc(v);
   float roll=.5+.5*cos(6.*a+4.73*b-1.19*t);
   float rim=bell(abs(sl)-.89,.053)+.27*bell(sl,.074);
   vec3 hue=psInk(.085*r+.122*t+roll*.193+.054*sl);
   float atten=S(.91,1.38,r)*(1.-S(3.,4.9,r))*S(22.,24.83,t);
   c+=hue*atten*(.031+rim*(.134+.35*pow4(roll))+.14*pow4(.5+.5*cos(sl*4.+b*3.37)))*(.38+.62*roll);
  }
  float band=S(2.3,3.1,r)*(1.-S(8.,12.,r));
  c+=band*(.04+.52*bell(k,.063))*(.13+psInk(.28*r+.12*t+.07*cos(2.*a)))*(.29+.71*pow4(.5+.5*cos(6.*a+t+r)));
 }
 for(int i=2;i>=0;--i){
  float z=float(i),w=sin(phase+.88*z),spin=i==1?1.:-1.;
  float k=(46.12+.95*z-.42*w+o.z)/max(-d.z,.001);
  if(k<0.||k>stopT)continue;
  vec2 p=o.xy+k*d.xy;
  float a=atan(p.y,p.x),r=length(p);
  if(r<1.72||r>15.)continue;
  vec3 R=vec3(cs(a),0.),T=vec3(-R.y,R.x,0.);
  float fan=sin(a*3.+tm*.81+z),bend=1.21*w+spin*.93;
  float u=(r-(2.5+.51*z+(.185+.12*z)*w+.106*fan))/(3.36+1.41*z+.68*fan+1.12*cos(tm*1.23+.39*z));
  float h=sin(PI*sat(u));
  float x=psArc((a-u*bend-.18*z-spin*.155*tm)*18./TAU)*TAU/18./(.24*sqrt(max(.0001,h))*(1.21-.35*sat(u)));
  if(abs(x)<1.&&u>0.&&u<1.){
   vec3 n=normalize(vec3(0,0,1)-1.84*x*T-R*(.23+.87*cos(PI*u)*(spin+w)-bend*.78*x));
   float nd=abs(dot(n,d)),pulse=.5+.5*cos(2.18*tm-9.*u+fan+z);
   vec3 pigment=psInk(.15*z+.052*tm+.145*(1.-nd)+.092*fan+.116*u-.071*x*x);
   pigment=mix(pigment,mix(vec3(.013,.71,.91),vec3(1.,.106,.024),.5+.5*sin(tm*.88+z+.64*fan)),.33);
   vec3 spec=psStudio(reflect(d,n),pigment,2.*u,t);
   float rim=bell(abs(x)-.939,.028)+.32*bell(x,.04);
   vec3 coat=.17+.13*cos(8.*x-3.*u)+.04*cos(x*61.+u*13.)+spec;
   c=pigment*(coat+.12*spec*spec+pow4(1.-nd)*.51+rim*(.09+2.*pulse))*(.18+.43*pulse)*(.19+.81*h);
  }
  float ph=phase*.91-z*2.16;
  float v=(r-2.4-.53*z)/(3.45+2.28*z);
  if(v<-.09||v>1.05)continue;
  float slide=spin*1.24+.93*sin(ph);
  float rot=.075*z+.37*tm*spin;
  float wire=TAU/18.*psArc((a-rot-v*slide-.22*sin(ph+3.18*v))*18./TAU)*r;
  if(v>=0.&&v<1.)c+=vec3(.59,.48,.32)*bell(wire,.043);
  float e=1.,j=0.,sc=0.;
  vec2 g=vec2(0);
  for(int m=-1;m<=1;m++){
   float ix=floor(21.*v+.5)+float(m);
   if(ix<0.||ix>21.)continue;
   float h0=ix/21.;
   float beta=rot+h0*slide+.22*sin(ph+3.18*h0);
   float fl=TAU/18.*psArc((a-beta)*18./TAU)*r;
   float size=(.221+.086*z)*(.72+.36*sin(PI*h0))*(1.-.81*h0*h0);
   vec2 xy=vec2(fl,(v-h0)*(3.45+2.28*z))/size;
   float radius=length(xy);
   if(radius<e){e=radius;j=ix;sc=h0;g=xy;}
  }
  if(e<1.&&j>=0.&&j<=21.){
   vec3 n=normalize(vec3(0,0,1)*(.29+sqrt(1.-e*e))+T*g.x+R*(g.y+.49*sin(ph+sc*4.71)));
   float gloss=.5+.5*sin(1.92*tm-sc*8.-z-1.);
   vec3 pig=psInk(-.062*tm+z*.132+sc*.23+.13*abs(dot(n,d)));
   pig=mix(pig,vec3(1.,.59,.273),.17);
   c=(.306+pig)*psStudio(reflect(d,n),pig,ph,t)*(.21+.24*gloss);
   c+=(pig+.06)*(.086+.15*gloss+.12*bell(e-.73,.021)+(.37+1.7*gloss)*S(.837,1.,e));
  }
 }
 return c;
}

float psRad(float z,float m,bool last){
 float a=last?z-46.:z;
 float r=last?2.53+.62*sin(.64*z+.53*m)+.14*cos(1.625*z):1.78+.19*sin(.68*z-1.1*m)+2.47*S(28.,35.,z);
 return mix(1.04,r,S(.76,3.33,a));
}

// Intersect each bent course between adjacent cross-sections.
vec3 passage(vec3 ro,vec3 rd,float t,float s,float bound){
 float m=t-10.,b=max(.001,-rd.z);
 bool last=t>22.9;
 vec3 bg=mix(vec3(.012,.033,.068),vec3(.041,.007,.049),S(22.8,26.,t));
 float hold=S(15.,17.77,t)*(1.-S(22.69,24.47,t));
 bg=mix(bg,vec3(.006,.011,.022),hold);
 vec3 glow=vec3(0.);
 float base=last?46.:0.,z=base+max(0.,floor(-ro.z-base));
 float l=(z+ro.z)/b;
 vec2 pos=ro.xy+l*rd.xy-axis(z);
 float rad=psRad(z,m,last);
 vec3 wall=bg;
 float hit=1.e5;
 if((t<17.32||t>23.24)&&(l<0.||dot(pos,pos)<rad*rad)){
  for(int j=0;j<28;j++){
   if(l>min(24.,bound)||(!last&&z>=35.))break;
   float nz=z+1.;
   float f=(nz+ro.z)/b;
   vec2 np=ro.xy+f*rd.xy-axis(nz);
   float nr=psRad(nz,m,last);
   if(dot(np,np)>nr*nr&&f>0.){
    vec2 v=np-pos;
    float u=nr-rad;
    float c=dot(pos,pos)-rad*rad,q=dot(pos,v)-rad*u,A=dot(v,v)-u*u;
    float root=sqrt(max(0.,q*q-A*c));
    float w=sat(q>0.?-c/max(.000001,q+root):(-q+root)/max(.000001,A));
    pos+=w*v; hit=mix(l,f,w); z=mix(z,nz,w);
    break;
   }
   float edge=length(np)-nr*(.79+.14*sin(nz*1.74+m+np.x*1.23));
   float pulse=pow4(.5+.5*cos(.69*nz-3.17*m+np.x+1.52*np.y));
   float width=.016+.0033*max(f,0.);
   glow+=mix(psInk(.041*nz-.19*m),vec3(1.,.68,.35),.35)*(bell(edge,width)*(.52+1.82*pulse)+.1*bell(edge,.083))*exp(-.016*f*f)*S(.38,2.4,f);
   rad=nr;l=f;z=nz;pos=np;
  }
  if(hit<min(29.,bound)&&hit>.001){
   float a=atan(pos.y,pos.x);
   float coil=last?-.43*z+.67*sin(.42*z)+.55*m:.245*z+.54*sin(.335*z)-.338*m;
   float n=last?12.:18.;
   float phi=(a-coil)*n/TAU;
   float fl=psArc((a-coil)*n/TAU+.28*cos(m-.61*z));
   float v=z*(last?.58:.72)+.23*sin(3.*a+.61*z-1.2*m);
   float u=fract(v+.34*cos(6.*a+.9*z-m));
   float x=psArc(phi+(last?.61:.24)*sin(TAU*v*.5+.85*cos(3.*a))+.28*sin(PI*u))*2.;
   vec3 R=vec3(cs(a),0.),T=vec3(-R.y,R.x,0.);
   vec3 N=normalize(-R+T*(1.63*x+(last?.84:.08)*sin(PI*u))+vec3(0.,0.,.69*cos(PI*u)-.216+.35*sin(1.87*m-.84*z+2.*a)));
   float nd=abs(dot(rd,N)),fres=pow4(1.-nd);
   float phase=.032*z-.082*m+.032+.092*sin(3.*a+.68*m)+.122*nd+.044*x;
   if(last)phase=.021*z-.142*m+.21*nd+.133*cos(3.*a+u*3.)+.097*u;
   float activate=last?1.:S(10.,15.2,t);
   vec3 pigment=mix(vec3(.21,.38,.79)+vec3(.12,-.061,-.18)*sin(.67*z-3.21*m),psInk(phase),activate);
   if(last)pigment.g*=.31;
   else pigment.g*=.84;
   vec3 spec=psStudio(reflect(rd,N),pigment,u*2.,t);
   float beat=pow4(.5+.5*cos(.65*z-3.*u-3.37*m));
   float rim=bell(abs(x)-.93,.026)+.38*bell(x,.033);
   float film=.6+.25*cos(8.*x-3.*u)+.09*cos(18.*x+u)+.026*cos(61.*x+7.*u);
   wall=(spec*(pigment+.25-.23*activate)+spec*spec*(.035+.15*beat)+film*pigment*.22)*S(0.,.39,u);
   wall+=(pigment+.045)*(.22*fres+rim*(.11+1.96*beat));
   wall*=film*(.34+.51*u)*(.61+.61*beat);
   vec3 traceColor=last?psInk(.033*z-.221*m+.154*sin(3.*a)):mix(pigment,vec3(.392,.674,.83),.35);
   wall+=traceColor*(.073+.93*beat)*(bell(fl,.016)+.16*bell(fl+.06,.01));
   wall+=(.12+traceColor)*.61*bell(psArc(z*1.42+.24*sin(6.*a+.511*z)),.019)*pow4(.5+.5*cos(6.*a-3.17*m));
   if(last){
    float e=length(vec2(x*1.27,(u-.41)*2.36));
    wall+=psInk(phase+.38+e*.22)*(.48*bell(e-.48,.043)+.29*bell(e-.61,.019)+1.4*bell(e-.237,.04));
   }
   float steelMix=S(30.85,32.5,t);
   wall=mix(wall,wall.bgr,.077);
   wall=mix(wall,vec3(.63,.84,1.)*dot(wall,vec3(.22,.68,.1))+.2*spec,steelMix*.91);
   wall=mix(bg,wall,exp(-.0048*hit*hit)*S(.21,1.18,hit)*(1.-S(20.,24.,hit)));
  }
 }
 if(bound<1.e3&&bound<hit)return vec3(-1.);
 float opacity=last?S(23.24,24.89,t):1.-S(15.76,17.32,t);
 vec3 c=mix(bg,wall+.31*glow,opacity);
 if(t>12.22&&t<25.44&&(last||hit>20.)){
  float k=(46.+ro.z)/b;
  vec3 petals=psCrown(ro,rd,t,bound,c);
  c=mix(c,petals,(last?1.:S(20.,24.,hit))*S(12.22,16.,t)*(1.-S(24.39,25.44,t))*exp(-.00207*k*k));
 }
 return c;
}

// AgX by Troy Sobotka, polynomial approximation by Benjamin Wrensch (MIT).
vec3 agx(vec3 c){
 c=mat3(.842479062,.042328242,.042375655,.0784336,.878468636,.0784336,.079223745,.079166127,.879142974)*max(c,0.);
 c=clamp((log2(max(c,1e-10))+12.47393)/16.5,0.,1.);
 vec3 a=c*c,b=a*a;
 return 15.5*b*a-40.14*b*c+31.96*b-6.868*a*c+.4298*a+.1191*c-.00232;
}

vec3 grade(vec3 c){
 c=max(agx(c*1.87),0.);
 c=pow(c,vec3(1.61))*1.10;
 float l=dot(c,vec3(.2126,.7152,.0722));
 c=mix(vec3(l),c,1.10)*mix(vec3(.93,1.0,1.06),vec3(1.025,1.0,.955),S(.04,.62,l));
 return clamp(c,0.,1.);
}

// Mirrors roll around the axis without pinning a reflection at the centre.
vec3 prism(vec2 p,float t){
 float cover=S(26.09,27.91,t)*(1.-S(29.,30.68,t));
 float edge=cover*1.41-.22;
 float l=length(p),w=PI/9.;
 float spin=(t-27.)*.755+.51*sin(t*1.83)+l*.53;
 float f=abs(mod(atan(p.y,p.x)+spin,2.*w)-w);
 float angle=f+.98*cos((t-26.2)*1.095)+1.42*l+.57*(t-26.);
 float throat=.094+.026*sin((t-26.)*2.7);
 float k=(1.-S(edge-.13,edge+.18,l))*S(throat,throat+.134,l);
 vec2 sampleUV=.5+cs(angle)*l*minRes()/res;
 vec2 folded=(.5-abs(fract(sampleUV*.5)*2.-1.))*res/minRes();
 return vec3(folded,k);
}

vec3 sceneColor(vec2 p,float t,vec4 cam,vec4 lens,vec4 trip,int mode){
 float s=trip.x;
 vec3 o=cam.xyz;
 vec3 view=normalize(vec3(p,-lens.x));
 vec3 d=gimbal(cam.w,lens.y,lens.z)*view;
 vec3 oT=vec3(0.,0.,-s),dT=d;
 bool portal=mode==2;
 float edge=length(p)-trip.y;
 if(mode==1){
  portal=edge<0.;
  oT.xy=axis(s);
  dT=gimbal(0.,0.,trip.z)*normalize(vec3(p,-trip.w));
 }else if(mode==2){
  float ahead=mix(1.18,1.55,S(46.,56.,s));
  vec2 delta=(axis(s+ahead)-axis(s))*.72/ahead;
  float steer=S(2.,6.,s)*(1.-S(25.,32.,s))+S(46.,52.,s)*(1.-S(82.,86.5,s));
  steer*=1.-S(30.50,30.82,t);
  d=gimbal(cam.w-delta.x*steer,lens.y-delta.y*steer,trip.z)*view;
  o.xy+=axis(s);
  oT.xy=o.xy;
  dT=d;
 }else if(mode==3){
  // Exit through the same aperture, then resume the orbit.
  vec2 at=o.xy-o.z*d.xy/max(.00001,d.z);
  portal=o.z>=0.||(d.z>0.&&length(at)<trip.y);
  oT=vec3(-o.x,o.y,-46.-o.z);
  dT=d*vec3(-1.,1.,-1.);
 }
 float depth=INF,refl=0.;
 vec3 bounce=d;
 vec3 c=vec3(0.);
 if(!portal)c=cistern(o,d,depth,bounce,refl);
 Hit h=Hit(INF,vec3(0.),0.,-1.,1.);
 for(int side=0;side<2;side++){
  if(mode!=2|| (s>10.&&s<47.))h=octo(o,d,lens.w,!portal,depth);
  if(h.mat>=0.){
   c=steel(h,o,d,t,mode==2);
   if(side==1)c=c*vec3(.77,.89,.91)*refl+vec3(.004,.014,.017);
   break;
  }
  if(refl<=0.||side==1)break;
  o+=d*depth;
  d=bounce;
  depth=INF;
 }
 if(portal){
  vec3 through=passage(oT,dT,t,s,h.d);
  if(through.r>=0.)c=through;
 }
 if(mode==1){
  float v=.71+.38*cos(3.*atan(p.y,p.x)-t*1.12);
  c+=S(7.38,7.82,t)*(.079*bell(edge,.055)+.47*bell(edge,.011)+2.42*bell(edge,.0021))*v*vec3(.13,.62,.984);
 }
 if(portal)c*=1.+.18*(1.-S(30.83,31.5,t));
 return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord){
 res=iResolution.xy;
 float t=mod(iTime,36.);
 vec4 cam,lens,j;int mode;
 cameraAt(t,res.x/res.y,cam,lens,j,mode);
 vec2 p=(fragCoord-.5*res)/minRes();
 vec3 c=vec3(0.);
 bool fold=t>26.09&&t<30.68;
 for(int k=0;k<2;k++){
  vec2 off=vec2(.21,.29)*(k==0?1.:-1.)/minRes();
  vec2 q=p+off;
  vec3 alt=vec3(q,0.);
  if(fold)alt=prism(q,t);
  for(int l=0;l<2;l++){
   float weight=l==0?1.-alt.z:alt.z;
   if(weight<.0001)continue;
   vec3 a=sceneColor(l==0?q:alt.xy,t,cam,lens,j,mode);
   c+=.5*weight*min(a,vec3(9.));
  }
 }
 vec2 q=fragCoord/res-.5;
 c=max(c,0.);
 c+=.39*c/(c+1.4);
 c*=1.05-.93*dot(q,q);
 c=clamp((grade(c)-.044)*1.07,0.,1.);
 c+=(hash12(fragCoord)-.5)*.016;
 fragColor=vec4(c,1.);
}
#undef S
