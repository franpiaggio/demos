// LA OTRA ORILLA  |  San Martín de los Andes, Neuquén, Argentina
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
float pixelAngle;
float t, midnight, crash, flash, night;
const vec3 fall=vec3(-291.4,0.,27.38);


// Touch pick: 2 RGBA8 pixels encode world x/z at 1/32 m and footprint.
// No additional scene mesh or CPU camera projection is required.
uniform vec3 uProbe;
uniform vec4 uDrops[8];
uniform int uDropCount;
vec2 split16(float value) {
 float n=clamp(floor(value+.5),0.,65535.);
 return vec2(floor(n/256.),mod(n,256.))/255.;
}
vec4 recordLake(float slot,vec3 p,float depth,float lens) {
 if(slot<1.)return vec4(split16((p.x+1280.)*32.),split16((p.z+1024.)*32.));
 float size=clamp(.112*depth/lens,.462,38.);
 return vec4(split16(size*1024.),0.,1.);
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
 float farLod=st(.019,.134,footprint/radius);
 bool evergreen=cone>.5;
 vec3 type=seeds(vec2(47.93*key,1.51));
 float phase=key*TAU;
 vec3 n=vec3(0.,1.,0.);
 float trunk=min(.083*radius,(.007+.005*type.x)*height);
 float lower=evergreen?.123+.122*type.y:.261+.174*type.y;
 vec3 lean=vec3(type.y-.5,0.,type.z-.5)*radius*.33;
 vec3 fork=vec3(0.,lower*height,0.)+lean*.36;
 vec3 apex=vec3(0.,height*(evergreen?.964:.807),0.)+lean;
 arStick(o,rd,vec3(0.),fork,trunk,trunk*.74,limit,n);
 arStick(o,rd,fork,apex,trunk*.78,trunk*.087,limit,n);
 vec3 inv=vec3(1./radius,1./height,1./radius);
 vec3 org=o*inv,dir=rd*inv;
 vec2 az=vec2(cos(phase),sin(phase));
 float span=1.-lower;
 float density=.0,lit=.0;
 float kind=0.;
 float seed=key*7.4;
 int count=evergreen?16:9;
 for(int i=0;i<16;i++){
  if(i>=count)break;
  float id=float(i);
  vec3 r=seeds(vec2(seed,id+1.67));
  az=mat2(-.73737,.67549,-.67549,-.73737)*az;
  float u=(id+.5+.53*(r.y-.5))/float(count);
  float width,halfY,y,dx;
  if(evergreen){
   float range=1.-u;
   width=(.125+.875*range)*(.71+.36*r.x);
   halfY=min(range,.041+.013*range);
   y=u;
   dx=width*(.083+.195*r.y);
   if(i==15){y=.919;halfY=.081;dx=.025;width=.102;}
   if(i==14){y=.888;halfY=.045;}
  }else{
   y=.151+.587*u+.095*(r.z-.5);
   width=.355+.162*r.x;
   halfY=.183+.095*r.y;
   dx=(.37+.101*r.z)*(1.-.38*u);
   if(i==8){dx=.025;y=.691;halfY=.309;width=.56;}
  }
  float cy=lower+y*span;
  halfY*=span;
  vec3 c=vec3(az.x*dx,cy,az.y*dx)+lean*inv*(.28+.72*u);
  width=min(width,.995-length(c.xz));
  vec2 slope=evergreen?az*(r.z-.56)*.061/max(.25,width):az*.22*(r.z-.5);
  float pad=halfY+width*length(slope);
  // Reject whole crowns behind a closer hit or outside this row.
  float up=org.y+first*dir.y,down=org.y+limit*dir.y;
  if(min(up,down)>cy+pad||max(up,down)<cy-max(.063,pad))continue;
  if(farLod<.84&&(evergreen||i!=8)){
    float joint=cy-(evergreen?.052:.111);
    vec3 a=joint<lower?fork*(joint/lower):mix(fork,apex,sat((joint-lower)/(apex.y/height-lower)));
    vec3 b=c/inv+vec3(az.x,.0,az.y)*radius*width*.47;
    float prev=limit;
    arStick(o,rd,a,b,trunk*(evergreen?.29:.42)*(1.-u*.7),.019,limit,n);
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
  float big=arMottle(g*6.4);
  float fine=arMottle(g.zxy*18.2);
  float speck=farLod<.93?arMottle(g.yzx*54.3):.5;
  float lump=.391*big+.359*fine+.25*speck;
  float cover=.806+1.39*(lump-.5);
  if(lump<.339-.084*farLod&&i!=count-1)continue;
  if(evergreen){
    vec2 radial=local.xz-c.xz;
    float branch=cos(atan(radial.x+.00001,radial.y)*7.+id*4.51);
    cover+=.19*branch;
  }
  cover=clamp(mix(cover,.886,farLod*.49),.42,1.);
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
 float direct=sat(dot(n,sunDir));
 float sky=.45+.55*sat(n.y);
 float exposure=st(.05,.82,y);
 if(kind<.5){
  float bark=arMottle(p*vec3(9.,.8,11.)+seed);
  color=mix(vec3(.054,.047,.04),vec3(.107,.079,.058),bark)
       +direct*vec3(.205,.113,.063)*(.32+.68*bark);
  color*=.55+.45*exposure;
 }else{
  float veins=arMottle(g*10.73);
  float dust=arMottle(g.zxy*38.22);
  float needle=farLod<.8?arMottle(g.yzx*117.):.5;
  float leafPatch=.41*veins+.31*dust+.28*needle;
  vec3 tint=mix(vec3(.249,.296,.111),vec3(.511,.435,.141),type.z);
  if(!evergreen){
    tint=mix(vec3(.342,.369,.109),vec3(.538,.501,.184),type.z);
    if(type.x>.68)tint=mix(vec3(.526,.175,.054),vec3(.724,.469,.13),type.z);
  }
  // Approximate the secondary light ray through the enclosing crown.
  vec3 l=vec3(p.x/radius,(y-lower)/span,p.z/radius);
  float radiusSun=evergreen?(1.-l.y)*.85+.06:.91;
  vec3 checkP=l+.54*sunDir*vec3(1.,radius/(height*span),1.);
  float occluder=1.-st(radiusSun-.27,radiusSun+.11,length(checkP.xz));
  float sun=(1.-occluder*(1.-st(.69,.99,l.y))*.69);
  float leaves=st(.30,.72,.58*leafPatch+.42*density);
  float spot=st(.12,.86,.74*dust+.26*needle);
  float scatter=pow(sat(dot(sunDir,rd)),5.)*(1.-edge)*.44;
  vec3 ambient=vec3(.036,.079,.091)*(.59+.96*sky)*(.49+.86*leafPatch);
  vec3 beam=tint*vec3(1.,.87,.71)*(direct*(.18+1.58*leaves)+.33*spot+scatter);
  color=(ambient+beam*sun*lit)*(.51+.49*exposure);
 }
 hit=center+limit;
}

// Chalet lots. Rays stay in metres, including the overhanging eaves.
// The same slab test handles beams, chimney caps and sheared metal roof panels.
float caSeed(float q){
 q=fract(.1031*q);q*=q+33.33;q*=q+q;return fract(q);
}
void caBox(vec3 p,vec3 inv,vec3 b,float id,inout float t,inout vec4 hit){
 vec3 m=-p*inv,r=abs(inv)*b,lo=m-r,hi=m+r;
 float a=max(max(lo.x,lo.z),lo.y);
 if(a>0.&&a<t&&a<=min(min(hi.x,hi.z),hi.y)){
  t=a;hit=vec4(-sign(inv)*step(vec3(a),lo),id);
 }
}
// Local Y is sheared along X so a pitched roof has a true thickness.
void caShell(vec3 o,vec3 d,vec3 iv,vec2 b,float tipY,float slope,float depth,float trim,float id,inout float t,inout vec4 hit){
 float aTip=tipY-depth;
 vec3 span=vec3(b.x-trim,aTip*.5,b.y-trim);
 vec4 h=vec4(0.);
 float saveT=t;
 caBox(o-vec3(0.,span.y,0.),iv,span,id,t,h);
 if(t<saveT){
  vec3 f=o+t*d;
  if(f.y+slope*abs(f.x)<=aTip+.02)hit=h;
  else t=saveT;
 }
 for(int j=0;j<2;j++){
  float side=j==0?1.:-1.;
  vec3 a=vec3(o.x-.5*side*b.x,o.y+slope*side*o.x-tipY+.5*depth,o.z);
  vec3 v=vec3(iv.x,1./(d.y+slope*side*d.x+1.e-8),iv.z);
  saveT=t;
  caBox(a,v,vec3(.5*b.x,.5*depth,b.y),id+1.,t,h);
  if(t<saveT){h.x+=h.y*side*slope;hit=h;}
 }
}
// Staggered fieldstone, cedar boards and folded metal from local coordinates.
vec3 caStone(vec2 q,float id,float px){
 vec2 p=q*vec2(1.65,3.45);
 p.x+=caSeed(floor(p.y)+id);
 float n=hsh(floor(p)+id);
 float r=N(14.*q);
 vec2 edge=abs(fract(p)-.5);
 float seam=max(edge.x,edge.y)+.06*(r-.5);
 vec3 rock=mix(vec3(.27,.275,.295),vec3(.642,.57,.467),n);
 return rock*(.72+.38*r)*(1.-.41*st(.42,.491,seam)*(1.-st(.025,.187,px)));
}
vec3 caBoard(vec2 q,float id,vec3 base,float px){
 float y=q.y*5.6;
 float f=fract(y);
 float p=caSeed(floor(y)+id);
 float g=N(q*vec2(1.79,66.)+p*3.);
 return base*(.76+.251*p+.226*g)*mix(.96,.607+.445*st(.0,.18,f),1.-st(.032,.16,px));
}
// Sub-window parallax. Sightlines reach a recessed room with a curtain,
// an emissive lamp or the dim reflection of the evening sky.
vec3 caWindow(vec2 xy,vec2 halfSize,vec2 slant,float key,float px,vec3 n,vec3 rd){
 vec2 q=xy/halfSize;
 vec2 back=q+.52*slant;
 float frost=.90+.1*st(-.84,.17,q.y);
 float curtain=st(.52,.97,abs(q.x+.093*slant.x)+.138*key);
 float blind=.57+.43*st(-.75,.83,sin(42.*q.x+4.*slant.x));
 float lamp=bell(length((back-vec2((key-.55)*1.45,.26))*vec2(1.76,1.4)));
 float source=.74+.45*key;
 float openRoom=1.-st(.92,1.49,max(abs(back.x),abs(back.y)));
 vec3 warm=mix(vec3(1.,.469,.132),vec3(1.18,.907,.568),key)*source;
 vec3 shine=warm*(.58+.37*openRoom+.17*q.y)+lamp*vec3(.72,.61,.35);
 shine*=mix(1.,.47+.34*blind,curtain);
 float bright=st(.33,.49,key);
 vec3 glint=mix(vec3(.054,.094,.136),vec3(.42,.595,.728),st(-.15,.42,reflect(rd,n).y));
 vec3 c=mix(glint,shine*frost,bright);
 c+=vec3(.962,.535,.257)*(.07+pow(max(0.,dot(reflect(rd,n),sunDir)),46.))*(.24+.61*key);
 float posts=halfSize.x>1.08?abs(abs(xy.x)-halfSize.x/3.):abs(xy.x);
 float bar=min(posts,abs(xy.y-.43*halfSize.y));
 float mull=1.-st(.015,.051+px*.33,bar);
 c*=1.-.79*mull*(1.-st(.064,.385,px));
 return c;
}
void chalet(vec3 ro,vec3 rd,vec2 sz,float wall,float key,float kind,inout float t,inout vec3 rgb){
 vec3 iv=1./(rd+mix(vec3(-1.e-8),vec3(1.e-8),greaterThanEqual(rd,vec3(0.))));
 float H=wall+7.8;
 vec3 slab=-(ro-vec3(0.,.5*H,0.))*iv,reach=vec3(sz.x,.5*H,sz.y)*abs(iv);
 vec3 a=slab-reach,b=slab+reach;
 float beginT=max(max(a.x,a.z),max(0.,a.y));
 if(beginT>=min(min(b.x,b.z),min(t,b.y)))return;
 float id=key*177.3+5.351;
 bool lodge=kind>.5;
 bool portico=lodge||caSeed(id+8.)>.66;
 bool detail=beginT*pixelAngle<.345;
 float dx=portico?.776:0.;
 vec3 o=ro-vec3(dx,0.,0.);
 vec2 pad=sz-vec2(dx,.0);
 float roofH=min(6.08,(lodge?.81:mix(.437,.876,caSeed(id+3.)))*pad.x);
 float peak=wall+roofH,slope=roofH/pad.x;
 float eave=portico?.782:.563;
 float levels=max(1.,floor(wall/3.+.29));
 float dy=wall/levels;
 vec4 hit=vec4(0.);
 caShell(o,rd,iv,pad,peak,slope,.244,eave,1.,t,hit);
 // Transverse west gable, and an optional second steep dormer.
 float shift=lodge?.336*sz.y:(caSeed(id+14.)-.5)*.71*sz.y;
 vec2 wing=vec2(min(lodge?2.76:2.11,.346*sz.y),.384*pad.x);
 vec3 wc=vec3(-.58*pad.x,wall-.07,shift);
 float wingY=wall+.646*roofH;
 float wingS=min(.725,(.625*roofH-.172)/wing.x);
 bool dormer=caSeed(id+7.)<.677||lodge;
 if(dormer){
  vec4 h=vec4(0.);
  caShell((o-wc).zyx,rd.zyx,iv.zyx,wing,wingY-wc.y,wingS,.174,.287,3.,t,h);
  if(h.w>0.)hit=h.zyxw;
  if(lodge){
   vec3 wc2=vec3(wc.x,wc.y,-.411*sz.y);
   h=vec4(0.);
   caShell((o-wc2).zyx,rd.zyx,iv.zyx,wing,wingY-wc.y,wingS,.174,.287,3.,t,h);
   if(h.w>0.)hit=h.zyxw;
  }
 }
 vec3 flue=vec3(.247*pad.x,peak-.926,(caSeed(id+13.)-.5)*1.28*sz.y);
 bool chimney=lodge||caSeed(id+6.)<.81;
 if(chimney){
  caBox(o-flue,iv,vec3(.434,2.04,.594),5.,t,hit);
  caBox(o-flue-vec3(0.,2.04,0.),iv,vec3(.559,.118,.688),6.,t,hit);
  if(detail){
   caBox(o-flue-vec3(0.,2.352,0.),iv,vec3(.227,.217,.317),7.,t,hit);
   caBox(o-flue-vec3(0.,2.612,0.),iv,vec3(.36,.065,.469),6.,t,hit);
  }
 }
 float front=-pad.x+eave;
 float outer=-sz.x+.186-dx;
 float extent=sz.y-eave-.485;

 if(portico){
   float center=.5*(front+outer);
   float radius=.5*(front-outer)+.126;
   // Stone plinth, exposed cantilevers and timber galleries.
   caBox(o-vec3(center,.184,0.),iv,vec3(radius,.184,extent+.195),8.,t,hit);
   for(int i=1;i<=2;i++){
    float h=float(i)*dy;
    if(float(i)>=levels)break;
    caBox(o-vec3(center,h-.102,0.),iv,vec3(radius,.143,extent+.143),9.,t,hit);
    caBox(o-vec3(outer,h+1.03,0.),iv,vec3(.096,.073,extent),10.,t,hit);
    for(int j=0;j<2;j++){
     float s=j==0?1.:-1.;
     caBox(o-vec3(center,h+1.03,s*extent),iv,vec3(radius,.073,.108),10.,t,hit);
     if(detail){
       float r=(s*extent-o.z)*iv.z;
       vec3 l=o+r*rd;
       if(r>0.&&r<t&&l.y>=h&&l.y<h+1.03&&abs(l.x-center)<radius){
          float baluster=center+floor((l.x-center)*4.+.5)*.25;
          caBox(o-vec3(baluster,h+.511,s*extent),iv,vec3(.036,.515,.038),10.,t,hit);
       }
     }
    }
    if(detail){
     float d=(outer-o.x)*iv.x;
     vec3 local=o+d*rd;
     if(d>0.&&d<t&&local.y>=h&&local.y<h+1.03&&abs(local.z)<extent){
       float stepZ=extent/ceil(extent*3.92);
       float loc=floor(local.z/stepZ+.5)*stepZ;
       caBox(o-vec3(outer,h+.482,loc),iv,vec3(.039,.51,.035),10.,t,hit);
     }
    }
   }
   for(int j=-2;j<=2;j++){
     float z=float(j)*extent*.5;
     float h=wall-.24;
     caBox(o-vec3(outer,.5*h,z),iv,vec3(.132,.5*h,.132),11.,t,hit);
     caBox(o-vec3(center,h-.03,z),iv,vec3(radius,.154,.154),10.,t,hit);
     if(detail){
      caBox(o-vec3(outer,.535,z),iv,vec3(.181,.533,.246),8.,t,hit);
      if(levels>1.)caBox(o-vec3(center,dy-.289,z),iv,vec3(radius,.127,.107),10.,t,hit);
      // Timber knee braces below each outer eave.
      if(lodge||beginT<84.){
       for(int m=0;m<2;m++){
         float k=m==0?-1.:1.;
         if(k*float(j)>1.5)continue;
         vec3 offset=o-vec3(outer,h-.498,z+k*.424);
         offset.y-=k*offset.z;
         float t0=t;
         caBox(offset,vec3(iv.x,1./(rd.y-k*rd.z+1.e-8),iv.z),vec3(.092,.118,.41),10.,t,hit);
         if(t<t0)hit.z-=k*hit.y;
       }
      }
     }
   }
   // Sloping porch roof anchored to the main house, with a full fascia.
   float k=.36;
   vec3 aRoof=o-vec3(center,wall+.256,0.);
   aRoof.y-=aRoof.x*k;
   float old=t;
   caBox(aRoof,vec3(iv.x,1./(rd.y-rd.x*k+1.e-8),iv.z),vec3(radius,.189,extent+.272),12.,t,hit);
   if(t<old)hit.x-=hit.y*k;
 }
 if(hit.w<.5)return;
 vec3 p=o+t*rd;
 vec3 n=normalize(hit.xyz);
 float px=max(.002,t*pixelAngle);
 float up=max(0.,n.y);
 float left=max(0.,dot(n,sunDir));
 vec3 ambient=vec3(.302,.394,.536)*(.48+.49*up+.052*n.z);
 vec3 sun=vec3(1.,.682,.374)*left*1.22;
 vec3 light=ambient+sun;
 float varnish=caSeed(id+1.31);
 vec3 wood=mix(vec3(.304,.159,.076),vec3(.6,.336,.172),varnish);
 vec3 plaster=mix(vec3(.603,.518,.426),vec3(.951,.874,.745),varnish);
 float roofKey=caSeed(id+2.56);
 vec3 pigment=mix(vec3(.193,.217,.256),vec3(.514,.581,.631),caSeed(id+11.));
 if(roofKey<.16)pigment=mix(vec3(.369,.079,.045),vec3(.611,.162,.079),varnish);
 else if(roofKey<.27)pigment=mix(vec3(.082,.153,.148),vec3(.231,.324,.308),varnish);
 if(lodge)pigment=vec3(.182,.248,.322);
 if(lodge&&p.z<0.)wc.z=-.411*sz.y;
 vec3 c;
 if(hit.w==2.||hit.w==4.||hit.w==12.){
   bool crossRoof=hit.w==4.;
   vec3 q=crossRoof?(p-wc).zyx:p;
   vec2 ext=crossRoof?wing:pad;
   float d=abs(q.x);
   float rim=min(ext.x-d,ext.y-abs(q.z));
   float k=q.z*1.83;
   float seam=abs(fract(k)-.5);
   float strip=caSeed(id+floor(k));
   float mottled=N(q.xz*5.1);
   float ridgeLine=1.-st(.047,.113+px,d);
   float detailSeam=1.-st(.033,.219,px);
   float v=.877+.119*strip+.106*mottled;
   v*=1.-.51*(1.-st(.019,.052+px,seam))*detailSeam;
   v+=.121*ridgeLine;
   float shadows=1.;
   if(hit.w==2.){
     vec2 qf=p.xz-flue.xz;
     vec2 l=sunDir.xz;
     float along=dot(-qf,l)/dot(l,l);
     vec2 closest=abs(qf+l*max(0.,along));
     float shadow=max(closest.x/.44,closest.y/.58);
     if(chimney)shadows*=mix(.14,1.,st(.86,1.42,shadow));
     if(dormer&&p.x>-.57*pad.x){
       float nearWing=abs(q.z-wc.z+sunDir.z*max(0.,q.x+.704*pad.x));
       shadows*=mix(.36,1.,st(.23,wing.x,nearWing+max(0.,q.y-wingY)*1.8));
     }
   }
   float glint=max(0.,dot(reflect(rd,n),sunDir));
   c=pigment*(ambient+sun*shadows)*v;
   c+=vec3(.071,.083,.099)*up;
   c+=vec3(1.,.76,.54)*(.068+.46*pow(glint,23.))*up*shadows*(.62+.42*strip);
   if(up<.01)c=wood*light*.84;
   else if(rim<.113)c+=vec3(.102,.084,.076);
   if(hit.w==12.)c*=.817;
   c*=1.-.098*(1.-st(.0,.69,rim))*up;
   if(hit.w==2.&&detail){
     vec2 vFlue=max(abs(p.xz-flue.xz)-vec2(.44,.60),0.);
     if(chimney)c*=.64+.36*st(.0,.71,length(vFlue));
     if(dormer&&p.x<-.41*pad.x){
       float dWing=max(.0,abs(p.z-wc.z)-wing.x);
       c*=.67+.33*st(.0,.72,length(vec2(dWing,max(.0,p.y-wingY+.344))));
     }
   }
 }else if(hit.w>4.5){
   vec2 j=vec2(abs(n.x)>.5?p.z:p.x,p.y);
   if(hit.w==5.||hit.w==8.)c=caStone(j,id,px);
   else if(hit.w==6.||hit.w==7.)c=vec3(.128,.132,.136);
   else c=caBoard(hit.w==11.?j.yx:j,id,wood,px);
   c*=light;
   if(hit.w==9.||hit.w==10.)c*=.821;
   if(hit.w>=8.){
     c*=.558+.442*st(.0,1.8,p.y);
     c+=vec3(.096,.041,.015)*max(0.,n.x);
   }
 }else{
   bool gable=hit.w==3.;
   vec3 q=gable?(p-wc).zyx:p;
   vec2 ext=gable?wing:pad;
   vec3 axis=gable?n.zyx:n;
   vec3 rayDir=gable?rd.zyx:rd;
   float yTop=(gable?wingY:peak)-(gable?wingS:slope)*abs(q.x);
   bool endWall=abs(axis.z)>.5;
   float halfW=endWall?ext.x:ext.y;
   float u=endWall?q.x:q.z;
   float row=floor(p.y/dy),attic=step(wall,p.y);
   float center=(row+.528)*dy;
   float cols=max(1.,floor((halfW-.4)*.647));
   if(gable||attic>.5)cols=1.;
   float bay=2.*(halfW-.41)/cols;
   float cell=floor(u/bay+cols*.5);
   float x=(fract(u/bay+cols*.5)-.5)*bay;
   float y=p.y-mix(center,wall+.322*(gable?.646:1.)*roofH,attic);
   bool timber=portico||caSeed(id+41.)<.511||p.y>=wall-.125;
   c=timber?caBoard(vec2(u,p.y),id,wood,px):plaster;
   if(p.y<1.04||(portico&&row<.5))c=caStone(vec2(u,p.y),id,px);
   if(halfW-abs(u)<.811||abs(fract(p.y/dy)-.5)>.458||abs(x)>.5*bay-.123)c=wood*.614;
   float soffit=st(.19,1.49,yTop-p.y);
   if(dormer&&n.x<-.9&&!gable){
     float gap=abs(p.z-wc.z)-wing.x;
     soffit*=.49+.51*st(-.1,.86,max(gap,.57*(wall-p.y)));
   }
   float shade=.224+.776*soffit;
   if(portico&&n.x<-.9){
      float zHits=p.z+max(0.,p.x-outer)*.607;
      float dz=abs(fract(zHits*2./extent+.5)-.5)*extent*.5;
      shade*=.772*mix(.251,1.,st(.09,.26,dz));
      shade*=.379+.621*st(.05,.36,1.-fract(p.y/dy));
   }
   c*=(.46+.54*soffit)*(ambient+sun*shade);
   float randomWindow=caSeed(id+cell*1.45+row*73.3+axis.x*55.+axis.z*7.+(gable?wc.z:0.));
   bool door=row<.5&&cell==floor(cols*.5)&&attic<.5&&(axis.x<-.93||axis.z<-.93);
   vec2 halfWin=vec2(min(.895,bay*.29),min(.937,.296*dy));
   if(portico)halfWin=vec2(min(1.49,bay*.377),dy*.353);
   if(attic>.5)halfWin=vec2(min(1.478,halfW*.433),.785);
   if(door){y+=.365;halfWin.y=dy*.405;}
   vec2 edge=halfWin-abs(vec2(x,y));
   float inside=min(edge.x,edge.y);
   if(!lodge)randomWindow*=.675+.291*caSeed(id+59.);
   if(door)randomWindow=.225;
   if(abs(x)<halfWin.x+.15&&y< -halfWin.y-.118&&y> -halfWin.y-.23)c*=.55;
   if(detail&&inside<-.132){
      float warmGlass=st(.33,.65,randomWindow);
      c+=vec3(.273,.123,.039)*warmGlass*exp(4.5*inside);
   }
   if(inside>-.133&&yTop-p.y>.286&&(randomWindow>.06||portico)){
     c=wood*light*.54;
     if(inside>.0){
       vec2 slant=vec2(endWall?rayDir.x:rayDir.z,rd.y)/max(.23,abs(dot(rd,n)));
       c=caWindow(vec2(x,y),halfWin,slant,randomWindow,px,n,rd);
       if(door){
         vec3 entry=caBoard(vec2(y,x),id,wood,px)*(.7*ambient+.73*sun*shade);
         if(y<-.05||abs(x)>halfWin.x*.64)c=entry;
         else c=mix(c,vec3(1.,.543,.219),.612);
         c+=vec3(.764,.578,.214)*bell(length(vec2(x-halfWin.x*.725,y+.073))/.078);
       }
       c*=.58+.42*st(.014,.132,inside);
       if(!lodge)c*=.824+.123*caSeed(id+6.92);
     }else if(y<0.&&edge.y<.0)c=plaster*light;
   }
   c*=.66+.34*st(0.,1.36,p.y);
 }
 rgb=clamp(c,0.,1.);
}

const float townY=2.3;
const float tileSize=24.;
const float PI=3.14159265;
const float worldSize=4480.;
float coast(float z){
 float d=z-55.;
 return -10.+.058*d-.000476*d*d-.00176*sq(max(z-257.,0.))-.00151*sq(max(-136.-z,0.))+1.46*sin(.037*d);
}
float shoreDist(vec2 p){return p.x-coast(p.y);}
float between(float x,float a,float b){return sat((x-a)/(b-a));}
float max3(vec3 a){return max(a.x,max(a.y,a.z));}
float min3(vec3 a){return min(a.x,min(a.y,a.z));}
vec2 slabRay(vec3 origin,vec3 iv,vec3 extent){
 vec3 d=-origin*iv,w=extent*abs(iv);
 return vec2(max3(d-w),min3(d+w));
}
vec2 encodeDepth(float n){
 float x=sat(n)*255.;
 return vec2(floor(x)/255.,fract(x));
}
float decodeDepth(vec2 p){return p.x+p.y/255.;}
float edgeCity(vec2 q){
 return min(min(q.x+259.,552.-q.x),min(q.y+327.,521.-q.y));
}
void intersectTown(vec3 ro,vec3 rd,inout float hit,inout vec3 rgb){
 vec3 iv=1./(rd+vec3(.00000018));
 vec2 slab=slabRay(ro-vec3(147.,townY+13.7,96.),iv,vec3(417.,13.731,444.));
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
   if(border>4.&&edgeCity(center)>0.){
     vec3 lot=seeds(cell+vec2(91.31,77.13));
     vec3 key=seeds(cell+vec2(39.6,55.41));
     vec2 block=mod(cell-vec2(2.,.0),4.);
     vec2 setback=vec2(block.x==0.?1.:(block.x==3.?-1.:.0),block.y==0.?1.:(block.y==3.?-1.:.0));
     bool hero=cell.x==0.&&cell.y==1.;
     bool park=abs(center.x-144.)<43.&&abs(center.y-144.)<43.;
     bool build=hero||(border>17.2&&lot.z>.115&&!park);
     vec3 p=ro-vec3(center.x,townY,center.y);
     if(build){
       vec2 extent=hero?vec2(7.6,9.6):vec2(5.1+2.72*key.z,5.83+2.1*lot.x);
       vec2 move=hero?vec2(.0):setback*2.72+(key.xy-.5)*1.18;
       float wall=hero?6.8:3.1+3.17*floor(3.18*key.y)+.71*lot.y;
       vec3 q=p-vec3(move.x,.0,move.y);
       if(hero||lot.y<.678)chalet(q,rd,extent,wall,hero?.42:key.x,hero?1.:0.,hit,rgb);
       else chalet(vec3(-q.z,q.y,q.x),vec3(-rd.z,rd.y,rd.x),extent,wall,key.x,.0,hit,rgb);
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
       arbol(p-vec3(pos.x,.0,pos.y),rd,high,radius,key.z,cone,hit,rgb);
       if(build&&!hero&&lot.x>.263){
         vec2 extra=vec2(-pos.x,.981*pos.y);
         if(setback.x!=.0)extra=vec2(pos.x,-pos.y);
         arbol(p-vec3(extra.x,.0,extra.y),rd,9.2+8.*lot.z,3.15,lot.z,step(.6,key.x),hit,rgb);
       }
       if(!build&&lot.x>.248)arbol(p+vec3(7.5,.0,7.5),rd,13.+9.*key.y,3.79,lot.z,1.,hit,rgb);
     }
   }
   if(min(edge.x,edge.y)>min(hit,farT))break;
   if(edge.x<edge.y){cell.x+=rayStep.x;edge.x+=tileStep.x;}
   else{cell.y+=rayStep.y;edge.y+=tileStep.y;}
 }
}
const float side=416.;
const vec2 shadowCenter=vec2(118.,119.);
vec2 shadowFoot(vec3 p){return p.xz-sunDir.xz*(p.y-townY)/sunDir.y;}
vec2 shadowUV(vec2 p){return vec2(.75,.25)+.5*(p-shadowCenter)/side;}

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
void moored(vec3 o,vec3 d,float time,inout float hit,inout vec3 c){
 if(o.y>14.2&&d.y>=0.)return;
 for(int i=0;i<6;i++){
    float k=float(i);
    vec3 r=seeds(vec2(151.,k+2.));
    vec2 z=vec2(-53.-68.*r.x,104.+29.*k);
    if(i==0)z=vec2(-44.,75.);
    if(i==1)z=vec2(-86.,104.);
    vec3 p=o-vec3(z.x,.039*sin(1.64*time+k*2.),z.y);
    float a=.91*(r.y-.44)+.045*sin(.372*time+k);
    mat2 turn=mat2(cos(a),sin(a),-sin(a),cos(a));
    float heel=.028*sin(1.224*time+4.92*k);
    mat2 tilt=mat2(cos(heel),sin(heel),-sin(heel),cos(heel));
    vec3 v=d;
    p.xz=turn*p.xz;v.xz=turn*v.xz;
    p.yz=tilt*p.yz;v.yz=tilt*v.yz;
    yate(p,v,r.z,hit,c,0.);
 }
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


// Waterfront furniture and a broken line of volcanic stones on the shore.
void paseo(vec3 o,vec3 d,inout float hit,inout vec3 c){
 vec3 iv=1./(d+vec3(.000001));
 vec2 bounds=slabRay(o-vec3(-12.,3.85,87.),iv,vec3(17.,3.93,171.));
 float a=max(.0,bounds.x),b=min(bounds.y,hit);
 if(b<=a)return;
 float from=o.z+d.z*a,to=o.z+d.z*b;
 float s=sign(d.z+.000001);
 float z=floor((from+8.)/16.)*16.;
 vec4 norm=vec4(.0);
 for(int i=0;i<24;i++){
    if((z-to)*s>8.)break;
    vec3 q=o-vec3(coast(z)+7.56,townY,z);
    vec2 span=slabRay(q-vec3(.0,2.40,2.),iv,vec3(.92,2.47,2.4));
    if(max(.0,span.x)<min(hit,span.y)){
       jetBox(q-vec3(.0,2.25,.0),iv,vec3(.073,2.25,.073),1.,hit,norm);
       jetBox(q-vec3(.0,.42,.0),iv,vec3(.142,.426,.142),1.,hit,norm);
       jetBox(q-vec3(.0,4.05,.0),iv,vec3(.207,.068,.203),1.,hit,norm);
       jetBox(q-vec3(.0,4.32,.0),iv,vec3(.185,.244,.185),2.,hit,norm);
       jetBox(q-vec3(.0,4.621,.0),iv,vec3(.301,.066,.301),1.,hit,norm);
       jetBox(q-vec3(.0,4.734,.0),iv,vec3(.132,.061,.132),1.,hit,norm);
       jetBox(q-vec3(.0,.43,3.),iv,vec3(.33,.057,1.31),3.,hit,norm);
       jetBox(q-vec3(.284,.782,3.),iv,vec3(.054,.141,1.31),3.,hit,norm);
       for(int j=0;j<2;j++){
          float f=2.06+1.88*float(j);
          jetBox(q-vec3(.0,.2,f),iv,vec3(.257,.201,.074),1.,hit,norm);
          jetBox(q-vec3(.284,.596,f),iv,vec3(.036,.324,.034),1.,hit,norm);
       }
    }
    z+=16.*s;
 }
 if(norm.w>.0){
    vec3 p=o+d*hit;
    float l=max(.0,dot(sunDir,norm.xyz));
    c=vec3(.082,.105,.121)*(.67+1.29*l);
    if(norm.w==2.)c=vec3(1.75,1.08,.461);
    if(norm.w==3.)c=vec3(.52,.278,.117)*(.44+.761*l)*(.74+.29*N(p.xy*31.+p.z));
 }
 if(o.y+d.y*min(hit,b)>2.91&&o.y+d.y*a>2.91)return;
 z=floor((from+2.)/4.)*4.;
 for(int i=0;i<86;i++){
    if((z-to)*s>2.27)break;
    vec3 q=o-vec3(coast(z),.0,z);
    vec2 span=slabRay(q-vec3(2.82,1.,.0),iv,vec3(4.6,2.,2.26));
    if(max(.0,span.x)<min(hit,span.y)){
       for(int j=0;j<5;j++){
          vec3 f=seeds(vec2(z,2.4+float(j)));
          float x=j<3?(f.x*2.12-.53):(3.73+2.24*f.x);
          vec3 r=q-vec3(x,x*.323,(f.y-.5)*2.93);
          vec3 size=(.148+.695*sq(f.z))*vec3(1.37,.47+.39*f.y,1.019);
          r.y+=.228*r.x;
          vec3 u=vec3(d.x,d.y+.228*d.x,d.z)/size;
          vec3 v=r/size;
          float A=dot(u,u),B=dot(v,u),C=dot(v,v)-1.;
          float det=B*B-A*C;
          if(det<=0.)continue;
          float dep=(-B-sqrt(det))/A;
          if(dep<=.0||dep>=hit)continue;
          hit=dep;
          vec3 pt=v+u*hit;
          vec3 n=normalize(pt/size);
          float grain=fb(pt.xy*3.73+pt.z*2.);
          vec3 stone=mix(vec3(.101,.123,.143),vec3(.626,.524,.409),sat(.52*f.y+.86*grain));
          c=stone*(.32+.22*n.y+.71*sat(dot(n,sunDir)))*(.53+.47*st(-.02,.33,d.y*hit+o.y));
       }
    }
    z+=4.*s;
 }
}

// Only the light, slope and height are cached. Every hit is traced from
// the current eye, including rays reflected off the water.
// Stars are placed in angular cells anchored to the sky, not to the camera.
vec3 starField(vec2 p,float frequency,float cut,float size){
 vec2 q=p*frequency;
 vec3 h=seeds(floor(q));
 if(h.x<cut)return vec3(.0);
 vec2 z=(fract(q)-.15-.7*h.yz)/frequency;
 float slope=length(z);
 float radius=max(size,.61*pixelAngle);
 float energy=min(1.,1.42*size/radius);
 float bloom=(bell(slope/radius)+.052*bell(slope/(3.67*radius)))*energy;
 float f=(h.x-cut)/(1.-cut);
 return mix(vec3(.56,.801,1.),vec3(1.,.747,.52),h.z)*bloom*f*f;
}
vec2 vortex(vec2 p,vec2 center,vec2 core,float twist) {
 vec2 v=(p-center)/core;
 float a=twist*exp(-dot(v,v));
 return center+core*(mat2(cos(a),sin(a),-sin(a),cos(a))*v);
}
vec3 gales(vec3 n,float lat){
 vec2 q=vec2(atan(n.x,-n.z)+.018*(t-30.),lat);
 q.x+=.056*sin(24.*lat+t*.071)+.048*cos(17.*lat-1.);
 q=vortex(q,vec2(-.44,.255),vec2(.27,.094),4.72);
 q=vortex(q,vec2(-.07,.337),vec2(.16,.054),-4.3);
 q=vortex(q,vec2(-.78,.034),vec2(.185,.063),4.3);
 q=vortex(q,vec2(.168,-.16),vec2(.27,.091),5.2);
 q=vortex(q,vec2(-.222,.582),vec2(.124,.046),3.1);
 vec2 jet=vec2(q.x*3.7,q.y*10.);
 float flank=fb(jet);
 float wind=fb(jet*2.96+4.4*flank+vec2(.079*t,1.1));
 float gas=fb(jet*vec2(2.45,7.7)+6.27*wind+2.*flank);
 float band=q.y+.042*(flank-.5)+.029*(wind-.5)+.014*(gas-.5);
 float layers=N(vec2(3.4,band*12.))+ .45*N(vec2(3.1,band*49.))+.18*N(vec2(7.,band*159.));
 float belts=.38*sin(23.*band)+.19*sin(51.*band)+.12*sin(101.*band);
 float mixGas=sat(layers*.88+.53*belts+.45*(gas-.5));
 vec3 c=mix(vec3(.38,.214,.181),vec3(.942,.648,.388),mixGas);
 c=mix(c,vec3(1.04,.95,.805),st(.644,1.,mixGas)*.85);
 c=mix(c,vec3(.36,.473,.55),st(.54,.89,abs(band))*(.54+.28*belts));
 return c*(.694+.385*gas+.182*wind+.11*flank);
}
float annulus(float r,float middle,float hw,float w) {
 return 1.-st(hw-w,hw+w,abs(r-middle));
}
float ringDust(float r,float w) {
 if(r<1.1||r>2.5)return 0.;
 float a=.16*annulus(r,1.331,.166,w+.048)+.42*annulus(r,1.453,.027,w)
        +.92*annulus(r,1.668,.164,w)+.49*annulus(r,2.023,.136,w)
        +.13*annulus(r,1.854,.009,w)+.59*annulus(r,2.21,.009,w)
        +.09*annulus(r,2.324,.072,w+.041);
 a*=1.-.84*annulus(r,1.718,.008,w);
 a*=1.-.69*annulus(r,2.09,.012,w);
 a*=1.-.88*annulus(r,1.929,.005,w);
 float grains=.31*N(vec2(3.,r*48.))+.47*N(vec2(r*173.,2.14))+.3*N(vec2(r*68.,3.75));
 return sat(a*(.42+grains));
}
// Both the lit limb and the translucent rings are ray intersections. Cast
// the sun through the ring plane, then test the planet's shadow on the ice.
vec3 crown(vec3 sky,vec3 rd,float alt,float az,float radius){
 vec3 e=vec3(sin(az)*cos(alt),sin(alt),cos(az)*cos(alt));
 vec3 s=vec3(cos(az),0.,-sin(az));
 vec3 y=cross(e,s);
 vec3 ray=vec3(dot(rd,s),dot(rd,y),dot(rd,e));
 if(ray.z<.76)return sky;
 vec3 center=vec3(0.,0.,1./sin(radius));
 vec3 pole=normalize(vec3(-.323,.92,-.324));
 vec3 light=normalize(vec3(-.94,.28,.224));
 float distanceToAxis=length(ray.xy)*center.z;
 float px=max(.001,pixelAngle*center.z);
 float disc=1.-st(1.-.62*px,1.+.62*px,distanceToAxis);
 float along=ray.z*center.z;
 float hit=along-sqrt(max(.0,1.-sq(distanceToAxis)));
 float rim=sat(dot(normalize(vec3(ray.xy,.001)),light));
 vec3 halo=vec3(1.,.48,.211)*(.09*bell((distanceToAxis-1.)/.184)
       +.44*bell((distanceToAxis-1.)/.019)+.23*bell((distanceToAxis-1.)/.046))*rim;
 if(disc>.0){
   vec3 n=normalize(ray*hit-center);
   float lat=dot(n,pole);
   vec3 rotX=normalize(cross(pole,vec3(.0,.0,1.)));
   vec3 planet=gales(vec3(dot(n,rotX),lat,dot(n,cross(rotX,pole))),lat);
   float shade=dot(n,light);
   float toRing=-lat/dot(pole,light);
   float shadow=toRing>.0?ringDust(length(n+light*toRing),.024):0.;
   float exposure=pow(sat(shade+.057),.517)*(1.-.81*shadow);
   float edge=1.-sat(dot(-ray,n));
   vec3 air=mix(vec3(.095,.23,.427),vec3(1.,.606,.29),st(-.24,.5,shade));
   vec3 globe=planet*(vec3(.113,.161,.215)*(.87-.22*lat)+vec3(1.12,1.061,.983)*exposure);
   globe+=air*(.13+.86*sq(edge))*edge;
   globe+=vec3(.061,.092,.166)*sq(sat(1.-shade))*(.3+.44*edge);
   sky=mix(sky,globe,disc);
 }
 float denom=dot(ray,pole);
 if(denom<-.01) {
   float travel=dot(center,pole)/denom;
   vec3 particle=ray*travel-center;
   float rad=length(particle);
   if(rad<2.5 && rad>1.1){
     float w=clamp(.6*pixelAngle*travel/abs(denom),.002,.048);
     float tex=ringDust(rad,w);
     float density=1.-exp(-tex*.813/abs(denom));
     if(travel>hit)density*=1.-disc;
     float occ=dot(particle,light);
     float eclipse=occ<.0?st(.93,1.087,length(particle-occ*light)):1.;
     vec3 ice=mix(vec3(.126,.144,.174),vec3(.847,.715,.544),eclipse);
     ice*=.554+.415*tex+.211*N(vec2(492.*rad,63.));
     sky=mix(sky,ice,density);
   }
 }
 return sky+halo;
}
vec3 nightSky(vec3 rd,vec3 clouds){
 vec2 p=vec2(atan(rd.x,rd.z),asin(clamp(rd.y,-.9999,.9999)));
 float drift=st(15.,42.,t);
 float alt=.266+.124*drift;
 float az=-1.635+.046*drift;
 float distanceToRidge=abs(p.x+1.68);
 float dusk=exp(-1.55*distanceToRidge);
 vec3 sky=mix(vec3(.027,.076,.159),vec3(.004,.008,.033),st(.04,.75,rd.y));
 vec2 lat=vec2(rd.x-.71*rd.y+.27*rd.z,rd.z+.62*rd.y);
 float fold=fb(lat*10.);
 float nebula=fb(34.*lat+2.91*fold);
 float path=rd.y-.565*rd.z-.77+.23*(fold-.5)+.053*nebula;
 float gas=exp(-3.85*abs(path))*(.12+1.61*nebula*nebula)*(.4+.82*fold);
 float soot=bell((path-.031+.086*nebula)/.096);
 sky+=mix(vec3(.117,.11,.184),vec3(.113,.214,.277),fold)*gas*(1.-.85*soot);
 sky+=starField(p,177.,.67,.00072)*(.227+.76*gas);
 sky+=starField(p,83.,.808,.00113)*.612+starField(p,24.,.932,.00183)*1.1;
 // A small rocky satellite catches the same last light.
 vec3 moon=normalize(vec3(-.781,.451,.554));
 float d=length(rd-moon)/.027;
 if(d<1.08){
   vec3 n=normalize(rd-moon-moon*(.027*sqrt(max(.0,1.-d*d))));
   float lit=sat(dot(n,normalize(vec3(-.29,.39,-.87))));
   vec3 rock=mix(vec3(.094,.119,.182),vec3(.968,.83,.637),sqrt(lit))*(.59+.71*fb(n.xy*8.3));
   sky=mix(sky,rock,1.-st(.98,1.045,d));
 }
 sky=crown(sky,rd,alt,az,.233);
 // Reuse the cloud field from the opening sunset as wisps in the low air.
 float haze=exp(-max(.0,rd.y-.07)*5.91);
 float cloud=st(.21,.89,clouds.r)*(.28+.72*(1.-st(.18,.45,rd.y)));
 vec3 base=mix(vec3(.091,.236,.347),vec3(1.021,.439,.198),dusk);
 sky=mix(sky,base,haze*.619);
 sky=mix(sky,clouds*vec3(.454,.383,.438),cloud*.481);
 sky+=vec3(.619,.213,.078)*haze*dusk;
 return sky;
}
vec3 cloudscape(vec3 rd){
 vec2 p=vec2(.5+atan(rd.x,rd.z)/TAU,.5+max(.003,asin(clamp(rd.y,-.999,.999)))/PI);
 vec3 c=textureLod(iChannel0,p,0.).rgb;
 vec3 fog=c;
 float m=length(rd-sunDir);
 c+=vec3(.39,.267,.114)*exp(-m*22.);
 c+=vec3(.17,.226,.125)*exp(-m*62.);
 c+=vec3(2.38,1.752,1.412)*(1.-st(.012,.013+pixelAngle,m));
 if(night>0.)c=mix(c,nightSky(rd,fog),night);
 return c;
}
vec3 nightRidge(vec3 c,vec3 p,vec3 rd,float depth) {
 if(night<=.0)return c;
 float l=dot(c,vec3(.28,.52,.2));
 float dust=exp(-max(p.y,0.)/110.);
 float mist=st(230.,1720.,depth);
 vec3 facing=normalize(vec3(-1.,.225,-.025));
 float sun=pow(sat(dot(rd,facing)),11.);
 vec3 color=vec3(.108,.225,.366)*l+vec3(.002,.012,.023);
 color+=vec3(.348,.129,.071)*sun*l;
 float drift=fb(p.xz*.0073+.007*t);
 color+=dust*mist*vec3(.047,.088,.139)*(1.+.72*drift);
 float rolling=bell((p.y-8.-32.*drift)/23.)*st(220.,1060.,depth);
 color+=vec3(.105,.159,.231)*rolling*(.64+.36*drift);
 color+=mist*vec3(.061,.065,.116)*st(.0,1750.,depth);
 float light=exp(-length(rd-facing)*5.1);
 color+=vec3(.284,.124,.06)*light*st(90.,920.,depth)*(.33+st(.0,.18,rd.y));
 return mix(c,color,night);
}
vec3 darken(vec3 c,vec3 p,vec3 rd,float depth) {
 // Cabin light is independent of the sun.
 vec3 evening=c*vec3(.161,.299,.476);
 float lantern=st(.293,.647,c.r)*st(.14,.27,c.r-c.b);
 evening=mix(evening,c*vec3(1.49,1.08,.714),lantern*(1.-st(1.61,2.3,p.y)));
 if(depth<205. && p.y>1.74) {
   float cloth=st(.373,.88,c.r);
   vec3 silk=vec3(.432,.691,.906)*c.r+vec3(.354,.141,.014)*st(3.,10.,p.y);
   silk+=vec3(.461,.239,.067)*bell((p.y-2.1)/2.12);
   evening=mix(evening,silk,cloth);
 }
 float wave=st(-2.,2.,15.6*max(.0,crash)+2.1*sqrt(max(.0,crash))-length(p.xz-fall.xz));
 return mix(c,evening,max(night,wave))+vec3(.17,.39,.48)*c*flash;
}

vec2 terrainUV(vec2 p){
 vec2 q=p/(1.+abs(p)/2800.);
 return clamp(q*(.5/worldSize)+.25,.0009,.4989);
}
vec4 fetchLand(vec2 p){return textureLod(iChannel0,terrainUV(p),.0);}
float altitude(vec2 p){return decodeDepth(fetchLand(p).rg)*2400.;}
float horizonHit(vec3 ro,vec3 rd,float endT){
 if(rd.y>.54&&ro.y>0.&&length(ro.xz)<300.)return endT;
 float d=max(1.,348.-length(ro.xz));
 float prev=d;
 for(int i=0;i<250;i++){
   if(d>=endT||d>10650.)break;
   vec3 p=ro+rd*d;
   if(p.y>1640.&&rd.y>.0)break;
   float gap=p.y-altitude(p.xz);
   if(gap<=0.){
     for(int k=0;k<7;k++){
       float mid=(prev+d)*.5;
       vec3 m=ro+rd*mid;
       if(m.y<altitude(m.xz))d=mid;
       else prev=mid;
     }
     return d;
   }
   prev=d;
   float stepSize=2.61+.0055*d+.0000032*d*d;
   // The inner basin is flat. Increase the stride over open water,
   // reducing it again as the ray approaches wooded slopes.
   if(p.y==gap)stepSize=max(stepSize,27.);
   d+=max(stepSize,min(363.,gap*.527));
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
 if(dist<3970.)top=mix(top,canopy(uv*vec2(.162,.158)+.31*vec2(leaf,tuft),needle),close);
 float cool=st(.231,.76,groves+.35*(tuft-.5));
 vec3 needles=mix(vec3(.041,.086,.099),vec3(.148,.204,.111),cool);
 vec3 broad=mix(vec3(.148,.176,.094),vec3(.357,.304,.121),cool);
 float species=st(.331,.654,fb(uv*.00461+74.21)+.36*(tuft-.47)+.23*(top.z-.5));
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
 // A blue fill in the shade, warmer forward scattering down the lake.
 float facing=sat(dot(rd,sunDir));
 float glare=pow(facing,8.);
 float low=exp(-p.y/250.);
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
 color*=vec3(.758,.771,.819);
 color+=vec3(.227,.097,.033)*pow(facing,23.)*st(236.,3170.,dist);
 return color;
}
vec3 aerial(vec3 rgb,vec3 ro,vec3 ray,float dist){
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
float contact(vec2 uv,float y,float bias){
 vec2 c=textureLod(iChannel0,uv,.0).rg;
 return st(bias,.238+bias,decodeDepth(c)*32.-y);
}
float sunlight(vec3 p){
 if(p.y<townY-.012)return 1.;
 vec2 uv=shadowUV(shadowFoot(p));
 float b=min(min(uv.x-.5,1.-uv.x),min(.5-uv.y,uv.y));
 if(b<=.002)return 1.;
 float y=p.y-townY;
 float tex=1./float(textureSize(iChannel0,0).x);
 float sum=contact(uv,y,.102)*2.;
 sum+=contact(uv+tex*vec2(.66,.18),y,.165);
 sum+=contact(uv-tex*vec2(.66,.18),y,.165);
 sum+=contact(uv+tex*vec2(-.18,.66),y,.165);
 sum+=contact(uv-tex*vec2(-.18,.66),y,.165);
 return 1.-sum*st(.001,.028,b)/6.;
}
vec3 shadeScene(vec3 c,vec3 p){
 float light=sunlight(p);
 float selfLight=st(.57,.917,c.r)*st(.189,.53,c.r-c.b);
 return c*mix(vec3(.402,.519,.68),vec3(1.),max(light,selfLight));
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
vec3 scene(vec3 ro,vec3 rd,float time,inout float d){
 vec3 c=vec3(.0);
 sailboat(ro,rd,time,d,c);
 vec3 flock;
 float closest=d;
 bandada(vec3(ro.xy,-ro.z),vec3(rd.xy,-rd.z),time,vec3(-324.,22.+1.9*sin(time*.43),-9.+time*8.51),closest,flock);
 if(closest<d){d=closest;c=flock;}
 if(ro.x> -141.||rd.x>.0){
 float ocean=d;
 beachHit(ro,rd,d,c);
 intersectTown(ro,rd,d,c);
 if(d<ocean){
    vec3 q=ro+rd*d;
    c=shadeScene(c,q);
    float light=st(.737,1.11,c.r)*st(.28,.5,c.r-c.b);
    vec3 dusk=c*vec3(.501,.511,.641);
    c=mix(dusk,c*vec3(1.12,.952,.81),light);
    c+=vec3(.052,.059,.077)*st(285.,690.,d);
 }
 paseo(ro,rd,d,c);
 marina(ro,rd,d,c);
 moored(ro,rd,time,d,c);
 }
 if(d>205.){
   float farHit=horizonHit(ro,rd,d);
   if(farHit<d){
     d=farHit;
     return nightRidge(distant(ro+d*rd,rd,d),ro+d*rd,rd,d);
   }
 }
 if(d>=11498.)return cloudscape(rd);
 return darken(aerial(c,ro,rd,d),ro+d*rd,rd,d);
}

vec2 waves(vec2 x,float footprint){
 float wavelength=1.54, amp=.475, angle=1.212;
 vec2 grad=vec2(0.);
 for(int i=0;i<10;i++){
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
 float small=1.-st(.03,.7,footprint);
 vec2 na=vec2(N(hit*3.62+.49*t),N(hit*6.07-.78*t))-.5;
 vec2 b=hit*vec2(.84,1.57);
 vec2 chaos=vec2(N(b+.431*t),N(b*2.2-.243*t))-.5;
 float s=.49+.673*wind.x;
 float distant=st(.26,6.,footprint);
 vec2 farChop=vec2(N(hit*vec2(.096,.31)+.17*t),N(hit*vec2(.046,.18)+.348*t))-.5;
 return s*(.081*g+.026*na*small+.034*chaos*(1.-distant)+.027*farChop*distant)*(1.-.77*st(12.,113.,footprint));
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

// Water ejected at speed v rises to y=v*t-g*t*t/2. Within each
// curtain its radial speed varies linearly with v. Intersecting
// the resulting cones lets us address the same water as it falls.
vec3 spray(vec3 source,vec3 ro,vec3 rd,float hit,vec3 center,float age){
 if(age<=0. || age>=3.6)return source;
 vec3 o=ro-center;
 float along=-dot(o,rd);
 if(hit<=.0)return source;
 vec3 nearPt=o+rd*along;
 float ext=min(31.,3.6+18.*age);
 vec3 closestJet=o+rd*clamp(along,.0,hit);
 if(dot(closestJet,closestJet)>ext*ext)return source;
 float px=max(.014,along*pixelAngle);
 vec3 rgb=source;
 float mist=1.-st(1.23,3.41,age);
 vec3 aqua=vec3(.36,.88,1.);
 float glow=exp(-age*1.48);
 float haze=bell(length(nearPt*vec3(1.,1.45,1.))/(1.4+6.*min(age,1.6)));
 rgb+=aqua*(.22*mist+.35*glow)*haze*st(along-5.,along+1.,hit)*st(-6.,3.,along);
 // Advected water vapour hangs over the expanding crater, fed at
 // the base by spray returning from the upper jets.
 float reachMist=1.9+7.7*age;
 float front=max(.0,along-reachMist*1.26);
 float da=(min(hit,along+reachMist*1.26)-front)/16.;
 if(da>.0){
   float depth=.0,lum=.0;
   float scaleH=.7+3.25*min(age,1.32);
   float mistR=1.55+6.4*age;
   float lobe=2.1+4.3*min(1.24,age);
   for(int i=0;i<16;i++){
     vec3 p=o+rd*(front+(float(i)+.5)*da);
     if(p.y<.0||p.y>3.2*scaleH)continue;
     float r=length(p.xz);
     if(r>1.65*mistR)continue;
     float u=p.y/scaleH;
     float column=bell(r/lobe)*exp(-1.31*u);
     float toe=bell((r-.71*mistR)/(1.05+.29*mistR))*exp(-3.27*u);
     vec2 q=vec2(p.x+.31*p.z,p.y+.16*p.z)/(.36+.31*age);
     q.y-=1.13*age; q.x+=.49*p.y*sin(3.4+p.z);
     float turb=N(q)*.56+.3*N(rot*q*2.3)+.14*N(q*6.9);
     float wet=st(.17,.81,turb);
     float dm=(column*.58+toe*1.23)*wet*da*exp(-age*.41)*(1.-st(1.65,3.2,u));
     depth+=dm;
     lum+=dm*(.35+.8*wet+.28*u)*exp(-depth);
   }
   rgb=mix(rgb,vec3(.21,.43,.52),.44*mist*(1.-exp(-depth)));
   rgb+=vec3(.60,.92,1.)*mist*(.35+.46*glow)*lum;
   rgb+=aqua*.17*exp(-age*1.88)*(1.-exp(-depth));
 }
 // Back to front, then outwards again for the near side.
 for(int i=0;i<12;i++){
   float k=abs(float(i)-5.5)-.5;
   float a=age-mix(.39,.0,st(.0,2.,k));
   if(a<=.0)continue;
   float fall=4.905*a*a;
   float reach=15.03-.204*k*k;
   float slope=.044+.028*k+.022*k*k;
   float spread=.27+k*k*.135;
   float start=.19+.22*k;
   float rad=start+spread*a+slope*fall;
   vec2 wind=vec2(-.58+.17*k,.23-.18*k);
   vec3 eye=o;
   eye.xz-=a*wind;
   float b=rad+slope*eye.y;
   float A=dot(rd.xz,rd.xz)-sq(slope*rd.y);
   float B=dot(eye.xz,rd.xz)-b*slope*rd.y;
   float C=dot(eye.xz,eye.xz)-b*b;
   float D=B*B-A*C;
   if(D<.0 || A<.00001)continue;
   float s=(-B+(i<6?1.:-1.)*sqrt(D))/A;
   if(s<=.0||s>=hit)continue;
   vec3 p=eye+s*rd;
   if(p.y<.0)continue;
   float v=(p.y+fall)/a;
   if(v>reach*1.23)continue;
   vec2 axis=normalize(p.xz);
   vec2 ring=axis*vec2(4.+k*1.9)+vec2(k*26.65,9.6);
   float u=v/reach;
   float bend=N(ring*1.21+v*.12);
   float rim=.22+.43*N(ring*.62)+.22*bend+.071*N(ring*3.7);
   rim+=.244*N(axis*1.7+vec2(k,4.));
   vec2 seed=ring+vec2(.96*bend,.53*u)+.18*N(ring*.71+vec2(.81*v,.0));
   float vein=N(seed*3.4+v*.033);
   float rough=N(5.3*seed+v*.67);
   float top=rim+.17*(vein-.5)+.11*(rough-.5);
   if(u>top+.23)continue;
   vec2 grain=vec2(dot(axis,vec2(.392,.919))*27.,v*2.)+ring*4.;
   float grit=N(grain*2.39);
   float stria=N(seed*8.16+vec2(v*.16,u*2.5));
   float wall=st(.25,.73,vein*.65+stria*.35+.19*rough);
   wall*=.34+.66*st(.21,.7,bend*.52+N(ring*.86+vec2(5.,.81))*.48);
   float tattered=u+.113*(.5-grit)-top;
   float opacity=(1.-st(-.21,.008,tattered))*wall;
   opacity*=1.-st(.32,2.57,a)*.94;
   opacity*=.34+.66*st(.0,.52,p.y);
   opacity*=.56+.44*st(.1,.52,rough);
   float glints=st(.54,.86,grit)*(1.-st(-.089,.20,tattered));
   float lit=.025+.5*stria+.41*grit+.15*vein;
   float back=dot(axis,rd.xz);
   vec3 foam=mix(vec3(.107,.305,.385),vec3(.872,.964,1.),sat(lit*.77+.12*back));
   foam+=aqua*glow*(.28+.37*grit);
   // A Lagrangian lattice on each sheet resolves detached beads.
   float theta=atan(axis.x,axis.y)/TAU+.5;
   vec2 uv=vec2(theta*(132.+k*32.),v*2.21);
   vec3 jitter=seeds(floor(uv)+vec2(k*59.,k*17.));
   vec2 cell=fract(uv)-.21-.58*jitter.xy;
   vec2 volume=vec2(TAU*(rad+slope*p.y)/(132.+k*32.),a/2.21);
   float d=length(cell*volume);
   float bead=(.016+.045*jitter.z)*min(1.,a*3.);
   float point=(1.-st(bead*.3,bead+px*.63,d))*min(1.,1.37*bead/px);
   point*=st(.77,.91,jitter.z)*(1.-st(.07,.23,u-top))*st(-.33,.21,u-top+.34)*(1.-st(1.04,1.23,u));
   rgb=mix(rgb,foam,opacity*.84);
   rgb+=vec3(.57,.91,1.)*point*(.61+.68*glow)*(1.-st(2.01,3.11,a));
   rgb+=aqua*(.12+.18*glow)*glints*wall*(1.-st(1.04,1.23,u))*(1.-st(1.87,2.94,a));
 }
 return mix(source,rgb,st(.0,.105,age)*(1.-st(2.78,3.57,age)));
}

// A small object skimming in from the right. Sample the point on the
// trajectory nearest the ray. Older fragments decelerate and spread out.
vec3 eventLight(vec3 c,vec3 o,vec3 rd,float hit) {
 if(crash< -4.5||crash>3.61)return c;
 vec3 v=vec3(-8.71,19.7,25.3);
 vec3 base=fall-o;
 vec3 ortho=v-rd*dot(v,rd);
 float along=-dot(base,ortho)/max(.002,dot(ortho,ortho));
 float head=max(.0,-crash);
 float closest=clamp(along,head,5.);
 vec3 onPath=base+closest*v;
 float travel=dot(rd,onPath);
 float delay=closest+crash;
 float visibility=st(-4.5,-3.0,crash)*st(0.,1.,travel)*(1.-st(hit,hit+1.8,travel));
 if(delay<2.85 && visibility>.0) {
   vec3 offset=rd*travel-onPath;
   float r=length(offset);
   float diameter=.107+.31*delay;
   float swirl=fb(vec2(closest*21.+r,.317*r+.67*t));
   float filaments=bell((r+.22*delay*swirl)/diameter)*(.54+.97*swirl);
   float streak=filaments*1.16+.363*bell(r/(4.*diameter))+.156*bell(r/(16.*diameter));
   vec3 fire=mix(vec3(.685,1.,1.),vec3(1.,.519,.157),st(.0,.28,delay));
   c+=fire*streak*visibility*exp(-delay*1.73)*(1.-st(1.12,2.85,delay));
   if(delay<1.66 && r<5.){
     for(int k=0;k<8;k++){
       vec3 h=seeds(vec2(float(k),38.));
       float trail=(h.z-.5)*1.51;
       float lag=delay-.144*float(k);
       vec3 dust=vec3(h.x-.5,h.y-.5,trail)*delay*2.81;
       float dist=length(offset-dust+rd*dot(rd,dust));
       c+=vec3(1.,.674,.298)*bell(dist/.104)*bell(lag/.161)*visibility*exp(-1.5*delay);
     }
   }
 }
 vec3 meteor=base+head*v;
 float d=dot(meteor,rd);
 float gap=length(meteor-d*rd);
 float bright=st(-4.5,-3.4,crash)*(1.-st(.0,.34,crash))*st(d-.71,d+.35,hit)*st(.0,1.,d);
 c+=vec3(.75,1.,1.)*bright*(2.8*bell(gap/.396)+.81*bell(gap/1.06)+.5*exp(-gap*.366)+.125*exp(-gap*.098));
 float splash=length(base-rd*dot(rd,base));
 c+=vec3(.37,.81,1.)*flash*(.14+1.42*bell(splash/10.6)+.499*bell(splash/21.));
 if(crash>0.)c=spray(c,o,rd,hit,fall,crash);
 return c;
}
vec3 surface(vec3 o,vec3 rd,float depth){
 vec3 point=o+depth*rd;
 point.y=.009;
 float dist=length(point.xz-fall.xz);
 float age=max(.0,crash);
 float run=age*15.6+2.1*sqrt(age+.001);
 float x=run-dist;
 float ripple=st(.0,.42,age)*(1.-st(7.,10.,age));
 float energy=st(-.04,.93,crash)*st(-2.,8.,x);
 // The lake sees the new sky first. The reflected ray samples the
 // transport at the front that has already crossed this patch of water.
 float newWater=max(energy,midnight);
 vec2 g=waterNormal(point.xz,depth,-rd.y)*(1.-(.671-.117*st(25.,31.,t))*newWater);
 vec2 axis=(point.xz-fall.xz)/max(.001,dist);
 float foamy=0.,crest=0.;
 if(ripple>.0 && x> -7. && x<52.) {
   vec2 q=point.xz;
   foamy=fb(.78*q-t*.472);
   float scallop=N(.22*q+.17*t)-.5;
   float cycle=x/(1.59+.156*age)+.591*(foamy-.5)+.31*scallop;
   float front=bell(cycle/.81);
   float shell=bell((cycle-2.8)/4.1)*st(-.26,.51,cycle);
   float slope=(.79*front+.73*shell)*cos(cycle*4.61);
   g+=axis*(.176*slope*ripple);
   crest=ripple*(front*(.31+1.26*foamy+.34*scallop)+shell*(.11+.319*slope+.36*foamy))*exp(-.117*age);
 }
 float foam, wash;
 g+=wake(point.xz,depth,foam,wash);
 vec3 drops=vec3(.0);
 if(uDropCount>0) {
   drops=disturb(point.xz,pixelAngle*depth,g);
   g+=drops.xy;
 }
 vec3 n=normalize(vec3(g.x,1.,g.y));
 vec3 reflected=reflect(rd,n);
 reflected.y=max(.001,reflected.y);
 reflected=normalize(reflected);
 float hit=11500.;
 night=newWater;
 vec3 reflection=scene(point,reflected,t,hit);
 night=midnight;
 if(crash> -4.5 && crash<3.61)reflection=eventLight(reflection,point,reflected,hit);
 float fres=fresnelSchlick(abs(dot(rd,n)),vec3(.027)).r;
 float delta=length(reflected-sunDir);
 float shallow=exp(-abs(shoreDist(point.xz))*.069);
 vec3 body=mix(vec3(.008,.124,.169),vec3(.076,.391,.327),shallow);
 body+=vec3(.029,.066,.074)*fb(.193*point.xz);
 body=mix(body,vec3(.224,.38,.377),wash);
 vec3 c=mix(body,reflection*vec3(.926,.972,1.),.22+.74*fres);
 float gleam=exp(-1.68*sq(delta*11.));
 float spark=exp(-1047.*delta*delta);
 c+=vec3(.862,.542,.228)*(1.96*spark+.165*exp(-9.*delta)+.195*gleam);
 c=mix(c,vec3(.862,.853,.772),sat(foam*.782));
 c+=vec3(.172,.24,.241)*(g.x+.54*g.y);
 c+=mix(vec3(.602,.826,1.),vec3(1.,.824,.547),pow(sat(dot(rd,sunDir)),10.))*drops.z;
 c=aerial(c,o,rd,depth*.72);
 if(newWater>.0){
   vec2 p=yawSail()*(point.xz-crossing(t));
   vec3 deep=vec3(.003,.038,.064)+.169*body;
   vec3 pool=mix(deep,reflection*vec3(.94,.992,1.),.669+.297*fres);
   pool+=vec3(.078,.156,.239)*(g.x+.54*g.y);
   float glow=0.;
   if(p.x> -8. && p.x<144. && abs(p.y)<9.+.44*p.x){
     float spread=1.57+.284*max(.0,p.x);
     float aft=st(-6.,.03,p.x)*exp(-max(.0,p.x)*.017);
     float salt=fb(point.xz*vec2(.447,.643)+.26*t);
     float bits=N(point.xz*2.19-.337*t);
     float line=bell((abs(p.y)-spread+.89*salt)/(.48+spread*.13));
     float channel=bell(p.y/(1.22*spread));
     float tracer=(.62*line+.32*channel)*aft;
     glow=(tracer+.79*wash+.41*foam)*(.071+.84*salt+1.17*st(.61,.94,bits));
     glow+=.41*bell(length(p*vec2(.19,.51)));
   }
   glow+=.45*exp(-age*.411)*bell(dist/19.);
   pool+=vec3(.009,.825,1.02)*glow+vec3(.562,.354,.273)*foam;
   pool+=vec3(.172,.91,1.)*(1.9*drops.z+max(.0,length(drops.xy)*.61));
   c=mix(c,pool,newWater);
 }
 c+=vec3(.172,.91,1.)*crest+vec3(.71,.33,.33)*st(.49,1.09,crest);
 return c;
}

// One take. Track the boat, follow the expanding front, then look up.
void mainImage(out vec4 fragColor,in vec2 fc){
 float slot=fc.x;
 if(uProbe.z>.5)fc=uProbe.xy;
 t=mod(iTime,42.);
 crash=t-12.7;
 flash=bell((crash-.042)/.138)+.31*bell((crash-.18)/.44);
 midnight=st(13.3,21.8,t);
 night=midnight;
 vec2 view=fc/iResolution.xy;
 vec2 screen=(fc-iResolution.xy*.5)/iResolution.y;
 float aspect=iResolution.x/iResolution.y;
 float wide=st(.57,2.36,aspect), phone=1.-st(.54,1.25,aspect);
 float lift=st(11.25,19.25,t);
 float rise=st(18.6,30.9,t);
 float cradle=st(23.6,42.,t);
 float orbit=-1.811+.704*st(-2.,14.,t)+.186*st(12.,16.,t)-.528*st(15.6,26.,t)-.172*st(23.5,42.,t);
 float span=36.+22.*(1.-st(-4.1,8.32,t))+19.*st(7.,14.7,t)
           +27.*lift-28.*rise+46.*cradle;
 float y=1.51+.66*st(0.,6.,t)+2.61*st(7.7,13.6,t)+32.*lift-32.6*rise+.08*sin(t*.87);
 vec2 center=crossing(t);
 vec2 loc=center-span*vec2(sin(orbit),cos(orbit));
 vec3 eye=vec3(loc.x,y,loc.y);
 float bias=(.178-.243*st(.0,9.6,t))*(.31+.69*wide)
          +.175*st(8.0,12.7,t)-.024*lift-.052*rise-.216*cradle;
 float yaw=orbit+bias;
 yaw-=.165*bell((t-20.5)/3.96);
 yaw+=.138*phone*cradle;
 float pitch=atan(mix(5.27,6.39,st(0.,7.,t))-y,span)+.062*st(8.3,11.2,t)
            -.053*st(11.2,14.8,t)+.068*lift+.116*rise+.025*cradle;
 pitch-=.139*bell((t-20.4)/3.91);
 pitch-=.094*phone*rise;
 float roll=.009*sin(.49*t+.33)-.024*bell((t-17.)/3.9)+.0018*flash*sin(crash*83.);
 float lens=1.957-.279*st(.3,9.6,t)-.356*st(8.,14.,t)-.282*lift-.06*rise+.017*cradle;
 lens*=mix(.397+.603*wide,1.-.495*phone-.137*(1.-wide),st(8.,14.,t));
 lens=max(min(.365*aspect,1.013),lens);
 vec3 centerRay=vec3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch));
 yaw+=uLook.x;
 pitch+=uLook.y;
 vec3 front=vec3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch));
 vec3 right=vec3(cos(yaw),0.,-sin(yaw));
 vec3 up=cross(front,right);
 eye.xz+=span*.55*(centerRay.xz-front.xz);
 eye.y=max(1.01,y*exp(-.76*uLook.y));
 screen=mat2(cos(roll),sin(roll),-sin(roll),cos(roll))*screen;
 vec3 rd=normalize(front*lens+right*screen.x+up*screen.y);
 pixelAngle=1./(lens*iResolution.y);
 float water=rd.y<-.00001?-eye.y/rd.y:1.e6;
 float d=min(11500.,water);
 vec3 c=scene(eye,rd,t,d);
 if(uProbe.z>.5){
   fragColor=vec4(.0);
   if(d>=water && water<853.)fragColor=recordLake(slot,eye+water*rd,water,lens);
   return;
 }
 if(d>=water)c=surface(eye,rd,water);
 float sun=sat(dot(rd,sunDir));
 vec2 arc=vec2(dot(sunDir,right),dot(sunDir,up))*lens-screen*dot(sunDir,front);
 float halation=exp(-length(arc)*8.9);
 float stripe=exp(-abs(arc.x)*3.91)*bell(arc.y/.0087);
 float shine=sat(dot(sunDir,front));
 c+=(1.-midnight)*(vec3(.562,.309,.128)*pow(sun,17.)*(.046+.107*st(.0,201.,d))
    +vec3(.114,.062,.019)*(halation+.421*stripe)*shine);
 c=eventLight(c,eye,rd,d);
 float l=dot(c,vec3(.251,.672,.077));
 c=mix(vec3(l),c,.916+.092*midnight);
 c*=vec3(1.031,1.002,.937);
 c+=mix(vec3(-.013,.012,.028),vec3(-.005,.0,.009),midnight)*(1.-st(.032,.473,l));
 c*=1.117-.477*dot(view-.5,view-.5);
 c=max(vec3(.0),c);
 c+=.21*c*(1.-clamp(c,0.,1.))*(c-.46);
 c=1.122*c/(.996+.182*c);
 c+=vec3(.009,.011,.018);
 c+=.009*(hsh(fc+floor(t*24.)*vec2(5.9,7.3))-.5);
 fragColor=vec4(c*(1.-st(40.32,41.98,t)),1.);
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

