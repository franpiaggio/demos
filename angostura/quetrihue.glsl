// QUETRIHUÉ  |  Villa La Angostura, Neuquén, Argentina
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
// Axes in metres, y up. Morning over Lago Nahuel Huapi.
const vec3 sunDir=vec3(.85943,.17676,-.47971);
float pixelAngle=0., t=0., highView=0.;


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
 if(slot<1.)return vec4(split16((p.x+3300.)*8.),split16((p.z+3700.)*8.));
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

 bool evergreen=cone>.5;
 vec3 type=seeds(vec2(47.93*key,1.51));
 float phase=key*TAU;
 vec3 n=vec3(0.,1.,0.);
 float trunk=min(.072*radius,(.007+.005*type.x)*height);
 float lower=evergreen?.205+.109*type.y:.272+.143*type.y;
 vec3 lean=vec3(type.y-.5,0.,type.z-.5)*radius*.256;
 // A slow breeze bends the leader, leaving the roots fixed.
 float gust=sin(.683*t+phase)+.24*sin(1.63*t+phase*.47);
 vec2 wind=vec2(.83,.36)*(.0042*height*gust);
 lean.xz+=wind;
 vec3 fork=vec3(0.,lower*height,0.)+lean*.33;
 fork.xz-=.23*wind;
 vec3 apex=vec3(0.,height*(evergreen?.997:.823),0.)+lean;
 arStick(o,rd,vec3(0.),fork,trunk,trunk*.74,limit,n);
 arStick(o,rd,fork,apex,trunk*.78,trunk*.087,limit,n);
 vec3 inv=vec3(1./radius,1./height,1./radius);
 vec3 org=o*inv,dir=rd*inv;
 vec2 az=vec2(cos(phase),sin(phase));
 float span=1.-lower;
 float density=.0,lit=.0;
 float kind=0.;
 float seed=key*7.4;
 float tipLight=.0;
 // The spruce fan study projects a branch onto the plane normal to the
 // viewing ray. Here we bound the set of radial limbs by the visible
 // height interval first, then taper the outer shoots in their own frame.
 if(evergreen){
   vec3 rel=o-fork;
   vec3 leader=apex-fork;
   float invL=1./max(.25,leader.y);
   float ya=(rel.y+rd.y*first)*invL, yb=(rel.y+rd.y*limit)*invL;
   float bot=max(.0,min(ya,yb)-radius*.47*invL);
   float top=min(1.,max(ya,yb)+radius*.7*invL);
   int startLimb=max(0,int(floor(bot*82.))-1);
   int endLimb=min(82,int(ceil(top*82.))+1);
   vec2 side=vec2(cos(phase+2.39996*float(startLimb)),sin(phase+2.39996*float(startLimb)));
   for(int i=0;i<82;i++){
     int j=startLimb+i;
     if(j>=endLimb)break;
     float index=float(j);
     vec3 r=seeds(vec2(index+47.91,seed+5.9));
     float u=(index+.14+.74*r.x)/82.;
     vec2 orient=side+(.56*r.y-.28)*vec2(-side.y,side.x);
     side=mat2(-.73736888,.6754903,-.6754903,-.73736888)*side;
     float taper=pow(1.-u,.724);
     float len=radius*(.026+.965*taper)*(.69+.346*r.z);
     float pitch=mix(-.382,.127,u)+(r.x-.5)*.36;
     vec3 axis=len*vec3(orient.x,pitch,orient.y);
     vec3 root=fork+leader*u;
     vec3 a=axis-rd*dot(rd,axis);
     vec3 delta=o-root;
     float h=sat(dot(delta,a)/max(.00001,dot(a,a)));
     vec3 v=delta-axis*h;
     float mid=-dot(rd,v);
     float girth=(.0157*radius+.176*len)*(.69+1.76*h*(1.-h));
     if(mid-girth*1.31>limit||mid+girth*1.31<first)continue;
     vec3 gap=v+mid*rd;
     float len2=dot(gap,gap);
     if(len2>sq(girth*1.35))continue;
     float along=h*len;
     float lateral=dot(gap.xz,vec2(-orient.y,orient.x));
     float down=gap.y+(.092-.12*u)*len*4.*h*(1.-h);
     // Staggered pairs of secondary twigs along the drooping arm.
     float node=along*5.47-abs(lateral)*3.3+2.28*down+r.y;
     float fan=1.-abs(fract(node)-.5)*2.;
     vec3 local=vec3(along-abs(lateral)*.52,lateral,down)+r*47.;
     float spray=arMottle(local*vec3(9.,13.,12.));
     float fineLod=1.-st(.004,.024,px);
     float filament=fineLod>0.?mix(.5,arMottle(local.zxy*32.),fineLod):.5;
     float detail=.26*mix(.5,fan,fLeaf)+.39*spray+.35*filament;
     float fanWidth=girth*(.25+1.38*detail)*(1.-.8*st(.73,1.,h));
     float barkRad=trunk*(.32-.26*h)*(.94-.66*u);
     float d2=max(.0,len2-gap.y*gap.y)+sq(down*(down>0.?1.31:.82));
     float cover=fanWidth*(.64+.36*st(.035,.26,h));
     if(d2>=cover*cover){
       if(len2>=barkRad*barkRad)continue;
       float wood=mid-sqrt(barkRad*barkRad-len2);
       if(wood<limit&&wood>first){
         limit=wood;kind=.0;n=normalize(gap+(wood-mid)*rd);
       }
       continue;
     }
     float depth=sqrt(cover*cover-d2);
     float entry=max(first,mid-.88*depth);
     if(entry>=limit)continue;
     n=normalize((gap-depth*rd)/max(.01,girth)+vec3(.49*orient.x,.19+1.8*(spray-.47),.49*orient.y));
     limit=entry;kind=1.;density=detail;
     lit=(.51+.49*h)*(.55+.45*u);
     tipLight=h;
   }
 }else{
 const int count=14;
 for(int i=0;i<count;i++){
  float id=float(i);
  vec3 r=seeds(vec2(seed,id+1.67));
  az=mat2(-.73737,.67549,-.67549,-.73737)*az;
  float u=(id+.5+.53*(r.y-.5))/float(count);
  float width,halfY,y,dx;
  y=.139+.644*u+.149*(r.z-.5);
  width=.25+.243*r.x;
  halfY=.116+.105*r.y;
  dx=(.451+.153*r.z)*(1.-.49*u);
  if(i==count-1){dx=.121;y=.778;halfY=.222;width=.393;}
  float cy=lower+y*span;
  halfY*=span;
  vec3 c=vec3(az.x*dx,cy,az.y*dx)+lean*inv*(.28+.72*u);
  width=min(width,.995-length(c.xz));
  vec2 slope=az*(.034+.127*r.z);
  float pad=halfY+width*length(slope);
  // Reject whole crowns behind a closer hit or outside this row.
  float up=org.y+first*dir.y,down=org.y+limit*dir.y;
  if(min(up,down)>cy+pad||max(up,down)<cy-max(.063,pad))continue;
  if(farLod<.91){
    float joint=cy-(.118+.032*r.z);
    vec3 a=joint<lower?fork*(joint/lower):mix(fork,apex,sat((joint-lower)/(apex.y/height-lower)));
    vec3 b=c/inv+vec3(az.x,.0,az.y)*radius*width*.57;
    float prev=limit;
    arStick(o,rd,a,b,trunk*.48*(1.-u*.7),.013,limit,n);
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
  // Broadleaf shoots break up the enclosing ellipsoid at three scales.
  float z=max(first,mid-(.61-.34*d2)*sqrt(invA));
  vec3 pos=o+z*rd;
  vec3 g=pos/radius+seed;
  float big=arMottle(g*6.52);
  float fine=mix(.5,arMottle(g.zxy*18.97),fLeaf);
  float twig=1.-st(.005,.023,px);
  float speck=twig>.0?mix(.5,arMottle(g.yzx*56.3),twig):.5;
  float lump=.37*big+.35*fine+.28*speck;
  float cover=clamp(.798+1.36*(lump-.5),.29,1.);
  float edge=st(.25,.86,d2);
  if(lump<.288+.097*edge-.125*farLod && d2>.12)continue;
  cover=mix(cover,.796,farLod*.66);
  if(d2>=cover*cover)continue;
  float t=max(first,mid-sqrt((cover*cover-d2)*invA));
  if(t>=limit)continue;
  vec3 crown=q+d*t;
  vec3 face=crown*axis;
  face.xz-=slope*face.y;
  n=normalize(normalize(face*inv)+vec3(fine-.5,speck-.37,big-.5)*1.45);
  limit=t;kind=1.;
  density=lump;
  lit=.56+.38*r.z;
  tipLight=st(.14,.86,length((pos/radius).xz));
 }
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
  // Sprays at the edge receive warm transmitted light. The cooler
  // skylight and bounce from the hillside fill the self-shadowed centre.
  float branch=arMottle(g*8.27);
  float blade=1.-st(.004,.028,px);
  float dust=mix(.5,arMottle(g.zxy*28.83),fLeaf);
  float speck=blade>0.?mix(.5,arMottle(g.yzx*79.),blade):.5;
  float leafMix=.34*density+.19*branch+.29*dust+.18*speck;
  float canopy=st(.27,.71,leafMix);
  float gap=st(.15,.84,dust*.56+speck*.44);
  float level=sat((y-lower)/span);
  float w=evergreen?(.075+.78*pow(1.-level,.765)):.82;
  vec2 local=(p.xz-lean.xz*y)/radius;
  float sunward=st(-.52,.78,dot(local,sunDir.xz)/w);
  float outer=st(.13,.97,length(local)/w);
  float ao=.11+.23*level+.26*outer+.27*tipLight+.17*canopy;
  float occlusion=mix(.11,1.,ao*ao);
  float sunlit=sat(.11+.65*sunward+.29*level+.18*(gap-.5));
  vec3 albedo=evergreen?mix(vec3(.072,.146,.086),vec3(.224,.269,.114),type.z)
                       :mix(vec3(.149,.211,.081),vec3(.339,.351,.108),type.z);
  vec3 hemi=mix(vec3(.062,.067,.034),vec3(.064,.123,.171),.5+.5*n.y);
  float wrap=sat((dot(n,sunDir)+.32)/1.32);
  vec3 beam=albedo*vec3(1.122,.848,.485)*(.17+wrap)*sunlit*occlusion;
  float edgeOn=sq(1.-edge);
  float back=pow(sat(dot(sunDir,rd)),2.62);
  float tip=tipLight*outer;
  float inside=(.11+.89*sunward)*(.13+.87*gap);
  beam+=vec3(.525,.29,.078)*tip*inside*(.148+.39*back+.184*edgeOn);
  float above=st(.1,.66,-rd.y);
  vec3 diffuse=(hemi+albedo*vec3(.082,.121,.073))*(.27+.713*ao);
  diffuse+=vec3(.067,.046,.014)*sunward*above*tipLight;
  color=(diffuse+beam*(.668+.552*lit))*(.53+.57*exposure);
  color*=.67+.538*canopy+.38*(gap-.5);
  color=color/(1.+max(vec3(.0),color-.21)*.95);
 }

 hit=center+limit;
}


const float PI=3.14159265;
const float worldSize=3600.;
float max3(vec3 a){return max(a.x,max(a.y,a.z));}
float min3(vec3 a){return min(a.x,min(a.y,a.z));}
vec2 slabRay(vec3 origin,vec3 iv,vec3 extent){
 vec3 d=-origin*iv,w=extent*abs(iv);
 return vec2(max3(d-w),min3(d+w));
}

// Interpolate signed elevations first. Clipping each submerged texel
// before interpolation would extend dry ground by up to a full atlas cell.
float bedMetres(vec2 p){return (p.x-3./255.+p.y/255.)*2400.;}
float decodeDepth(vec2 p){return max(.0,bedMetres(p))/2400.;}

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
// World sun expressed in the frame of the boat, a southbound tack.

vec3 ytLocalSun(){
 return vec3(-.3122499*sunDir.x+.95*sunDir.z,sunDir.y,-.95*sunDir.x-.3122499*sunDir.z);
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
 vec2 q=p/(1.+abs(p)/2100.);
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
// Public jetties on both sides of the isthmus. Coordinates in metres
// east and north of Mirador Bahía Mansa, from the OpenStreetMap outlines.
mat2 amFrame(vec2 u){return mat2(u.x,-u.y,u.y,u.x);}
void amJetty(vec3 o,vec3 v,vec2 a,vec2 b,float halfWidth,inout float dist,inout vec3 rgb){
 float reach=.5*length(b-a);
 mat2 frame=amFrame((b-a)/max(.001,2.*reach));
 o.xz=frame*(o.xz-.5*(a+b));v.xz=frame*v.xz;
 vec3 inv=1./(v+vec3(1.e-7));
 vec2 bound=ytBounds(o,inv,vec3(0.,2.,0.),vec3(reach+.52,2.4,halfWidth+.34));
 if(max(.0,bound.x)>=min(bound.y,dist))return;
 vec4 face=vec4(0.);
 ytBox(o,inv,vec3(0.,1.46,0.),vec3(reach+.08,.38,halfWidth),1.,dist,face);
 for(int i=0;i<2;i++){
   float side=i==0?-1.:1.;
   float z=side*(halfWidth-.12);
   ytBox(o,inv,vec3(0.,2.75,z),vec3(reach,.092,.091),2.,dist,face);
   float x=o.x+v.x*clamp((z-o.z)*inv.z,max(.0,bound.x),bound.y);
   float post=clamp(3.82*round(x/3.82),-reach+.2,reach-.2);
   ytBox(o,inv,vec3(post,1.28,z),vec3(.226,1.52,.225),3.,dist,face);
   ytBox(o,inv,vec3(post,2.91,z),vec3(.22,.134,.22),2.,dist,face);
 }
 if(face.w<.5)return;
 vec3 p=o+v*dist;
 float plank=.87+.24*hsh(vec2(floor(p.x*1.35),floor(p.z*1.7)));
 vec3 timber=vec3(.595,.413,.255)*plank;
 if(abs(p.z)>halfWidth-.32 || face.w==2.)timber=vec3(.93,.838,.669);
 if(face.w==3.)timber=vec3(.259,.166,.105);
 vec2 s=frame*sunDir.xz;
 float warmth=sat(dot(face.xyz,vec3(s.x,sunDir.y,s.y)));
 rgb=timber*(vec3(.45,.52,.61)+vec3(.84,.693,.475)*warmth+.21*face.y);
 rgb*=.48+.52*st(.04,1.22,p.y);
}
// Use a clipped hull, a window band and a short wheelhouse for launches.
// The larger, two-deck excursion boat is alongside the west pier.
void amCraft(vec3 o,vec3 v,vec4 mooring,float id,inout float dist,inout vec3 rgb){
 float k=abs(mooring.z);
 bool ferry=k>1.55;
 bool sail=mooring.z>0.;
 float size=6.24*k;
 o.xz-=mooring.xy;
 vec2 range=ytBounds(o,1./(v+vec3(1.e-7)),vec3(.0,sail?6.8*k:1.81*k,.0),
                    vec3(size,sail?7.62*k+.5:2.47*k,size));
 if(max(.0,range.x)>=min(range.y,dist))return;
 float phase=id*2.37;
 float theta=mooring.w+(ferry?.0:.059)*sin(.46*iTime+phase);
 mat2 frame=amFrame(vec2(cos(theta),sin(theta)));
 o.xz=frame*o.xz;v.xz=frame*v.xz;
 o.y-=.055*sin(.99*iTime+phase);
 vec3 inv=1./(v+vec3(1.e-7));
 vec4 face=vec4(.0);
 // A flat transom, flared sides and a tapered bow.
 vec2 span=vec2(.0,dist);
 vec3 n=vec3(.0);
 ytPlane(o,v,vec3(0.,1.,0.),1.15*k,span,n);
 ytPlane(o,v,vec3(0.,-1.,0.),.28*k,span,n);
 ytPlane(o,v,vec3(-1.,0.,0.),5.17*k,span,n);
 for(int i=0;i<2;i++){
   float z=i==0?-1.:1.;
   ytPlane(o,v,vec3(.0,-.235,z),1.55*k,span,n);
   ytPlane(o,v,vec3(.545,-.065,z),2.89*k,span,n);
 }
 if(span.x>.0 && span.x<span.y){dist=span.x;face=vec4(normalize(n),1.);}
 float lengthCabin=sail?2.46:(ferry?4.13:2.9);
 float top=sail?1.75:(ferry?2.36:2.08);
 float mid=ferry?-.38:-.62;
 ytBox(o,inv,k*vec3(mid,.5*(top+1.03),.0),k*vec3(lengthCabin,.5*(top-1.03),1.292),2.,dist,face);
 ytBox(o,inv,k*vec3(mid,top,.0),k*vec3(lengthCabin+.13,.113,1.41),3.,dist,face);
 if(ferry){
    ytBox(o,inv,k*vec3(1.86,2.69,0.),k*vec3(1.034,.362,1.11),2.,dist,face);
    ytBox(o,inv,k*vec3(1.86,3.07,0.),k*vec3(1.14,.1,1.246),3.,dist,face);
 }
 if(sail){
   float gauge=clamp(pixelAngle*max(range.x,.0)*.38,.101,.32);
   ytBox(o,inv,k*vec3(.64,7.25,.0),vec3(gauge,k*6.65,gauge),4.,dist,face);
   ytBox(o,inv,k*vec3(-1.45,3.16,.0),vec3(2.24*k,.18,.178),5.,dist,face);
 }
 // Mooring float at the bow. Keep a single fixed position per boat.
 if(!ferry && mod(id,2.)<.5){
   vec3 q=o-k*vec3(5.62,.168,.74);
   float along=-dot(q,v);
   vec3 lateral=q+along*v;
   float disc=.135*k*k-dot(lateral,lateral);
   if(disc>.0 && along>.0 && along-sqrt(disc)<dist){
     dist=along-sqrt(disc);
     rgb=vec3(1.08,.257,.041);
     return;
   }
 }
 if(face.w<.5)return;
 vec3 p=(o+v*dist)/k;
 vec2 s=frame*sunDir.xz;
 float sun=sat(dot(vec3(s.x,sunDir.y,s.y),face.xyz));
 vec3 hull=vec3(1.,.96,.892);
 vec3 navy=vec3(.062,.119,.165);
 if(face.w==1. && p.y<.33)hull=navy;
 if(face.w==2. && fract(p.x*1.28+.29)<.87)hull=navy;
 if(face.w==3. && !sail && !ferry)hull=mix(vec3(.114,.196,.266),vec3(.811,.238,.101),step(.45,fract(id*.618)));
 if(face.w==4.)hull=vec3(.76,.806,.799);
 if(face.w==5.)hull=navy;
 rgb=hull*(vec3(.588,.656,.750)+vec3(.76,.536,.323)*sun+.312*face.y);
}
void puertos(vec3 ro,vec3 rd,inout float d,inout vec3 c){
 if((ro.y>20. && rd.y>=.0)||(ro.z<390. && rd.z<=.0))return;
 vec3 inv=1./(rd+vec3(1.e-7));
 vec2 west=ytBounds(ro,inv,vec3(-348.,4.,611.),vec3(65.,4.7,23.));
 if(max(.0,west.x)<min(west.y,d)){
   amJetty(ro,rd,vec2(-287.58,621.27),vec2(-335.18,620.74),2.19,d,c);
   amJetty(ro,rd,vec2(-335.18,620.74),vec2(-371.06,611.81),2.15,d,c);
   amJetty(ro,rd,vec2(-371.06,611.81),vec2(-406.52,600.15),2.18,d,c);
   amCraft(ro,rd,vec4(-390.,598.,-2.22,3.46),11.,d,c);
 }
 vec2 east=ytBounds(ro,inv,vec3(53.,8.2,540.),vec3(197.,9.2,134.));
 if(max(.0,east.x)>=min(east.y,d))return;
 amJetty(ro,rd,vec2(14.03,586.68),vec2(47.18,549.72),2.34,d,c);
 amJetty(ro,rd,vec2(40.78,549.66),vec2(48.13,556.37),4.33,d,c);
 amJetty(ro,rd,vec2(79.44,640.77),vec2(99.39,616.44),1.32,d,c);
 amJetty(ro,rd,vec2(114.16,670.43),vec2(132.93,644.82),1.13,d,c);
 // Approximate seasonal moorings. Kept out of the open channel.
 const vec4 craft[11]=vec4[11](
   vec4(-132.,434.,-.71,-.45),vec4(-98.,474.,.87,-.53),
   vec4(-56.,438.,1.09,-.96),vec4(-25.,486.,-.73,-.41),
   vec4(11.,452.,.94,-.73),vec4(27.,506.,-.86,-.32),
   vec4(67.,551.,-.72,-.84),vec4(101.,522.,1.12,-.87),
   vec4(145.,572.,1.05,-.65),vec4(191.,591.,-.8,-.49),
   vec4(227.,553.,.94,-.72));
 for(int i=0;i<11;i++)amCraft(ro,rd,craft[i],float(i),d,c);
}

// The port axis follows Avenida Nahuel Huapi between the two piers.
float vlaRoad(vec2 p){
 float a=lineD(p,vec2(-288.,621.),vec2(-219.,615.));
 a=min(a,lineD(p,vec2(-219.,615.),vec2(-12.,618.)));
 a=min(a,lineD(p,vec2(-12.,618.),vec2(14.,587.)));
 a=min(a,lineD(p,vec2(-12.,618.),vec2(-7.,826.)));
 a=min(a,lineD(p,vec2(-7.,826.),vec2(155.,913.)));
 a=min(a,lineD(p,vec2(-219.,615.),vec2(-263.,775.)));
 return a;
}
float clearing(vec2 p){
 if(p.y<406. || p.y>4000. || p.x< -480. || p.x>3390.)return 1.;
 float f=1.;
 if(p.y<960.){
   if(p.x<330.){
     f=mix(.12,.95,st(2.5,11.,vlaRoad(p)));
     vec2 a=abs(p-vec2(-86.,624.))-vec2(82.,22.);
     f=min(f,st(5.,34.,max(a.x,a.y)));
     f=min(f,st(23.,49.,length(p-vec2(39.,643.))));
     f=min(f,st(15.,34.,length(p-vec2(130.,708.))));
     f=min(f,st(16.,36.,length(p-vec2(274.,692.))));
     f=min(f,st(14.,33.,length(p-vec2(-289.,460.))));
   }else f=st(14.,41.,length(p-vec2(614.,741.)));
 }
 vec2 q=(p-vec2(1350.,2650.))/vec2(1350.,885.);
 float grove=st(.25,.76,N(p*.061+7.23));
 float crown=st(.095,.48,N(p*.125));
 f=mix(f,1.,(.19+.39*grove)*crown*(1.-st(310.,467.,p.x)));
 return min(f,mix(.18,1.,st(.28,1.,dot(q,q))));
}
vec3 settlement(vec3 c,vec3 p,vec3 n,float d){
 vec2 x=p.xz;
 if(x.y<406. || x.y>4000. || x.x< -480. || x.x>3390. || p.y<1.5)return c;
 float aa=max(.46,d*pixelAngle*.79);
 if(x.y<960.){
   float f=1.-clearing(x);
   if(f>0.){
     float a=vlaRoad(x);
     vec3 grass=vec3(.195,.203,.102)*(.58+.49*N(x*.081)+.29*N(x*.45));
     c=mix(c,grass,.71*f);
     c=mix(c,vec3(.413,.386,.305)*(.64+.31*N(x*.277)),(.42+.28*N(x*.083))*(1.-st(1.9-aa,3.54+aa,a))*st(.18,.68,f));
   }
 }else{
   // A handful of softly resolved roof planes beyond the woods.
   vec2 q=(x-vec2(1350.,2650.))/vec2(1350.,885.);
   float town=(1.-st(.32,1.06,dot(q,q)+.28*(N(x*.007)-.5)))*st(.76,.95,n.y);
   if(town>.001){
     vec2 lot=amFrame(vec2(.876,.482))*x/32.;
     vec3 rnd=seeds(floor(lot));
     vec2 u=(fract(lot)-.5)*32.+5.*(rnd.xy-.5);
     vec2 e=abs(u)-vec2(5.+4.*rnd.x,3.4+2.6*rnd.y);
     float roof=1.-st(-aa,aa,max(e.x,e.y));
     vec3 paint=mix(vec3(.261,.27,.265),vec3(.49,.232,.125),rnd.z);
     paint*=.78+.37*st(-aa,aa,u.y);
     c=mix(c,paint,.72*town*roof*st(.19,.28,rnd.x));
   }
 }
 return c;
}
// Extruded gables in local metres. Each roof is clipped by two planes.
void vlaGable(vec3 o,vec3 v,vec3 center,vec2 b,float ridge,float pitch,vec3 roof,inout float d,inout vec3 c){
 o-=center;
 vec2 r=vec2(.001,d);
 vec3 n=vec3(0.);
 ytPlane(o,v,vec3(1.,0.,0.),b.x,r,n);
 ytPlane(o,v,vec3(-1.,0.,0.),b.x,r,n);
 ytPlane(o,v,vec3(0.,0.,1.),b.y,r,n);
 ytPlane(o,v,vec3(0.,0.,-1.),b.y,r,n);
 ytPlane(o,v,vec3(0.,1.,pitch),ridge,r,n);
 ytPlane(o,v,vec3(0.,1.,-pitch),ridge,r,n);
 ytPlane(o,v,vec3(0.,-1.,0.),9.,r,n);
 if(r.x>=r.y || r.x>=d)return;
 d=r.x;
 vec3 p=o+v*d;
 float u=abs(n.x)>.5?p.z:p.x;
 float slit=(1.-st(.103,.217,abs(fract(.326*u+.5)-.5)))*st(.84,1.31,p.y)*(1.-st(2.31,2.94,mod(p.y,3.36)));
 vec3 wall=mix(vec3(.675,.568,.421),vec3(.095,.098,.11),.94*slit);
 c=n.y>.2?roof*(.764+.41*step(.0,n.z)):wall*.61;
 float day=.57+.4*st(.3,.84,N((p.xz+center.xz)*.134));
 c*=(.32+.68*st(-1.2,4.,p.y))*day;
 c+=vec3(.14,.096,.036)*st(.8,1.,n.y)*st(.58,.7,day);
}
void messidor(vec3 ro,vec3 rd,inout float d,inout vec3 c){
 if(rd.z<.005||ro.z>935.)return;
 vec2 span=ytBounds(ro,1./(rd+1.e-8),vec3(160.,32.,625.),vec3(485.,83.,202.));
 if(span.x>min(d,span.y)||span.y<.0)return;
 // OSM 406344703. Rotation and wing proportions from the surveyed footprint.
 vec2 origin=vec2(614.,741.);
 vec2 offset=origin-ro.xz;
 vec2 planar=normalize(rd.xz);
 if(abs(dot(offset,vec2(-planar.y,planar.x)))<31. && dot(offset,planar)>0.){
   mat2 m=amFrame(vec2(.676,.737));
   vec3 o=ro; o.xz=m*(ro.xz-vec2(596.69,752.39));
   o.y-=altitude(origin);
   vec3 v=rd;v.xz=m*rd.xz;
   vec3 slate=vec3(.182,.209,.233);
   vlaGable(o,v,vec3(4.3,0.,-29.5),vec2(13.5,4.6),12.4,1.2,slate,d,c);
   vlaGable(o.zyx,v.zyx,vec3(-17.,0.,-1.5),vec2(10.,8.),14.2,.88,slate,d,c);
   vlaGable(o.zyx,v.zyx,vec3(-7.,0.,4.9),vec2(7.5,5.3),13.,1.04,slate,d,c);
 }
 // Mapped park buildings, inns and museum around the two embarkations.
 const vec4 homes[8]=vec4[8](vec4(-128.,631.,10.,5.),vec4(-140.,593.,6.,6.),vec4(-95.,630.,12.,6.),vec4(10.,617.,7.,5.),vec4(47.,635.,8.,6.),vec4(130.,708.,10.,7.),vec4(274.,692.,13.,7.),vec4(-289.,460.,8.,6.));
 for(int k=0;k<8;k++){
   vec4 a=homes[k];
   vec2 r=a.xy-ro.xz;
   if(abs(dot(r,vec2(-planar.y,planar.x)))>17.||dot(r,planar)<.0)continue;
   vec3 o=ro; o.xz=-r;o.y-=altitude(a.xy);
   vec3 v=rd;
   if(k>2){mat2 m=amFrame(vec2(.766,.643));o.xz=m*o.xz;v.xz=m*v.xz;}
   vec3 roof=mix(vec3(.189,.213,.226),vec3(.57,.214,.085),fract(.71*float(k)+.37));
   vlaGable(o,v,vec3(.0),a.zw,4.1+.56*a.w,.614,roof,d,c);
 }
}

const vec2 heading=vec2(.3122499,-.9500000);
vec2 crossing(float time){
 return vec2(170.,365.)+4.*time*heading;
}
mat2 yawSail(){
 return mat2(-heading.x,heading.y,-heading.y,-heading.x);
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
const uint skyline[512]=uint[512](
604775180u,604972045u,554705424u,571613456u,689644821u,891891490u,993343791u,993868857u,944257602u,911488846u,
962541402u,996620900u,1047477610u,1064583026u,1014775415u,965556869u,949237907u,965621907u,1032206985u,1116029061u,
1199916421u,1233602950u,1200113799u,1166493319u,1149715591u,1149846664u,1166820745u,1184319120u,1118061983u,1067860134u,
1084178340u,1150435992u,1183335820u,1182811780u,1131890044u,1013858418u,912603497u,794767970u,761081438u,761081181u,
744565854u,745090149u,762129516u,812789359u,913847157u,914110331u,880489852u,830026362u,830157177u,864039549u,
881276036u,881472649u,881407113u,898184329u,898119048u,914568582u,931018367u,964639102u,931346817u,864695686u,
797979022u,781201040u,864956304u,982005644u,1098923652u,1232684412u,1316047989u,1332170604u,1315065700u,1248087139u,
1231440229u,1231767912u,1215187309u,1131628144u,1047937141u,897006199u,779759736u,813706877u,948319107u,1066024072u,
1099776140u,1150108557u,1183794574u,1250969743u,1301302416u,1318080144u,1334726287u,1351241868u,1317687434u,1250839692u,
1200572302u,1200506766u,1183664013u,1116554381u,1083064717u,1049706384u,1016282514u,982858644u,831993495u,697773208u,
664086678u,747710867u,831271055u,797323401u,796733058u,880160888u,1014315125u,1081622390u,1048330106u,997997692u,
997931900u,981154427u,947730556u,948058239u,998586756u,1048919429u,1048854148u,1048788612u,1048854148u,1048919685u,
1082408837u,1149452932u,1233340291u,1300646788u,1351175815u,1418285449u,1502107529u,1568955270u,1602379395u,1635934338u,
1636000131u,1568759939u,1467832959u,1400329594u,1316311413u,1148668533u,1048133753u,1064910458u,1131823479u,1249199734u,
1333087349u,1433817717u,1450661495u,1450661495u,1433818486u,1433556340u,1416582512u,1399477357u,1365594471u,1315262565u,
1264995429u,1248152166u,1247955556u,1264667233u,1298025568u,1314606428u,1314475610u,1297632857u,1297632600u,1314540889u,
1348227163u,1314869342u,1281313887u,1281182815u,1314213209u,1330400848u,1346719816u,1312902979u,1279282496u,1245727552u,
1195526465u,1161971267u,1094665281u,977092158u,909784891u,859387193u,758657080u,607267126u,422387503u,287904811u,
254218280u,287706919u,455349797u,488512802u,471014426u,453319436u,436214529u,436214272u,452991744u,469834752u,
487005188u,504372491u,504765971u,454565143u,420944408u,370153492u,302781453u,269160715u,235605771u,185338891u,
185666318u,169216788u,135727383u,135661590u,135661590u,152504343u,236522520u,270274331u,253497372u,219811355u,
219614489u,236064021u,252710673u,286134287u,336400909u,453908238u,504044813u,487005705u,402791172u,385881856u,
419436544u,452991744u,469769216u,469769216u,486546432u,486546688u,520101376u,603988224u,654386688u,671361026u,
671492101u,654845703u,672016395u,672278545u,672409618u,672540693u,689711128u,723921185u,825306923u,876163894u,
943601212u,943798335u,893728579u,843657800u,860566090u,877605708u,911619411u,945370968u,995965275u,1030175841u,
1031093614u,1015037308u,998390658u,1065499778u,1149321857u,1166165377u,1149715844u,1116357513u,1099448713u,1183269511u,
1284065928u,1267551371u,1183795599u,1150305680u,1200702864u,1318275986u,1318473620u,1285246362u,1285115035u,1267878806u,
1233930894u,1267419787u,1284394125u,1217612689u,1117144469u,1016479895u,932395158u,948713360u,1015430024u,1015430278u,
982006406u,965491082u,915355534u,948844175u,1015692172u,981613703u,997669501u,1114127727u,1214006881u,1229998167u,
1262963274u,1329810757u,1346261056u,1295929150u,1178946369u,994918473u,928069711u,928397139u,928659289u,911882075u,
878261593u,878326873u,945567323u,1029585757u,1046822241u,1047412329u,1047740017u,1031290486u,1031552378u,1048723071u,
1015561861u,931740041u,914896521u,981874823u,1032403847u,1049378443u,965819789u,882259348u,915813527u,999241875u,
1032404108u,1048985223u,1065762437u,1082736775u,1032601483u,965688206u,932133007u,932066959u,982399118u,1015954318u,
1049443725u,1066090124u,1182941832u,1232226426u,1130645610u,911883615u,794046806u,793653073u,826749003u,843264581u,
859714368u,893269053u,960575295u,1011039043u,1027947844u,1045315144u,1062813269u,1079853147u,1080115295u,1063469154u,
1046953572u,1114193768u,1214858857u,1248479593u,1265191530u,1298615656u,1248218214u,1130907238u,1063993706u,1063927403u,
1147814250u,1198081898u,1164134246u,1130382433u,1079984735u,1029258846u,1045052754u,1044528708u,994393411u,977812039u,
1078606921u,1162495050u,1145718090u,1045119051u,1028275531u,1128677192u,1162233157u,1162888779u,1112884307u,978665301u,
911357779u,877737297u,861025361u,878392150u,929510754u,997210476u,1064648051u,1081491318u,1114915189u,1131561843u,
1148208241u,1131299951u,1114587758u,1081098608u,980434288u,913323888u,913389168u,913520242u,913716853u,930625143u,
964180088u,947337592u,880096886u,846541685u,829829749u,762916728u,679095161u,611984762u,594944889u,577512306u,
543170918u,508895066u,508304976u,525016907u,575479885u,642262092u,708651075u,724773432u,774515758u,824782888u,
875639339u,910112056u,927414084u,877213257u,793326153u,759705160u,742927431u,726543178u,727067475u,727133015u,
693512791u,676211027u,675620937u,675227713u,708519997u,742271803u,792931905u,793325382u,759770698u,675490374u,
658450240u,759310656u,826748997u,826945865u,827011403u,860697164u,944780622u,1012087634u,944651090u,793261130u,
725756997u,741944126u,825569079u,875836212u,909391156u,909784631u,943732541u,977484097u,1011301445u,961035080u,
910440263u,909719103u,909063732u,875246892u,875312171u,892154924u,908998190u,892220975u,841692204u,757673770u,
706947878u,706488864u,739519512u,739061008u,722152204u,688794124u,655435792u,605300242u,605627159u,605627418u,
605496344u,555098902u,538451990u,572137753u,605955100u,589505568u,539369765u,539369510u,522461221u,488840740u,
539041314u,589504802u,639902755u,639968804u,656877350u,690563112u,724249130u,774843692u,791948850u,842215476u,
908801072u,958609446u,941701665u,841037089u,774058018u,723922213u,640034855u,622994724u,622339357u,605037843u,
571220749u,571154955u
);

vec2 contours(int i){
 uint a=skyline[(i&1023)/2]>>uint(16*(i&1));
 return vec2(float(a&255u),float((a>>8u)&255u))/1550.;
}
vec3 cloudscape(vec3 rd){
 vec2 p=vec2(.5+atan(rd.x,rd.z)/TAU,.5+max(.003,asin(clamp(rd.y,-.999,.999)))/PI);
 vec3 c=showLayer(L_CLOUDS)?textureLod(iChannel0,p,0.).rgb:skyGradient(rd);
 if(showLayer(L_PEAKS) && rd.y<.18){
   // Two DEM horizons. Samples are measured in azimuth about the lookout.
   float a=atan(rd.x,rd.z);
   float bin=fract(a/TAU)*1024.;
   vec2 levels=mix(contours(int(bin)),contours(int(bin)+1),fract(bin));
   float h=levels.y+.008*(fb(vec2(a*125.,132.))-.52);
   float peak=levels.x+.007*(fb(vec2(a*95.,41.))-.52);
   float warm=pow(sat(dot(rd,sunDir)),5.8);
   vec3 horizon=mix(vec3(.396,.491,.564),vec3(.957,.715,.512),warm);
   float foot=1.-st(-.044,.061,rd.y);
   vec2 q=vec2(a,rd.y);
   float spurs=fb(q*vec2(71.,27.)+rd.y*37.);
   float snowline=rd.y+.028*(spurs-.56)+.019*(fb(q*153.)-.46);
   float snow=st(.055,.091,snowline);
   float sunlit=st(.373,.684,spurs);
   vec3 far=horizon*(.884+.141*sunlit*(1.-foot)+.198*foot);
   far+=mix(vec3(.117,.122,.129),vec3(.357,.312,.237),sunlit)*snow*(1.-.35*warm);
   c=mix(c,far, .94*(1.-st(h-.001,h+.001,rd.y)));
   vec3 nearHill=horizon*(.808+.223*foot+.091*fb(q*vec2(64.,33.)-rd.y*9.)*(1.-foot));
   c=mix(c,nearHill+vec3(.184,.182,.163)*snow*sunlit, .86*(1.-st(peak-.001,peak+.001,rd.y)));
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
 vec2 tile=(mod(q-vec2(-64.,-64.),128.)+1.)/130.;
 return textureLod(iChannel0,vec2(.5,.0)+tile*.5,0.);
}
float axisClear(vec2 q){
 return min(lineD(q,vec2(.0,-10.),vec2(26.,67.)),length(q-vec2(0.,0.))-.8);
}
float forestDepth(float d,float h,float slope,vec2 ground){
 float ridge=st(8.,24.,length(ground));
 if(showLayer(L_TOWN))ridge*=clearing(ground);
 return ridge*st(48.,114.,d)*(1.-st(1000.,2680.,d))*st(1.53,7.2,h)*
        (1.-st(798.,1030.,h))*(1.-st(.554,1.064,slope));
}
float forestGap(vec3 p,float d){
 vec4 a=fetchLand(p.xz);
 float h=decodeDepth(a.rg)*2400.;
 float gap=p.y-h;
 if(!showLayer(L_FOREST) || gap>20. || gap<=0. || d>=2480. || d<60. || h<=1.4)return gap;
 return gap-20.*crowns(p.xz).r*forestDepth(d,h,a.b,p.xz);
}

float horizonHit(vec3 ro,vec3 rd,float endT){
 if(rd.y>.62 && ro.y>180.)return endT;
 // The lower camera rail stays in the surveyed open channel.
 float start=max(0.,min(150.-length(ro.xz-vec2(182.,340.)),115.));
 float d=max(.22,start);
 if(d>=endT)return endT;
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
     d=mix(mix(prev,d,fraction),d,st(120.,180.,d)*st(5.,9.,p.y));
     return d;
   }
   if(d>=endT-.026)break;
   prev=d; above=gap;
   float stepSize=2.08+.011*d+.0000012*d*d;
   if(p.y<64.)stepSize=min(24.,stepSize);
   // The inner basin is flat. Increase the stride over open water,
   // reducing it again as the ray approaches wooded slopes.
   if(p.y==gap)stepSize=max(stepSize,mix(13.,69.,st(0.,1120.,d)));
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
// A single gravel bed above and below the waterline, in world metres.
// Patches of pale shingle break up where wooded spurs reach the lake.
vec3 shingle(vec2 p,float h,float width,out float beach){
 float deposit=fb(.0137*p+vec2(8.21,37.3));
 float pebbles=fb(.147*p+1.38*deposit);
 float chips=mix(N(p*.95),.5,st(.38,1.86,width));
 float patches=st(.37,.72,deposit+.36*(pebbles-.5));
 float bay=st(-390.,-132.,p.x)*st(364.,561.,p.y)*(1.-st(209.,517.,p.x));
 // The sunlit shingle beach is concentrated around the Mansa piers.
 float port=1.-st(65.,174.,length((p-vec2(41.,594.))*vec2(.86,1.32)));
 float slope=length(vec2(altitude(p+vec2(9.,.0))-altitude(p-vec2(9.,.0)),
                          altitude(p+vec2(.0,9.))-altitude(p-vec2(.0,9.))))/9.;
 float low=1.-st(.18,.68,slope);
 beach=sat((.143+.88*patches+.4*port)*(.53+.47*bay)*(.34+.66*low));
 float dry=st(.0,.69,h+.14*(pebbles-.5));
 vec3 wet=mix(vec3(.149,.201,.196),vec3(.387,.393,.326),beach);
 vec3 exposed=mix(vec3(.191,.208,.186),vec3(.637,.565,.426),beach);
 vec3 gravel=mix(wet,exposed,dry);
 float shards=st(.39,.63,pebbles+.28*(chips-.5));
 return gravel*(.92+.35*(pebbles-.5)+.265*(chips-.5)+.19*shards);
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
 float exposed=st(.63,.915,slope+.316*(fracture-.54)+.23*(groves-.48)+.081*(strata-.5));
 float barren=st(792.,1160.,p.y+166.*(groves-.46));
 vec3 rock=mix(vec3(.095,.101,.119),vec3(.519,.433,.352),.28*fracture+.61*strata+.28*(veins-.6));
 rock*=.71+.62*needle+.53*(leaf-.5);
 float bare=max(exposed,barren);
 vec3 color=mix(forest*variation*canopyShade,rock,bare);
 float snow=st(906.,1150.,p.y-261.*slope+209.*(fracture-.46));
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
   float weight=st(56.,116.,dist)*(1.-st(795.,2220.,dist))*
                (1.-.87*bare)*st(1.8,10.,base);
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
   weight*=.63+.37*st(.11,.55,cluster);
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
   // Use the same crown orientation for the last glint as for the
   // shadow to keep the transition steady while climbing above the grove.
   float edgeLight=st(.521,.926,cap+.22*(leafNoise-.5))*st(.11,.71,tree.b);
   float litTips=(.41+.59*sunSpot)*edgeLight*(1.-.74*occlusion);
   float warmSpray=.28+.72*sat(.18+.8*side+.32*sun);
   copses+=vec3(.227,.149,.052)*litTips*warmSpray;
   copses*=.87+.25*st(.32,.68,tree.b);
   copses=mix(copses,color,.18+.24*st(280.,1114.,dist));
   color=mix(color,copses,weight);
 }
 // A blue fill in the shade, warmer forward scattering down the lake.
 float shadowBreak=fb(p.xz*.00178+vec2(52.1,1.7));
 float wash=st(.34,.72,shadowBreak+.22*(side-.23));
 float bandLight=st(270.,1572.,dist)*highView;
 color*=mix(vec3(1.),vec3(.586,.665,.801)+vec3(.876,.701,.41)*wash,bandLight);
 color+=vec3(.185,.091,.035)*wash*bandLight*max(.0,side+.27);
 float facing=sat(dot(rd,sunDir));
 float glare=pow(facing,8.);
 float low=exp(-p.y/250.);
 color=mix(color,color*vec3(.75,.885,.997)+vec3(.006,.016,.026),.74*highView*st(145.,1330.,dist));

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

 if(dist<100.){
 float bed=(1.-st(35.,100.,dist))*(1.-st(.33,3.8,p.y-decodeDepth(meta.rg)*2400.));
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
   float roots=showLayer(L_FOREST)?st(.135,.64,crowns(ground).r):.0;
   float litterFine=arMottle(vec3(ground*10.25,landY*4.));
   float floorLight=sat(.68*litterFine+.49*blades+.18*(micro-.37));
   fern*=.56+.59*floorLight+.196*st(.38,.7,blades);
   fern+=vec3(.079,.095,.03)*st(.55,.75,litterFine)*shade;
   fern*=1.-.51*roots;
   fern*=vec3(.87,.74,.82)*(.89-.52*shelter);
   color=mix(color,fern,.843*bed);
 }
 }
 color+=vec3(.031,.053,.013)*highView*st(.14,.65,tuft);

 color+=vec3(.227,.097,.033)*pow(facing,23.)*st(236.,3170.,dist);
 if(showLayer(L_TOWN))color=settlement(color,p,norm,dist);
 if(showLayer(L_SHORE) && p.y<6.){
   float beach;
   vec3 gravel=shingle(p.xz,p.y,footprint,beach);
   float stones=fb(p.xz*.084+2.3*tuft);
   float rise=p.y+1.26*(stones-.49)+.79*(leaf-.5);
   float cover=st(.22+1.21*beach,1.3+1.89*beach,rise);
   float coverShade=st(.29,.66,stones+.63*(tuft-.5));
   float light=(.84+.18*nLight+.11*(sun-.38))*(.72+.28*max(coverShade,beach));
   gravel*=mix(1.,light,st(.0,1.26,p.y));
   gravel=mix(gravel,vec3(.364,.45,.514),.26*st(190.,1280.,dist));
   color=mix(gravel,color,max(cover,st(780.,1710.,dist)));
 }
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

// Visit every crown that overlaps the ray, even when its trunk is in a
// neighbouring cell. Project expanded strips on the ray's longer map axis.
void clipStand(float x,float v,float cap,inout float a,inout float b){
 float l=(cap-x)/(abs(v)>.0000001?v:.0000001);
 if(v<-.0000001)a=max(a,l);else b=min(b,l);
}
void grove(vec3 ro,vec3 rd,inout float d,inout vec3 c){
 if(ro.y>214. || ro.z>165. || ro.x>148.)return;
 const float size=7.57;
 const float reach=4.55;
 mat2 woods=mat2(.91138,-.41156,.41156,.91138);
 vec2 q=woods*ro.xz,v=woods*rd.xz;
 // The local ridgeline falls to the east and north. Bound the
 // measured elevations with another 25 m for leaders and branch spread.
 float start=.0,finish=min(d,151.);
 clipStand(ro.y,rd.y,188.,start,finish);
 clipStand(q.x,v.x,130.,start,finish);
 clipStand(ro.y+dot(q,vec2(.81,.26)),rd.y+dot(v,vec2(.81,.26)),170.,start,finish);
 clipStand(ro.y+q.x,rd.y+v.x,172.,start,finish);
 if(finish<=start)return;
 bool swapXY=abs(v.y)>abs(v.x);
 if(swapXY){q=q.yx;v=v.yx;}
 float speed=length(v);
 v.x+=v.x<.0?-.0000001:.0000001;
 float invX=1./v.x;
 float stride=sign(v.x);

 float col=floor((q.x+v.x*start-stride*reach)/size);
 for(int k=0;k<24;k++){
   float begin=((col+.5)*size-q.x)*invX;
   float span=(size*.5+reach)*abs(invX);
   float stop=min(d,finish);
   if(begin-span>stop)break;
   vec2 other=q.y+v.y*vec2(max(start,begin-span),min(stop,begin+span));
   float row=floor((min(other.x,other.y)-reach)/size);
   float endRow=floor((max(other.x,other.y)+reach)/size);
   for(int j=0;j<5;j++){
     if(row+float(j)>endRow)break;
     vec2 cell=vec2(col,row+float(j));
     if(swapXY)cell=cell.yx;
     vec2 center=(cell+.5)*size;
     // Conservative coarse height test for the steep slopes below the lookout.
     vec2 worldCenter=center*woods;
     ivec2 uv=ivec2(terrainUV(worldCenter)*vec2(textureSize(iChannel0,0)));
     float h=decodeDepth(texelFetch(iChannel0,uv,0).rg)*2400.;
     float eye=ro.y+rd.y*clamp(begin,start,stop);
     float pad=abs(rd.y)*min(span,stop-start);
     if(eye>h+35.+pad || eye<h-20.-pad)continue;
     for(int layer=0;layer<2;layer++){
       vec3 seed=seeds(cell+77.431+float(layer)*67.271);
       if(layer>0 && seed.z<.14)continue;
       vec2 pos=(center+(seed.xy-.5)*7.43)*woods;
       vec2 off=pos-ro.xz;
       if(abs(dot(off,vec2(-rd.z,rd.x)))>reach*speed)continue;
       float gap=axisClear(pos);
       if(gap<6.1)continue;
       float base=altitude(pos)-3.3;
       if(base<=.65)continue;
       float glade=st(5.6,13.3,gap);
       float conifer=step(.597,seed.z);
       float high=(8.1+11.1*seed.x+3.3*conifer)*(.31+.69*glade);
       if(layer==1)high*=.814;
       float dist=length(vec3(off,base+.69*high-ro.y));
       float fade=1.-st(82.+15.*seed.y,129.+13.*seed.y,dist);
       if(fade<=.0)continue;
       float rad=(3.05+1.3*seed.y)*(.441+.559*glade)*(.37+.63*fade);
       if(abs(dot(off,vec2(-rd.z,rd.x)))>(rad+.05)*speed)continue;
       high*=.18+.82*fade;
       float prev=d;
       arbol(ro-vec3(pos.x,base,pos.y),rd,high,rad,seed.z,conifer,d,c);
       if(d<prev){
         vec3 p=ro+d*rd;
         c*=.89+.18*seed.x;
         c*=.74+.26*st(.06,.58,(p.y-base)/high);
         float distanceFade=st(43.,124.,d);
         float soft=st(37.,98.,d)*st(.11,.72,-rd.y);
         float sunPatch=st(.31,.78,arMottle(p*.92+seed));
         c+=soft*mix(vec3(.035,.038,.009),vec3(.181,.128,.037),sunPatch)*st(.32,.96,(p.y-base)/high);
         c=mix(c,vec3(.089,.134,.159),.32*distanceFade);
         c+=vec3(.148,.103,.047)*distanceFade*pow(sat(dot(rd,sunDir)),6.);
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
 vec3 flock=vec3(.0);
 if(showLayer(L_BIRDS) && (time< -14. || time>8.)){
    bool crest=time< -14.;
    float when=crest?time+80.:time-11.;
    vec3 position=crest ? vec3(50.-.65*(when-55.),125.+4.*sin(.51*when),92.+9.74*(when-55.)) :
                          vec3(276.,13.+1.9*sin(when*.43),121.+when*11.44);
    vec3 flip=vec3(1.,1.,1.);
    bandada(ro*flip,rd*flip,when,position,bird,flock);
 }
 if(bird<d){c=flock;d=bird;}
 if(showLayer(L_ROCK) && ro.z<80.)cliff(ro-vec3(0.,112.,0.),rd,d,c);
 if(showLayer(L_SHORE))puertos(ro,rd,d,c);
 if(showLayer(L_TOWN))messidor(ro,rd,d,c);
 if(showLayer(L_TREES))grove(ro,rd,d,c);
 float old=d;
 float ridgeHit=showLayer(L_HILLS)?horizonHit(ro,rd,d):d;
 d=min(d,ridgeHit);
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
 return delta*yawSail();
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
     if(lower.y>max(0.,lower.x)){
       vec3 local=o+v*max(.0,lower.x);
       float a=clamp(local.x/5.1,-1.,1.);
       float beam=1.53*(1.-pow(abs(a),2.43))*(1.+a*.275);
       float fade=1.-st(beam-.58,beam+.18,abs(local.z));
       float scan=.76+.24*N(.52*p.xz);
       if(fade>0.)return mix(vec3(.34,.319,.26),vec3(.147,.168,.178),fade)*scan;
     }
     float h=(.655-o.z)*inv.z;
     vec2 a=o.xy+h*v.xy;
     bool mainSail=a.y>3.45 && a.x>-.78 && a.x<5.05-.431*a.y;
     bool jib=a.y>1.7 && a.x> -5.36+.383*a.y && a.x< -1.47+.066*a.y;
     if(h>.0 && a.y<13. && (mainSail||jib))
       return vec3(.846,.551,.238)*(.66+.34*st(1.7,7.,a.y));
   }
 }
 float m=length(ray-sunDir);
 float warm=pow(sat(dot(ray,sunDir)),6.);
 // Keep a partial silhouette at grazing intersections. The width is
 // angular, so a slope fading into the sky never switches in a single step.
 float cover=0.;
 vec3 reflectedLand=vec3(0.);
 if(showLayer(L_HILLS) && ray.y<.84){
   float d=5.8;
   float spread=.052+.071*highView+.11*st(.18,.58,ray.y);
   float visibility=1.-st(.63,.84,ray.y);
   for(int i=0;i<34;i++){
     vec3 x=p+ray*d;
     if(x.y>1530. || d>10200.)break;
     vec4 land=fetchLand(x.xz);
     float h=bedMetres(land.rg);
     float tree=showLayer(L_FOREST)?st(1.9,8.,h)*(1.-st(1460.,2730.,d)):.0;
     float hill=h+tree*7.4;
     float silhouette=st(-spread,spread,(hill-x.y)/d)*st(.0,2.8,hill);
     if(silhouette>cover){
       float previousCover=cover;
       cover=silhouette;
       float treeShade=.78+.41*N(x.xz*.029);
       vec3 slope=vec3(.062,.093,.098)+vec3(.171,.141,.052)*land.a;
       slope*=treeShade;
       slope+=vec3(.191,.154,.121)*exp(-x.y*.024)*st(288.,1400.,d);
       slope+=vec3(.265,.147,.057)*exp(-m*7.26);
       vec3 haze=mix(vec3(.446,.521,.595),vec3(.966,.626,.352),warm);
       vec3 sampleLight=mix(slope,haze,1.-exp(-.000255*d));
       reflectedLand=mix(reflectedLand,sampleLight,1.-previousCover/max(.0001,cover));
       if(cover>.996)break;
     }
     float stepD=5.3+.183*d+st(25.,135.,d)*st(1.,22.,-h)*30.;
     d+=min(600.,max(stepD,(x.y-max(.0,h))*.73));
   }
   cover*=visibility;
 }
 vec2 uv=vec2(.5+atan(ray.x,ray.z)/TAU,.5+max(.003,asin(clamp(ray.y,-.999,.999)))/PI);
 vec3 sky=showLayer(L_CLOUDS)?textureLod(iChannel0,uv,0.).rgb:skyGradient(ray);
 sky=mix(sky,sky*vec3(.81,.94,1.17)+vec3(.0,.026,.052),.54*highView);
 if(showLayer(L_SUN))sky+=vec3(.39,.267,.114)*exp(-m*22.)+vec3(.17,.226,.125)*exp(-m*62.)+
     vec3(2.38,1.752,1.412)*(1.-st(.012,.013+pixelAngle,m));
 return mix(sky,reflectedLand,cover);
}

// Beer-Lambert transmission (shader-skills, glsl/water.glsl).
vec3 beerTransmittance(vec3 extinction,float pathLength){
 return exp(-max(extinction,vec3(0.))*max(pathLength,.0));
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
 if(showLayer(L_WAVES) && depth<255.){
    vec2 seed=point.xz*vec2(2.2,3.02);
    reflected.xz+=.046*(vec2(N(seed+.77*t),N(seed.yx-.58*t))-.5)*(1.-st(53.,255.,depth));
    reflected=normalize(reflected);
 }
 reflected.y=max(.001,reflected.y);
 vec3 reflection=showLayer(L_MIRROR)?lakeMirror(point,reflected,depth):vec3(.0);
 float fres=fresnelSchlick(abs(dot(rd,n)),vec3(.027)).r;
 float delta=length(reflected-sunDir);
 vec4 shoal=fetchLand(point.xz);
 float bedDepth=max(.0,-bedMetres(shoal.rg));
 float shallow=showLayer(L_SHORE) ? mix(1.,shoal.a,st(.0,2.2,bedDepth)) : .0;
 float shade=showLayer(L_HILLS)?shoal.b:0.;
 if(!showLayer(L_HILLS) && bedMetres(shoal.rg)>=.0){
    bedDepth=28.;
    shallow=.0;
 }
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

    float uneven=fb(vec2(.0032,.0061)*p+vec2(t*.012,0.));
    float wind=N(p*vec2(.022,.036)+vec2(0.,.075*t));
    float rough=fb(vec2(.027,.071)*p+6.*uneven);
    float thin=fb(vec2(.051,.296)*p+8.73*uneven+.17*t);
    float chop=N(rot*p*vec2(.323,.55)+vec2(.14,-.27)*t+rough);
    float resolved=1.-st(1.12,5.24,pixelAngle*depth/max(.053,-rd.y));
    float ruffle=(chop-.5)*resolved+.51*(thin-.5);
    // Wind streaks have a fixed compass bearing. Short crests fade
    // with projected size before they can turn into isolated specks.
    vec2 drift=mat2(.81,.5864,-.5864,.81)*p;
    vec2 lane=drift*vec2(.078,.68)+vec2(2.81*rough,.69*t+1.46*uneven);
    float crest=N(lane)-.5;
    float crossWind=N(lane*vec2(2.48,1.61)-vec2(.04*t,.22*t))-.5;
    vec3 blue=mix(vec3(.009,.117,.219),vec3(.061,.311,.372),.79*uneven+.21*wind);
    blue+=vec3(.027,.048,.054)*(rough+thin-1.);
    blue+=vec3(.018,.025,.031)*ruffle*(.52+.75*wind);
    blue+=vec3(.029,.046,.045)*(crest+.63*crossWind)*(.53+.79*wind)*resolved;
    float stripe=length((reflected-sunDir)*vec3(.57,1.,1.));
    float sunset=exp(-stripe*6.6);
    float beam=exp(-abs(dot(rd.xz/max(length(rd.xz),.0001),vec2(.47971,.85943)))*6.3)
      *st(-.51,.27,dot(rd,sunDir));
    float blaze=pow(sat(.163*wind+.529*thin+.308*rough),3.);
    if(showLayer(L_GLINT) && showLayer(L_SUN)){
    blue+=vec3(.962,.585,.239)*(.31*sunset+(.21+1.25*blaze)*beam);
    blue+=vec3(1.,.768,.452)*(.71*gleam+1.28*spark)*(.269+1.68*blaze);
    }
    blue+=vec3(.101,.11,.13)*st(650.,2810.,depth);
    // The protected eastern bay changes from cobalt to turquoise in the shallows.
    float fringe=shallow*(.789+.398*rough+.09*ruffle);
    float green=st(-285.,-46.,p.x);
    blue*=mix(vec3(.66,.81,.985),vec3(.72,.989,1.01),green);
    blue+=vec3(.003,.246,.189)*fringe*(.54+.46*green);
    blue=mix(blue,blue*vec3(.62,.88,.93),st(.0,.72,fringe)*(1.-green*.69));
    vec3 mist=mix(vec3(.347,.45,.5),vec3(.951,.676,.441),pow(sat(dot(rd,sunDir)),5.8));
    if(showLayer(L_MIST))blue=mix(blue,mist,.79*st(1720.,6470.,depth));
    if(showLayer(L_HILLS))blue=mix(blue,blue*vec3(.44,.74,.84),shade);
    float shine=.148+.082*st(.49,.92,1.+rd.y);
    c=mix(c,blue+shine*reflection*vec3(.911,.924,1.),.93*highView);
    c+=vec3(.326,.735,.961)*drops.z*highView;
 }
 // Approximate a refracted ray through the shallow shelf. As the
 // optical path vanishes the water meets the exposed gravel continuously.
 if(showLayer(L_SHORE) && bedDepth<12. && depth<1710.){
   vec3 through=refract(rd,n,.75019);
   float travel=bedDepth/max(.57,-through.y);
   vec2 bottom=point.xz+through.xz*travel;
   float corrected=max(.0,-bedMetres(fetchLand(bottom).rg))/max(.57,-through.y);
   travel=mix(travel,clamp(corrected,.46*travel,1.57*travel),.71);
   float beach;
   vec3 gravel=shingle(point.xz+through.xz*travel,.0,pixelAngle*depth,beach);
   float gravelPatch=fb(bottom*.087+.146*fb(bottom*.214));
   float shallows=st(.0,2.8,bedDepth);
   gravel*=1.-.32*shade*st(.0,1.64,bedDepth);
   c*=1.+(.33*(gravelPatch-.50)-.18*(1.-beach))*(1.-st(3.,11.,bedDepth));
   c+=vec3(.052,.069,.039)*st(.49,.75,gravelPatch)*shallows*(1.-st(4.,11.,bedDepth));
   vec3 T=beerTransmittance(vec3(.79,.387,.289),travel);
   float seeBed=(1.-st(7.,12.,bedDepth))*(1.-st(780.,1710.,depth));
   c=mix(c,gravel,T*seeBed*(1.-.72*fres*st(.0,1.52,travel)));
 }
 c=aerial(c,o,rd,min(mix(616.,316.,highView),depth*.71));
 if(depth>7600. && showLayer(L_MIST))c=mix(c,cloudscape(rd),st(7600.,11498.,depth));
 return c;
}

// A single continuous Hermite rail. Time in seconds, positions in metres.
// East X, up Y, north Z. Shot stores yaw, pitch, bank and focal length.
void route(float time,out vec3 eye,out vec4 shot){
 float u;
 if(time<3.){
   u=clamp((time-0.)/3.,0.,1.);
   eye=vec3(-0.4,118.2,-8.)+u*(vec3(1.02,0.72,2.46)+u*(vec3(-5.0962707,-10.2386568,0.6106053)+u*vec3(7.7762707,11.3186568,3.9293947)));
   shot=vec4(-0.0523599,-0.2094395,0.0095993,1.013)+u*(vec4(-0.039,0.,-0.003,0.015)+u*(vec4(-0.0528933,0.0109779,-0.0054582,0.0230374)+u*vec4(-0.0128265,-0.0109779,0.0006042,-0.0050374)));
   return;
 }
 if(time<6.){
   u=clamp((time-3.)/3.,0.,1.);
   eye=vec3(3.3,120.,-1.)+u*(vec3(14.1562707,14.1986568,15.4693947)+u*(vec3(15.6844061,18.5979853,12.704092)+u*vec3(-0.1406768,-0.7966421,1.8265133)));
   shot=vec4(-0.1570796,-0.2094395,0.0017453,1.046)+u*(vec4(-0.183266,-0.0109779,-0.0121037,0.0459626)+u*(vec4(-0.1178194,-0.0164668,-0.0063746,0.0194439)+u*vec4(0.0567392,-0.0074619,0.0041667,-0.0314064)));
   return;
 }
 if(time<9.){
   u=clamp((time-6.)/3.,0.,1.);
   eye=vec3(33.,152.,29.)+u*(vec3(45.1030525,49.0047011,46.3571186)+u*(vec3(15.2623758,16.208059,18.1836319)+u*vec3(-4.3654283,-6.2127601,-5.5407505)));
   shot=vec4(-0.4014257,-0.2443461,-0.0125664,1.08)+u*(vec4(-0.248687,-0.0662972,-0.012353,-0.009369)+u*(vec4(0.0523984,-0.0388525,0.0061254,-0.0747754)+u*vec4(-0.0131509,0.0248645,0.0004679,0.0341444)));
   return;
 }
 if(time<13.){
   u=clamp((time-9.)/4.,0.,1.);
   eye=vec3(89.,211.,88.)+u*(vec3(83.3753589,83.7100518,88.1361744)+u*(vec3(3.8508283,-4.3203933,2.7757872)+u*vec3(-9.2261872,-8.3896585,0.0880384)));
   shot=vec4(-0.6108652,-0.3246312,-0.018326,1.03)+u*(vec4(-0.2444574,-0.0925448,0.0017356,-0.0753154)+u*(vec4(0.0230143,0.0635396,0.0133853,0.0491696)+u*vec4(0.0294568,-0.0233546,-0.0042999,-0.0198542)));
   return;
 }
 if(time<16.){
   u=clamp((time-13.)/3.,0.,1.);
   eye=vec3(167.,282.,179.)+u*(vec3(47.5488404,37.4252173,70.4638979)+u*(vec3(-13.4031,-16.58777,1.709945)+u*vec3(-2.1457403,-5.8374473,-0.173843)));
   shot=vec4(-0.8028515,-0.3769911,-0.0075049,0.984)+u*(vec4(-0.0825437,-0.0266472,0.0117049,-0.0274041)+u*(vec4(0.0626539,-0.0036699,0.0002731,-0.0058461)+u*vec4(0.0146538,0.0006465,0.0002393,-0.0007498)));
   return;
 }
 if(time<19.){
   u=clamp((time-16.)/3.,0.,1.);
   eye=vec3(199.,297.,251.)+u*(vec3(14.3054193,-13.2626646,73.3622591)+u*(vec3(-19.840321,-34.1001119,1.1884161)+u*vec3(2.5349017,9.3627765,-4.5506752)));
   shot=vec4(-0.8080874,-0.4066617,0.0047124,0.95)+u*(vec4(0.0867255,-0.0320476,0.012969,-0.0413457)+u*(vec4(0.1066153,-0.0017305,0.000991,-0.0080956)+u*vec4(-0.0135718,0.0075982,0.0005262,0.0164413)));
   return;
 }
 if(time<22.){
   u=clamp((time-19.)/3.,0.,1.);
   eye=vec3(196.,259.,321.)+u*(vec3(-17.7705176,-53.3745589,62.0870657)+u*(vec3(-12.2356158,-6.0117824,-12.4636096)+u*vec3(4.0061334,0.3863414,2.3765439)));
   shot=vec4(-0.6283185,-0.4328417,0.0191986,0.917)+u*(vec4(0.2592405,-0.0127141,0.0165296,-0.0082129)+u*(vec4(0.0658997,0.0210639,0.0025696,0.0412284)+u*vec4(0.0588322,0.0091035,-0.0023441,-0.0140155)));
   return;
 }
 if(time<25.){
   u=clamp((time-22.)/3.,0.,1.);
   eye=vec3(170.,200.,373.)+u*(vec3(-30.223349,-64.2390997,44.2894783)+u*(vec3(-0.2172156,-4.8527583,-5.3339778)+u*vec3(2.4405646,6.091858,-1.9555004)));
   shot=vec4(-0.2443461,-0.4153884,0.0359538,0.936)+u*(vec4(0.5675366,0.0567242,0.0146366,0.0321974)+u*(vec4(0.2423964,0.0483744,-0.0044627,-0.0008182)+u*vec4(-0.094348,-0.0213229,-0.0017963,0.0026208)));
   return;
 }
 if(time<28.){
   u=clamp((time-25.)/3.,0.,1.);
   eye=vec3(142.,137.,410.)+u*(vec3(-23.3360864,-55.6690423,27.7550213)+u*(vec3(7.1044783,13.4228157,-11.2004792)+u*vec3(-0.7683919,-3.7537735,-0.5545421)));
   shot=vec4(0.4712389,-0.3316126,0.0443314,0.97)+u*(vec4(0.7692853,0.0895045,0.0003223,0.0384234)+u*(vec4(-0.0406477,-0.0155942,-0.0098516,0.0070442)+u*vec4(0.0393072,-0.0215505,0.0035951,-0.0054677)));
   return;
 }
 if(time<31.){
   u=clamp((time-28.)/3.,0.,1.);
   eye=vec3(125.,91.,426.)+u*(vec3(-11.4323056,-40.0847312,3.6904366)+u*(vec3(4.7993025,2.1614954,-12.8641055)+u*vec3(2.6330031,1.9232358,3.173669)));
   shot=vec4(1.2391838,-0.2792527,0.0383972,1.01)+u*(vec4(0.8059117,-0.0063352,-0.0085954,0.0361089)+u*(vec4(0.077274,-0.0802456,0.0009338,-0.0093588)+u*vec4(-0.0803342,0.0516742,-0.0038576,0.0152499)));
   return;
 }
 if(time<34.){
   u=clamp((time-31.)/3.,0.,1.);
   eye=vec3(121.,55.,420.)+u*(vec3(6.0653087,-29.992033,-12.5167676)+u*(vec3(12.6983118,7.9312027,-3.3430986)+u*vec3(-2.7636204,-1.9391697,-2.1401337)));
   shot=vec4(2.0420352,-0.3141593,0.0268781,1.052)+u*(vec4(0.719457,-0.0118037,-0.0183005,0.063141)+u*(vec4(-0.1637286,0.0747771,-0.0106389,0.0363908)+u*vec4(-0.0495829,-0.0175949,0.0057265,-0.0025318)));
   return;
 }
 if(time<36.){
   u=clamp((time-34.)/2.,0.,1.);
   eye=vec3(137.,31.,402.)+u*(vec3(15.4473806,-13.2980911,-17.0822441)+u*(vec3(1.9588669,0.9394194,-4.3393333)+u*vec3(-2.4592576,0.5586717,1.5226189)));
   shot=vec4(2.5481807,-0.2687807,0.0036652,1.149)+u*(vec4(0.1621673,0.056644,-0.0149325,0.0855515)+u*(vec4(-0.1388789,0.0097745,0.0029069,0.012798)+u*vec4(0.0325621,0.0003922,-0.0000172,-0.0103495)));
   return;
 }
 if(time<39.){
   u=clamp((time-36.)/3.,0.,1.);
   eye=vec3(151.9469899,19.2,382.1010415)+u*(vec3(17.9810125,-14.6148558,-31.7895808)+u*(vec3(-12.1925381,5.8847276,0.5141778)+u*vec3(3.8970428,-1.3698718,1.2520147)));
   shot=vec4(2.6040312,-0.2019701,-0.0083776,1.237)+u*(vec4(-0.0268563,0.1160541,-0.0137553,0.1201484)+u*(vec4(-0.0926835,0.0246397,0.0064246,-0.0410638)+u*vec4(0.01482,-0.0068001,-0.0024431,0.0229153)));
   return;
 }
 if(time<42.){
   u=clamp((time-39.)/3.,0.,1.);
   eye=vec3(161.632507,9.1,352.0776532)+u*(vec3(5.2870645,-6.9550161,-27.0051812)+u*(vec3(-0.5014098,1.7751121,4.2702218)+u*vec3(-0.4757988,0.079904,-1.1010632)));
   shot=vec4(2.4993115,-0.0680765,-0.0181514,1.339)+u*(vec4(-0.1677632,0.144933,-0.0082354,0.1067669)+u*(vec4(-0.0482234,0.0042392,-0.0009046,0.0276822)+u*vec4(0.006547,-0.0170658,0.0046022,-0.0264491)));
   return;
 }
 if(time<45.){
   u=clamp((time-42.)/3.,0.,1.);
   eye=vec3(165.942363,4.,328.2416306)+u*(vec3(2.8568487,-3.16508,-21.7679272)+u*(vec3(-1.9288061,2.014824,0.9670322)+u*vec3(0.7969195,-0.549744,-0.1934088)));
   shot=vec4(2.289872,0.06403,-0.0226893,1.447)+u*(vec4(-0.2445688,0.1022141,0.0037619,0.082784)+u*(vec4(-0.0285823,-0.0469581,0.0129019,-0.0516651)+u*vec4(0.0061157,0.0091969,-0.0044465,0.0068811)));
   return;
 }
 if(time<48.){
   u=clamp((time-45.)/3.,0.,1.);
   eye=vec3(167.6673251,2.3,307.2473267)+u*(vec3(1.3899949,-0.784664,-20.4140893)+u*(vec3(0.4619523,0.365592,0.3868057)+u*vec3(-0.005702,-0.0409281,0.6360522)));
   shot=vec4(2.0228366,0.1284829,-0.010472,1.485)+u*(vec4(-0.2833862,0.0358887,0.0162262,0.0000971)+u*(vec4(-0.0102351,-0.0193673,-0.0004376,-0.0310218)+u*vec4(0.0353125,0.0016699,-0.0028731,0.0029247)));
   return;
 }
 if(time<51.){
   u=clamp((time-48.)/3.,0.,1.);
   eye=vec3(169.5135703,1.84,287.8560953)+u*(vec3(2.2967935,-0.1762641,-17.7323213)+u*(vec3(0.4448462,0.2428079,2.2949623)+u*vec3(-0.5581159,0.1834562,-0.3539446)));
   shot=vec4(1.7645279,0.1466742,0.0024435,1.457)+u*(vec4(-0.1979188,0.0021638,0.0067316,-0.0531724)+u*(vec4(0.0957025,-0.0143576,-0.009057,-0.0222478)+u*vec4(-0.0192586,-0.0028142,0.0052925,0.0054202)));
   return;
 }
 if(time<54.){
   u=clamp((time-51.)/3.,0.,1.);
   eye=vec3(171.6970941,2.09,272.0647916)+u*(vec3(1.5121382,0.8597203,-14.2042305)+u*(vec3(-1.2295015,0.7931765,1.2331285)+u*vec3(-0.002716,-0.1928967,0.0822398)));
   shot=vec4(1.643053,0.1316663,0.0054105,1.387)+u*(vec4(-0.0642897,-0.034994,0.004495,-0.0814074)+u*(vec4(0.0379266,-0.0228003,0.0068205,-0.0059872)+u*vec4(0.0101316,0.0032475,-0.0053814,0.0103946)));
   return;
 }
 if(time<57.){
   u=clamp((time-54.)/3.,0.,1.);
   eye=vec3(171.9770149,3.55,259.1759294)+u*(vec3(-0.9550127,1.867383,-11.4912541)+u*(vec3(-1.2376494,0.2144863,1.4798479)+u*vec3(-1.666222,0.8381307,0.8745652)));
   shot=vec4(1.6268214,0.0771195,0.0113446,1.31)+u*(vec4(0.0419582,-0.0708521,0.0019918,-0.062198)+u*(vec4(0.0683213,-0.0130578,-0.0093237,0.0251966)+u*vec4(-0.0127156,0.0018764,0.0031431,-0.0329986)));
   return;
 }
 {
   u=clamp((time-57.)/3.,0.,1.);
   eye=vec3(168.1181308,6.47,250.0390885)+u*(vec3(-8.4289775,4.8107477,-5.9078625)+u*(vec3(-6.2363153,2.7288784,4.1035437)+u*vec3(2.0787718,-0.9096261,-1.3678479)));
   shot=vec4(1.7243853,-0.004914,0.0071558,1.24)+u*(vec4(0.140454,-0.0913384,-0.0072263,-0.1108006)+u*(vec4(0.0301745,-0.0074286,0.0001056,-0.0737991)+u*vec4(-0.0100582,0.0024762,-0.0000352,0.0245997)));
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
 float yaw=shot.x+phone*(.109*(1.-st(.0,5.,elapsed))-.124*st(7.,16.,elapsed)*(1.-st(17.,23.,elapsed)));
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
templates/{terrain,cloudline-forest,ocean}.glsl, glsl/{water,shading}.glsl and
multipass/forest-lod (shared seeds, branch structure and foliage lighting).
https://github.com/gokayfem/shader-skills

MIT License

Additional foliage techniques from GLSL Studies (MIT):
https://github.com/gokayfem/glsl-studies/blob/main/terrain/lib/38_spruce_fan_impostors.glsl
https://github.com/gokayfem/glsl-studies/blob/main/terrain/lib/32_backlit_tree_stand.glsl

Copyright (c) 2026 Gökay Aydoğan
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

