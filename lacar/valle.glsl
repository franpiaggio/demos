// LÁCAR  |  San Martín de los Andes, Neuquén, Argentina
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
const vec3 sunDir=vec3(-.8019,.3467,.4864);
float pixelAngle;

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
const float worldSize=7800.;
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

// Store elevations in two channels so interpolation preserves centimetric
// roof and terrain depth. Material detail is reconstructed in world space.
float mass(vec2 world){
 vec2 p=world*.001;
 float farD=length(p);
 float valley=st(.525,.951,length((p-vec2(.152,.058))*vec2(1.07,1.)));
 float window=st(-.192,.815,-p.x-.96*abs(p.y+.048));
 float h=0.,w=.51,b=.0;
 vec2 u=p*1.89+5.86;
 for(int i=0;i<8;i++){
   float f=ridge(u);
   h+=w*f*(.63+.45*b);
   b=f;u=rot*u*2.061+12.32;w*=.525;
 }
 float f=fb(.87*p+22.);
 float land=(.039+.323*h+.214*(f-.535))*valley;
 float nearH=land*(1.-window)*(.758+.286*sin(p.x*3.97+p.y*4.12));
 float farWall=st(1.47,2.77,farD)*(1.-st(3.22,3.84,farD));
 float mountains=farWall*(.211+.722*h+.332*(f-.51)+.129*sin(p.y*3.74+.3)+.22*bell((p.x-.41)/.38)+.218*bell((p.y-1.23)/.62));
 float summit=max(nearH,mountains);
 summit=max(summit,.014*valley);
 return max(.0,1000.*summit-14.);
}
vec4 terrain(vec2 world){
 float h=mass(world);
 vec2 d=vec2(mass(world+vec2(2.45,0.)),mass(world+vec2(.0,2.45)))-h;
 vec3 norm=normalize(vec3(-d.x,2.45,-d.y));
 float occl=1.;
 for(int i=0;i<8;i++){
   float t=6.2*exp2(float(i)*1.055);
   float shadow=(mass(world+sunDir.xz*t)-h)/t;
   occl=min(occl,1.-st(.223,.46,shadow));
 }
 return vec4(encodeDepth(h/2400.),sat(.41+.59*dot(norm,sunDir)),occl);
}
vec4 rayShadow(vec2 base){
 vec3 o=vec3(base.x,townY,base.y)+sunDir*89.;
 float d=89.;
 vec3 c=vec3(0.);
 intersectTown(o,-sunDir,d,c);
 float h=(89.-d)*sunDir.y;
 return vec4(encodeDepth(h/32.),0.,1.);
}
float puff(vec2 p){
 float a=.5,v=.0;
 for(int i=0;i<7;i++){
   float f=N(p);
   v+=a*f;
   a*=.535;p=rot*p*2.08+17.5;
 }
 return v;
}
vec3 skyBox(vec3 d){
 float h=max(0.,d.y);
 float m=sat(dot(d,sunDir));
 float ds=length(d-sunDir);
 float low=exp(-3.32*h);
 vec3 sky=mix(vec3(.054,.201,.375),vec3(.791,.769,.702),low);
 sky+=vec3(.292,.073,.011)*low;
 sky+=vec3(.622,.382,.124)*pow(m,9.);
 vec2 v=d.xz/(h+.097);
 vec2 p=v*vec2(.833,1.21);
 float drift=puff(p*2.+2.81);
 float d0=puff(p*1.48+drift*.55);
 float density=st(.432,.653,.944*d0+.104*drift);
 float skyMask=st(.012,.13,h);
 float dark=st(.42,.728,.52*d0+.53*drift);
 vec3 body=mix(vec3(.871,.759,.689),vec3(.212,.287,.434),dark);
 float rim=1.-st(.465,.633,d0);
 body+=vec3(.646,.294,.078)*rim*(.37+.76*m);
 sky=mix(sky,body,skyMask*density*.88);
 float veil=puff(v*vec2(1.68,6.3)+3.*d0);
 sky+=vec3(.174,.168,.181)*st(.51,.737,veil);
 sky+=vec3(.58,.362,.109)*exp(-ds*6.)+vec3(.571,.639,.327)*exp(-ds*26.);
 return sky;
}
void mainImage(out vec4 fragColor,in vec2 fc){
 vec2 uv=fc/iResolution.xy;
 pixelAngle=.00009;
 if(uv.y>=.5){
   vec2 a=(uv-vec2(.5,.5))*vec2(TAU,PI);
   vec3 d=vec3(sin(a.x)*cos(a.y),sin(a.y),cos(a.x)*cos(a.y));
   fragColor=vec4(skyBox(d),1.);
 }else if(uv.x<.5)fragColor=terrain((2.*uv-.5)*worldSize);
 else fragColor=rayShadow(shadowCenter+(2.*uv-vec2(1.5,.5))*side);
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

