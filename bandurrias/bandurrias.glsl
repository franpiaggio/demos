// BANDURRIAS  |  San Martín de los Andes, Neuquén, Argentina
// Coordinates in projected metres, y up. No data files or input imagery.
const float TAU=6.283185307;
float st(float a,float b,float x){return smoothstep(a,b,x);}
float sat(float x){return clamp(x,0.,1.);}
float sq(float x){return x*x;}
float bell(float x){return exp(-x*x);}
float blob(float x,float u,float w){return bell((x-u)/w);}
float hsh(vec2 p){
 vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
vec3 seeds(vec2 p){
 vec3 p3=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 p3+=dot(p3,p3.yxz+33.33);
 return fract((p3.xxy+p3.yxx)*p3.zyx);
}
float N(vec2 p){
 vec2 i=floor(p), f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(hsh(i),hsh(i+vec2(1,0)),f.x),
            mix(hsh(i+vec2(0,1)),hsh(i+1.),f.x),f.y);
}
const mat2 rot=mat2(.80,.60,-.6,.80);
float fb(vec2 p){
 float g=.52*N(p);p=rot*p*2.09+8.7;
 g+=.26*N(p);p=rot*p*2.06+11.;
 g+=.135*N(p);p=rot*p*2.03+19.;
 return g+.085*N(p);
}
float ridge(vec2 p){return 1.-abs(2.*N(p)-1.);}
float lineD(vec2 p,vec2 a,vec2 b){
 vec2 v=b-a;return length(p-a-v*sat(dot(p-a,v)/dot(v,v)));
}
// Axes in metres, y up. Last light from the mountains across the lake.
const vec3 sunDir=vec3(-.97645,.1673,.1363);
float pixelAngle, t, highView;


// Touch pick: 2 RGBA8 pixels encode world x/z at 1/8 m and footprint.
// No additional scene mesh or CPU camera projection is required.
// A set bit enables a drawing layer. The final edge filter runs after this pass.
uniform int uLayerMask;
const int L_CLOUDS=1;
const int L_SUN=2;
const int L_PEAKS=4;
const int L_MIST=8;
const int L_HILLS=16;
const int L_FOREST=32;
const int L_TREES=64;
const int L_ROCK=128;
const int L_TOWN=256;
const int L_SHORE=512;
const int L_BIRDS=1024;
const int L_BOAT=2048;
const int L_LAKE=4096;
const int L_WAVES=8192;
const int L_MIRROR=16384;
const int L_WAKE=32768;
const int L_GLINT=65536;
const int L_GRADE=131072;
const int L_GRAIN=262144;
bool showLayer(int bitFlag){return (uLayerMask & bitFlag)!=0;}
vec3 skyGradient(vec3 d){
 float h=max(.0,d.y);
 vec3 c=mix(vec3(.032,.112,.197),vec3(.871,.623,.462),exp(-4.15*h));
 c+=vec3(.219,.136,.098)*exp(-1.9*h);
 if(showLayer(L_SUN)){
   c+=vec3(.364,.142,.034)*pow(sat(dot(d,sunDir)),3.);
   c=mix(c,vec3(.945,.586,.31),.726*exp(-length(d-sunDir)*4.88));
 }
 return c;
}
uniform vec3 uProbe;
uniform vec4 uDrops[8];
uniform int uDropCount;
vec2 split16(float value) {
 float n=clamp(floor(value+.5),0.,65535.);
 return vec2(floor(n/256.),mod(n,256.))/255.;
}
vec4 recordLake(float slot,vec3 p,float depth,float lens) {
 if(slot<1.)return vec4(split16((p.x+6090.)*8.),split16((p.z+2420.)*8.));
 float size=clamp(.112*depth/lens,.462,243.);
 return vec4(split16(size*256.),0.,1.);
}
// A radially dispersing packet. Steeper leading waves spread faster
// than trailing ripples. Sum slopes before tracing the reflected ray.
vec3 disturb(vec2 x, float footprint,vec2 chop) {
 vec2 slope=vec2(.0);
 float radiance=.0;
 for(int k=0;k<8;k++) {
   if(k>=uDropCount)break;
   vec4 impact=uDrops[k];
   float age=impact.z;
   vec2 q=(x-impact.xy)/impact.w;
   float r2=dot(q,q);
   float front=.074+1.31*age+.19*sqrt(age+.005);
   if(r2>sq(front+.35))continue;
   float r=sqrt(r2+.0000001);
   vec2 dir=q/r;
   float width=.29+.047*age;
   float cycle=(front-r+.061*dot(chop,dir))/width;
   float decay=exp(-.555*age)*(1.-st(2.4,3.6,age));
   float band=st(-.49,-.045,cycle)*(1.-st(1.82,3.92,cycle));
   float strength=band*decay*st(.0,.117,r)*exp(-.401*max(cycle,.0));
   float phase=TAU*(cycle+.034*cycle*cycle);
   float detail=1.-st(.12,.62,footprint/(impact.w*width));
   float wave=cos(phase)*strength*detail;
   slope+=dir*(.246*wave+.089*strength*bell(3.8*cycle));
   float sparkle=.166+.19*sq(dot(dir,sunDir.xz));
   radiance+=sparkle*(sq(max(.0,wave))-.41*max(.0,-wave));
   radiance+=.37*bell(r*12.)*exp(-age*11.);
 }
 return vec3(slope,radiance);
}


// Local coordinates in metres. The ray is rebased before the small
// intersections so that branches stay stable far down the valley.
float arMottle(vec3 p){
 vec3 cell=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 vec3 basis=vec3(.1031,.7833,.35719);
 vec4 id=vec4(0.,basis.x,basis.y,basis.x+basis.y)+dot(cell,basis);
 vec4 a=fract(id),b=fract(id+basis.z);
 a*=a+33.33;b*=b+33.33;
 vec4 h=mix(fract(a*(a+a)),fract(b*(b+b)),f.z);
 vec2 k=mix(h.xz,h.yw,f.x);
 return mix(k.x,k.y,f.y);
}
// A thin, tapered branch in 3-D. Project onto the plane normal to the
// view ray for the closest point, then recover the actual entry depth.
void arStick(vec3 o,vec3 d,vec3 a,vec3 b,float r,float r2,
             inout float limit,inout vec3 normal){
 vec3 e=b-a,w=a-o;
 vec3 u=e-d*dot(e,d);
 float h=sat(-dot(u,w)/max(.00001,dot(u,u)));
 vec3 v=w+e*h;
 float t=dot(d,v),rad=mix(r,r2,h);
 vec3 gap=d*t-v;
 float disc=rad*rad-dot(gap,gap);
 if(disc>0.){
  float z=sqrt(disc);
  if(t-z<limit){
   limit=t-z;
   normal=(gap-z*d)/rad;
  }
 }
}
void arbol(vec3 ro,vec3 rd,float height,float radius,float key,float cone,
           inout float hit,inout vec3 color){
 vec3 box=vec3(radius,height*.5,radius);
 vec3 off=ro-vec3(0.,box.y,0.);
 vec3 iv=1./(rd+mix(vec3(-1.e-9),vec3(1.e-9),greaterThanEqual(rd,vec3(0.))));
 vec3 m=-off*iv,e=abs(iv)*box;
 vec3 lo=m-e,hi=m+e;
 float nearT=max(0.,max(lo.x,max(lo.y,lo.z)));
 float farT=min(hit,min(hi.x,min(hi.y,hi.z)));
 if(farT<=nearT)return;
 float center=-dot(off,rd);
 vec3 o=ro+center*rd;
 float first=nearT-center,limit=farT-center;
 float avail=limit;
 float footprint=nearT*pixelAngle;
 float px=footprint/radius;
 float farLod=st(.018,.119,px);
 float fLeaf=1.-st(.017,.071,px);
 float fWhorl=1.-st(.031,.110,px);
 bool evergreen=cone>.5;
 vec3 type=seeds(vec2(47.93*key,1.51));
 float phase=key*TAU;
 vec3 n=vec3(0.,1.,0.);
 float trunk=min(.069*radius,(.006+.004*type.x)*height);
 float lower=evergreen?.147+.109*type.y:.309+.152*type.y;
 vec3 lean=vec3(type.y-.5,0.,type.z-.5)*radius*.256;
 vec3 fork=vec3(0.,lower*height,0.)+lean*.36;
 vec3 apex=vec3(0.,height*(evergreen?.996:.807),0.)+lean;
 arStick(o,rd,vec3(0.),fork,trunk,trunk*.74,limit,n);
 arStick(o,rd,fork,apex,trunk*.78,trunk*.087,limit,n);
 vec3 inv=vec3(1./radius,1./height,1./radius);
 vec3 org=o*inv,dir=rd*inv;
 vec2 az=vec2(cos(phase),sin(phase));
 float span=1.-lower;
 float density=.0,lit=.0;
 float kind=0.;
 float seed=key*7.4;
 int count=evergreen?18:11;
 for(int i=0;i<18;i++){
  if(i>=count)break;
  float id=float(i);
  vec3 r=seeds(vec2(seed,id+1.67));
  az=mat2(-.73737,.67549,-.67549,-.73737)*az;
  float u=(id+.5+.53*(r.y-.5))/float(count);
  float width,halfY,y,dx;
  if(evergreen){
   float range=1.-u;
   // Taper the leader toward the top. Longer whorls skew into
   // the light while older limbs below have weathered unevenly.
   width=(.061+.923*range)*(.803+.34*r.x);
   halfY=min(range,.046+.013*r.y+.011*range);
   y=u;
   dx=width*(.064+.126*r.y)*(1.-.76*st(.57,.94,u));
   if(i==17){y=.956;halfY=.044;dx=.0;width=.054;}
   if(i==16){y=.918;halfY=.052;dx=.004;width=.112;}
  }else{
   y=.185+.555*u+.146*(r.z-.5);
   width=.302+.173*r.x;
   halfY=.155+.117*r.y;
   dx=(.392+.141*r.z)*(1.-.39*u);
   if(i==10){dx=.076;y=.729;halfY=.271;width=.39;}
  }
  float cy=lower+y*span;
  halfY*=span;
  vec3 c=vec3(az.x*dx,cy,az.y*dx)+lean*inv*(.28+.72*u);
  width=min(width,.995-length(c.xz));
  vec2 slope=evergreen?az*(r.z-.84)*.069/max(.33,width):az*(.018+.115*r.z);
  float pad=halfY+width*length(slope);
  // Reject whole crowns behind a closer hit or outside this row.
  float up=org.y+first*dir.y,down=org.y+limit*dir.y;
  if(min(up,down)>cy+pad||max(up,down)<cy-max(.063,pad))continue;
  if(farLod<.84&&(evergreen||i!=10)){
    float joint=cy-(evergreen?.052:.111);
    vec3 a=joint<lower?fork*(joint/lower):mix(fork,apex,sat((joint-lower)/(apex.y/height-lower)));
    vec3 b=c/inv+vec3(az.x,.0,az.y)*radius*width*.57;
    float prev=limit;
    arStick(o,rd,a,b,trunk*(evergreen?.29:.42)*(1.-u*.7),.013,limit,n);
    if(limit<prev)kind=0.;
  }
  vec3 axis=1./vec3(width,halfY,width);
  vec3 q=(org-c)*axis,d=dir*axis;
  q.y-=dot(slope,org.xz-c.xz)*axis.y;d.y-=dot(slope,dir.xz)*axis.y;
  float invA=1./dot(d,d);
  float mid=-dot(q,d)*invA;
  vec3 v=q+d*mid;
  float d2=dot(v,v);
  if(d2>=1.)continue;
  float reach=sqrt((1.-d2)*invA);
  if(mid-reach>=limit||mid+reach<=first)continue;
  float z=max(first,mid-(.58-.29*d2)*sqrt(invA));
  vec3 local=org+z*dir;
  vec3 p=o+z*rd;
  vec3 g=p/radius+seed;
  // Irregular margins, anchored in tree space even when the view moves.
  float big=arMottle(g*5.7);
  float fine=mix(.5,arMottle(g.zxy*16.4),fLeaf);
  float needleScale=st(.006,.026,px);
  float speck=needleScale<1.?mix(arMottle(g.yzx*52.),.5,needleScale):.5;
  float lump=.421*big+.327*fine+.252*speck;
  vec2 radial=local.xz-c.xz;
  float cover=.791+1.02*(lump-.5);
  if(evergreen){
    float arm=atan(radial.y,radial.x+.00001)*6.+id*4.51+phase;
    cover+=fWhorl*(.131*cos(arm)+.074*cos(arm*2.+u*8.));
    if(i>=16)cover=.81+.85*(lump-.5);
  }else{
    cover+=.11*(big-.5);
  }
  // Keep the centre of each spray attached to its branch. Restrict
  // the fine cutouts to its outer leaves, especially against the sky.
  float core=evergreen?.717:.803;
  cover=clamp(.835+(cover-.791)*(evergreen?.62:.36),core,.938);
  cover=mix(cover,.813,farLod*.51);
  if(d2>=cover*cover)continue;
  float t=max(first,mid-sqrt((cover*cover-d2)*invA));
  if(t>=limit)continue;
  vec3 crown=q+d*t;
  vec3 face=crown*axis;
  face.xz-=slope*face.y;
  n=normalize(face*inv);
  limit=t;kind=1.;
  density=lump;
  lit=.58+.42*r.z;
 }
 if(limit>=avail||limit<first-.001)return;
 vec3 p=o+limit*rd;
 float y=sat(p.y/height);
 vec3 g=p/radius+seed;
 float edge=sat(dot(-rd,n));
 float direct=sat(dot(n,sunDir)*(.79+.21*fLeaf)+.064*(1.-fLeaf));
 float sky=.45+.55*sat(n.y);
 float exposure=st(.05,.82,y);
 if(kind<.5){
  float bark=arMottle(p*vec3(9.,.8,11.)+seed);
  color=mix(vec3(.054,.047,.04),vec3(.107,.079,.058),bark)
       +direct*vec3(.205,.113,.063)*(.32+.68*bark);
  color*=.55+.45*exposure;
 }else{
  // Filter fine detail once an individual spray is smaller than a pixel.
  float veins=arMottle(g*8.27);
  float dust=mix(.5,arMottle(g.zxy*31.22),1.-st(.009,.041,px));
  float needleFilter=st(.003,.014,px);
  float needle=needleFilter<1.?mix(arMottle(g.yzx*99.),.5,needleFilter):.5;
  float leafPatch=.45*veins+.33*dust+.22*needle;
  vec3 tint=evergreen?mix(vec3(.149,.229,.113),vec3(.348,.364,.127),type.z):
                         mix(vec3(.267,.307,.118),vec3(.461,.442,.151),type.z);
  // The face of each cluster is lit through the rest of the crown.
  vec3 l=vec3(p.x/radius,(y-lower)/span,p.z/radius);
  float radiusSun=evergreen?(1.-l.y)*.76+.085:.87;
  vec3 checkP=l+.54*sunDir*vec3(1.,radius/(height*span),1.);
  float occluder=1.-st(radiusSun-.28,radiusSun+.14,length(checkP.xz));
  float sun=1.-occluder*(1.-st(.69,.99,l.y))*.739;
  float leaves=st(.274,.734,.57*leafPatch+.43*density);
  float spot=st(.28,.77,.76*dust+.24*needle);
  float against=pow(sat(dot(sunDir,rd)),4.);
  float rim=(1.-edge)*(1.-edge)*(.71+.29*fLeaf);
  float loose=st(.33,.88,length(l.xz)/max(.11,radiusSun));
  float translucent=against*(.048+.49*rim+.29*loose)*(.27+.73*spot);
  vec3 ambient=vec3(.044,.078,.083)*(.51+1.11*sky)*(.32+1.24*leafPatch);
  vec3 beam=tint*vec3(1.08,.793,.55)*(direct*(.21+1.11*leaves)+.18*spot);
  beam+=vec3(.974,.643,.238)*translucent;
  color=(ambient+beam*sun*lit)*(.43+.57*exposure);
  color+=tint*.08*exposure*(.25+leafPatch);
 }
 hit=center+limit;
}


const float PI=3.14159265;
const float worldSize=4480.;
float coast(float z){
 float d=z-55.;
 return -10.+.058*d-.000476*d*d-.00176*sq(max(z-257.,0.))-.00151*sq(max(-136.-z,0.))+1.46*sin(.037*d);
}
float shoreDist(vec2 p){return p.x-coast(p.y);}

float max3(vec3 a){return max(a.x,max(a.y,a.z));}
float min3(vec3 a){return min(a.x,min(a.y,a.z));}
vec2 slabRay(vec3 origin,vec3 iv,vec3 extent){
 vec3 d=-origin*iv,w=extent*abs(iv);
 return vec2(max3(d-w),min3(d+w));
}

float decodeDepth(vec2 p){return p.x+p.y/255.;}

// A 10.5 m cruising sloop. Both sides of the hull are quadrics. The
// rail and the deck follow their intersections with a curved sheer line.
float ytDeck(float x){return .986+.0092*sq(x-.62);}
float ytBeam(float x,float y){return 1.71-.0476*sq(x-.75)-.274*sq(y-1.)+.092*(y-1.);}
vec2 ytBounds(vec3 o,vec3 inv,vec3 center,vec3 size){
 vec3 m=(center-o)*inv,r=abs(inv)*size;
 vec3 a=m-r,b=m+r;
 return vec2(max(a.x,max(a.y,a.z)),min(b.x,min(b.y,b.z)));
}
void ytBox(vec3 o,vec3 inv,vec3 center,vec3 b,float id,inout float t,inout vec4 h){
 vec3 m=(center-o)*inv,r=b*abs(inv),a=m-r,z=m+r;
 float u=max(a.x,max(a.y,a.z));
 if(u>.0001&&u<t&&u<=min(z.x,min(z.y,z.z))){
  h=vec4(-sign(inv)*step(vec3(u),a),id);
  t=u;
 }
}
// Rounded fittings and stays. The discriminant is evaluated in the plane
// normal to the cylinder axis, across the actual finite length of the stay.
void ytRod(vec3 o,vec3 d,vec3 a,vec3 b,float radius,float id,inout float t,inout vec4 h){
 vec3 v=b-a,q=o-a;
 float L=dot(v,v),u=dot(v,q)/L,w=dot(v,d)/L;
 vec3 p=q-v*u,r=d-v*w;
 float A=dot(r,r),B=dot(p,r);
 vec3 side=cross(p,r);
 float delta=A*radius*radius-dot(side,side);
 if(delta<=0.||A<1.e-10)return;
 float z=(-B-sqrt(delta))/A;
 if(z<=.0001||z>=t)return;
 float k=u+z*w;
 if(k<0.||k>1.){
  vec3 cp=q-v*step(1.,k);
  vec3 off=cross(d,cp);
  float cap=radius*radius-dot(off,off);
  if(cap<=0.)return;
  z=-dot(cp,d)-sqrt(cap);
  if(z<=.0001||z>=t)return;
  h=vec4((cp+d*z)/radius,id);
 }else h=vec4((p+z*r)/radius,id);
 t=z;
}
void ytPlane(vec3 o,vec3 d,vec3 n,float dist,inout vec2 range,inout vec3 normal){
 float v=dot(n,d);
 float u=dist-dot(n,o);
 if(abs(v)<1.e-7){if(u<0.)range.y=-1.;return;}
 float z=u/v;
 if(v>0.)range.y=min(z,range.y);
 else if(z>range.x){range.x=z;normal=n;}
}
void ytHull(vec3 o,vec3 d,inout float t,inout vec4 h){
 vec2 z=vec2(.0,t);
 vec3 n=vec3(0.,1.,0.);
 ytPlane(o,d,vec3(1.,-.462,0.),4.696,z,n);
 ytPlane(o,d,vec3(0.,-1.,0.),.25,z,n);
 float A=.0476*d.x*d.x+.274*d.y*d.y;
 float B=.0952*(o.x-.75)*d.x+(.548*(o.y-1.)-.092)*d.y;
 float C=-ytBeam(o.x,o.y);
 for(int i=0;i<2;i++){
  float s=i==0?-1.:1.;
  float b=.5*(B+s*d.z),c=C+s*o.z;
  float k=b*b-A*c;
  if(k<=0.)return;
  float root=sqrt(k);
  float q=-b-(b<0.?-root:root);
  float v1=q/max(A,1.e-11),v2=c/q;
  float nearZ=min(v1,v2);
  z.y=min(z.y,max(v1,v2));
  if(nearZ>z.x){
   z.x=nearZ;
   vec3 p=o+d*nearZ;
   n=vec3(.0952*(p.x-.75),.548*(p.y-1.)-.092,s);
  }
 }
 if(z.x>=z.y)return;
 vec3 p=o+d*z.x;
 float height=p.y-ytDeck(p.x);
 if(height>.0){
  // Downward intersection with the deck, using the stable quadratic root.
  float b=.5*d.y-.0092*(p.x-.62)*d.x;
  float den=sqrt(b*b+.0092*d.x*d.x*height)-b;
  if(den<1.e-8)return;
  z.x+=height/den;
  if(z.x>=z.y)return;
  n=vec3(-.0184*(p.x+d.x*(height/den)-.62),1.,0.);
 }
 if(z.x>.0){t=z.x;h=vec4(n,1.);}
}
void ytCabin(vec3 o,vec3 d,inout float t,inout vec4 h){
 vec2 z=vec2(0.,t);
 vec3 n=vec3(0.);
 ytPlane(o,d,vec3(0.,-1.,0.),-.938,z,n);
 ytPlane(o,d,vec3(-1.,1.21,0.),4.037,z,n);
 ytPlane(o,d,vec3(1.,.187,0.),2.551,z,n);
 for(int i=0;i<2;i++){
  float s=i==0?-1.:1.;
  ytPlane(o,d,vec3(-.034,.242,s),1.39,z,n);
  ytPlane(o,d,vec3(-.38,.382,s),2.23,z,n);
  ytPlane(o,d,vec3(.0,1.,.085*s),1.854,z,n);
 }
 if(z.x>0.&&z.x<z.y){h=vec4(n,2.);t=z.x;}
}
// World sun expressed in the frame of the boat, heading 1.34 rad.

vec3 ytLocalSun(){
 return vec3(.228753*sunDir.x-.973485*sunDir.z,sunDir.y,.973485*sunDir.x+.228753*sunDir.z);
}
vec3 ytFinish(vec3 p,vec3 n,vec3 eye,float id,float seed,vec3 localSun,float sailing){
 float a=abs(p.z),x=p.x,y=p.y;
 float left=max(.0,dot(n,localSun));
 float edge=1.-sat(dot(n,eye));
 vec3 r=reflect(-eye,n);
 vec3 sky=vec3(.434,.545,.681)*(.66+.34*n.y);
 vec3 warm=vec3(1.,.632,.285);
 vec3 gold=warm*(.41*left+.51*sqrt(left));
 vec3 glass=vec3(.034,.069,.106);
 vec3 teak=vec3(.47,.288,.171);
 vec3 white=vec3(.864,.893,.912);
 vec3 navy=vec3(.039,.117,.169);
 vec3 base=white,col=vec3(0.);
 float spec=.68,ao=1.,sunMask=1.-.28*sailing;
 // Project the sail bag, boom and stays along the low sun, keeping occlusion
 // separate from the cool sky fill on the shaded side of the deck.
 if(id<=2.||id==6.||id==7.){
  vec3 q=p+localSun*((3.578-p.y)/localSun.y);
  float dh=length(vec2(q.x-clamp(q.x,-.761,3.74),q.z));
  float dm=lineD(p.xz,vec2(-.91,0.),vec2(-.91,0.)-localSun.xz*12.);
  sunMask*=.11+.89*st(.04,.16,dm);
  sunMask*=.12+.88*st(.261,.538,dh);
  if(sailing>.5)sunMask*=mix(.49,1.,st(-2.5,.3,p.z+.08*p.x));
 }
 if(id==1.){
  float gap=ytDeck(x)-y;
  if(n.y>.93){
   // Teak planking, margin boards, footwell and non-slip coach surround.
   float rel=ytBeam(x,y)-a;
   float strip=min(rel,a);
   float seam=fract(strip*9.);
   base=teak*(.81+.27*hsh(vec2(floor(strip*9.),seed)));
   base*=.75+.25*st(.02,.115,seam);
   if(rel>.26&&rel<.324)base=white;
   if(rel<.106)base=vec3(.725,.706,.648);
   if(x>2.12&&x<4.661&&a<.63)base*=.39+.27*st(2.2,3.,x);
   vec3 q=p+localSun*((1.784-y)/localSun.y);
   float projected=max(abs(q.z)-.91,abs(q.x-.13)-2.074);
   sunMask*=.08+.92*st(-.081,.103,projected);
   ao=.48+.52*st(.84,1.38,a+max(x-2.17,-2.53-x));
   ao*=1.-.47*blob(a,1.386,.05)*st(-3.,-2.6,x)*(1.-st(1.8,2.9,x));
  }else{
   base*=.95+.04*N(p.xy*vec2(13.,74.));
   if(gap<.061)base=teak;
   if(abs(gap-.115)<.043)base=navy;
   if(abs(gap-.182)<.014)base=vec3(.68,.51,.289);
   if(y<.15)base=vec3(.039,.105,.157);
   if(abs(y-.185)<.021)base=vec3(.288,.425,.493);
   ao*=1.-.39*st(.64,1.,gap)*bell((gap-.931)*7.);
   ao*=.61+.39*st(-.06,.37,y);
   float port=length(vec2(fract((x+.39)*.789)-.5,(gap-.361)*1.7));
   if(port<.139&&abs(x)<2.193){
    base=port>.101?vec3(.485,.515,.534):glass;
    if(port<.101)col+=warm*.155;
   }
   float wash=fb(vec2(x*1.9,y*23.)+seed);
   col+=vec3(.107,.171,.204)*(.30+.70*wash)*blob(y,.387,.219);
   col+=vec3(.084,.097,.114)*blob(gap,.244,.055);
   col+=warm*.061*blob(gap,.26,.233)*blob(x,.6,1.99);
  }
 }else if(id==2.){
  if(n.y>.94){
   ao*=.55+.45*st(.0,.883,length(p.xz-vec2(-.89,0.)));
   ao*=1.-.39*blob(a,.38,.122)*(1.-st(.8,1.83,abs(x-.5)));
   base=mix(white,teak,.216);
  }else{
   float top=1.854-.085*a;
   float u=x;
   float v=y-1.435;
   if(n.x<-.56)u=p.z*1.243;
   if(n.x>.76)u=p.z*1.175;
   float frame=abs(fract((u-.188+.37*v)/.796)-.5);
   float window=max(max((frame-.432)*.796,abs(v)-.174),abs(u-.041)-1.933);
   float idx=floor((u-.188+.37*v)/.796);
   float wkey=hsh(vec2(idx+sign(n.z)*12.,seed*3.));
   float bright=.506+.448*wkey;
   if(wkey<.19)bright=.107;
   if(n.x<-.5)bright*=.27;
   if(n.x>.5&&abs(p.z)>.39)bright*=.42;
   if(window<.055)base=teak*.59;
   if(window<.0){
    base=glass;
    float reflectSky=st(1.49,1.54,y);
    col=mix(vec3(1.,.563,.204),vec3(.97,.768,.443),st(.0,.17,v))*bright;
    col*=.73+.27*st(.0,.082,-window);
    col*=.7+.30*st(.027,.084,abs(frame-.19));
    col+=vec3(.047,.077,.131)*reflectSky;
   }else col+=warm*.14*exp(-19.*window);
   if(y>top-.088)base=teak;
   // The companionway has hardwood washboards and a recessed glazed hatch.
   if(n.x>.89&&a<.42&&y<1.728){
    if(a>.352||y>1.666)base=teak*.65;
    else if(y<1.351)base=teak*(.42+.25*step(.07,fract(y*11.)));
    else base=glass;
    col=(a<.352&&y<1.666&&y>1.351)?warm*(.45+.43*st(1.351,1.631,y)):vec3(.0);
   }
   ao=.55+.45*st(.0,.29,y-1.);
  }
 }else if(id==3.){
  base=vec3(.545,.575,.647);spec=1.35;
 }else if(id==4.){
  base=vec3(.173,.198,.219);spec=.74;
 }else if(id==5.){
  base=mix(vec3(.124,.218,.307),vec3(.102,.247,.238),fract(seed*.711));
  float folds=N(vec2(x*12.+.7*n.y,p.z*13.));
  base*=.73+.48*folds;
  base+=vec3(.116,.135,.15)*blob(n.y,.56+folds*.072,.066);
  base*=.74+.27*st(.077,.165,abs(fract(27.*x+.66*n.y)-.5));
  if(abs(fract(x*1.366)-.5)<.051)base=vec3(.015,.028,.047);
  spec=.28;
 }else if(id==6.){
  base=teak;spec=.49;
 }else if(id==7.){
  base=glass;
  spec=1.38;
  if(n.y>.7){
   col=vec3(.042,.076,.098)+vec3(.071,.078,.083)*sat(.55+.41*r.x);
   if(x<0.?a>.302:a>.347)base=vec3(.34,.35,.364);
  }
 }else if(id==8.){
  return mix(vec3(1.,.149,.041),vec3(1.,.919,.616),st(.07,.61,n.y));
 }else if(id==9.){
  base=vec3(.903,.18,.046);
 }else if(id==10.){
  base=vec3(.903,.922,.916);spec=.39;
 }
 float peak=pow(sat(dot(r,localSun)),79.);
 col+=ao*base*(sky+gold*sunMask);
 col+=spec*(warm*sunMask*(.77*peak+.147*left*edge)+vec3(.136,.184,.242)*edge*edge);
 col+=spec*vec3(.23,.245,.27)*blob(r.y,.176,.11)*st(-.71,.48,r.x);
 return clamp(col,0.,1.);
}
// In sail coordinates u goes from tack to clew and v from foot to head.
// Draft follows a parabolic section that narrows towards the masthead.
// Intersecting its rational surface reduces to one quadratic in ray depth.
void ytCanvas(vec3 o,vec3 d,vec3 tack,vec3 clew,vec3 head,float draft,float jib,
              float footprint,inout float t,inout vec4 h){
 vec3 a=clew-tack,b=head-tack,r=o-tack;
 float det=a.x*b.y-b.x*a.y;
 vec2 pu=vec2(b.y,-b.x)/det,pv=vec2(-a.y,a.x)/det;
 float u=dot(r.xy,pu),v=dot(r.xy,pv);
 float du=dot(d.xy,pu),dv=dot(d.xy,pv);
 float w=r.z-a.z*u-b.z*v,dw=d.z-a.z*du-b.z*dv;
 float A=draft*du*(du+dv)-dw*dv;
 float B=.5*(dw*(1.16-v)-w*dv-draft*(du*(1.-v-2.*u)-dv*u));
 float C=w*(1.16-v)-draft*u*(1.-v-u);
 float k=B*B-A*C;
 if(k<=.0)return;
 float Q=-B-(B<0.?-sqrt(k):sqrt(k));
 for(int i=0;i<2;i++){
   if(i==0&&abs(A)<.0000001)continue;
   float s=i==0?Q/A:C/Q;
   if(s<.0001||s>=t)continue;
   float U=u+s*du,V=v+s*dv,W=1.-U-V;
   if(min(U,min(V,W))<.0)continue;
   float chord=max(.001,1.-V);
   float f=U/chord;
   float tu=a.z+draft*(W-U)/(1.16-V);
   float tv=b.z-draft*U*(.16+U)/sq(1.16-V);
   vec3 n=normalize(vec3(-tu*pu-tv*pv,1.));
   vec3 p=o+s*d;
   vec3 sol=ytLocalSun();
   float back=st(-.25,.2,-d.z);
   float exposure=abs(dot(n,sol));
   float sheen=pow(sat(dot(d,sol)),6.);
   float roll=.22*bell((f-.23)*3.8)+.27*bell((f-.91)*5.);
   float band=V*(jib>.5?13.:12.)+(jib>.5?.249:-.36)*U+.078*sin(6.283*f)*chord;
   float seam=abs(fract(band+.5)-.5);
   float stitch=1.-st(.013,.03+.88*footprint,seam);
   float rim=min(min(U,W)*abs(a.x),V*abs(b.y));
   float border=1.-st(.042,.086+footprint,rim);
   float radial=length(vec2(W*3.7,V*10.));
   float reinforcement=(1.-st(.54,.62,radial))+(1.-st(.65,.78,U*4.+V*10.))+(1.-st(.41,.62,chord*10.));
   float battens=(1.-st(.009,.021+footprint,abs(fract(band*.25+.50)-.5)))*st(.58,.85,f)*(1.-jib);
   float fine=N(vec2(floor(band),jib+77.));
   float tension=.015*sin(44.*f+V*6.)*exp(-3.1*V);
   float transmit=(.41+.56*exposure)*(1.-roll);
   vec3 lit=mix(vec3(.37,.219,.135),vec3(1.17,.86,.485),transmit);
   lit+=vec3(.219,.112,.039)*sheen*(1.-roll);
   vec3 face=vec3(.342,.356,.39)+vec3(.782,.53,.30)*exposure;
   vec3 cloth=mix(face,lit,back)*(.86+.12*fine+.048*jib+tension+.046*V);
   cloth*=1.-.145*stitch-.202*border-.146*reinforcement-.128*battens;
   cloth*=1.-.081*bell((f-.04)*14.);
   cloth+=vec3(.17,.095,.033)*exp(-rim*72.)*sheen;
   t=s;h=vec4(cloth,11.);
 }
}
void yate(vec3 ro,vec3 rd,float key,inout float hit,inout vec3 color,float drive){
 vec3 inv=1./(rd+mix(vec3(-1.e-8),vec3(1.e-8),greaterThanEqual(rd,vec3(0.))));
 vec2 box=ytBounds(ro,inv,vec3(0.,6.68,0.),vec3(5.55,6.96,2.1));
 if(box.y<max(.0,box.x)||box.x>=hit)return;
 // Shift the camera origin closer before intersecting the slender rods.
 float start=max(.0,box.x-.10);
 vec3 o=ro+rd*start;
 float t=hit-start;
 vec4 h=vec4(0.);
 float wire=clamp(.39*pixelAngle*max(start,1.),.014,.046);
 float rod=max(.025,wire);
 vec3 top=vec3(-.613,13.205,0.);
 vec3 foot=vec3(-.91,1.702,0.);
 vec2 body=ytBounds(o,inv,vec3(0.,1.005,0.),vec3(5.5,1.266,2.095));
 if(body.y>max(0.,body.x)&&body.x<t){
  ytHull(o,rd,t,h);
  ytCabin(o,rd,t,h);
  ytBox(o,inv,vec3(-3.326,1.159,0.),vec3(.337,.046,.392),3.,t,h);
  ytBox(o,inv,vec3(-3.326,1.214,0.),vec3(.29,.025,.358),7.,t,h);
  ytBox(o,inv,vec3(.536,1.861,0.),vec3(.532,.069,.442),3.,t,h);
  ytBox(o,inv,vec3(.536,1.951,0.),vec3(.492,.034,.389),7.,t,h);
  ytBox(o,inv,vec3(3.632,1.118,0.),vec3(.133,.219,.124),10.,t,h);
  // Cockpit coaming, paired rails and hull stanchions.
  for(int j=0;j<2;j++){
   float s=j==0?-1.:1.;
   ytBox(o,inv,vec3(3.356,1.121,.816*s),vec3(1.094,.168,.198),10.,t,h);
   ytBox(o,inv,vec3(3.355,1.297,.816*s),vec3(1.087,.025,.197),6.,t,h);
   ytRod(o,rd,vec3(2.663,1.262,.855*s),vec3(2.663,1.488,.855*s),.101,3.,t,h);
   ytRod(o,rd,vec3(-1.84,1.777,.759*s),vec3(1.778,1.777,.759*s),.03,6.,t,h);
   vec3 prev=vec3(-5.151,1.886,0.);
   if(j==0)ytRod(o,rd,vec3(-5.052,1.285,0.),prev,rod,3.,t,h);
   for(int k=1;k<=8;k++){
    float x=-5.122+1.268*float(k),y=ytDeck(x);
    vec3 startPt=vec3(x,y-.055,(ytBeam(x,y)-.096)*s);
    vec3 endPt=startPt+vec3(.0,.595,.0);
    ytRod(o,rd,startPt,endPt,rod,3.,t,h);
    ytRod(o,rd,prev,endPt,k==1||k==8?rod:wire,3.,t,h);
    prev=endPt;
   }
   ytRod(o,rd,prev,vec3(5.0,1.687,0.),rod,3.,t,h);
   // The fenders are stowed on departure.
   if(drive<=.5)for(int i=0;i<3;i++){
    float x=1.25+.49*float(i)+1.27*step(1.5,float(i));
    float y=ytDeck(x),z=ytBeam(x,y);
    vec3 a=vec3(x,y+.19,s*(z+.074)),b=vec3(x-.04,y-.313,s*(z+.11));
    ytRod(o,rd,a,b,.112,10.,t,h);
    ytRod(o,rd,a,vec3(x,y+.544,s*(z-.135)),wire,4.,t,h);
   }
  }
  // Wheel and spokes in the open cockpit, small orange lifering aft.
  vec3 axle=vec3(3.81,1.624,0.);
  ytRod(o,rd,axle,vec3(3.63,1.019,0.),.069,3.,t,h);
  for(int j=0;j<12;j++){
   float a=TAU*float(j)/12.;
   vec3 u=vec3(0.,sin(a),cos(a)),v=vec3(0.,sin(a+.52359878),cos(a+.52359878));
   ytRod(o,rd,axle+.418*u,axle+.418*v,rod,6.,t,h);
   if(j%3==0)ytRod(o,rd,axle,axle+.418*u,rod,3.,t,h);
   vec3 life=vec3(5.02,1.454,-.397);
   ytRod(o,rd,life+.226*u,life+.226*v,.065,9.,t,h);
  }
 }
 vec2 rig=ytBounds(o,inv,vec3(.0,7.046,.0),vec3(5.4,6.48,1.88));
 if(rig.y>max(0.,rig.x)&&rig.x<t){
  ytRod(o,rd,foot,top,.088,3.,t,h);
  ytRod(o,rd,top,top+vec3(0.,.23,.013),.084,8.,t,h);
  ytRod(o,rd,vec3(-4.951,1.247,0.),vec3(-.637,12.30,0.),.054,10.,t,h);
  ytRod(o,rd,vec3(5.035,1.54,0.),top,wire,4.,t,h);
  if(drive>.5){
   float fp=clamp(start*pixelAngle,.004,.117);
   vec3 clew=vec3(3.56,3.53,1.42);
   vec3 jib=vec3(-1.28,2.72,1.28);
   ytCanvas(o,rd,vec3(-.787,3.423,.0),clew,vec3(-.542,13.035,.0),2.28,.0,fp,t,h);
   ytCanvas(o,rd,vec3(-4.809,1.598,.0),jib,vec3(-.65,12.20,.0),2.19,1.,fp,t,h);
   ytRod(o,rd,vec3(-.864,3.334,.0),clew-vec3(.0,.075,.0),.095,3.,t,h);
   ytRod(o,rd,vec3(-.864,1.971,.0),vec3(1.18,3.381,.659),.043,3.,t,h);
   ytRod(o,rd,jib,vec3(1.72,1.326,1.23),wire,4.,t,h);
   ytRod(o,rd,vec3(2.73,3.442,1.163),vec3(2.67,1.364,.661),wire,4.,t,h);
  }else{
  ytRod(o,rd,vec3(-.864,3.334,0.),vec3(3.975,3.466,0.),.107,3.,t,h);
  // Mainsail, furled on the boom, with lashing bands on the cover.
  ytRod(o,rd,vec3(-.704,3.584,0.),vec3(3.65,3.655,0.),.224,5.,t,h);
  ytRod(o,rd,vec3(3.913,3.416,0.),top,wire,4.,t,h);
  ytRod(o,rd,vec3(-.864,1.971,0.),vec3(1.23,3.393,0.),.043,3.,t,h);
  }
  for(int j=0;j<2;j++){
   float s=j==0?-1.:1.;
   vec3 lower=vec3(-.80,5.91,1.115*s);
   vec3 upper=vec3(-.704,9.65,.81*s);
   ytRod(o,rd,vec3(-.801,5.82,0.),lower,.036,3.,t,h);
   ytRod(o,rd,vec3(-.702,9.58,.0),upper,.031,3.,t,h);
   ytRod(o,rd,top,upper,wire,3.,t,h);
   ytRod(o,rd,upper,lower,wire,3.,t,h);
   ytRod(o,rd,lower,vec3(-.304,1.002,1.537*s),wire,3.,t,h);
   ytRod(o,rd,vec3(-.792,5.82,0.),vec3(-1.786,1.02,1.34*s),wire,4.,t,h);
   if(drive<=.5)ytRod(o,rd,vec3(2.81,3.458,0.),vec3(2.674,1.3,.87*s),wire,4.,t,h);
  }
 }
 if(h.w>.5){
  hit=start+t;
  color=h.w==11.?h.xyz:ytFinish(o+t*rd,normalize(h.xyz),-rd,h.w,key,drive>.5?ytLocalSun():sunDir,step(.500001,drive));
 }
}

// Four kelp gulls in loose formation, advancing along local +Z.
// Recenter before intersecting to retain precision on thin feathers.
void avOval(vec3 p,vec3 d,vec3 b,float id,inout float t0,inout vec4 shade){
 vec3 u=p/b,v=d/b;
 float mid=-dot(u,v)/dot(v,v);
 vec3 m=u+v*mid;
 float k=1.-dot(m,m);
 if(k<=0.)return;
 float t1=mid-sqrt(k/dot(v,v));
 if(t1<t0){t0=t1;shade=vec4(normalize((u+t1*v)/b),id);}
}
void avClip(float p,float d,inout vec2 lohi){
 float t=-p/(d+.00000001);
 if(d>0.)lohi.y=min(lohi.y,t);
 else lohi.x=max(lohi.x,t);
}
// Root and tip define the span, sweep, dihedral and half-chord.
void avBlade(vec3 p,vec3 d,vec4 a,vec4 b,float pad,float id,inout float t0,inout vec4 shade){
 vec4 k=(b-a)/(b.x-a.x);
 p-=a.xyz;
 vec3 r=vec3(p.x,p.yz-p.x*k.yz);
 vec3 v=vec3(d.x,d.yz-d.x*k.yz);
 vec2 range=vec2(-2.,t0);
 avClip(-r.x,-v.x,range);
 avClip(r.x+a.x-b.x,v.x,range);
 avClip(r.y-pad,v.y,range);
 avClip(-r.y-pad,-v.y,range);
 avClip(r.z-a.w-r.x*k.w,v.z-v.x*k.w,range);
 avClip(-r.z-a.w-r.x*k.w,-v.z-v.x*k.w,range);
 if(range.x>=range.y)return;
 t0=range.x;
 shade=vec4(normalize(vec3(-k.y,1.,.0))*-sign(v.y),id);
}
void bandada(vec3 ro,vec3 rd,float time,vec3 center,inout float hit,inout vec3 c){
 vec3 org=ro-center;
 float z=-dot(org,rd);
 vec3 off=org+z*rd;
 if(z<-14.||z>hit+14.||dot(off,off)>196.)return;
 for(int i=0;i<4;i++){
   float j=float(i),phase=1.97*j;
   vec3 delta=i==0?vec3(0.,1.,8.3):(i==1?vec3(-4.,-.4,3.3):(i==2?vec3(3.2,.56,-2.7):vec3(-1.,-1.,-9.8)));
   delta+=vec3(1.86*sin(.51*time+phase),.58*cos(.86*time+phase),.91*cos(.4*time+phase));
   vec3 o=org-delta;
   float mid=-dot(o,rd);
   vec3 p=o+rd*mid;
   if(mid<1.||mid>hit+1.||dot(p,p)>1.31)continue;
   float a=-.129*cos(.51*time+phase);
   float roll=.223*sin(.51*time+phase)+.12*cos(.84*time+phase);
   mat2 yaw=mat2(cos(a),sin(a),-sin(a),cos(a));
   mat2 bank=mat2(cos(roll),sin(roll),-sin(roll),cos(roll));
   vec3 d=rd;
   p.xz=yaw*p.xz;d.xz=yaw*d.xz;
   p.xy=bank*p.xy;d.xy=bank*d.xy;
   float flap=st(.38,.9,sin(1.16*time+phase));
   float beat=time*12.13+j*1.97;
   float arm=.302+.113*sin(.94*time+phase)+.552*flap*sin(beat);
   float tip=-.145+.108*sin(.94*time+phase)+flap*(.774*sin(beat-.48)-.079);
   float pad=clamp(pixelAngle*mid*.254,.012,.045);
   float t0=hit-mid;
   vec4 shade=vec4(.0);
   avOval(p,d,vec3(.092,.086,.254),1.,t0,shade);
   avOval(p-vec3(.0,.043,.226),d,vec3(.066,.063,.097),1.,t0,shade);
   avOval(p-vec3(.0,.034,.325),d,vec3(.022,.019,.077),2.,t0,shade);
   avOval(p-vec3(.0,.016,-.252),d,vec3(.102,.024,.147),1.,t0,shade);
   vec4 root=vec4(.024,.021,.006,.123);
   vec4 elbow=root+vec4(.287*cos(arm),.287*sin(arm),-.02,-.018);
   float bend=.48*tip+.52*arm;
   vec4 wrist=elbow+vec4(.177*cos(bend),.177*sin(bend),.043,-.009);
   vec4 knuckle=wrist+vec4(.192*cos(tip),.192*sin(tip),-.061,-.024);
   vec4 endp=knuckle+vec4(.222*cos(tip-.184),.222*sin(tip-.184),-.153,-.071);
   for(int wing=0;wing<2;wing++){
     avBlade(p,d,root,elbow,pad+.012,3.,t0,shade);
     avBlade(p,d,elbow,wrist,pad+.007,3.,t0,shade);
     avBlade(p,d,wrist,knuckle,pad,3.,t0,shade);
     avBlade(p,d,knuckle,endp,pad*.82,4.,t0,shade);
     p.x=-p.x;d.x=-d.x;
   }
   if(shade.w<.5)continue;
   hit=mid+t0;
   float sun=sat(dot(rd,sunDir));
   float light=.139+.17*sat(shade.y)+.3*sat(dot(shade.xyz,sunDir));
   vec3 albedo=shade.w==1.?vec3(.867,.81,.727):(shade.w==2.?vec3(.92,.47,.11):vec3(.442,.448,.474));
   if(shade.w>3.5)albedo*=.28;
   c=light*albedo*(1.-.654*sun)+vec3(.017,.021,.032);
 }
}

vec2 terrainUV(vec2 p){
 vec2 q=p/(1.+abs(p)/2800.);
 return clamp(q*(.5/worldSize)+.25,.0009,.4989);
}
// Height spans two bytes. Some GPUs round a filtered RGBA8 sample
// back to eight bits per channel, creating a moving 2400/255 m step.
// Interpolate the four texels at float precision instead.
vec4 fetchLand(vec2 p){
 vec2 s=terrainUV(p)*vec2(textureSize(iChannel0,0))-.5;
 ivec2 i=ivec2(floor(s));
 vec2 f=fract(s);
 vec4 a=texelFetch(iChannel0,i,0);
 vec4 b=texelFetch(iChannel0,i+ivec2(1,0),0);
 vec4 c=texelFetch(iChannel0,i+ivec2(0,1),0);
 vec4 d=texelFetch(iChannel0,i+ivec2(1,1),0);
 return mix(mix(a,b,f.x),mix(c,d,f.x),f.y);
}
float altitude(vec2 p){
 return decodeDepth(fetchLand(p).rg)*2400.;
}
const float townY=2.3;
const float tileSize=24.;
// Distant houses. Intersect the footprint once and clip the entry
// against both roof planes. Each roof still has a real ridge and pitch.
float caSeed(float q){
 q=fract(.1031*q);q*=q+33.33;q*=q+q;return fract(q);
}
void chalet(vec3 o,vec3 d,vec2 sz,float wall,float key,float kind,inout float hit,inout vec3 rgb){
 vec2 iv=1./(d.xz+vec2(1.e-8));
 vec2 mid=-o.xz*iv,extent=abs(iv)*sz;
 vec2 lo=mid-extent,hi=mid+extent;
 float a=max(.0,max(lo.x,lo.y)),b=min(hit,min(hi.x,hi.y));
 if(a>=b)return;
 float id=key*177.3+5.351;
 float slope=kind>.5?.81:mix(.437,.876,caSeed(id+3.));
 float peak=wall+min(6.08,slope*sz.x);
 slope=(peak-wall)/sz.x;
 vec2 sides=vec2(slope,-slope);
 vec2 speed=d.y+d.x*sides;
 vec2 gap=peak-o.y-o.x*sides;
 vec2 plane=gap/(speed+vec2(1.e-8));
 float entry=max(a,max(speed.x<.0?plane.x:.0,speed.y<.0?plane.y:.0));
 if(entry>=b)return;
 vec3 p=o+entry*d;
 if(p.y<.0 || p.y+abs(p.x)*slope>peak+.006)return;
 hit=entry;
 float wood=caSeed(id+1.31);
 if(entry>a){
   vec3 n=normalize(vec3(sign(p.x)*slope,1.,.0));
   float k=caSeed(id+2.56);
   vec3 metal=mix(vec3(.193,.217,.256),vec3(.514,.581,.631),caSeed(id+11.));
   if(k<.16)metal=mix(vec3(.369,.079,.045),vec3(.611,.162,.079),wood);
   else if(k<.27)metal=mix(vec3(.082,.153,.148),vec3(.231,.324,.308),wood);
   if(kind>.5)metal=vec3(.182,.248,.322);
   rgb=metal*(vec3(.268,.338,.464)+vec3(1.14,.779,.43)*sat(dot(n,sunDir)))+vec3(.11,.103,.102);
   rgb*=.91+.14*caSeed(floor(p.z*1.83)+id);
   return;
 }
 bool endWall=lo.y>lo.x;
 float u=endWall?p.x:p.z;
 float direct=sat(endWall?-sign(d.z)*sunDir.z:-sign(d.x)*sunDir.x);
 vec3 pigment=mix(vec3(.306,.16,.081),vec3(.638,.336,.172),wood);
 if(caSeed(id+41.)>.69&&p.y<wall) pigment=vec3(.753,.664,.569);
 rgb=pigment*(vec3(.131,.185,.261)+vec3(.878,.584,.34)*direct);
 vec2 pane=vec2(u,p.y)/vec2(3.55,3.22);
 float lamp=hsh(floor(pane)+id);
 vec2 edge=abs(fract(pane)-.5);
 if(edge.x<.276&&edge.y<.255&&p.y<wall-.22)
   rgb=lamp>.414?vec3(.995,.597,.247)*(.64+.41*lamp):vec3(.075,.121,.164);
 float eave=wall-p.y;
 float boards=.854+.146*caSeed(floor(p.y*3.13)+id);
 rgb*=boards*(.59+.41*st(.0,1.63,p.y));
 rgb*=1.-.45*st(-1.07,-.26,-abs(eave));
}
void townTree(vec3 o,vec3 d,float height,float radius,float key,float cone,inout float hit,inout vec3 rgb){
 // The town stays below the flight. Rebase the ray at the trunk and
 // resolve the whorls from local metres, even across the whole bay.
 float axis=1./max(.01,dot(d.xz,d.xz));
 float center=-dot(o.xz,d.xz)*axis;
 if(center>hit+radius*1.2 || center<.0)return;
 vec3 p=o+center*d;
 if(p.y<.0 || p.y>=height || dot(p.xz,p.xz)>radius*radius)return;
 vec3 r=seeds(vec2(key*29.71,3.583));
 float y=p.y/height;
 float bottom=mix(.28+.19*r.x,.104+.173*r.y,cone);
 vec2 side=p.xz/radius-(r.xz-.5)*.32*y;
 float dist=length(side);
 float h=(y-bottom)/(1.-bottom);
 float resolution=1.-st(.069,.285,center*pixelAngle/radius);
 float cover=.0;
 float light=.0;
 vec3 tint=vec3(.0);
 float offset=key*139.;
 if(h>0.){
   vec3 uv=vec3(side.x,h,side.y)+offset;
   float lump=arMottle(uv*vec3(3.14,8.12,3.57));
   float leaf=arMottle(uv*vec3(10.28,23.52,11.94));
   float fine=(leaf-.5)*resolution;
   float rim=.37*(lump-.5)+.49*fine;
   if(cone>.5){
     float tier=fract(h*(7.31+4.28*r.z)+.67*dist+.23*lump+r.x);
     float spray=st(.0,.21,tier)*(1.-st(.33,1.,tier));
     float flare=st(.0,.14,h);
     float taper=(1.-h)*(.8+.61*h);
     cover=(.061+taper*(.826+.283*r.x))*(.56+.44*flare);
     cover*=.785+.32*spray+rim;
     light=.27*spray+.76*st(.25,.85,lump+.63*fine);
     tint=mix(vec3(.147,.256,.136),vec3(.354,.389,.102),r.x);
   }else{
     float rise=sqrt(max(.0,4.*h*(1.-h)));
     float lobe=cos(10.*h+7.3*(side.x-side.y)+offset);
     cover=rise*(.69+.21*r.z+.11*lobe+rim);
     light=st(.285,.805,lump+.78*fine+.09*lobe);
     tint=mix(vec3(.228,.34,.146),vec3(.422,.451,.121),r.y);
   }
 }
 if(dist>=cover){
   if(center>=hit||dist>.046*(1.-y)||y>.79)return;
   hit=center;
   rgb=vec3(.093,.075,.047);
   return;
 }
 float inward=sqrt(max(.0,cover*cover-dist*dist)*axis);
 float entry=center-radius*inward;
 if(entry>=hit || entry<=.0)return;
 hit=entry;
 vec2 normal=(side-inward*d.xz)/max(.001,cover);
 float sun=sat(.09+dot(normal,sunDir.xz));
 float exposure=st(.1,.96,y);
 vec3 sky=vec3(.022,.061,.067)*(.42+.9*exposure);
 float direct=(.121+.89*light)*(.137+.863*sun)*(.39+.61*exposure);
 rgb=sky+tint*vec3(1.09,1.03,.74)*direct*(.62+.38*r.z);
}
float edgeCity(vec2 q){
 float away=st(155.,1400.,q.x);
 float border=fb(q*.0048+15.);
 float north=438.+260.*away;
 float south=301.-339.*away;
 float farEdge=1397.-.0046*sq(q.y-141.-227.*away);
 return min(min(q.x+259.,farEdge-q.x),min(q.y+south,north-q.y))+244.*(border-.54);
}
void intersectTown(vec3 ro,vec3 rd,inout float hit,inout vec3 rgb){
 vec3 iv=1./(rd+vec3(.00000018));
 vec2 slab=slabRay(ro-vec3(726.,townY+21.,128.),iv,vec3(990.,21.1,578.));
 float nearT=max(.0,slab.x)+.000075;
 float farT=min(hit,slab.y);
 if(nearT>=farT)return;
 vec2 cell=floor((ro.xz+nearT*rd.xz)/tileSize);
 vec2 rayStep=sign(rd.xz);
 vec2 tileStep=tileSize*abs(iv.xz);
 vec2 edge=((cell+.5+.5*rayStep)*tileSize-ro.xz)*iv.xz;
 for(int i=0;i<45;i++){
   vec2 center=(cell+.5)*tileSize;
   float border=shoreDist(center);
   // Streets are 96 metres apart, with the seafront road curving west.
   float city=border>4.?edgeCity(center):-1.;
   if(city>0.){
     vec3 lot=seeds(cell+vec2(91.31,77.13));
     vec3 key=seeds(cell+vec2(39.6,55.41));
     vec2 block=mod(cell-vec2(2.,.0),4.);
     vec2 setback=vec2(block.x==0.?1.:(block.x==3.?-1.:.0),block.y==0.?1.:(block.y==3.?-1.:.0));
     bool hero=cell.x==0.&&cell.y==1.;
     bool park=abs(center.x-144.)<43.&&abs(center.y-144.)<43.;
     float inland=st(204.,1387.,center.x);
     float lowland=altitude(center);
     if(lowland>22.)lowland=23.;
     float clearance=st(0.,159.,city);
     float density=.906-.39*inland-.61*(1.-clearance);
     density*=1.-st(12.,23.,lowland);
     bool build=hero||(border>17.2&&lot.z>1.-density&&!park);
     vec3 p=ro-vec3(center.x,max(townY,lowland-1.3),center.y);
     if(build){
       vec2 extent=hero?vec2(7.6,9.6):vec2(5.1+2.72*key.z,5.83+2.1*lot.x);
       vec2 move=hero?vec2(.0):setback*2.72+(key.xy-.5)*1.18;
       float wall=hero?6.8:3.1+3.17*floor(3.18*key.y)+.71*lot.y;
       vec3 q=p-vec3(move.x,.0,move.y);
       vec3 ray=rd;
       if(!hero&&lot.y>=.678){q=vec3(-q.z,q.y,q.x);ray=vec3(-rd.z,rd.y,rd.x);}
       chalet(q,ray,extent,wall,hero?.42:key.x,hero?1.:0.,hit,rgb);
     }
     vec2 pos=vec2(key.z<.5?-1.:1.,key.x<.46?-1.:1.)*8.52;
     if(setback.x!=.0)pos.x=-setback.x*8.25;
     if(setback.y!=.0)pos.y=-setback.y*8.25;
     float radius=2.94+lot.z*.394;
     float high=9.28+8.6*lot.y;
     float cone=step(.481,lot.x);
     if(!build){
       pos=(lot.xy-.5)*8.1;
       radius=4.25+1.61*key.x;
       high=15.+10.42*key.z;
       cone=step(.173,lot.z);
     }
     if(hero){pos=vec2(8.9,8.6);high=16.6;}
     if(border>13.75||(!build&&border>8.)){
       townTree(p-vec3(pos.x,.0,pos.y),rd,high,radius,key.z,cone,hit,rgb);
       if(build&&!hero&&lot.x>.263){
         vec2 extra=vec2(-pos.x,.981*pos.y);
         if(setback.x!=.0)extra=vec2(pos.x,-pos.y);
         townTree(p-vec3(extra.x,.0,extra.y),rd,9.2+8.*lot.z,3.15,lot.z,step(.6,key.x),hit,rgb);
       }
       if(!build&&lot.x>.248)townTree(p+vec3(7.5,.0,7.5),rd,13.+9.*key.y,3.79,lot.z,1.,hit,rgb);
     }
   }
   if(min(edge.x,edge.y)>min(hit,farT))break;
   if(edge.x<edge.y){cell.x+=rayStep.x;edge.x+=tileStep.x;}
   else{cell.y+=rayStep.y;edge.y+=tileStep.y;}
 }
}
float streetCoord(vec2 p){
 vec2 streets=abs(mod(p+vec2(0.,48.),96.)-48.);
 return min(streets.x,streets.y);
}
vec3 floorColor(vec2 p,float edge){
 float random=N(p*vec2(.78,.81));
 float detail=N(p*11.);
 float grass=.53*fb(.399*p)+.24*detail+.23*random;
 vec3 color=mix(vec3(.028,.063,.037),vec3(.414,.421,.164),grass);
 float road=streetCoord(p);
 float d=abs(fract((p.y+2.)/24.)-.5)*24.;
 if(d<1.05&&p.x<8.32)color=vec3(.432,.354,.254)*(.68+.33*detail);
 float shadow=st(.0,4.4,length(max(vec2(0.),abs(mod(p,24.)-12.)-vec2(6.,7.))));
 color*=.55+.45*shadow;
 float beach=6.89+.092*sin(p.y*.54)+.07*fb(.81*p);
 float walk=abs(edge-7.997);
 if(edge<15.9)road=min(road,abs(edge-11.82)+1.16);
 if((road<5.14||walk<.99)&&edge>beach){
   float roughness=.68+.17*random+.22*detail;
   color=vec3(.277,.272,.258)*roughness;
   if(road>3.78||walk<1.21){
     color=vec3(.577,.516,.438)*roughness;
     if(fract(p.x)<.021||fract(p.y)<.029)color*=.757;
   }else if(edge<16.&&abs(edge-11.82)<.088&&fract(p.y*.182)>.5)color=vec3(.921,.779,.378);
   else if(road<.073&&fract((p.x+p.y)*.173)>.485)color=vec3(.943,.733,.388);
   if(road<3.75&&road>3.47)color+=.377;
 }
 if(edge<beach){
    color=mix(vec3(.277,.236,.208),vec3(.764,.653,.506),st(.22,2.98,edge+.42*random));
    color*=.761+.241*detail+.17*random;
    color+=vec3(.582,.615,.537)*bell((edge-.19-.081*random)/.158);
    float baseZ=floor((p.y+2.)/4.)*4.;
    for(int j=0;j<5;j++){
       vec3 f=seeds(vec2(baseZ,2.4+float(j)));
       float x=j<3?(f.x*2.12-.53):(3.73+2.24*f.x);
       float r=.148+.695*sq(f.z);
       vec2 dp=vec2(p.x-coast(baseZ)-x,p.y-baseZ-(f.y-.5)*2.93);
       vec2 uv=vec2(.522, .91)*(dp/r-vec2(.42,-.27));
       color*=.363+.637*st(.39,1.17,length(uv));
    }
 }
 if(edge>5.&&edge<22.){
   vec2 q=vec2(edge-7.56,mod(p.y+8.,16.)-8.);
   float stripe=lineD(q,vec2(.0),vec2(10.31,-6.24));
   color*=1.-.47*(1.-st(.0,.15+.038*length(q),stripe));
   color*=1.-.51*bell(length(q*vec2(1.1,.67)-vec2(.0,2.01)));
   color+=vec3(.218,.121,.033)*bell(length(q)*.498);
 }
 return color;
}
// A low shelf and sand bank meet at the same waterline as the reflected ray.
void beachHit(vec3 o,vec3 d,inout float hit,inout vec3 c){
 if(d.y>=0.||o.y<.0)return;
 float t=max(.0,(townY-o.y)/d.y);
 if(t>=hit)return;
 vec3 p=o+d*t;
 float e=shoreDist(p.xz);
 if(e<7.){
    float endT=min(hit,-o.y/d.y);
    if(shoreDist(o.xz+d.xz*endT)<.0)return;
    for(int i=0;i<9;i++){
       float mid=.5*(t+endT);
       vec3 q=o+d*mid;
       if(q.y<townY*sat(shoreDist(q.xz)/7.))endT=mid;
       else t=mid;
    }
    t=endT;p=o+d*t;e=shoreDist(p.xz);
 }
 if(t>0.&&t<hit&&edgeCity(p.xz)>-68.){
   hit=t;c=floorColor(p.xz,e);
 }
}
// Bounded ray intersections for the L-shaped timber jetty.
void jetBox(vec3 ro,vec3 iv,vec3 b,float id,inout float t,inout vec4 data){
 vec3 m=-ro*iv,w=abs(iv)*b,n=m-w,v=m+w;
 float a=max3(n);
 if(a>0.&&a<t&&a<min3(v)){t=a;data=vec4(-sign(iv)*step(vec3(a),n),id);}
}
void jetSpan(vec3 ro,vec3 rd,float extent,float width,inout float hit,inout vec3 c){
 vec3 iv=1./(rd+vec3(.000001));
 vec2 span=slabRay(ro-vec3(.0,2.6,.0),iv,vec3(extent+.25,2.7,width+.25));
 if(max(.0,span.x)>min(hit,span.y))return;
 vec4 normal=vec4(.0);
 jetBox(ro-vec3(.0,1.438,.0),iv,vec3(extent,.203,width),1.,hit,normal);
 for(int i=0;i<2;i++){
   float z=(width-.202)*(i==0?-1.:1.);
   jetBox(ro-vec3(.0,1.083,z),iv,vec3(extent,.185,.123),2.,hit,normal);
   jetBox(ro-vec3(.0,2.51,z),iv,vec3(extent,.054,.05),3.,hit,normal);
   jetBox(ro-vec3(.0,2.17,z),iv,vec3(extent,.023,.025),3.,hit,normal);
   float d=(z-ro.z)/(rd.z+.00001);
   vec3 p=ro+clamp(d,span.x,span.y)*rd;
   float x=round(p.x/3.)*3.;
   if(abs(x)>extent)continue;
   jetBox(ro-vec3(x,1.19,z),iv,vec3(.127,1.528,.132),2.,hit,normal);
   jetBox(ro-vec3(x,2.706,z),iv,vec3(.149,.044,.15),3.,hit,normal);
   if(i==0&&abs(mod(x+4.,12.)-4.)<.2){
     jetBox(ro-vec3(x,3.,z),iv,vec3(.068,1.79,.072),4.,hit,normal);
     jetBox(ro-vec3(x,4.56,z),iv,vec3(.165,.24,.165),5.,hit,normal);
     jetBox(ro-vec3(x,4.846,z),iv,vec3(.257,.063,.257),4.,hit,normal);
   }
 }
 if(normal.w<.5)return;
 vec3 p=ro+rd*hit;
 float s=N(p.xz*vec2(.49,21.)+p.y*4.);
 float light=.32+.65*sat(dot(sunDir,normal.xyz));
 vec3 rgb=vec3(.463,.278,.153)*(.68+.57*s);
 if(normal.w<1.5){
    rgb*=.74+.56*hsh(vec2(floor(p.x*4.),4.));
    if(fract(p.x*4.)<.047)rgb*=.45;
    if(abs(p.z)>width-.24)rgb=vec3(.88,.821,.706);
 }
 if(normal.w>2.5)rgb=vec3(.594,.637,.679);
 if(normal.w>3.5)rgb=vec3(.067,.083,.071);
 c=rgb*light*st(-.327,.781,p.y)+vec3(.028,.034,.056);
 if(normal.w>4.5)c=vec3(1.5,.945,.329);
}
void marina(vec3 o,vec3 d,inout float hit,inout vec3 c){
 vec3 p=o-vec3(-37.,.0,98.);
 jetSpan(p,d,36.,1.82,hit,c);
 p=o-vec3(-75.8,.0,100.);
 jetSpan(p.zyx,d.zyx,18.,2.9,hit,c);
}
// The boat, the wave train and its reflection share this moving frame.
const vec2 heading=vec2(-.228753,.973485);
vec2 crossing(float time){
 return vec2(-256.,-55.)+3.63*time*heading;
}
mat2 yawSail(){
 return mat2(.228753,.973485,-.973485,.228753);
}
void sailboat(vec3 o,vec3 d,float time,inout float hit,inout vec3 c){
 vec2 center=crossing(time);
 vec3 q=o-vec3(center.x,.048*sin(time*1.31)-.042,center.y);
 vec3 ray=d;
 q.xz=yawSail()*q.xz;ray.xz=yawSail()*ray.xz;
 float heel=.095+.027*sin(1.01*time)+.013*sin(time*1.51);
 mat2 tip=mat2(cos(heel),sin(heel),-sin(heel),cos(heel));
 q.yz=tip*q.yz;ray.yz=tip*ray.yz;
 float pitch=.009*sin(1.79*time);
 mat2 dip=mat2(cos(pitch),sin(pitch),-sin(pitch),cos(pitch));
 q.xy=dip*q.xy;ray.xy=dip*ray.xy;
 yate(q,ray,.136,hit,c,1.);
}



// Only the light, slope and height are cached. Every hit is traced from
// the current eye, including rays reflected off the water.
vec3 cloudscape(vec3 rd){
 vec2 p=vec2(.5+atan(rd.x,rd.z)/TAU,.5+max(.003,asin(clamp(rd.y,-.999,.999)))/PI);
 vec3 c=showLayer(L_CLOUDS)?textureLod(iChannel0,p,0.).rgb:skyGradient(rd);
 if(showLayer(L_PEAKS) && highView>.0 && rd.y<.137){
   // Ridges beyond the surveyed basin. Long flutes and high snowfields.
   float a=atan(rd.x,rd.z);
   float h=.024+.085*fb(vec2(a*11.,391.))+.019*ridge(vec2(a*33.,247.));
   h+=.007*(fb(vec2(a*121.,111.))-.5);
   float peak=fb(vec2(a*14.,136.))*.055+.014+.007*N(vec2(a*83.,54.));
   float warm=pow(sat(dot(rd,sunDir)),5.8);
   vec3 horizon=mix(vec3(.396,.491,.564),vec3(.957,.715,.512),warm);
   float foot=1.-st(-.044,.061,rd.y);
   vec2 q=vec2(a,rd.y);
   float spurs=fb(q*vec2(71.,27.)+rd.y*37.);
   float snowline=rd.y+.028*(spurs-.56)+.019*(fb(q*153.)-.46);
   float snow=st(.078,.106,snowline);
   float sunlit=st(.373,.684,spurs);
   vec3 far=horizon*(.884+.141*sunlit*(1.-foot)+.198*foot);
   far+=mix(vec3(.117,.122,.129),vec3(.357,.312,.237),sunlit)*snow*(1.-.35*warm);
   c=mix(c,far,highView*.94*(1.-st(h-.001,h+.001,rd.y)));
   vec3 nearHill=horizon*(.808+.223*foot+.091*fb(q*vec2(64.,33.)-rd.y*9.)*(1.-foot));
   c=mix(c,nearHill,highView*.86*(1.-st(peak-.001,peak+.001,rd.y)));
 }

 float m=length(rd-sunDir);
 c=mix(c,c*vec3(.81,.94,1.17)+vec3(.0,.026,.052),.54*highView);
 if(!showLayer(L_SUN))return c;
 c+=vec3(.39,.267,.114)*exp(-m*22.);
 c+=vec3(.17,.226,.125)*exp(-m*62.);
 c+=vec3(2.38,1.752,1.412)*(1.-st(.012,.013+pixelAngle,m));
 return c;
}
// The lookup is in world metres, never in screen coordinates. Each ray
// meets a single surface with relief from both terrain and tree tops.
vec4 crowns(vec2 xz){
 vec2 q=mat2(.91138,-.41156,.41156,.91138)*xz/7.57;
 vec2 tile=(mod(q-vec2(-224.,64.),128.)+1.)/130.;
 return textureLod(iChannel0,vec2(.5,.0)+tile*.5,0.);
}
float axisClear(vec2 q){
 float a=lineD(q,vec2(-1390.,164.),vec2(-1509.,294.));
 float b=lineD(q,vec2(-1509.,294.),vec2(-1551.,333.));
 float v=lineD(q,vec2(-1551.,333.),vec2(-1670.,375.));
 return min(min(a,b),v);
}
float forestDepth(float d,float h,float slope,vec2 ground){
 // The glade has no crowns. Match the tree placement on the ridge
 // so its far representation cannot push the soil up during the flight.
 float density=1.;
 if(ground.x< -1378. && ground.x> -1682. && ground.y>152. && ground.y<387.)
   density=st(1.8,8.4,axisClear(ground));
 return density*st(60.,138.,d)*(1.-st(940.,2480.,d))*st(5.,21.,h)*
        (1.-st(784.,1060.,h))*(1.-st(.49,.87,slope));
}
float forestGap(vec3 p,float d){
 vec4 a=fetchLand(p.xz);
 float h=decodeDepth(a.rg)*2400.;
 float gap=p.y-h;
 if(!showLayer(L_FOREST) || gap>20. || gap<=0. || d>=2480. || d<60. || h<=5.)return gap;
 return gap-20.*crowns(p.xz).r*forestDepth(d,h,a.b,p.xz);
}

float horizonHit(vec3 ro,vec3 rd,float endT){
 if(rd.y>.54&&ro.y>0.&&length(ro.xz)<300.)return endT;
 if(endT<=348.-length(ro.xz))return endT;
 float d=max(.35,348.-length(ro.xz));
 float prev=d, above=0.;
 // Anchor samples to planes fixed in the forest as the camera moves.
 bool useX=abs(rd.x)>abs(rd.z);
 float axis=useX ? rd.x : rd.z;
 float cell=1.671;
 float spacing=cell/max(.62,abs(axis));
 float phase=(useX?ro.x:ro.z)*sign(axis)/cell;
 for(int i=0;i<368;i++){
   if(d>10650.)break;
   if(d>=endT){
     if(rd.y>=0.||endT>10500.||endT<.09)break;
     d=endT-.025;
   }
   vec3 p=ro+rd*d;
   if(p.y>1640.&&rd.y>.0)break;
   float gap=forestGap(p,d);
   if(gap<=0. && p.y>.00001){
     // Reuse the bracket from the march. Interpolating inside it prevents
     // small jumps when the last bisection changes sides on nearby soil.
     for(int k=0;k<6;k++){
       float mid=(prev+d)*.5;
       float g=forestGap(ro+rd*mid,mid);
       if(g<.0){d=mid;gap=g;}
       else {prev=mid;above=g;}
     }
     float fraction=sat(above/max(.00001,above-gap));
     d=mix(mix(prev,d,fraction),d,st(120.,180.,d));
     return d;
   }
   if(d>=endT-.026)break;
   prev=d; above=gap;
   float stepSize=2.08+.011*d+.0000012*d*d;
   if(p.y<64.)stepSize=min(24.,stepSize);
   // The inner basin is flat. Increase the stride over open water,
   // reducing it again as the ray approaches wooded slopes.
   if(p.y==gap)stepSize=max(stepSize,57.);
   if(showLayer(L_FOREST) && d>60. && d<2480. && gap<p.y-5. && p.y<1080.){
      float scale=1.-st(940.,2480.,d);
      if(gap<23.*scale && d<1420. && gap<p.y-12.){
         float nextD=d+max(.23,.185*gap-(.5*spacing));
         d=(ceil(phase+nextD/spacing)-phase)*spacing;
      }else{
         if(gap<22.*scale)stepSize=min(stepSize,1.36+.00377*d);
         d+=max(stepSize,min(425.,max(gap-15.1*scale,.405*gap)*.69));
      }
   } else d+=max(stepSize,min(425.,gap*.69));
 }
 return endT;
}
// Grove coordinates follow the outward rise of the slopes. Neighbouring
// cells overlap so the sun can pick out a crown above a darker understory.
vec3 canopy(vec2 p,float sprig){
 vec2 a=floor(p);
 vec2 f=fract(p);
 float h=-1.4;
 vec3 best=vec3(.0);
 for(int j=-1;j<=1;j++){
   for(int i=-1;i<=1;i++){
      vec2 b=vec2(float(i),float(j));
      vec3 tree=seeds(a+b+66.73);
      vec2 q=(f-b-.11-.78*tree.xy);
      float r=length(q*vec2(1.24,.87));
      float d=tree.z*.385-r*(1.64-.48*tree.y);
      if(d>h){
         h=d;
         best=vec3(q,tree.z);
      }
   }
 }
 float peak=st(-.74,.15,h+.33*(sprig-.5));
 float edge=st(-.44,.37,-best.x*.99+best.y*.48+.71*(sprig-.5));
 return vec3(peak,edge,best.z);
}
vec3 distant(vec3 p,vec3 rd,float dist){
 vec4 meta=fetchLand(p.xz);
 float slope=meta.b;
 float sun=meta.a;
 float s=2.38+.0016*dist;
 vec2 eps=vec2(s,0.);
 vec2 grad=vec2(altitude(p.xz+eps.xy)-altitude(p.xz-eps.xy),
                altitude(p.xz+eps.yx)-altitude(p.xz-eps.yx));
 vec3 norm=normalize(vec3(-grad.x,2.*s,-grad.y));
 float side=dot(norm,sunDir);
 float nLight=sat(.585+side*.78);
 float face=st(.041,.39,slope);
 // Stretch outward up each hillside. Both sides of the glacial valley
 // get the same density of foliage, including steep slopes.
 vec2 uv=p.xz*(1.+.83*p.y/max(184.,length(p.xz)));
 vec2 crag=vec2(p.x*.81+p.z*.67+.21*p.y,p.y*.82-.21*p.x+.4*p.z);
 float groves=fb(p.xz*.0105+.0012*p.y);
 float leaf=fb(uv*.56+p.y*.128);
 float tuft=fb(uv*vec2(.069,.103));
 float needle=fb(crag*vec2(.47,.83)+uv*.45);
 float footprint=pixelAngle*dist;
 float close=(1.-st(1480.,3970.,dist))*(1.-.72*st(.69,3.78,footprint));
 vec3 top=vec3(.55,.5,.5);
 if(showLayer(L_FOREST) && dist<3970.)top=mix(top,canopy(uv*vec2(.162,.158)+.31*vec2(leaf,tuft),needle),close);
 float cool=st(.231,.76,groves+.35*(tuft-.5));
 vec3 needles=mix(vec3(.041,.086,.099),vec3(.148,.204,.111),cool);
 vec3 broad=mix(vec3(.148,.176,.094),vec3(.357,.304,.121),cool);
 float species=st(.331,.654,fb(uv*.00461+74.21)+.36*(tuft-.47)+.23*(top.z-.5));
 needles=mix(needles,vec3(.105,.206,.083),highView*.69);
 vec3 forest=mix(needles,broad,species);
 float canopyShade=.492+.632*top.x+.246*top.y+.26*(top.z-.5);
 float variation=.80+.338*st(.276,.677,tuft)+(.455*(leaf-.5)+.563*(needle-.5))*(1.-.63*st(.42,2.38,footprint));
 float gap=st(.624,.78,groves+.239*(tuft-.5)+.041*face);
 forest=mix(forest,vec3(.436,.355,.171),gap);
 float fracture=fb(crag*vec2(.091,.038));
 float veins=ridge(crag*vec2(.063,.144)+2.*fracture);
 float strata=fb(vec2(crag.x*.079,crag.y*.327-crag.x*.116+2.71*fracture));
 float exposed=st(.582,.835,slope+.316*(fracture-.54)+.23*(groves-.48)+.081*(strata-.5));
 float barren=st(792.,1160.,p.y+166.*(groves-.46));
 vec3 rock=mix(vec3(.095,.101,.119),vec3(.519,.433,.352),.28*fracture+.61*strata+.28*(veins-.6));
 rock*=.71+.62*needle+.53*(leaf-.5);
 float bare=max(exposed,barren);
 vec3 color=mix(forest*variation*canopyShade,rock,bare);
 float snow=st(1035.,1220.,p.y-261.*slope+209.*(fracture-.46));
 color=mix(color,vec3(.781,.854,.956),snow);
 float sky=.398+.354*norm.y+.291*nLight;
 float light=sun*(.48+.94*nLight);
 vec3 ambient=vec3(.551,.723,1.018)*sky;
 vec3 solar=vec3(1.532,1.094,.66)*pow(light,.853);
 float lowFog=st(.36,.735,fb(p.xz*.0031+p.y*.00079+25.4));
 float band=st(.152,.645,lowFog+.129*tuft);
 float cloud=.41+.59*band;
 color*=ambient*(.79+.23*cloud)+solar*cloud;
 color+=vec3(.083,.061,.027)*light*st(.44,.77,tuft);
 color+=vec3(.103,.083,.041)*(1.-bare)*top.x*top.y*(.15+.91*light);
 color*=.65+.35*st(.0,10.,p.y);
 // Sun through the trees. A few samples towards the low sun darken
 // overlapping crowns while leaving the outermost tips backlit.
 if(showLayer(L_FOREST) && dist<2250. && dist>55. && p.y<1070.){
   vec4 tree=crowns(p.xz);
   float base=decodeDepth(meta.rg)*2400.;
   float amount=forestDepth(dist,base,slope,p.xz);
   float weight=st(63.,152.,dist)*(1.-st(548.,2080.,dist))*(1.-bare)*st(5.,19.,base);
   vec2 ahead=p.xz+sunDir.xz*6.8;
   float h1=altitude(ahead)+crowns(ahead).r*20.*amount;
   vec2 above=p.xz+sunDir.xz*17.8;
   float h2=altitude(above)+crowns(above).r*20.*amount;
   float occlusion=st(-2.3,3.7,max(h1-p.y-1.18,h2-p.y-3.06));
   float rim=tree.b*tree.b;
   float cap=tree.g;
   float leafNoise=arMottle(p*vec3(2.97,4.47,2.97));
   float brush=arMottle(p*vec3(1.2,1.7,1.02));
   float detail=1.-st(.24,1.82,footprint);
   float lightPatch=st(.25,.73,.31*leaf+.27*needle+.42*mix(tuft,leafNoise,detail));
   float cluster=.56*groves+.44*fb(p.xz*.019+tuft*.34);
   float sunSpot=st(.33,.69,cluster+.1*(brush-.5)+.21*(lowFog-.5));
   weight*=.48+.51*st(.13,.53,cluster);
   float openSky=.37+.63*norm.y;
   float energy=(1.-.73*occlusion)*(.18+.82*st(-.19,.59,side+.22))*(.34+.66*cloud);
   energy*=.43+.68*sunSpot;
   float exposure=(.24+.76*tree.b)*(.781+.42*lightPatch);
   vec3 crown=mix(vec3(.063,.115,.129),vec3(.206,.203,.054),tree.a);
   vec3 under=vec3(.026,.062,.071)+crown*vec3(.43,.63,.79)*(.47+.42*lightPatch+.33*tuft)*openSky;
   vec3 gold=mix(vec3(.227,.227,.061),vec3(.491,.319,.084),tree.a);
   vec3 beam=gold*energy*(.8*cap*cap+.36*rim)*(.25+1.18*lightPatch)*(.36+1.17*brush);
   vec3 reflected=vec3(.116,.125,.117)*st(.81,1.,tree.b)*(.243+lightPatch)*energy;
   vec3 copses=(under+beam+reflected)*(.57+.59*exposure);
   copses+=vec3(.194,.127,.063)*pow(sat(dot(rd,sunDir)),6.)*(.27+.73*tree.b);
   float patchLight=st(.32,.66,.49*leafNoise+.51*brush);
   copses*=mix(.85+.34*tuft,.623+.749*patchLight,detail);
   copses*=.73+.52*groves;
   copses+=vec3(.057,.056,.042)*st(.65,.86,lightPatch)*energy*rim;
   copses=mix(copses,color,.23+.21*st(210.,921.,dist));
   color=mix(color,copses,weight);
 }
 // A blue fill in the shade, warmer forward scattering down the lake.
 float facing=sat(dot(rd,sunDir));
 float glare=pow(facing,8.);
 float low=exp(-p.y/250.);
 if(showLayer(L_MIST)){
 float air=1.-exp(-dist*(.000198+.000084*low));
 vec3 haze=mix(vec3(.373,.475,.609),vec3(.942,.576,.332),.778*glare);
 color=mix(color,haze,air*.928);
 float footHaze=exp(-p.y/129.)*st(351.,2580.,dist);
 float trail=bell((p.y-78.-49.*lowFog)/49.)*lowFog*st(511.,1800.,dist);
 color+=vec3(.124,.137,.156)*footHaze+vec3(.085,.088,.092)*trail;
 color*=.804+.196*st(140.,1724.,dist);
 color+=vec3(.043,.049,.067)*exp(-p.y/91.)*st(280.,910.,dist);
 float aureole=exp(-length(rd-sunDir)*8.6);
 color+=vec3(.342,.171,.066)*aureole*st(231.,1331.,dist);
 float fogBank=exp(-p.y/32.)*st(395.,1180.,dist);
 float sunset=exp(-length(rd-sunDir)*4.84);
 color+=vec3(.128,.113,.102)*fogBank+vec3(.096,.057,.039)*sunset;
 color+=vec3(.077,.079,.093)*bell((p.y-49.*lowFog-9.)/26.)*st(347.,1308.,dist);
 }
 color*=vec3(.758,.771,.819);

 if(dist<121.){
 float bed=1.-st(48.,121.,dist);
 vec2 ground=p.xz;
 // The forest floor has a fixed altitude even where crowns gain volume.
 float landY=decodeDepth(meta.rg)*2400.;
 vec2 bedUV=ground*(1.+.83*landY/max(184.,length(ground)));
 float herbs=fb(bedUV*vec2(.069,.103));
 float groundLeaf=fb(bedUV*.56+landY*.128);
 float micro=fb(ground*2.72);
 float bush=fb(ground*.733+4.6*herbs);
 vec3 litter=mix(vec3(.131,.079,.028),vec3(.32,.313,.09),st(.31,.529,bush));
 litter*=.68+.59*micro+.19*groundLeaf;
 vec3 cover=litter;
 color=mix(color,cover*(.298+.54*sky+.167*light),bed*.718);
 // At the crest, moss and ferns lie between the trunks.
 if(bed>.001) {
   vec2 bank=vec2(ground.x*.77+ground.y*.64,ground.y*.77-ground.x*.64);
   float hummocks=fb(bank*.366+2.5*herbs+micro*.16);
   float blades=fb((bank*vec2(.91,2.77)+hummocks*2.11));
   float shade=st(.346,.646,.72*hummocks+.28*bush);
   float dappling=st(.38,.78,.74*herbs+.26*groves);
   vec3 fern=mix(vec3(.051,.092,.059),vec3(.344,.363,.084),shade);
   fern*=.347+.262*micro+.823*blades;
   fern*=.75+.68*dappling;
   fern+=vec3(.212,.171,.063)*st(.652,.831,blades)*shade;
   float shadeSample=showLayer(L_FOREST)?crowns(ground+sunDir.xz*9.4).r:0.;
   float shelter=st(.04,.67,shadeSample);
   fern*=vec3(.87,.74,.82)*(.94-.49*shelter);
   color=mix(color,fern,.71*bed);
 }
 }
 color+=vec3(.031,.053,.013)*highView*st(.14,.65,tuft);
 
 color+=vec3(.227,.097,.033)*pow(facing,23.)*st(236.,3170.,dist);
 return color;
}
vec3 aerial(vec3 rgb,vec3 ro,vec3 ray,float dist){
 if(!showLayer(L_MIST))return rgb;
 float h=ro.y+ray.y*dist;
 float sun=pow(sat(dot(ray,sunDir)),4.);
 float fog=1.-exp(-.00061*dist);
 float dust=exp(-max(0.,h)/189.);
 vec3 scatter=mix(vec3(.411,.531,.716),vec3(.916,.631,.365),sun);
 vec3 c=mix(rgb,scatter,fog*(.749+.153*dust));
 c+=vec3(.116,.079,.042)*sun*sun*st(.0,513.,dist);
 c+=vec3(.048,.037,.026)*st(24.,412.,dist)*exp(-max(.0,h)/80.);
 return c;
}
// Local origin is the worn crown of the western overlook. The main
// joint runs out towards the lake. Two lower shelves turn down the sides.
float penMax(float a,float b,float r){
 float h=max(.0,r-abs(a-b));
 return max(a,b)+(.25/r)*h*h;
}
vec2 penStrike(vec3 p){
 return vec2(p.x*.79+p.z*.61+p.y*.37,p.z*.79-p.x*.61+p.y*.26);
}
float penRock(vec3 p){
 vec2 q=penStrike(p);
 float u=.69*N(q*.52+1.57)+.31*N(1.42*q);
 float v=N(q*.217+.43*u);
 float ridge=q.y+.51*u;
 float ledge=p.y-.0725*q.x-.128*ridge;
 float hump=sq(p.x*.081)+sq(p.z*.091);
 // A low domed cap, flanked by joints along two directions of cleavage.
 float crown=p.y+.87*hump+.062*p.x-.29+.238*(v-.5);
 float shear=.38*st(-.13,.33,ridge+1.18)-.4*st(-.04,.28,ridge-2.6);
 crown+=shear+.18*abs(fract(q.x*.259+u*.252)-.5);
 crown+=.47*st(1.74,2.57,-q.x+.22*u)+.36*st(6.2,7.7,q.y);
 float side=length(vec2(p.x*.822,p.z+.173*p.x))-(9.73-.156*p.y);
 side=penMax(side,abs(q.x-.31*q.y+.071*p.y)-10.36,1.2);
 side=penMax(side,abs(q.y+.07*q.x)-8.44+.26*p.y,1.83);
 side=penMax(side,abs(p.z)-11.56,1.27);
 side=penMax(side,abs(p.x)-13.64,.87);
 float d=penMax(crown,side,2.4);
 // A second slab juts out at the lip.
 float stepRock=length(vec2((p.x+4.91)*.87,p.z+1.7))-(6.31-.064*p.y);
 float low=ledge+2.03+.338*abs(q.x*.26);
 stepRock=penMax(stepRock,low,1.11);
 d=-penMax(-d,-stepRock,.32);
 float undulation=(.647-u)*.233+.763*(.49-v)+.067*(.42-N(4.19*q));
 return max(d+undulation,-p.y-16.);
}
// Fade only the unresolved octaves, before they can displace the veins.
float stoneNoise(vec2 p,float width){
 vec4 a=1.-smoothstep(vec4(.38),vec4(1.28),width*vec4(1.,2.09,4.3054,8.74));
 float g=.52*a.x*(N(p)-.5);p=rot*p*2.09+8.7;
 g+=.26*a.y*(N(p)-.5);p=rot*p*2.06+11.;
 g+=.135*a.z*(N(p)-.5);p=rot*p*2.03+19.;
 return .5+g+.085*a.w*(N(p)-.5);
}
vec3 penStone(vec3 p,vec3 ray,float distanceToEye){
 float w=max(.001,distanceToEye*pixelAngle);
 float e=clamp(w,.011,.08);
 vec2 v=vec2(e,-e);
 vec3 n=normalize(v.xyy*penRock(p+v.xyy)+v.yyx*penRock(p+v.yyx)
             +v.yxy*penRock(p+v.yxy)+v.xxx*penRock(p+v.xxx));
 vec2 q=penStrike(p);
 vec2 f=vec2(q.x,q.y*.676+p.y*.537);
 float mist=fb(f*1.89);
 float footprint=w*inversesqrt(max(.31,abs(dot(n,ray))));
 float textureA=stoneNoise(f*11.62+.159*mist,11.62*footprint);
 float fine=stoneNoise(q*31.5,31.5*w);
 float flecks=N(24.3*q+vec2(13.5,41.1));
 float grit=(flecks-.5)*(1.-st(.49,1.25,24.3*w));
 float mineral=mix(.5,N(q*133.6),1.-st(.27,1.04,133.6*footprint));
 float detail=1.-st(.009,.054,w);
 float grains=1.22*(textureA-.5)+(.56*detail+.31)*(fine-.5)+.53*grit+.46*detail*(mineral-.5);
 vec2 a=f+.14*mist+.056*textureA+.023*fine;
 // Broken, widening faults. The pale rim catches the setting sun.
 float veinA=abs(fract(a.y*.387+.391+.033*a.x+.065*fb(1.4*a))-.5);
 float veinB=abs(fract(a.x*.258-.054*a.y+.016*N(a*4.)+.114)-.5);
 float veinC=abs(fract(1.73*a.y+.28*mist+.188*a.x)-.5);
 float breaks=st(.34,.648,fb(q*.718)+.318*grains);
 float crack=max((1.-st(.001,.013+w*.32,veinA))*(.17+.83*breaks),
              (1.-st(.0,.006+w*.21,veinB))*(.79-.61*breaks));
 float quartz=(.31+.69*breaks)*(1.-st(.0,.022+w*1.42,veinC));
 float patina=fb(q*.42+1.84*textureA);
 vec3 base=mix(vec3(.237,.225,.221),vec3(.554,.499,.462),
                 st(.186,.806,patina+.21*(mist-.5)));
 base+=vec3(.072,.061,.052)*(.43*quartz+.91*st(.716,.85,textureA));
 base*=(.98+.591*grains+.29*(mist-.5));
 float lichen=st(.629,.7,.52*fb(f*2.1+5.73)+.46*textureA+.195*(fine-.5)+.117*grit+.41*(patina-.4));
 vec3 moss=mix(vec3(.182,.196,.096),vec3(.571,.412,.132),st(.396,.734,patina+.51*grains));
 base=mix(base,moss*(.7+.56*fine+.34*grit),lichen*.797);
 base*=1.-.69*crack/(1.+w*18.);
 // Short and long self-shadow samples are anchored to the rock.
 float ao=.53+.47*sat(penRock(p+.47*n)/.47);
 float grazingDepth=min(penRock(p+sunDir*.38),penRock(p+sunDir*1.87));
 float exposed=st(-.176,.096,grazingDepth);
 float direct=sat(dot(n,sunDir)+.132*grains)*(.11+.89*exposed);
 vec3 illumination=vec3(.668,.752,.864)*(.387+.625*sat(n.y))+vec3(1.221,.88,.574)*direct;
 float glint=pow(sat(dot(reflect(ray,n),sunDir)),29.);
 vec3 shine=vec3(.158,.099,.055)*glint*(.745+grains)*exposed;
 return ao*base*illumination+shine;
}
// Insulated tussocks in cracks. Each address is the foot of a cluster
// on the same eroded surface. Clip to a sphere before testing the blades.
void penTufts(vec3 ro,vec3 rd,inout float hit,inout vec3 c){
 const vec3 roots[20]=vec3[20](
  vec3(-8.,-.932,-3.30),vec3(-7.15,-.647,-3.24),vec3(-7.25,-.583,-2.59),
  vec3(-5.10,.35,4.15),vec3(-4.68,.364,4.35),vec3(-4.28,.33,4.83),
  vec3(-1.65,.498,3.55),vec3(-1.71,.439,4.21),vec3(-1.06,.385,4.31),
  vec3(-3.73,-.425,-5.6),vec3(-2.9,-.343,-6.1),vec3(-3.11,-.368,-5.7),
  vec3(1.15,-.453,-.39),vec3(1.77,-.245,-.14),vec3(2.24,-.137,.01),
  vec3(5.86,-2.011,7.),vec3(6.14,-1.811,6.5),vec3(6.38,-1.605,5.91),
  vec3(-8.,-.336,2.48),vec3(-8.51,-.402,2.17));
 float lowest=hit;
 float shade=1.;
 for(int i=0;i<20;i++){
   vec3 root=roots[i]-ro;
   float z=dot(rd,root);
   if(z<.0||z>hit+.84)continue;
   vec3 delta=root-rd*z;
   if(dot(delta,delta)>.764)continue;
   float id=float(i);
   float size=.59+.41*fract(.678*id+.17);
   if(lowest<z+2.){
     vec3 point=rd*lowest-root;
     vec2 x=point.xz+sunDir.xz*.241*size;
     float r=dot(x,x)/(.287*sq(size));
     shade=min(shade,1.-.48*exp(-r*1.6)*bell(point.y/.41));
   }
   float aa=pixelAngle*z*.387;
   vec2 bend=vec2(.081,.023)*cos(iTime*2.43+.4*roots[i].x+.61*roots[i].z)+vec2(.092,-.032);
   for(int k=0;k<23;k++){
     vec3 rnd=seeds(vec2(float(k),id)+15.);
     float a=float(k)*2.4+id;
     vec2 dir=vec2(cos(a),sin(a));
     float stalk=step(.78,rnd.z);
     float spread=.106+.278*rnd.x;
     float top=.346+.218*rnd.y+.17*stalk-.159*rnd.x;
     vec3 prev=root+size*vec3(dir.x*.106,-.085,dir.y*.106);
     for(int m=1;m<=3;m++){
       float h=float(m)*.3333333;
       vec2 d=dir*(.106+(.38+.62*h)*h*spread)+bend*h*h;
       vec3 b=root+size*vec3(d.x,-.085+h*(top-.86*spread*h*h*(1.-stalk)),d.y);
       vec3 ba=b-prev;
       vec3 proj=ba-rd*dot(ba,rd);
       float f=sat(-dot(prev,proj)/max(.0000001,dot(proj,proj)));
       vec3 blade=prev+ba*f;
       prev=b;
       float depth=dot(rd,blade);
       if(depth<=.0||depth>=hit)continue;
       float pos=h+(f-1.)*.333333;
       float dist=length(blade-depth*rd);
       float ear=stalk*bell((pos-.903)/.072);
       float width=size*(.017*(1.-pos)+.002+.019*ear);
       if(dist>width+aa)continue;
       float alpha=1.-st(width-aa,width+aa,dist);
       if(alpha<.016)continue;
       vec3 green=mix(vec3(.172,.221,.062),vec3(.689,.476,.138),.49*rnd.y+.38*rnd.z);
       green*=.24+1.08*pos;
       green+=vec3(.31,.192,.081)*sq(pos)+vec3(.326,.265,.18)*ear;
       c=mix(c,green,alpha);
       if(alpha>.42)hit=depth;
     }
   }
 }
 if(lowest==hit)c*=shade;
}

void cliff(vec3 ro,vec3 rd,inout float hit,inout vec3 c){
 vec2 bounds=slabRay(ro+vec3(.0,7.,.0),1./(rd+.0000001),vec3(14.72,9.1,12.73));
 float dist=max(.001,bounds.x);
 float farClip=min(bounds.y,hit);
 if(dist>=farClip)return;
 float last=dist, lastGap=0.;
 for(int i=0;i<54;i++){
   vec3 p=ro+rd*dist;
   float d=penRock(p);
   if(d<max(.003,min(.049,dist*pixelAngle*.279))){
     // One guarded secant step keeps millimetre-scale veins on the rock.
     if(lastGap>d && last<dist){
       float offset=d*(dist-last)/max(.00001,lastGap-d);
       float next=clamp(dist+offset,last,min(farClip,dist+.045));
       vec3 probe=ro+rd*next;
       if(abs(penRock(probe))<abs(d)){dist=next;p=probe;}
     }
     c=penStone(p,rd,dist);
     hit=dist;
     break;
   }
   last=dist;lastGap=d;
   dist+=.64*d;
   if(dist>=farClip)break;
 }
 if(bounds.x<87. && ro.y> -7.)penTufts(ro,rd,hit,c);
}

// Traverse the forest in map space. The bark and individual crowns
// use a local frame anchored to each cell. Cap the far field in metres.
void grove(vec3 ro,vec3 rd,inout float d,inout vec3 c){
 if(ro.x> -900. || rd.y>.39 || (ro.y>234. && rd.y>-.035))return;
 // Conservative bounds on the tree tops along this ridge. Include
 // the full width of each cell and the tallest conifer. Start the
 // grid traversal only when the ray can pass below the canopy.
 float limit=min(197.,d);
 float zMax=ro.z+max(.0,rd.z*limit);
 float start=.0;
 if(zMax<320.){
   float gap=ro.y+.15*(ro.x+1450.)-241.;
   float slope=rd.y+.15*rd.x;
   if(zMax<240. && ro.x+max(.0,rd.x*limit)<-875.){
     float second=ro.y+.25*(ro.x+1450.)-252.;
     float trend=rd.y+.25*rd.x;
     if(second+min(.0,trend*limit)>.0)return;
     if(second>.0)start=second/max(.001,-trend);
   }
   if(gap+min(.0,slope*limit)>.0 && ro.x+max(.0,rd.x*limit)<-875.)return;
   if(gap>.0 && ro.x+max(.0,rd.x*limit)<-875.)start=max(start,gap/max(.001,-slope));
 }
 if(start>=limit)return;
 // A trunk can sit on a cell edge. Test each strip crossed by the ray
 // expanded by the full reach of the branches, including its neighbours.
 const float size=7.57;
 const float reach=4.55;
 mat2 woods=mat2(.91138,-.41156,.41156,.91138);
 vec2 q=woods*ro.xz,v=woods*rd.xz;
 bool swapXY=abs(v.y)>abs(v.x);
 if(swapXY){q=q.yx;v=v.yx;}
 float speed=length(v);
 v.x+=v.x<.0?-.0000001:.0000001;
 float invX=1./v.x;
 float stride=sign(v.x);
 float span=(size*.5+reach)*abs(invX);
 float col=floor((q.x+v.x*start-stride*reach)/size);
 for(int k=0;k<30;k++){
   float begin=((col+.5)*size-q.x)*invX;
   float stop=min(d,limit);
   if(begin-span>stop)break;
   vec2 other=q.y+v.y*vec2(max(start,begin-span),min(stop,begin+span));
   float row=floor((min(other.x,other.y)-reach)/size);
   float endRow=floor((max(other.x,other.y)+reach)/size);
   for(int j=0;j<5;j++){
     if(row+float(j)>endRow)break;
     vec2 cell=vec2(col,row+float(j));
     if(swapXY)cell=cell.yx;
     vec2 center=(cell+.5)*size;
     ivec2 uv=ivec2(terrainUV(center*woods)*vec2(textureSize(iChannel0,0)));
     float h=decodeDepth(texelFetch(iChannel0,uv,0).rg)*2400.;
     float eye=ro.y+rd.y*clamp(begin,start,stop);
     float pad=abs(rd.y)*min(span,stop-start);
     if(eye>h+35.+pad||eye<h-20.-pad)continue;
     for(int layer=0;layer<2;layer++){
       vec3 seed=seeds(cell+77.431+float(layer)*67.271);
       if(layer>0&&seed.z<.14)continue;
       vec2 pos=(center+(seed.xy-.5)*7.43)*woods;
       float offset=abs(dot(pos-ro.xz,vec2(-rd.z,rd.x)));
       if(offset>reach*speed)continue;
       float gap=axisClear(pos);
       float glade=st(1.8,8.4,gap);
       float dist=length(pos-ro.xz);
       float fade=1.-st(88.+38.*seed.y,168.+27.*seed.y,dist);
       float conifer=step(.597,seed.z);
       float high=(8.1+11.1*seed.x+3.3*conifer)*(.31+.69*glade)*(.49+.51*fade);
       float rad=(3.05+1.3*seed.y)*(.441+.559*glade);
       if(offset>(rad+.05)*speed)continue;
       if(layer==1)high*=.814;
       float base=altitude(pos)-3.3;
       if(gap>1.44 && base> -2.97 && dist<197.){
         float prev=d;
         arbol(ro-vec3(pos.x,base,pos.y),rd,high,rad,seed.z,conifer,d,c);
         if(d<prev){
           c*=.86+.19*seed.x;
           vec3 p=ro+d*rd;
           c*=.64+.36*st(.0,.69,(p.y-base)/high);

           float distanceFade=st(54.,171.,d);
           c*=mix(vec3(1.),vec3(.80,.84,.91),distanceFade);
           c=mix(c,vec3(.087,.136,.148),.31*distanceFade);
           float fleck=arMottle(p*vec3(2.41,3.36,2.41));
           c+=vec3(.12,.087,.032)*distanceFade*st(.35,.78,fleck)*st(.1,.67,(p.y-base)/high);
           c+=vec3(.189,.147,.058)*highView*st(54.,186.,d)*pow(sat(dot(rd,sunDir)),6.);
         }
       }
     }
   }
   col+=stride;
 }
}
vec3 scene(vec3 ro,vec3 rd,float time,inout float d){
 vec3 c=vec3(0.);
 if(showLayer(L_BOAT))sailboat(ro,rd,time,d,c);
 float bird=d;
 vec3 flock;
 if(showLayer(L_BIRDS) && (time< -14. || time>8.)){
    bool crest=time< -14.;
    float when=crest?time+80.:time-11.;
    vec3 position=crest ? vec3(-1659.,201.+9.*sin(.51*when),321.+9.74*(when-55.)) :
                          vec3(-324.,22.+1.9*sin(when*.43),-9.+when*8.51);
    vec3 flip=vec3(1.,1.,crest?1.:-1.);
    bandada(ro*flip,rd*flip,when,position,bird,flock);
 }
 if(bird<d){c=flock;d=bird;}
 if(showLayer(L_ROCK) && ro.x< -1250. && ro.x> -1740.)cliff(ro-vec3(-1551.54,198.,333.08),rd,d,c);
 if(showLayer(L_TREES))grove(ro,rd,d,c);
 float old=d;
 float ridgeHit=showLayer(L_HILLS)?horizonHit(ro,rd,d):d;
 d=min(d,ridgeHit);
 // Only the turn to the northeast can see the bay from this ridge.
 if(rd.x>.08 && rd.y<.038 && d>65. &&
    ro.x+rd.x*d> -265. && ro.y+min(.0,rd.y*d)<45. &&
    (rd.y>=.0 || ro.y*rd.x>rd.y*(265.+ro.x))){
    float beforeTown=d;
    if(showLayer(L_SHORE))beachHit(ro,rd,d,c);
    if(showLayer(L_TOWN))intersectTown(ro,rd,d,c);
    if(showLayer(L_SHORE))marina(ro,rd,d,c);

    if(d<beforeTown){
      float fire=st(.578,.945,c.r)*st(.191,.406,c.r-c.b);
      vec3 terra=c*vec3(.949,.773,.653)+vec3(.019,.027,.028);
      terra+=vec3(.227,.108,.032)*fire;
      vec3 point=ro+rd*d;
      float district=fb(point.xz*.007+.13);
      float canopy=fb(point.xz*.067);
      float fringe=1.-st(17.,132.,edgeCity(point.xz)-121.*(district-.426));
      float road=min(abs(mod(point.z,96.)-48.),abs(mod(point.x,96.)-48.));
      float lamp=bell(road*.54)*st(.62,.78,canopy);
      terra=terra*(.627+.332*district)+vec3(.123,.109,.103);
      terra+=vec3(.75,.415,.117)*lamp;
      terra=mix(terra,vec3(.238,.321,.213)*(.52+.762*canopy),fringe*.581);
      return aerial(terra,ro,rd,d*.675);
    }
 }
 if(d>=11498.)return cloudscape(rd);
 if(d==ridgeHit && ridgeHit<old)
    return distant(ro+d*rd,rd,d);
 return aerial(c,ro,rd,d);
}

vec2 waves(vec2 x,float footprint){
 float wavelength=1.54, amp=.475, angle=1.212;
 vec2 grad=vec2(0.);
 for(int i=0;i<10;i++){
   if(wavelength*footprint*.22>=3.45)break;
   vec2 axis=vec2(cos(angle),sin(angle));
   float resolve=1.-st(.53,3.45,wavelength*footprint*(.22+.78*abs(axis.y)));
   float b=dot(x,axis)*wavelength-t*sqrt(9.81*wavelength)*.76+20.94*float(i);
   float d=cos(b)*exp(sin(b)-1.24);
   grad+=axis*(d*amp*resolve);
   x+=axis*d*.38/wavelength;
   amp*=.897;
   angle+=2.4;
   wavelength*=1.658;
 }
 return grad;
}
vec3 fresnelSchlick(float u, vec3 f0) {
    float m = clamp(1.0 - u, 0.0, 1.0);
    float m2 = m * m;
    return f0 + (1.0 - f0) * (m2 * m2 * m);
}
vec2 waterNormal(vec2 hit,float dist,float grazing){
 float footprint=pixelAngle*dist/max(.016,grazing);
 vec2 wind=vec2(N(.094*hit+t*.074),N(.185*hit-t*.11));
 vec2 g=waves(hit+wind*1.24,footprint);
 if(footprint>=6.){
   vec2 farSlope=vec2(N(hit*vec2(.096,.31)+.17*t),N(hit*vec2(.046,.18)+.348*t))-.5;
   return (.49+.673*wind.x)*(.089*g+.032*farSlope)*(1.-.77*st(12.,113.,footprint));
 }
 float small=1.-st(.03,.7,footprint);
 vec2 na=vec2(N(hit*3.62+.49*t),N(hit*6.07-.78*t))-.5;
 vec2 b=hit*vec2(.84,1.57);
 vec2 chaos=vec2(N(b+.431*t),N(b*2.2-.243*t))-.5;
 float s=.49+.673*wind.x;
 float distant=st(.26,6.,footprint);
 vec2 farChop=vec2(N(hit*vec2(.096,.31)+.17*t),N(hit*vec2(.046,.18)+.348*t))-.5;
 return s*(.089*g+.033*na*small+.042*chaos*(1.-distant)+.032*farChop*distant)*(1.-.77*st(12.,113.,footprint));
}
// In the hull frame +X points astern. The two oblique wave trains
// spread from the bow and stern, with slower transverse ripples between.
vec2 wake(vec2 x,float dist,out float foam,out float wash){
 vec2 p=yawSail()*(x-crossing(t));
 foam=.0;wash=.0;
 float behind=p.x+5.02;
 float radius=abs(p.y);
 if(behind<-.65||behind>142.||radius>4.85+.486*behind)return vec2(.0);
 float salt=N(vec2(p.x*.93-t*2.38,p.y*2.54));
 float noise=fb(p*vec2(.84,1.23)-vec2(2.42*t,.0));
 float small=N(p*vec2(4.4,7.1)-vec2(t*10.41,t*.68));
 float jitter=.68*(noise-.5)+.27*(salt-.5)+.18*(small-.5);
 float h=max(.0,behind);
 float age=exp(-h*.031)*st(-.41,1.4,behind)*(1.-st(107.,139.,h));
 float scale=1.+.019*h;
 float bow=radius-.352*h-.519*st(.0,2.75,h)+.48*jitter;
 float aft=h-8.5;
 float stern=radius-1.04-.298*aft+.39*jitter;
 float caustic=st(.0,2.1,aft);
 float u=bow/scale;
 float v=stern/scale;
 float front=bell(u*.79);
 float back=bell(v*.81)*caustic;
 float wakeA=sin(5.25*u+.49)*front+.317*sin(6.1*u+.24*h)*bell((u+2.)/2.);
 float wakeB=sin(6.08*v-.17)*back;
 float trail=st(4.,9.,h)*exp(-max(aft,.0)*.051);
 float center=bell(radius/(1.28+.064*h))*trail;
 float ripple=sin(.84*h+.123*radius*radius);
 vec2 delta=vec2(-.35,sign(p.y))*(wakeA*.166+wakeB*.092)*age;
 delta+=vec2(ripple,.34*sin(.58*h)*sign(p.y))*.078*center;
 float churning=st(-.28,.91,behind)*exp(-.053*h);
 float beam=clamp(1.58-.039*sq(p.x-.53),.13,1.49);
 float rail=bell((radius-beam+1.1*jitter)/.391)*(1.-st(8.,10.,h));
 float moving=bell((radius-1.07-.083*max(.0,aft)+.83*jitter)/(.328+.015*h))*trail;
 float lather=.34*front+.275*back+.98*rail+.43*center+.596*moving;
 foam=sat((lather+jitter*.69)*st(.19,.59,noise+.32*(small-.46))*churning);
 foam*=st(.0,.08,lather);
 foam+=.31*churning*bell((u+.06)/.203)*st(.28,.58,salt);
 wash=clamp(.573*center+.36*moving+.23*age*(front+back)+.075*rail,.0,1.);
 delta+=jitter*vec2(.78,.61)*(wash+churning*rail)*.59;
 return vec2(.228753*delta.x+.973485*delta.y,-.973485*delta.x+.228753*delta.y);
}

// A secondary ray only resolves broad slopes, sky and the moving sailboat.
// The wave footprint hides the finer trees, windows and rigging.
vec3 lakeMirror(vec3 p,vec3 ray,float depth){
 vec2 q=p.xz-crossing(t);
 if(showLayer(L_BOAT) && dot(q,q)<14400. && depth<300.){
   vec3 o=vec3(q.x,p.y+.042-.048*sin(t*1.31),q.y),v=ray;
   o.xz=yawSail()*o.xz;v.xz=yawSail()*v.xz;
   float heel=.095+.027*sin(1.01*t)+.013*sin(t*1.51);
   mat2 tip=mat2(cos(heel),sin(heel),-sin(heel),cos(heel));
   o.yz=tip*o.yz;v.yz=tip*v.yz;
   vec3 inv=1./(v+vec3(.0000001));
   vec2 b=ytBounds(o,inv,vec3(0.,6.68,0.),vec3(5.55,6.96,2.1));
   if(b.y>=max(.0,b.x)){
     vec2 lower=ytBounds(o,inv,vec3(0.,.44,.0),vec3(4.86,.71,1.42));
     if(lower.y>max(0.,lower.x))return vec3(.166,.189,.208);
     float h=(.655-o.z)*inv.z;
     vec2 a=o.xy+h*v.xy;
     bool mainSail=a.y>3.45 && a.x>-.78 && a.x<5.05-.431*a.y;
     bool jib=a.y>1.7 && a.x> -5.36+.383*a.y && a.x< -1.47+.066*a.y;
     if(h>.0 && a.y<13. && (mainSail||jib))
       return vec3(.846,.551,.238)*(.66+.34*st(1.7,7.,a.y));
   }
 }
 if(showLayer(L_TOWN) && ray.x>.18 && ray.y<.26 && p.x< -4. && p.x> -620.){
   float z=p.z-ray.z*p.x/ray.x;
   float dist=(coast(z)-p.x)/ray.x;
   if(dist>0. && z> -299. && z<441.){
     vec2 street=vec2(p.z+ray.z*dist,ray.y*dist);
     float row=hsh(vec2(floor(street.x*.0625),2.31));
     if(street.y<(5.+10.*row)*(1.-st(282.,440.,z))){
       float windowLight=st(.45,.72,N(street*vec2(.37,.5)));
       return vec3(.113,.131,.143)+vec3(.439,.193,.046)*windowLight*(1.-st(212.,430.,z));
     }
   }
 }
 float m=length(ray-sunDir);
 float warm=pow(sat(dot(ray,sunDir)),6.);
 if(showLayer(L_HILLS) && ray.y<.58){
   float d=41.;
   for(int i=0;i<34;i++){
     vec3 x=p+ray*d;
     if(x.y>1530. || d>10200.)break;
     vec4 land=fetchLand(x.xz);
     float h=decodeDepth(land.rg)*2400.;
     if(h>x.y){
       float treeShade=.78+.41*N(x.xz*.029);
       vec3 slope=vec3(.062,.093,.098)+vec3(.171,.141,.052)*land.a;
       slope*=treeShade;
       slope+=vec3(.191,.154,.121)*exp(-x.y*.024)*st(288.,1400.,d);
       slope+=vec3(.265,.147,.057)*exp(-m*7.26);
       vec3 haze=mix(vec3(.446,.521,.595),vec3(.966,.626,.352),warm);
       return mix(slope,haze,1.-exp(-.000255*d));
     }
     d+=max(h<.03?155.:48.+.065*d,min(590.,x.y-h));
   }
 }
 vec2 uv=vec2(.5+atan(ray.x,ray.z)/TAU,.5+max(.003,asin(clamp(ray.y,-.999,.999)))/PI);
 vec3 sky=showLayer(L_CLOUDS)?textureLod(iChannel0,uv,0.).rgb:skyGradient(ray);
 sky=mix(sky,sky*vec3(.81,.94,1.17)+vec3(.0,.026,.052),.54*highView);
 if(!showLayer(L_SUN))return sky;
 return sky+vec3(.39,.267,.114)*exp(-m*22.)+vec3(.17,.226,.125)*exp(-m*62.)+
     vec3(2.38,1.752,1.412)*(1.-st(.012,.013+pixelAngle,m));
}

vec3 surface(vec3 o,vec3 rd,float depth){
 vec3 point=o+depth*rd;
 point.y=.009;
 vec2 g=showLayer(L_WAVES)?waterNormal(point.xz,depth,-rd.y):vec2(.0);
 float foam=.0, wash=.0;
 if(showLayer(L_WAKE))g+=wake(point.xz,depth,foam,wash);
 vec3 drops=vec3(.0);
 if(uDropCount>0) {
   drops=disturb(point.xz,pixelAngle*depth,g);
   g+=drops.xy;
 }
 vec3 n=normalize(vec3(g.x,1.,g.y));
 vec3 reflected=reflect(rd,n);
 reflected.y=max(.001,reflected.y);
 vec3 reflection=showLayer(L_MIRROR)?lakeMirror(point,reflected,depth):vec3(.0);
 float fres=fresnelSchlick(abs(dot(rd,n)),vec3(.027)).r;
 float delta=length(reflected-sunDir);
 float shallow=exp(-abs(shoreDist(point.xz))*.069);
 vec3 body=mix(vec3(.008,.124,.169),vec3(.076,.391,.327),shallow);
 body+=vec3(.029,.066,.074)*fb(.193*point.xz);
 body=mix(body,vec3(.224,.38,.377),wash);
 vec3 c=showLayer(L_MIRROR)?mix(body,reflection*vec3(.926,.972,1.),.22+.74*fres):body;
 float gleam=exp(-1.68*sq(delta*11.));
 float spark=exp(-1047.*delta*delta);
 if(showLayer(L_GLINT) && showLayer(L_SUN))c+=vec3(.862,.542,.228)*(1.96*spark+.165*exp(-9.*delta)+.195*gleam);
 c=mix(c,vec3(.862,.853,.772),sat(foam*.782));
 c+=vec3(.172,.24,.241)*(g.x+.54*g.y);
 c+=mix(vec3(.602,.826,1.),vec3(1.,.824,.547),pow(sat(dot(rd,sunDir)),10.))*drops.z;
 if(highView>.001){
    vec2 p=point.xz;
    float shadow=exp(-.008*abs(altitude(p+.281*vec2(240.,94.))));
    float uneven=fb(vec2(.0022,.0061)*p+vec2(t*.012,0.));
    float wind=N(p*vec2(.022,.036)+vec2(0.,.075*t));
    float rough=fb(vec2(.027,.071)*p+6.*uneven);
    float thin=fb(vec2(.058,.387)*p+8.73*uneven+.17*t);
    vec3 blue=mix(vec3(.011,.134,.199),vec3(.061,.311,.372),.79*uneven+.21*wind);
    blue+=vec3(.021,.037,.036)*(rough+thin-1.)*2.35;
    float stripe=length((reflected-sunDir)*vec3(.57,1.,1.));
    float sunset=exp(-stripe*6.6);
    float beam=exp(-abs(dot(normalize(rd.xz),vec2(-.1363,-.97645)))*6.3)
      *st(-.51,.27,dot(rd,sunDir));
    float blaze=pow(sat(.163*wind+.529*thin+.308*rough),3.);
    if(showLayer(L_GLINT) && showLayer(L_SUN)){
    blue+=vec3(.962,.585,.239)*(.31*sunset+(.21+1.25*blaze)*beam);
    blue+=vec3(1.,.768,.452)*(.71*gleam+1.28*spark)*(.269+1.68*blaze);
    }
    blue+=vec3(.101,.11,.13)*st(650.,2810.,depth);
    float bayLight=st(.71,.92,rd.x)*(1.-st(7.,221.,abs(point.x+38.)));
    if(showLayer(L_TOWN))blue+=vec3(.42,.314,.171)*bayLight*(.114+blaze);
    vec3 mist=mix(vec3(.347,.45,.5),vec3(.951,.676,.441),pow(sat(dot(rd,sunDir)),5.8));
    if(showLayer(L_MIST))blue=mix(blue,mist,.79*st(1720.,6470.,depth));
    if(showLayer(L_HILLS))blue=mix(blue,blue*vec3(.44,.74,.84),1.-shadow);
    c=mix(c,blue+.231*reflection*vec3(.911,.924,1.),.93*highView);
    c+=vec3(.326,.735,.961)*drops.z*highView;
 }
 return aerial(c,o,rd,min(mix(616.,316.,highView),depth*.71));
}

// Cubic Hermite flight in survey coordinates, +Y up.
void route(float time,out vec3 eye,out vec4 shot){
 float u;
 if(time<4.){
   u=clamp((time-0.00)/4.00,0.,1.);
   eye=vec3(-1543.86,204.86,329.1)+u*(vec3(-2.785,1.285,0.975)+u*(vec3(-27.85,-4.3866667,9.75)+u*vec3(19.495,8.2416667,-6.825)));
   shot=vec4(-1.131,-0.19,0.014,1.051)+u*(vec4(-0.02725,0.0085,-0.0035,0.01725)+u*(vec4(-0.2725,0.0506667,-0.0133333,0.1725)+u*vec4(0.19075,-0.0251667,0.0028333,-0.12075)));
   return;
 }
 if(time<7.){
   u=clamp((time-4.00)/3.00,0.,1.);
   eye=vec3(-1555.,210.,333.)+u*(vec3(0.,12.9275,0.)+u*(vec3(-14.5,18.145,-1.)+u*vec3(15.5,-9.0725,-10.)));
   shot=vec4(-1.24,-0.156,0.,1.12)+u*(vec4(0.,0.02575,-0.01625,0.)+u*(vec4(0.24,0.0265,-0.006,-0.215)+u*vec4(0.02,-0.02625,0.00025,0.107)));
   return;
 }
 if(time<10.){
   u=clamp((time-7.00)/3.00,0.,1.);
   eye=vec3(-1554.,232.,322.)+u*(vec3(17.5,22.,-32.)+u*(vec3(22.,4.5,-39.)+u*vec3(-5.5,-4.5,18.)));
   shot=vec4(-0.98,-0.13,-0.022,1.012)+u*(vec4(0.54,0.,-0.0275,-0.109)+u*(vec4(0.4435,-0.055,-0.044,-0.112)+u*vec4(-0.1635,0.032,0.0385,0.111)));
   return;
 }
 if(time<13.){
   u=clamp((time-10.00)/3.00,0.,1.);
   eye=vec3(-1520.,254.,269.)+u*(vec3(45.,17.5,-56.)+u*(vec3(22.,4.,-13.5)+u*vec3(-11.,-8.5,10.5)));
   shot=vec4(-0.16,-0.153,-0.055,0.902)+u*(vec4(0.9365,-0.014,0.,0.)+u*(vec4(0.4235,0.013,0.,0.155)+u*vec4(-0.307,-0.004,0.,-0.027)));
   return;
 }
 if(time<16.){
   u=clamp((time-13.00)/3.00,0.,1.);
   eye=vec3(-1464.,267.,210.)+u*(vec3(56.,0.,-51.5)+u*(vec3(6.25,-9.5,11.75)+u*vec3(-6.25,4.5,-4.25)));
   shot=vec4(0.893,-0.158,-0.055,1.03)+u*(vec4(0.8625,0.,0.,0.229)+u*(vec4(-0.17625,0.0385,0.09825,0.3145)+u*vec4(-0.01425,-0.0195,-0.05325,-0.2135)));
   return;
 }
 if(time<18.){
   u=clamp((time-16.00)/2.00,0.,1.);
   eye=vec3(-1408.,262.,166.)+u*(vec3(33.1666667,-3.6666667,-27.1666667)+u*(vec3(-33.5,7.3333333,17.5)+u*vec3(29.3333333,-7.6666667,-15.3333333)));
   shot=vec4(1.565,-0.139,-0.01,1.36)+u*(vec4(0.3115,0.0123333,0.0245,0.145)+u*(vec4(-0.098,0.0113333,0.008,-0.08)+u*vec4(-0.0385,-0.0116667,-0.0135,0.005)));
   return;
 }
 if(time<21.){
   u=clamp((time-18.00)/3.00,0.,1.);
   eye=vec3(-1379.,258.,141.)+u*(vec3(81.25,-18.,-57.25)+u*(vec3(22.5,-6.5,-26.)+u*vec3(15.25,-5.5,6.25)));
   shot=vec4(1.74,-0.127,0.009,1.43)+u*(vec4(0.,0.,0.,0.)+u*(vec4(-0.008,-0.042,0.003,-0.035)+u*vec4(-0.028,0.02,-0.004,-0.015)));
   return;
 }
 if(time<24.){
   u=clamp((time-21.00)/3.00,0.,1.);
   eye=vec3(-1260.,228.,64.)+u*(vec3(172.,-47.5,-90.5)+u*(vec3(66.,-26.,-41.5)+u*vec3(-13.,8.5,28.)));
   shot=vec4(1.704,-0.149,0.008,1.38)+u*(vec4(-0.1,-0.024,-0.006,-0.115)+u*(vec4(-0.151,-0.03,-0.0095,-0.16)+u*vec4(0.087,0.028,0.0045,0.095)));
   return;
 }
 if(time<27.){
   u=clamp((time-24.00)/3.00,0.,1.);
   eye=vec3(-1035.,163.,-40.)+u*(vec3(265.,-74.,-89.5)+u*(vec3(101.8776115,-39.,7.730043)+u*vec3(-61.8776115,30.,6.769957)));
   shot=vec4(1.54,-0.175,-0.003,1.2)+u*(vec4(-0.141,0.,-0.0115,-0.15)+u*(vec4(0.148,0.162,-0.013,-0.06)+u*vec4(-0.125,-0.108,0.0125,0.09)));
   return;
 }
 if(time<30.){
   u=clamp((time-27.00)/3.00,0.,1.);
   eye=vec3(-730.,80.,-115.)+u*(vec3(283.1223885,-62.,-53.730043)+u*(vec3(29.007106,31.,10.079828)+u*vec3(-50.8847175,-10.,11.190129)));
   shot=vec4(1.422,-0.121,-0.015,1.08)+u*(vec4(-0.22,0.,0.,0.)+u*(vec4(-0.224,-0.095523,-0.0045,0.31)+u*vec4(0.122,0.063682,0.0135,-0.18)));
   return;
 }
 if(time<33.){
   u=clamp((time-30.00)/3.00,0.,1.);
   eye=vec3(-468.755223,39.,-147.460086)+u*(vec3(188.482448,-30.,0.)+u*(vec3(-122.427952,17.,66.0051755)+u*vec3(49.665623,-6.,-34.2691025)));
   shot=vec4(1.1,-0.152841,-0.006,1.21)+u*(vec4(-0.302,0.,0.0315,0.08)+u*(vec4(0.166,0.026522,0.099,-0.105)+u*vec4(-0.146,-0.010422,-0.0765,0.055)));
   return;
 }
 if(time<36.){
   u=clamp((time-33.00)/3.00,0.,1.);
   eye=vec3(-353.035104,20.,-115.724013)+u*(vec3(92.623413,-14.,29.2030435)+u*(vec3(-29.706187,8.,-8.779525)+u*vec3(6.609481,-3.,6.2464955)));
   shot=vec4(0.818,-0.136741,0.048,1.24)+u*(vec4(-0.408,0.021778,0.,0.035)+u*(vec4(-0.1885,-0.016861,-0.019,-0.015)+u*vec4(0.0625,0.022539,0.008,0.02)));
   return;
 }
 if(time<39.){
   u=clamp((time-36.00)/3.00,0.,1.);
   eye=vec3(-283.508397,11.,-89.053999)+u*(vec3(53.039482,-7.,30.38348)+u*(vec3(-18.825381,2.945,7.9195195)+u*vec3(2.338156,-0.945,-4.2060535)));
   shot=vec4(0.284,-0.109285,0.037,1.28)+u*(vec4(-0.5975,0.055673,-0.014,0.065)+u*(vec4(-0.224,0.0563645,0.0035,0.06)+u*vec4(0.1605,-0.0281475,-0.0065,-0.035)));
   return;
 }
 if(time<42.){
   u=clamp((time-39.00)/3.00,0.,1.);
   eye=vec3(-246.95614,6.,-54.957053)+u*(vec3(22.403188,-3.945,33.6043585)+u*(vec3(-20.044019,1.395,3.3174155)+u*vec3(5.89495,-0.34,-3.810003)));
   shot=vec4(-0.377,-0.025395,0.02,1.37)+u*(vec4(-0.564,0.0839595,-0.0265,0.08)+u*(vec4(0.1125,0.007492,-0.055,-0.01)+u*vec4(-0.0155,-0.0074225,0.0455,0.)));
   return;
 }
 if(time<45.){
   u=clamp((time-42.00)/3.00,0.,1.);
   eye=vec3(-238.702021,3.11,-21.845282)+u*(vec3(0.,-2.175,28.8091805)+u*(vec3(-4.278946,-0.03,-5.890708)+u*vec3(1.872105,0.745,1.5881175)));
   shot=vec4(-0.844,0.058634,-0.016,1.44)+u*(vec4(-0.3855,0.076676,0.,0.06)+u*(vec4(0.124,0.0150135,0.001,0.03)+u*vec4(-0.0425,-0.0223665,0.001,-0.04)));
   return;
 }
 if(time<48.){
   u=clamp((time-45.00)/3.00,0.,1.);
   eye=vec3(-241.108862,1.65,2.661308)+u*(vec3(-2.941577,0.,21.792117)+u*(vec3(-2.0684555,0.045,-3.858574)+u*vec3(1.5337195,0.065,1.144101)));
   shot=vec4(-1.148,0.127957,-0.014,1.49)+u*(vec4(-0.265,0.0396035,0.005,0.)+u*(vec4(0.047,-0.049555,0.006,-0.065)+u*vec4(-0.008,0.0198355,-0.003,0.025)));
   return;
 }
 if(time<51.){
   u=clamp((time-48.00)/3.00,0.,1.);
   eye=vec3(-244.585175,1.76,21.738952)+u*(vec3(-2.4773295,0.285,17.507272)+u*(vec3(0.519621,-0.125,-2.6568515)+u*vec3(0.4793625,0.3,1.0864795)));
   shot=vec4(-1.374,0.137841,-0.006,1.45)+u*(vec4(-0.195,0.,0.008,-0.055)+u*(vec4(0.041,-0.049186,0.008,-0.03)+u*vec4(-0.01,0.017716,-0.008,0.015)));
   return;
 }
 if(time<54.){
   u=clamp((time-51.00)/3.00,0.,1.);
   eye=vec3(-246.063521,2.22,37.675852)+u*(vec3(0.,0.935,15.4530075)+u*(vec3(0.103608,0.135,-1.2030825)+u*vec3(0.610946,0.34,0.71919)));
   shot=vec4(-1.538,0.106371,0.002,1.38)+u*(vec4(-0.143,-0.045224,0.,-0.07)+u*(vec4(0.0465,-0.0121225,-0.003,-0.01)+u*vec4(-0.0255,-0.0016315,0.002,0.01)));
   return;
 }
 if(time<57.){
   u=clamp((time-54.00)/3.00,0.,1.);
   eye=vec3(-245.348967,3.63,52.644967)+u*(vec3(2.040054,2.225,15.2044125)+u*(vec3(1.8946585,0.875,-0.087726)+u*vec3(-0.5691585,-0.06,0.3230235)));
   shot=vec4(-1.66,0.047393,0.001,1.31)+u*(vec4(-0.1265,-0.0743635,0.,-0.06)+u*(vec4(-0.028,-0.0246815,0.006,0.045)+u*vec4(0.0235,0.009296,-0.004,-0.035)));
   return;
 }
 {
   u=clamp((time-57.00)/3.00,0.,1.);
   eye=vec3(-241.983413,6.67,68.084677)+u*(vec3(4.1218955,3.795,15.998031)+u*(vec3(5.9030963,5.605,16.0173588)+u*vec3(-5.1467548,-4.85,-15.4590378)));
   shot=vec4(-1.791,-0.042356,0.003,1.26)+u*(vec4(-0.112,-0.0958385,0.,-0.075)+u*(vec4(-0.0457,-0.1039142,-0.0174,-0.14)+u*vec4(0.0647,0.0978247,0.0114,0.115)));
   return;
 }
}
void mainImage(out vec4 fragColor,in vec2 fc){
 float slot=fc.x;
 if(uProbe.z>.5)fc=uProbe.xy;
 float elapsed=mod(iTime,60.);
 t=elapsed-26.;
 highView=1.-st(21.,39.,elapsed);
 vec2 view=fc/iResolution.xy;
 vec2 screen=(fc-iResolution.xy*.5)/iResolution.y;
 float aspect=iResolution.x/iResolution.y;
 float wide=st(.52,2.32,aspect);
 float phone=1.-st(.5,1.18,aspect);
 vec3 eye;vec4 shot;route(elapsed,eye,shot);
 float yaw=shot.x-phone*.113*st(13.,22.,t)*(1.-st(26.,34.,t));
 float pitch=shot.y+.005*sin(t*1.24);
 float roll=shot.z+.004*sin(t*1.01+.12);
 float lens=shot.w*(1.-.43*phone-.102*(1.-wide));
 lens=max(min(.344*aspect,1.051),lens);
 yaw+=uLook.x;
 pitch+=uLook.y;
 vec3 front=vec3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch));
 vec3 right=vec3(cos(yaw),0.,-sin(yaw));
 vec3 up=cross(front,right);
 screen=mat2(cos(roll),sin(roll),-sin(roll),cos(roll))*screen;
 vec3 rd=normalize(front*lens+right*screen.x+up*screen.y);
 pixelAngle=1./(lens*iResolution.y);
 float water=showLayer(L_LAKE) && rd.y<-.00001?-eye.y/rd.y:1.e6;
 float d=min(11500.,water);
 vec3 c=scene(eye,rd,t,d);
 if(uProbe.z>.5){
   fragColor=vec4(.0);
   if(d>=water&&water<5400.)fragColor=recordLake(slot,eye+water*rd,water,lens);
   return;
 }
 if(d>=water)c=surface(eye,rd,water);
 float sun=sat(dot(rd,sunDir));
 vec2 arc=vec2(dot(sunDir,right),dot(sunDir,up))*lens-screen*dot(sunDir,front);
 float halo=exp(-length(arc)*8.9);
 float flare=exp(-abs(arc.x)*3.91)*bell(arc.y/.0087);
 float shine=sat(dot(sunDir,front));
 if(showLayer(L_GLINT) && showLayer(L_SUN))c+=(vec3(.562,.309,.128)*pow(sun,17.)*(.046+.107*st(.0,201.,d))
  +vec3(.114,.062,.019)*(halo+.421*flare)*shine);

 if(showLayer(L_GRADE)){
 float l=dot(c,vec3(.251,.672,.077));
 c=mix(vec3(l),c,.968);
 c*=vec3(1.031,1.002,.937);
 c+=vec3(-.013,.012,.028)*(1.-st(.032,.473,l));
 c*=1.117-.477*dot(view-.5,view-.5);
 c=max(vec3(.0),c);
 c+=.21*c*(1.-clamp(c,0.,1.))*(c-.46);
 c=1.122*c/(.996+.182*c);
 c+=vec3(.009,.011,.018);
 }
 if(showLayer(L_GRAIN))c+=.007*(hsh(fc)-.5);
 fragColor=vec4(c*(1.-st(58.,59.98,elapsed)),1.);
}

/*
Contains code and techniques adapted from gokayfem/shader-skills,
templates/{terrain,cloudline-forest,ocean}.glsl and glsl/shading.glsl.
https://github.com/gokayfem/shader-skills

MIT License

Copyright (c) 2026 gokayfem

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/

