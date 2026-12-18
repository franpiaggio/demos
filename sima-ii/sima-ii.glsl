// S I M A   I I    /    C O N J U N C I Ó N        40 s
// One continuous shot. Shadertoy Image, no channels or external data.
// The player defines SIMA_CAMERA and provides uniform vec2 uLook.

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
float crystal=0.;
float span(float a,float b,float c,float d,float t){
 return st(a,b,t)*(1.-st(c,d,t));
}
void prepare(){
 when=mod(iTime,40.);
 phase=when*TAU/40.;
 float t=when;
 // Ten 3.2-unit bays, two complete periods of the motes.
 road=.33*t+6.6*st(5.,14.,t)+5.1*st(17.,26.,t)+7.1*st(22.,34.,t);
 drift=sin(phase);
 float mouth=span(1.,8.,10.,15.,t);
 crystal=span(8.1,13.5,15.5,20.5,t);
 float bend=span(15.,22.,28.5,35.,t);
 float fall=span(23.,30.,31.,39.,t);
 iris=.91*span(2.1,9.,10.,15.,t)+.77*span(16.,20.3,24.,30.,t)+.39*span(30.,34.,34.,39.,t);
 peak=.92*span(3.,9.8,10.,13.,t)+span(15.,21.7,26.,34.,t);
 part=st(6.68,10.95,t);
 after=span(19.5,26.,28.,36.,t);
 disrupt=.77*crystal+.9*fall;
 spin=.24+.174*sin(phase+.77)-.816*mouth+.94*crystal-1.1*bend+.81*fall-PI*st(20.,36.,t);
 twist=.166+.242*mouth-.086*drift-.344*crystal-.433*after+.174*fall;
 width=2.74+.164*cos(phase+.41)+.42*crystal+.18*iris+.29*bend+.27*fall;
 float angle=mix(PI*.475,PI*.16,iris);
 mirror=vec2(-sin(angle),cos(angle));
 roll1=rot(-.512+.263*sin(phase-.7)+.644*mouth-.53*crystal+.55*bend+1.08*fall);
 roll2=rot(.092+.167*iris+.122*cos(phase+.8)-.251*after-.29*crystal);
 lumen=.15+.85*peak+.26*crystal;
 axis=rot(-.79+.25*drift+1.07*span(5.1,10.9,13.,20.,t));
}
mat3 rx(float a){
 float c=cos(a),s=sin(a);return mat3(1,0,0,0,c,s,0,-s,c);
}
mat3 ry(float a){
 float c=cos(a),s=sin(a);return mat3(c,0,-s,0,1,0,s,0,c);
}
mat3 rz(float a){
 float c=cos(a),s=sin(a);return mat3(c,s,0,-s,c,0,0,0,1);
}

// Expansion and collapse of the second eclipse.
float radiusAt(float t){
 return .866+1.13*span(28.46,31.07,31.07,31.98,t)-.553*span(31.1,31.99,31.99,33.26,t);
}
float waveRadius(float t){
 float dt=max(.0,t-31.62);
 return .36+2.59*dt+1.19*dt*dt;
}

// Seven local folds form the stone. The closest approach in the orbit
// controls the patina. Two intermediate planes mark the copper seams.
// @approx The final step is damped for the twist around the optical axis.
float cathedral(vec3 p){
 // The normal to this mirror turns through the first quadrant.
 // Successive folds tighten the passage.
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
 float charge=lumen*bell((p.z+3.+3.*sin(phase*2.))/.8);
 float fire=bell((p.z+8.2-road)/1.36)*st(2.,5.,when)+1.6*bell((p.z+17.4-road)/1.72)*st(15.,19.,when);
 fire+=bell((p.z+28.3-road)/1.46)*1.12;
 charge+=fire*2.;
 col+=vec3(1.,.285,.093)*fire*(.016+.195*sq(ao))*cut*sun;
 col+=steel*(.017+.21*cut)*sq(ao)*crystal*sun;
 col+=fil*vec3(1.,.468,.106)*(.013+.37*sq(1.-ao))*(.01+3.5*charge);
 float oxid=fbm(p.xy*2.7+p.z*.6);
 col*=.36+1.15*oxid;
 float sparkle=st(.18,.8,sa)*st(.31,.78,occ);
 col+=gold*.16*bell((mt.x-.341)*79.)*sparkle*(1.-soft);
 col*=.76+.24*st(.16,.8,sa);
 float shell=abs(length(p+vec3(0.,0.,40.2-road))-waveRadius(when));
 float flood=bell(shell/1.43)*span(31.82,32.66,33.84,35.,when);
 col+=flood*(vec3(1.,.291,.096)*(.051+.77*cut*sun)*sq(ao)+.71*fil);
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
 c+=steel*(.12+.31*dust)*crystal*exp(-d*2.2);
 c+=vec3(.26,.17,.075)*exp(-d*5.)*bell((when-20.)/1.55);
 return c;
}
// The two halves are analytic half-balls. Trace the tangent, the outer
// surface and the inner cut independently so the camera can pass between them.
vec3 eclipse(vec3 rgb,vec3 ro,vec3 rd,inout float dist,float pixel,float path,float slit,float force){
  if(path<-.98||rd.z>-.03)return rgb;
  vec3 orig=vec3(axis*ro.xy,path);
  vec3 ray=vec3(axis*rd.xy,rd.z);
  float radius=radiusAt(when);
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
  float reach=dist;
  float nearMask=st(-.01,.01,reach-hit)*step(.001,hit);
  float cover=facing*tangent*nearMask;
  vec3 capColor=rgb;
  float capAlpha=.0;
  vec3 warm=mix(vec3(1.,.536,.236),vec3(1.,.286,.086),peak*.86);
  vec3 halo=mix(warm,bone,.48);
  float live=st(2.,6.8,when)*(1.-st(10.,11.8,when));
  float beam=force*live+.005;
  if(slit>.00001&&orig.x<0.&&ray.x>.0001){
    float t=-orig.x/ray.x;
    vec3 s=orig+t*ray;
    vec2 q=s.yz;
    float d=length(q);
    capAlpha=(1.-st(radius-f,radius+f,d))*st(-.003,.003,dist-t)*st(.0,.075,t);
    if(capAlpha>.5)dist=min(dist,t);
    if(capAlpha>0.){
      float a=atan(q.x,q.y+1.0e-8);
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
    edge+=halo*occult*bell((eclipseLight-.976)/.022)*(.18+.58*force)*exp(-abs(circle)*11.);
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
  if(cover>.5)dist=min(dist,hit);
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
   float power=(.11+1.73*pow4(key.z))*dz*st(.13,1.6,z)*st(.0,.12,closest-t);
   float halo=.05*exp(-d/(15.*blur));
   float air=exp(-d/(blur))+halo;
   sum+=mix(steel,gold,st(.12,.79,key.z))*power*air*sq(size)/blur;
 }
 return sum;
}

// Part I. Thin illuminated strata, with five moons on inclined orbits.
// Analytic depth puts the far half of the belt behind the eclipse.
vec3 conjunction(vec3 rgb,vec3 ro,vec3 rd,float pixel,inout float depth,float path,float t){
 // The satellites begin on the far side of the eclipse and leave
 // through the sides of the frame as the camera overtakes them.
 vec3 origin=ro+vec3(0,0,path);
 float front=depth;
 float slope=-.47+.133*t+.39*sin(t*.47);
 float tilt=.42+.27*cos(.54*t+.74)-.144*st(1.,5.,t);
 mat3 plane=rz(slope)*rx(1.571-tilt);
 vec3 N=plane[2];
 float V=dot(N,rd);
 // The annulus spirals inward until its outer edge passes below the limb.
 float belt=.094+.906*span(-7.42,-3.07,4.27,6.64,t);
 if(belt>.12&&abs(V)>.00001){
   float u=-dot(N,origin)/V;
   if(u>0.&&u<front){
     vec3 x=((origin+rd*u)*plane)/belt;
     float r=length(x.xy);
     float bands=st(1.08,1.36,r)*(1.-st(2.01,2.7,r));
     if(bands>.00001){
       float phi=atan(x.y,x.x+1.0e-8);
       float thin=1.-st(.003,.039,pixel*u/max(.01,abs(V)));
       float breakup=fbm(vec2(r*5.,sin(phi-.37*t)+1.3*cos(phi-.37*t)));
       float broad=valueNoise(vec2(r*43.,86.07));
       float fine=valueNoise(vec2(213.*r,15.));
       float grain=valueNoise(x.xy*117.+rot(.41*t)*x.xy*99.);
       float clumps=.22+.93*sq(breakup+.3*broad);
       float grainy=mix(.42,grain,thin);
       float stripes=.47+.7*broad+thin*(fine-.5)+grainy*.74;
       float cassini=1.-.93*bell((r-1.76)/.046)-.69*bell((r-1.99)/.071);
       float dust=bands*clumps*cassini*stripes;
       float arcs=.75*bell((r-1.17)/.016)+.27*bell((r-1.875)/.02)+.13*bell((r-2.39)/.023);
       float scatter=.12+.55*pow4(sat(.55+.45*cos(phi+1.7)))+.13*st(1.2,1.72,r);
       float glints=st(.71,1.,grain)*thin*breakup*3.1;
       vec3 light=mix(vec3(.63,.48,.368),bone,breakup)*(.24+glints)*dust*scatter;
       light+=gold*(.33*arcs+.018*dust);
       float shade=sat(.73*dust);
       rgb=mix(rgb,light,shade)+gold*(.075*arcs+.019*dust)*scatter;
     }
   }
 }
 for(int j=0;j<5;j++){
   float k=float(j);
   float a=.251+t*(.53-.041*k)+k*2.26;
   float r=1.28+.259*k;
   float size=j==0?.174:(j==1?.267:(j==2?.092:(j==3?.121:.061)));
   float rise=st(-7.11+.18*k,-3.28+.34*k,t);
   float fling=st(4.18+.21*k,9.65+.09*k,t);
   vec3 orbit=plane*vec3(cos(a),sin(a),.077*sin(k*1.2+.72*t));
   vec2 arc=vec2(cos(a+slope),sin(a+slope));
   vec3 m=normalize(mix(vec3(.0,.0,-1.),orbit,rise)+
                    vec3(arc,.0)*(1.-rise)*rise*.6)*(r+.24*k*(1.-rise));
   vec2 exitDir=rot(slope+.043*fling+.44*cos(2.76*k))*vec2(cos(a),.51*sin(a));
   m+=vec3(6.1*normalize(exitDir),6.4)*fling;
   vec3 oc=origin-m;
   float mid=-dot(oc,rd);
   vec3 offset=oc+rd*mid;
   float l=length(offset);
   float hit=mid-sqrt(max(.0,size*size-l*l));
   float e=max(.0005,pixel*hit);
   if(hit<.0||hit>front||l>size*1.63+e)continue;
   vec3 n=(oc+rd*hit)/size;
   vec3 sun=normalize(-m);
   float f=sat(dot(sun,n));
   float rim=pow4(1.-sat(dot(-rd,n)));
   vec3 dir=n*ry(.73*t+k);
   float rock=fbm(vec2(dir.x,dir.z+dir.y)*6.32+12.3*k);
   float albedo=sq(.31+rock);
   vec3 col=.00092*steel+(.187*f*f*bone+.029*steel*sat(n.y))*albedo;
   float edge=abs(l-size);
   float reflected=pow4(sat(dot(normalize(offset+1.0e-5),sun)));
   col+=gold*rim*(.044+.85*f);
   float aa=1.-st(-e,e,l-size);
   rgb=mix(rgb,col,aa);
   rgb+=bone*(.023+reflected)*(.72*exp(-edge/(.002+e))+.135*exp(-edge/(.127*size)));
   if(l<size)front=hit;
 }
 depth=front;
 return rgb;
}

// Part II. The reliquary is built from eight pieces of cut iron.
// Clip the ray against three pairs of local planes for each piece.
// Only the nearest face needs to be engraved and lit.
vec3 relic(vec3 rgb,vec3 ro,vec3 rd,float pixel,inout float depth,float t){
 float z=17.4-road;
 vec3 origin=ro+vec3(0.,0.,z);
 float r=.386;
 float a=st(11.7,17.1,t);
 float glow=span(13.7,17.7,20.,22.,t);
 float b=st(15.85,18.77,t),burst=st(17.55,21.65,t);
 vec2 parallax=vec2(0.);
 float whorl=.11*(t-11.)+.68*sin((t-9.)*.49)+1.34*burst;
 mat3 basis=rz(whorl)*rx(-.51+.17*a+.24*burst)*ry(-.59+1.318*sin(.32*(t-11.8))-.39*burst);
 vec3 beam=vec3(1.,.39,.117);
 float nearest=depth,side=0.,index=0.,border=1.;
 vec3 hit=vec3(0.),normal=vec3(0.);
 vec2 uv=vec2(0.);
 float h=0.;
 // Specular light in the heart of the cube frames the same distant
 // eclipse seen through the five broken collars as the blocks separate.
 vec3 lightCentre=vec3(ro.xy*(z/(40.2-road)),z);
 float d=-dot(lightCentre,rd);
 vec3 closest=lightCentre+d*rd;
 if(d>.02&&d<depth){
   float rr=length(closest);
   float radius=.866*z/(40.2-road);
   float e=abs(rr-radius);
   vec2 g=normalize(closest.xy+1.0e-6);
   float plume=fbm(5.2*g+vec2(t*.31,rr*1.22));
   float rays=fbm(g*23.+plume*2.1-.3*t);
   float flare=.17+1.47*bell((t-18.14)/.61)+.52*bell((t-20.9)/.65);
   vec3 light=beam*(.17+1.66*plume*rays)*(.77*exp(-e*5.1)+.21*exp(-e*1.77));
   light+=bone*(.77+3.*rays)*exp(-e*32.)+gold*3.4*exp(-e*128.);
   float horn=abs((rot(-.12)*closest.xy).y);
   light+=bone*(.69*exp(-horn*147.)+.12*exp(-horn*20.))*exp(-rr*1.65);
   float live=span(12.,16.9,20.,21.8,t);

   rgb+=light*(flare*live)*(.24+.76*st(-.025,.0,rr-radius));
 }
 for(int j=0;j<8;j++){
   float k=float(j);
   vec3 sg=vec3((j&1)*2-1,((j>>1)&1)*2-1,((j>>2)&1)*2-1);
   vec3 seed=hash33(sg+14.);
   float split=.004+.027*st(12.6,15.2,t)+.118*b;
   vec3 off=(r+split)*sg;
   off.y+=sg.y*.129*span(14.,16.,16.,18.1,t);
   vec3 c=basis*off;
   float eject=st(17.05+.71*seed.x,21.8-.4*seed.y,t);
   c.xy+=normalize(c.xy+.0001)*eject*(1.24+.68*seed.z);
   c.z+=eject*(1.48*seed.x-.53);
   mat3 obj=basis*rx(eject*1.6*sg.x)*ry(eject*(2.9*seed.z-1.67))*rz(eject*sg.y);
   vec3 u=(origin-c)*obj,v=rd*obj;
   vec3 inv=1./mix(vec3(1.0e-7),v,greaterThan(abs(v),vec3(1.0e-7)));
   vec3 mid=-u*inv,extent=r*abs(inv);
   vec3 lo=mid-extent,hi=mid+extent;
   float entry=max(max(lo.x,lo.y),lo.z),leave=min(min(hi.x,hi.y),hi.z);
   if(entry<=0.||entry>nearest||entry>=leave)continue;
   vec3 q=(u+v*entry)/r;
   vec3 n=vec3(0.);
   if(lo.x>=max(lo.y,lo.z)){n.x=-sign(v.x);uv=q.zy;}
   else if(lo.y>=lo.z){n.y=-sign(v.y);uv=q.xz;}
   else{n.z=-sign(v.z);uv=q.xy;}
   parallax=abs(n.x)>.5?v.zy:(abs(n.y)>.5?v.xz:v.xy);
   vec3 roundN=max(abs(q)-.973,vec3(.0))*sign(q);
   normal=obj*normalize(roundN+n*.006);

   nearest=entry;
   side=step(.0,-dot(n,sg));
   index=k;
   border=1.-max(abs(uv.x),abs(uv.y));

   hit=origin+rd*entry;
   h=sat((leave-entry)/max(.00015,pixel*entry));
 }
 if(nearest<depth){
   vec2 tex=uv+index;
   float ore=fbm(tex*4.1);
   float patina=fbm(tex*22.+ore*1.76);
   float tiny=hash21(floor(uv*76.)+index);
   vec3 toCore=normalize(-hit+.00001);
   float hot=sat(dot(normal,toCore));
   float f=sat(dot(normal,-rd));
   float spec=pow(sat(dot(normal,normalize(vec3(.39,.8,.91)-rd))),32.);
   float silver=sat(dot(normal,normalize(vec3(.3,.91,.47))));
   float bronze=sat(dot(normal,normalize(vec3(-.64,.36,-.89))));
   float wear=sq(.039+.52*ore+.49*patina)*(.87+.26*tiny);
   float sheen=.24+.75*ore;
   vec3 rock=steel*.0022*(.36+.64*sheen);
   rock+=mix(steel,bone,.45)*(.097*silver*silver+.19*spec)*wear;
   rock+=gold*(.16*bronze+.038*pow4(1.-f))*wear;
   // Recesses cut at four scales. Each lip occludes the deeper layer.
   vec2 tile=uv;
   float layer=0.,goldline=0.,edge=0.,seam=0.,undercut=0.;
   vec2 slope=parallax/max(.18,f);
   float cutScale=1.;
   for(int i=0;i<4;i++){
     vec2 s=tile;
     vec2 u=abs(s);
     float reach=1.-max(u.x,u.y);
     float fov=max(.001,2.45*nearest*pixel*cutScale);
     float detail=1.-st(.14,.46,fov);
     float bevelDist=abs(reach-.13);
     float highlight=st(-.14,.49,dot(step(u.yx,u)*sign(s),vec2(-.6,.8)));
     float filigree=.009+fov*.45;
     goldline+=detail*(.2+.91*highlight)*exp(-bevelDist/filigree)*.01/filigree;
     edge+=detail*highlight*bell((reach-.026)/(.021+fov))*.021/(.021+fov);
     seam+=detail*bell((reach-.079)/(.034+fov))*.034/(.034+fov);
     layer+=detail*st(.19,.205,reach);
     vec2 shift=s+.071*slope;
     undercut+=detail*st(.192,.214,reach)*st(.791,.813,max(abs(shift.x),abs(shift.y)));
     if(reach<.20||fov>.36||max(abs(shift.x),abs(shift.y))>.8)break;
     tile=abs(shift)*2.5-1.;
     cutScale*=2.5;
   }
   vec3 inlay=gold*(.07+.65*wear);
   float energy=glow*(.38+.62*sq(sin(index+1.1*t)));
   float lit=glow*(.26+.74*burst)*hot*hot;
   float engrave=fbm(uv*vec2(19.,4.)+2.1*ore);
   float bright=st(.17,.9,engrave);
   vec2 v=uv+1.0e-6;
   float inset=length(v);
   float angle=atan(v.y,v.x+1.0e-8);
   float glyph=exp(-abs(inset-.648)*111.)+.28*exp(-abs(inset-.577)*146.);
   float spiral=abs(fract(inset*19.+.067*ore)-.5);
   float marks=exp(-spiral*23.)*st(.24,.97,cos(67.*angle+inset*7.))*(1.-st(.57,.78,inset));
   vec3 faceLight=(inlay+beam*energy*bright)*(.071*goldline+.063*edge);
   rock*=mix(.27,1.,exp(-layer*.36));
   rock*=max(.09,1.-seam*.85);
   rock+=faceLight*(.8+2.5*glow);
   rock+=steel*(.18+.95*silver)*sq(edge)*.17*wear;
   rock+=inlay*.026*engrave;
   float heat=span(10.8,14.75,15.1,16.7,t);
   rock+=gold*heat*(.006+.19*exp(-border*8.))*wear;
   rock+=beam*side*.009*energy;
   rock+=beam*energy*exp(-border*10.)*(.018+.071*patina);
   rock+=beam*energy*side*(.062+1.1*wear)*exp(-inset*2.73);
   rock+=beam*side*(.035+.19*wear)*glow*(.16+sat(dot(normal,toCore)));
   rock+=beam*lit*(.026+.56*wear);
   rock*=mix(1.,.071,sat(undercut));
   float energized=st(.0,.18,glow)*(.09+.91*glow);
   rock+=beam*(.07+energized*2.39)*side*(.009+glyph+.68*marks+.02*exp(-inset*3.))*(.18+wear);
   float trim=exp(-border*154.)+.34*exp(-abs(border-.037)*193.);
   rock+=bone*(.053+.96*glow)*trim*(.18+hot)*wear;
   rock+=vec3(.0028,.0039,.0047)*sq(nearest*.085);
   rgb=mix(rgb,rock,h);
   depth=nearest;
 }
 return rgb;
}

// Part III. Intersect a family of inclined annular drums. The slab
// and the cylinders give separate hits for the rim and the inner wall.
vec3 drums(vec3 rgb,vec3 ro,vec3 rd,float pixel,inout float depth,float t){
 float nearHit=depth;
 float rim=0.,angle=0.,u=0.,axial=0.,ring=0.,gap=1.,energy=0.;
 vec3 N=vec3(0.);
 float mist=0.;
 for(int j=0;j<5;j++){
   float i=float(j);
   // The collars advance down the shaft. They are initially hidden
   // behind the front of the cube, then seen through its opening.
   float z=20.88+2.081*i-road+9.64*(1.-st(16.89,22.2,t));
   if(z< -2.5||z>nearHit+2.25)continue;
   float tilt=(.69+.36*sin(1.28*i+.823*t))*(1.-.65*st(5.1,12.,z));
   float roll=2.4*i+sin(.53*t+i)+.26*(t-25.);
   if(j==4)tilt*=1.24;
   tilt*=.48+.52*st(-.5,2.2,z);
   mat3 basis=rz(roll)*rx(tilt);
   vec3 o=(ro+vec3(.13*sin(i*8.),.17*cos(i*7.),z))*basis;
   vec3 v=rd*basis;
   float g=clamp(-.64*z+2.5,.0,1.);
   float w=.114+.054*cos(i*2.83);
   float R=1.49+.21*cos(i*2.)+.32*st(.0,1.,g);
   float r=R-.283-.082*sin(i*4.);
   float radial=max(.0000001,dot(v.xy,v.xy));
   float M=-dot(v.xy,o.xy)/radial;
   vec2 closest=o.xy+v.xy*M;
   float disc=dot(closest,closest);
   if(disc>R*R)continue;
   float inv=1./(abs(v.z)>.00001?v.z:.00001);
   float slab=-o.z*inv,spanZ=w*abs(inv);
   float outRad=sqrt(max(0.,(R*R-disc)/radial));
   float a=max(slab-spanZ,M-outRad);
   float b=min(slab+spanZ,M+outRad);
   if(b<a||a>nearHit||b<=.01)continue;
   float inRad=sqrt(max(0.,(r*r-disc)/radial));
   if(disc<r*r&&a>=M-inRad&&a<=M+inRad)a=M+inRad;
   if(a>b||a<.01||a>nearHit)continue;
   vec3 p=o+v*a;
   float phi=atan(p.y,p.x);
   float theta=phi+((j&1)==0?1.:-1.)*(.23*t+.38*i+1.83*st(7.,11.,13.-z));
   float stripe=fract(theta*3./TAU);
   float leave=.035+.099*st(.01,1.,g)+.067*sat(sin(1.87*i+1.3));
   float edge=min(stripe,1.-stripe)-leave;
   bool endFace=false;
   vec3 cutNormal=vec3(0.);
   if(edge<0.){
     // If the view enters through a break, clip both exposed ends.
     float candidate=nearHit;
     float gapCentre=floor(theta*3./TAU+.5)*TAU/3.-theta+phi;
     for(int endIndex=0;endIndex<2;endIndex++){
       float side=endIndex==0?-1.:1.;
       float cut=gapCentre+side*leave*TAU/3.;
       vec2 ray=vec2(cos(cut),sin(cut));
       vec3 nc=vec3(ray.y,-ray.x,0.)*side;
       float vN=dot(nc,v);
       if(vN>=-.0001)continue;
       float capHit=-dot(nc,o)/vN;
       if(capHit<a||capHit>b||capHit>=candidate)continue;
       vec3 pt=o+capHit*v;
       float radius=dot(ray,pt.xy);
       if(radius<r||radius>R||abs(pt.z)>w)continue;
       candidate=capHit;
       cutNormal=nc;
     }
     if(candidate>=nearHit)continue;
     endFace=true;
     a=candidate;
     p=o+v*a;
     edge=.18;
   }

   float rad=max(.0001,length(p.xy));
   float k=sat((rad-r)/(R-r));
   float h=p.z/w;
   vec3 sideways=vec3(p.xy/rad,0.)*sign(k-.5);
   float cap=1.-st(.964,.999,abs(h));
   vec3 n=mix(vec3(0.,0.,sign(h)),sideways,cap);
   if(endFace){
     n=cutNormal;
     theta=k*PI/12.;
     cap=1.;
   }
   N=basis*normalize(n+vec3(1.0e-7));
   nearHit=a;
   rim=cap;
   u=k;
   axial=h;
   gap=edge;
   angle=theta;
   ring=i;
   mist=st(6.,13.,z);
   energy=.19+.81*bell((z-2.7)/2.55);
 }
 if(nearHit>=depth)return rgb;
 float y=mix(u,.5+.5*axial,rim);
 vec2 x=vec2(angle*12./PI,y);
 float f=1.-st(.004,.016,nearHit*pixel);
 float chunk=floor(x.x);
 float seed=hash21(vec2(mod(chunk,24.),ring));
 float slab=abs(fract(x.x)-.5);
 float notch=1.-st(.38,.49,slab);
 float band=min(y,1.-y);
 float edge=exp(-band*67.)+.55*exp(-abs(band-.073)*129.);
 float line=exp(-abs(band-.167)*68.)+.4*exp(-abs(band-.192)*98.);
 float channel=st(.12,.14,band)*(1.-st(.29,.33,band));
 float tongue=st(.38,.49,slab);
 float grooves=exp(-abs(fract(x.x*23.)-.5)*8.);
 vec2 wraps=vec2(cos(angle),sin(angle));
 float grit=fbm(wraps*12.+y*3.);
 float fleck=fbm(wraps*74.+y*13.);
 float soot=(.17+.72*grit+.39*fleck)*(.41+.74*seed);
 vec3 L=normalize(vec3(.32,.79,-.46));
 vec3 albedo=mix(steel,bone,.24+.56*grit);
 float al=sat(dot(N,L));
 float shininess=pow(sat(dot(N,normalize(vec3(-.58,.95,.2)-rd))),21.);
 float lit=.09+.72*pow4(sat(cos(2.1*ring+.35*t)));
 vec3 light=vec3(1.,.288,.079);
 float patina=.28+.72*grit;
 vec3 rock=albedo*(.004+.093*al*al+.108*shininess)*sq(soot)*(.56+.44*notch);
 rock+=gold*.11*soot*(.11+rim)*exp(-abs(slab-.432)*61.);
 rock*=1.-.69*channel-.21*tongue;
 float height=fbm(vec2(ceil(y*19.),mod(floor(x.x*5.),120.))+33.*ring);
 float brick=hash21(floor(vec2(fract(angle/TAU)*188.,y*6.))+ring);
 float surface=.47+.68*height+.55*brick;
 rock*=surface*surface*(.45+.61*grit);
 rock+=gold*(.096*edge+.086*line+.14*exp(-gap*153.))*patina;
 rock+=light*(.15+1.15*energy)*patina*surface*(.56*edge+line*.36+.42*channel*grooves*f+.91*exp(-gap*166.))*(.32+lit);
 rock+=light*(.05+.51*energy)*rim*(.021+.34*pow4(1.-sat(dot(-rd,N))));
 float inner=mix(1.-u,.66,rim);
 rock+=light*energy*sq(inner)*sq(fleck)*.27;
 rock+=vec3(.00122,.0016,.002)*nearHit;
 depth=nearHit;
 return rock+.118*mist*mix(gold,bone,.59);
}

// Dust torn from the inner rim. Sample the moving sheets in spiral
// coordinates, stretching the trails along their projected paths.
vec3 splinters(vec3 rgb,vec3 ro,vec3 rd,float pixel,float dist,float u){
 if(u<=0.||u>=1.||rd.z>-.08)return rgb;
 vec3 sum=vec3(0.);
 for(int j=0;j<12;j++){
   float h=float(j), age=(u-.038*h)/.582;
   if(age<=0.||age>=1.)continue;
   float z=5.8-5.65*age*(.51+.49*age);
   float t=z/(-rd.z);
   if(t>dist)continue;
   vec2 p=ro.xy+rd.xy*t;
   float r=length(p), base=.62+.43*age+.16*sin(h*2.08);
   if(r<.13||r>2.4)continue;
   float theta=atan(p.y,p.x);
   float a=theta-.93*h-3.9*age-.35*age*age;
   float n=19.+mod(h*7.,15.);
   vec2 uv=vec2(n*a/TAU,(r-base)*3.1);
   vec2 cell=floor(uv);
   vec3 k=hash33(vec3(mod(cell.x,n),cell.y,h+1.74));
   vec2 d=fract(uv)-vec2(.41+.31*k.x,.29+.42*k.y);
   float flow=.47+.53*sin(2.*theta-2.3*r-6.2*u+.57*sin(h*3.6));
   float density=bell((r-base-.19*sin(a+h*.85))/.47)*(.065+1.17*flow*flow);
   density*=st(.13,.37,r)*(1.-st(1.90,2.38,r));
   float flare=pow4(k.z);
   float trail=.009+.129*flare;
   float slope=(.43+r*5.65*(.51+.98*age)/z)*TAU*3.1/(n*(3.9+.7*age));
   d.y-=d.x*min(.87,slope);
   vec2 q=d*vec2(r*TAU/n,1./3.1);
   float size=.0009+.0026*k.z+.0018*pow4(k.x);
   float w2=sq(size)+sq(.57*pixel*t)+sq(.007*max(.0,1.5-z));
   float m=sq(min(.0,q.x))/(w2+sq(trail*r*TAU/n))+(sq(max(.0,q.x))+sq(q.y))/w2;
   float live=st(.0,.26,age)*st(.0,.13,dist-t)*(1.-st(.80,1.,age));
   float hot=(.10+2.3*flare)*live*sq(size)/w2;
   hot*=.25+.92*sq(sin(6.18*k.x+5.*age));
   vec3 fire=mix(vec3(1.,.122,.023),gold,sq(k.y));
   sum+=fire*density*hot*(exp(-m)+.052*exp(-.074*m));
 }
 return rgb+sum*2.71;
}

// Part IV. A shell of incandescent material expands through the ravine.
// Extinction at the tangent makes the wave visible against the eclipse.
vec3 surge(vec3 rgb,vec3 ro,vec3 rd,float pixel,float depth,float t){
 vec3 o=ro+vec3(0.,0.,40.2-road);
 float b=-dot(rd,o);
 vec3 q=o+rd*b;
 float d=length(q);
 vec3 corona=vec3(1.,.177,.036);
 vec2 n=q.xy/max(.001,length(q.xy));
 float k=span(28.3,31.2,31.42,32.71,t);
 float blaze=bell((t-31.91)/.36);
 float r=radiusAt(t);
 float f=fbm(n*4.1+vec2(.27,-.82)*t+d*.38);
 float torch=fbm(n*20.+2.8*f+vec2(.37,.46)*t-d*.68);
 float falloff=abs(d-r);
 float burn=pow4(sat(.44*f+1.09*torch));
 vec3 filament=corona*(.24+burn*2.34)*exp(-falloff*3.)+bone*burn*.93*exp(-falloff*8.);
 float visible=st(3.2,8.1,depth);
 rgb*=1.-.62*k;
 rgb+=filament*k*visible*st(-.15,.011,d-r);
 float R=waveRadius(t);
 float noise=fbm(n*8.+vec2(d*.88-.76*t,t*.48)+f*.88);
 float wave=d-R*(1.+.15*(noise-.49));
 float tangent=abs(wave);
 float hit=b-sqrt(max(.0,R*R-d*d));
 float facing=st(-.4,.4,depth-hit);
 float hot=span(31.65,31.99,32.7,33.88,t);
 float off=abs(wave+R*(.08+.076*torch));
 vec3 heat=mix(corona,gold,noise);
 float alpha=.08+.92*st(.09,1.,(f+.26)*(.35+torch));
 float fog=exp(-tangent*1.41)*.47+exp(-10.*tangent)*.56;
 fog+=exp(-off*12.)*.48+exp(-off*2.53)*.17;
 rgb+=heat*alpha*fog*hot*facing*st(-.64,.06,hit);
 float breath=exp(-d*.83)*(.17+f)*(.19+2.31*burn);
 float ray=abs(q.y-.143*q.x);
 rgb+=blaze*(bone*(.53*exp(-23.*ray)+.34*exp(-3.4*ray))*exp(-.48*d)+gold*breath*2.98)*(.14+.86*visible);
 return rgb;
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
 float t=when;
 // A single depth buffer shared by both eclipses, the cube, collars
 // and satellites. The first eclipse occludes the whole scene at wrap.
 float path=8.2-road, star=path+32.;
 float mask=dist<19.?dist:64.;
 // Until the split, the entire corridor lies in the silhouette.
 if(part>0.){
   if(mask>star-2.1)c=eclipse(c,ro,rd,mask,pixel,star,0.,1.);
   if(t>28.3&&t<34.2)c=surge(c,ro,rd,pixel,dist,t);
   if(t>32.54)c=conjunction(c,ro,rd,pixel,mask,star,t-40.);
   if(road<31.65)c=drums(c,ro,rd,pixel,mask,t);
   if(road<20.5&&mask>15.1-road)c=relic(c,ro,rd,pixel,mask,t);
 }
 if(path>-.98){
   c=eclipse(c,ro,rd,mask,pixel,path,1.47*part,1.);
   if(path>0.)c=conjunction(c,ro,rd,pixel,mask,path,t);
 }
 float emberClock=t<26. ? (t-16.1)/7.5 : (t-30.68)/5.84;
 c=splinters(c,ro,rd,pixel,min(mask,dist),emberClock);
 c+=ash(ro,rd,pixel,min(mask,dist));
 return c;
}
void mainImage(out vec4 o,in vec2 fc){
 prepare();
 vec2 xy=(fc-.5*iResolution.xy)/iResolution.y;
 float wide=st(.46,1.55,iResolution.x/iResolution.y);
 float t=when;
 float lens=(1.03+.072*drift+.063*crystal-.127*after+.089*iris)*mix(.742,1.,wide);
 vec3 ro=vec3(0.);
 ro.xy=vec2(.284*sin(phase*2.+.36),-.227*cos(phase*3.+.87))+vec2(.205,.161)*crystal;
 float flight=span(6.,10.,11.,14.,t)+span(18.,21.5,23.,26.,t);
 ro.xy*=1.-.78*flight;
 vec2 aim=vec2(.072*cos(phase*2.+.84),.05*sin(phase*3.-.47))*(1.-.71*flight);
 aim+=vec2(-.073,.049)*after;
 float target=mix(max(2.4,8.2-road),max(2.4,17.4-road),st(7.7,10.9,t));
 target=mix(target,40.2-road,st(20.,24.,t));
 vec3 fw=normalize(vec3(aim-ro.xy/target,-1.));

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
