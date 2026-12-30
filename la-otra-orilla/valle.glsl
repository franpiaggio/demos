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
const vec3 sunDir=vec3(-.97645,.1673,.1363);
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

// Lake Lacar. 96 x 96 nonuniform elevation samples, three 10-bit heights per word.
// Mapzen Terrain Tiles via AWS Open Data, 2026-12-16. SRTM terrain data courtesy
// of the U.S. Geological Survey. Source and transformation in README.md.
const uint heights[3072]=uint[3072](
344187269u,334809446u,643468787u,675872313u,652976862u,753550944u,810341168u,649742019u,
569940542u,605587979u,670676566u,587798110u,478652941u,387322275u,369461606u,372608353u,
383099237u,390453618u,392547698u,401995127u,415636866u,430330257u,450271648u,487001526u,
545772003u,593007115u,814389833u,950913862u,1035926408u,786247561u,894207783u,670875526u,
316088821u,312774972u,558414236u,807049819u,831286037u,883744546u,937271129u,758929240u,
670745284u,557358673u,562577933u,509086226u,463929804u,471259572u,518485454u,565715453u,
675914299u,775610007u,774655751u,622469817u,548970046u,491228663u,517447136u,606628346u,
715794029u,561589875u,558367224u,754570817u,860734235u,561641151u,498607612u,447243770u,
478644820u,329671180u,502623544u,787185252u,779867901u,854347511u,933063491u,920522634u,
885862234u,855448408u,784059143u,808183533u,798738172u,715849449u,717926063u,827052740u,
872231744u,801910565u,703272686u,594101874u,538456605u,563614204u,607705647u,688504407u,
715877062u,619276913u,617122344u,781877872u,1073741723u,560592715u,474602151u,422981104u,
538607233u,562498035u,392484196u,616062415u,632922752u,795519602u,914181945u,925746035u,
940439414u,998145933u,1022307269u,1013933011u,960392105u,918404993u,912106346u,897413985u,
855448402u,779886361u,710596295u,657061521u,649695841u,721038965u,960333538u,783115155u,
669670072u,693794431u,742026916u,684354222u,923510460u,663404429u,576266943u,637042293u,
600538699u,453492213u,412565915u,486912335u,520548765u,665377299u,795588293u,829174530u,
875351845u,914198356u,917351275u,938333036u,949889925u,915262339u,915252070u,917348198u,
929947509u,928895859u,912105326u,912096100u,910007138u,902653792u,930970462u,877490052u,
830232362u,874317617u,839756637u,608889557u,737814098u,740009821u,702045787u,567864010u,
599492277u,600441403u,433494483u,369462673u,522634616u,671709730u,681185933u,766197407u,
734711488u,726334146u,779834048u,864838396u,893213517u,908946256u,862798689u,798767908u,
745236200u,691705525u,659149441u,681183865u,684342921u,664400513u,676985464u,766174864u,
774609640u,750486240u,752565953u,571034299u,686404107u,902697787u,838507235u,461975178u,
716924542u,536423026u,533180895u,357943771u,404060499u,509078969u,586680791u,598315613u,
578364993u,596161068u,639194704u,666491507u,651812478u,676981359u,639221373u,621364822u,
632911446u,597236306u,586726963u,607710771u,600373827u,599325246u,657020480u,692722297u,
708476572u,705316504u,600408733u,517473846u,672738870u,964455149u,853238625u,543914665u,
654999052u,562578023u,618202689u,380057171u,378885471u,405171607u,458647947u,504856002u,
464987598u,507980231u,489119210u,487008716u,506949076u,528998898u,538445309u,545790467u,
558383627u,545801749u,545789444u,534258188u,534243830u,544738817u,575162889u,619247149u,
643402328u,667547246u,636079726u,548911685u,693717536u,844834517u,863814391u,434850554u,
614035942u,603461182u,656031366u,431461927u,330656111u,346363197u,362114377u,405129565u,
392552826u,396744054u,417734014u,413540754u,432427404u,461816231u,480711102u,499604947u,
510105058u,510106087u,492264929u,493309395u,495410650u,497509850u,514296289u,568861172u,
604568113u,606661178u,604585530u,503792147u,710442489u,726275831u,898440906u,373954299u,
552076778u,691606053u,658154150u,444069439u,329629083u,312772915u,320130354u,330627380u,
343219527u,344264006u,376797518u,369458530u,391488863u,396748148u,410388862u,425085324u,
432431511u,447125923u,457628080u,454482358u,473361838u,466032069u,468116921u,503791048u,
517445089u,559442438u,551062054u,492229064u,657981944u,653920911u,869029596u,379176641u,
541583858u,685365804u,666539649u,512236085u,340123070u,287605046u,281280774u,295986457u,
310689068u,329562412u,325376318u,328523062u,360004930u,370508127u,365265250u,385193309u,
398852473u,391497076u,418781564u,425084304u,411447698u,416686470u,432431510u,452367772u,
483856821u,505890245u,450330106u,478587293u,618188235u,615110219u,787210936u,340313827u,
581380559u,609815112u,685354638u,575194717u,343264696u,293904694u,251907324u,261343476u,
279190787u,299132174u,324314405u,305436980u,305429790u,328513831u,361060681u,344277333u,
341120324u,339022149u,354761033u,372596054u,373660009u,396734824u,422979972u,426144155u,
420888995u,440827274u,438763946u,457626995u,584645074u,607724071u,733667921u,346496703u,
569750901u,576222858u,609820250u,516450872u,323313057u,255081760u,236163302u,247701725u,
249802984u,285480190u,299137304u,296002857u,281294095u,293882127u,305431838u,315924773u,
322228530u,332719411u,334816573u,339023171u,333770047u,366302536u,371560803u,364235117u,
360014167u,377839955u,410377588u,447104350u,594065903u,582524436u,681160257u,300320477u,
460660011u,552063557u,570968637u,517509697u,301279640u,202608916u,198374595u,221462726u,
259237084u,282327283u,270800132u,274992384u,319056141u,315936055u,308582697u,312779046u,
302284069u,312781093u,302284069u,306483490u,308576547u,320130355u,339027259u,345315645u,
341122380u,333777226u,388327747u,426083664u,582456751u,599263766u,715695594u,275177174u,
412431598u,505911834u,570952200u,476609064u,268769658u,203628789u,188894374u,210962622u,
248746192u,256103657u,277078250u,336906524u,371547464u,354774368u,331680072u,308590901u,
298085663u,306480414u,288643360u,291792152u,281286929u,283393296u,290736397u,293888277u,
311727388u,339019066u,314890563u,401916211u,531025296u,525840886u,674823608u,319280760u,
363079900u,475493860u,554159594u,427315776u,227828039u,198377682u,202535071u,207820994u,
221455560u,250824912u,352627975u,408293744u,373670267u,351624541u,326436166u,304390446u,
294936859u,285498649u,273947913u,264501505u,256106746u,282334457u,272900371u,281298194u,
289684749u,299132181u,319081762u,376729887u,475400552u,499640792u,712637926u,376987162u,
321086656u,442955189u,577221058u,430423608u,217330056u,145915076u,203597966u,225651905u,
218324200u,216226000u,346318054u,438713714u,436641196u,378924432u,326440277u,294943017u,
286545175u,271850763u,263450880u,250859769u,248756465u,260297974u,262398199u,274988283u,
267660553u,277083392u,302270728u,323245339u,430281035u,457737653u,734581151u,347626955u,
313689241u,423004540u,517416355u,484919806u,189000053u,144898214u,220376194u,234049753u,
273930483u,240386312u,260274381u,350556452u,363169111u,311742788u,283401506u,273947915u,
270798085u,267652355u,256106747u,255053043u,236170485u,242457832u,281273578u,267665677u,
269739251u,255052033u,270790906u,294927624u,401942845u,435669414u,701040986u,354952613u,
266491020u,401995092u,468088192u,505893331u,165916035u,130183313u,209884302u,227760339u,
269728990u,259264773u,217282801u,245589193u,258200815u,250850541u,248759538u,253998315u,
259251447u,262401275u,252959992u,248753386u,228816106u,228818148u,247699679u,260313334u,
248755434u,268679407u,259244266u,299102447u,371521821u,458724780u,636001602u,332853622u,
236051633u,373641528u,426112357u,478639541u,153321848u,119672963u,198341761u,245594317u,
258184417u,254009593u,237220078u,215177433u,198379720u,207814843u,234052815u,270792942u,
248764670u,243503333u,248757485u,262401268u,238267636u,222520542u,218314961u,229866715u,
244544738u,260295912u,244559083u,310627564u,381971759u,433557907u,577204512u,293995911u,
253937916u,351591709u,399879507u,440868248u,140734818u,106045554u,213035141u,267626708u,
248758512u,247706860u,243508460u,220419293u,229868759u,208874705u,194176193u,270772430u,
272900362u,245612794u,228814049u,246650077u,231971050u,230900946u,212028639u,187886789u,
238239925u,266575069u,230920427u,294893796u,342120753u,440894871u,460756248u,256145829u,
222538053u,335847689u,375758143u,433488250u,130251107u,103943273u,238223504u,260311285u,
254005494u,263442676u,258212101u,221478121u,225662159u,195235026u,192078009u,201515190u,
238246090u,251906286u,240363759u,224619745u,214122709u,244545743u,210990316u,199425225u,
197323949u,272865480u,221485290u,266564832u,289706304u,410456455u,389386506u,239335844u,
181680460u,317993199u,344277293u,431356265u,120817028u,117549152u,275995806u,268713239u,
290736397u,270797066u,247718144u,214130916u,205722824u,204670145u,209920197u,209924298u,
192083140u,203610290u,244544721u,243508462u,219374820u,238251216u,206802153u,173206718u,
182630556u,244524217u,245599469u,248736980u,269779284u,374769008u,328482030u,185833808u,
140842296u,304334048u,324326687u,409310537u,123984259u,129055835u,299077807u,294949170u,
311745837u,276050194u,255064324u,221478121u,218312912u,233011417u,237204700u,238264550u,
220422366u,203630798u,188929211u,240348355u,235113702u,229856468u,206790878u,181600448u,
172134550u,203612323u,249796822u,239296724u,272917815u,339069251u,307483874u,158551335u,
106260782u,284414141u,301246739u,377832751u,128177516u,138490965u,303277247u,335872322u,
324350281u,282349860u,252960006u,230915308u,246649052u,241412333u,245602532u,248758511u,
241410281u,229871845u,193137871u,216194223u,224617688u,204679376u,181582010u,193139894u,
158489753u,183668889u,242419895u,256070866u,277108005u,298142991u,291732700u,151197967u,
95807777u,264485045u,293882118u,339026200u,151225666u,133260365u,280198336u,359988516u,
326440272u,287602987u,255058179u,244545769u,264501495u,245614841u,263442668u,262406400u,
256102646u,248759538u,217276643u,182636737u,199420081u,170047671u,183674010u,200465571u,
149046431u,167927956u,196253852u,252929212u,267671813u,268741902u,275994830u,150118644u,
101080347u,249836699u,274991357u,319081735u,144920847u,124883017u,260261045u,340045062u,
285503790u,260308234u,243511538u,256082144u,282339587u,263459084u,267644154u,282343687u,
268699912u,257157374u,243514608u,214127837u,179487934u,167934115u,194174121u,172132528u,
145898645u,155333768u,182608015u,264487090u,260333795u,251929843u,249775296u,149056744u,
128388380u,254040201u,264497388u,313821437u,119730424u,120682573u,225635495u,279197939u,
229879034u,209917135u,209925325u,223548611u,267639016u,278146311u,281286917u,285491471u,
276044044u,282342667u,248767749u,234061027u,205723863u,173192381u,191028404u,197333185u,
146944169u,153242756u,159531147u,316936365u,254033140u,239318249u,223557819u,143807699u,
157791536u,282360964u,243517673u,283404530u,105044189u,107053144u,203602073u,218334425u,
185788605u,163733664u,168986779u,177376414u,221452472u,257139932u,282335485u,267653388u,
271842557u,271847685u,249814270u,246654185u,224619752u,180543690u,198367408u,210981062u,
144853179u,149048445u,131212423u,332667049u,247708927u,200527063u,212022450u,139607202u,
203936067u,301230222u,228822252u,261362906u,118671582u,107056214u,179477643u,178446522u,
138552467u,128040054u,132250750u,143785083u,178419857u,220401845u,253996254u,247709939u,
246654186u,260296943u,241411315u,251902185u,230919405u,191050965u,204661935u,208886988u,
146951350u,143790211u,132256900u,326349989u,240342277u,184774858u,201533614u,137506966u,
243781970u,322204825u,247689448u,247711950u,117617891u,107056216u,166885505u,140677286u,
101812324u,88153168u,90273887u,105997400u,149028981u,180521112u,231949500u,229865697u,
226710744u,243504350u,235112679u,241408226u,223569119u,195244241u,204660918u,213084363u,
146957491u,140629127u,127012995u,306404493u,221468942u,173219009u,201529517u,139605138u,
262663512u,335838367u,267616487u,244555983u,109210857u,112303201u,156386414u,92416155u,
64019517u,34631720u,48280620u,67162161u,118591569u,153231485u,196262048u,203621571u,
209916100u,220416207u,221467858u,216220880u,208875725u,198373568u,200463541u,215178439u,
146965690u,140625030u,121766016u,284351624u,208891155u,170054843u,203621546u,143795345u,
282577261u,334804113u,265523428u,237209805u,98721000u,128032868u,150079595u,42054795u,
6305803u,5248011u,12590088u,25184274u,88150061u,129085535u,171072649u,183679148u,
197319859u,202574016u,200475840u,195227837u,186833081u,185775281u,199412907u,220414147u,
144871617u,124899465u,115469423u,258108550u,205752596u,165850298u,202563752u,140645519u,
290942342u,335886472u,248742120u,227761359u,79838421u,130128992u,132235359u,61555u,
0u,0u,0u,4194304u,55615504u,96549954u,152177776u,171081882u,
183675046u,191027381u,195224758u,184729779u,162694313u,172131485u,195224748u,222508220u,
143818947u,108138631u,112316514u,231884933u,200510737u,167945403u,198355112u,131206288u,
291970465u,330651778u,246643946u,222501095u,77734072u,136427608u,105986129u,23619u,
0u,0u,0u,0u,19933184u,74502175u,125937753u,157435015u,
167930008u,175283366u,179478696u,174234793u,151152799u,167931022u,191035562u,225649842u,
144854212u,120722570u,110206040u,190984321u,198409482u,171087040u,188912812u,121767056u,
295093685u,332737653u,258180326u,202565867u,82964628u,126995534u,50396231u,6u,
0u,0u,0u,0u,0u,40913922u,105994304u,137489522u,
153236616u,159543448u,159534228u,159538332u,143800466u,162679946u,179495076u,224594089u,
145893566u,131208332u,107044942u,164764790u,197361914u,168983735u,161652927u,115461263u,
302408129u,336922724u,267620577u,188939500u,77706379u,118600781u,27298876u,0u,
0u,0u,0u,0u,0u,12584960u,78698520u,116496473u,
134343798u,140647556u,138545284u,151136392u,142742668u,160580749u,176341152u,222490789u,
146941111u,115477646u,90244159u,155317350u,190022877u,164783276u,158510289u,112302222u,
301339083u,315939935u,268675293u,204694788u,66163860u,104959056u,13354u,0u,
0u,0u,0u,0u,0u,1048576u,47212555u,92351550u,
107058273u,111254631u,119649386u,133294196u,138542209u,154291343u,167937176u,215145633u,
142744753u,93449358u,74501170u,153207893u,182683834u,159534246u,156415180u,110195854u,
301320659u,284459099u,278121690u,223598877u,63016086u,85023828u,26u,0u,
0u,0u,0u,0u,0u,0u,13640704u,72409125u,
89216079u,78718030u,90261582u,117545051u,131193971u,142750856u,147992715u,199410843u,
140646567u,81905803u,68202547u,145851464u,183730346u,152193182u,151173304u,113342608u,
304456161u,264506456u,289662171u,235158837u,63014040u,64046164u,13u,0u,
0u,0u,0u,0u,0u,0u,3145728u,52465679u,
67176508u,48285752u,66118704u,99694661u,120695915u,135404667u,138545283u,183671952u,
135400606u,76656772u,67152952u,131157056u,192115864u,146948250u,142782637u,116489355u,
299211246u,257150040u,304342240u,240426319u,60912790u,53551186u,2u,0u,
0u,0u,3072u,0u,0u,0u,0u,31472644u,
41987112u,24148002u,41973781u,76606514u,107053148u,130152560u,128052350u,171075717u,
130150552u,70359158u,67156018u,111217724u,194207859u,142747801u,135442595u,117534850u,
297115128u,252940380u,320068839u,248828263u,56712335u,40963150u,0u,0u,
0u,2097152u,4203531u,0u,0u,0u,0u,11536384u,
24143895u,8407062u,16786434u,56663065u,93409353u,113356897u,109160555u,161626230u,
125943946u,71398511u,65065009u,78702649u,186849376u,139598996u,128099482u,116486261u,
314948097u,242440290u,325308652u,263515506u,52510853u,21034056u,0u,0u,
0u,22020096u,11564066u,0u,0u,0u,0u,0u,
5248003u,2106375u,3146752u,33573897u,82912312u,96562261u,94461013u,150073443u,
117543034u,77682795u,64023601u,58776633u,175291475u,128059535u,122846354u,118584414u,
338032139u,235084907u,319013103u,278202734u,49356926u,9496640u,0u,0u,
0u,48239617u,18924605u,0u,0u,0u,0u,0u,
0u,1049600u,1048576u,13634561u,73459747u,85017675u,79763529u,131174481u,
109146216u,72437855u,62976041u,56679480u,166879297u,108133517u,113393805u,119636044u,
354823704u,234022004u,316915951u,284505448u,44102782u,54330u,0u,0u,
0u,73423876u,27321425u,2u,0u,0u,0u,0u,
0u,0u,0u,2098176u,60856338u,70324291u,66125889u,103887935u,
92357725u,52497487u,61925411u,56678457u,160562230u,98692234u,102898819u,120684614u,
368461353u,234015864u,316919018u,280321377u,37799040u,42040u,0u,0u,
1048576u,94414866u,36767838u,3u,0u,0u,0u,0u,
0u,0u,0u,1024u,45112325u,64026682u,59831354u,76600372u,
75563092u,34645046u,60875809u,55628855u,159498291u,93441156u,94505080u,120686660u,
384194105u,228775035u,313782497u,274040151u,34642044u,32823u,0u,0u,
7340032u,105967651u,42015843u,5u,0u,0u,0u,0u,
0u,0u,0u,0u,26223616u,60874793u,55633976u,51418154u,
53523524u,30434334u,59826212u,54579254u,155290675u,88189047u,93441133u,119639108u,
398873157u,216201347u,307500248u,266710354u,37779569u,22581u,0u,0u,
18874368u,114372661u,46210143u,8u,0u,0u,0u,0u,
0u,0u,0u,0u,9438208u,47227926u,53534772u,37776417u,
30442542u,34626580u,58778666u,52482102u,140593203u,83981412u,98665573u,117537860u,
410403406u,200483974u,298068177u,257281360u,40919139u,12338u,0u,0u,
34604032u,118584392u,47259740u,9u,0u,0u,0u,0u,
0u,0u,0u,0u,1048576u,29382663u,47238185u,27283484u,
18897946u,34628633u,56680497u,52483125u,107018290u,79771735u,98654304u,114385988u,
419839579u,191059072u,285480138u,248895826u,37767250u,3113u,0u,0u,
50331648u,117553246u,44114013u,4u,0u,0u,0u,0u,
0u,0u,0u,0u,1048576u,12592129u,35688474u,19938326u,
16794638u,36732966u,56679477u,52482100u,70307890u,76615760u,92351576u,114378820u,
431374955u,199458934u,277074115u,236305754u,30420029u,33u,0u,0u,
65018880u,113371246u,39915609u,1032u,0u,0u,0u,0u,
0u,0u,1048576u,0u,0u,3148801u,20986890u,14690319u,
22035467u,43033652u,56677430u,51431476u,55626802u,73469002u,80804938u,120665155u,
437666424u,212043889u,274957501u,210070880u,25169957u,30u,0u,0u,
78658560u,111279229u,40961108u,6302739u,1053705u,1u,0u,0u,
0u,0u,1049600u,1u,1024u,3147777u,7343107u,10493962u,
29374475u,48283712u,54578229u,52480052u,54578226u,71370818u,70312000u,128005188u,
438716025u,218331250u,273893557u,181729626u,15728659u,16u,0u,0u,
91256832u,111280259u,52498518u,32541732u,9450518u,11u,0u,0u,
0u,0u,1048576u,1025u,1050625u,3146753u,4198404u,9446406u,
33568778u,51433541u,53529653u,53527603u,52479025u,70320190u,66116669u,130108484u,
429280871u,215179384u,271781036u,155489610u,7340034u,1u,0u,0u,
104898560u,109180032u,72431705u,60874806u,23106612u,13u,1048576u,2u,
0u,0u,0u,0u,1049601u,3147777u,4197380u,10494982u,
32525322u,51432517u,52480053u,53529650u,51429425u,70319164u,64018492u,132213827u,
407260754u,200489085u,278063267u,117705008u,0u,0u,0u,0u,
111203336u,108122234u,90273889u,83965001u,47248458u,11292u,1048576u,3u,
0u,0u,0u,1048576u,1049601u,3148802u,4196356u,9445383u,
40924174u,51428413u,51430452u,53530672u,52478002u,70318137u,62969915u,130121794u,
379983440u,182647930u,277007517u,74641675u,0u,0u,0u,0u,
110173207u,109165676u,104967277u,109153373u,67190878u,17864755u,1u,1u,
0u,0u,0u,0u,1024u,2099202u,3146754u,15738890u,
50373657u,50377777u,50382898u,55627826u,51430451u,68218936u,60873786u,121733187u,
371565145u,170048634u,253923477u,57773273u,0u,0u,0u,11534336u,
99702827u,115454052u,117560437u,131197040u,99721334u,58796115u,4120u,0u,
0u,0u,0u,0u,0u,2099201u,5243906u,25178125u,
57722917u,48281645u,50382895u,54580278u,51431475u,67168312u,61923385u,115443778u,
376782430u,161643649u,211963021u,53546120u,0u,0u,0u,25166848u,
89221184u,118595680u,129100920u,153239684u,132254862u,97628280u,22062150u,2058u,
0u,1024u,0u,0u,0u,2098176u,5243907u,34621453u,
61921323u,47232048u,57722926u,54582329u,51431475u,67169334u,62971963u,112293953u,
375713365u,147993740u,168949889u,16457u,0u,0u,0u,37749760u,
85020746u,120682584u,141689977u,171087001u,152197277u,129114254u,57752678u,4214823u,
2104323u,1024u,0u,0u,0u,1048576u,13635587u,48264212u,
65072180u,48279605u,61918256u,57729083u,50381875u,68215861u,66116665u,116483138u,
372544068u,142738580u,123839601u,45u,0u,0u,0u,50345986u,
82915402u,121732186u,164769918u,192082098u,170043566u,148001948u,80840827u,24159294u,
4208657u,1u,0u,0u,0u,1025u,28327938u,62963747u,
75564092u,50379835u,59820080u,57730112u,52479030u,64020533u,65068087u,123828290u,
366236216u,135385233u,77672540u,19u,0u,0u,0u,65041420u,
82919498u,135378010u,192052364u,217273549u,186836163u,160603311u,95537291u,35703879u,
1060887u,1u,1u,0u,1024u,1049600u,40924173u,71366710u,
89203774u,69271616u,60868659u,60877887u,52480057u,59826228u,62970935u,129077311u,
354696753u,121741455u,36741196u,0u,0u,0u,0u,77641757u,
85022803u,153220190u,224587940u,242465004u,206778587u,173200574u,119678107u,49353819u,
2108442u,1025u,0u,0u,0u,2098176u,64005141u,70322243u,
83963973u,87110721u,61918276u,59831357u,53529658u,59825204u,61923382u,129083456u,
343154213u,103901330u,4210747u,0u,0u,0u,0u,81851434u,
96560215u,173158504u,259228863u,262406403u,231972082u,187890892u,143816873u,74547316u,
9461806u,1050628u,1025u,0u,0u,6292480u,52457489u,72415289u,
86069325u,91308102u,57725016u,61929533u,51431479u,58775604u,61924407u,126998592u,
334752292u,88160407u,34u,0u,0u,0u,0u,83954731u,
107050074u,190998651u,288618720u,285500695u,245625095u,195242203u,162700464u,88193157u,
18914367u,3154954u,1025u,0u,1048576u,10486786u,41969685u,71368758u,
83985493u,83976272u,57732172u,60879935u,53527606u,56677428u,60874806u,121769030u,
325301798u,81858719u,16u,0u,0u,0u,2097152u,87099435u,
118590555u,216178829u,331648257u,324333883u,264522024u,215181544u,166902974u,109177995u,
38863958u,16799766u,2100235u,1049602u,1049601u,27272194u,76604469u,92370006u,
87125086u,78731349u,60892230u,62978115u,53528630u,57726005u,61921333u,129116236u,
311640597u,72455332u,2u,0u,0u,0u,5242880u,86049832u,
135373922u,240308381u,364183825u,360024417u,289718599u,230929662u,181600465u,128066714u,
71389286u,29396014u,10499093u,4201482u,10489860u,51399690u,117545049u,103922805u,
97611866u,80829534u,63005779u,62978116u,51431477u,54579251u,60874805u,131211348u,
281216500u,56761509u,0u,0u,0u,0u,15728640u,86051874u,
151111783u,263399598u,389373224u,384170367u,310707547u,248780056u,197338331u,153255087u,
102875265u,71375956u,34646073u,20996124u,23086096u,68194328u,140637280u,114420868u,
120696921u,108122234u,63009883u,64029761u,51431475u,56676402u,59825205u,133327973u,
252933596u,28453030u,0u,0u,0u,0u,23068672u,82900009u,
165804134u,287541437u,405122373u,410407314u,342192501u,261380405u,215180519u,188936388u,
151162029u,111257721u,81875040u,65082442u,69272635u,93401150u,155326577u,129115287u,
132243565u,131206273u,71417965u,68231234u,52479029u,56676402u,61923381u,133359727u,
217314757u,16896162u,0u,0u,0u,0u,30409728u,89197611u,
188886124u,322169042u,419811673u,421944726u,366324095u,284471628u,243515646u,228819171u,
191036620u,150103209u,125960333u,121756792u,115467384u,133290086u,166873220u,153244833u,
140655750u,135401605u,81923200u,71380037u,51433529u,55629876u,65069110u,133385335u,
161747376u,13734036u,1u,0u,0u,0u,30414848u,95490095u,
204628088u,349462756u,421927274u,408297870u,377870718u,316996948u,281300256u,248764675u,
208882913u,186834110u,164796590u,163737754u,153249952u,160590998u,166881429u,165849257u,
163740821u,137503887u,75629699u,72430662u,57733177u,56677428u,91289653u,133408901u,
129233299u,2197626u,1u,0u,0u,0u,37748736u,108078135u,
213034118u,356821238u,424035699u,405151117u,378916220u,339031386u,306496827u,269756693u,
244568315u,226718947u,208873681u,208872647u,192084164u,174238903u,172130468u,175298741u,
177384614u,137503900u,66168965u,86067272u,73479233u,61923397u,124868665u,133432480u,
132359555u,38994u,1u,0u,0u,0u,37750784u,125912119u,
231926936u,370469133u,434535811u,414599575u,409351565u,369466740u,348478813u,321188163u,
286552358u,268698887u,252960000u,243517680u,220420318u,185791686u,182623403u,193127609u,
182637743u,140642442u,75577477u,116481101u,99720286u,61935739u,141675595u,134488260u,
138610017u,2111u,0u,0u,0u,0u,51391488u,134316099u,
252912809u,380970271u,451323277u,447134124u,441890216u,414597529u,391502206u,372616563u,
335885657u,309635380u,281302305u,273948932u,225676536u,201527503u,196263092u,196279488u,
167942319u,140646545u,93404292u,134332512u,118620302u,79796361u,164765793u,137645285u,
102925689u,41u,0u,0u,0u,0u,56650752u,157405266u,
280200382u,400917821u,476502421u,472324552u,458683840u,445036977u,437680544u,406204826u,
373668217u,349524314u,324333890u,290748711u,250871052u,207828191u,202570942u,203619525u,
160588966u,142747789u,132212869u,161620100u,144879787u,103948427u,196245624u,146041096u,
93466980u,28u,0u,0u,0u,0u,75533312u,176293988u,
310644951u,409314638u,483845533u,472328657u,460774841u,453430711u,460773809u,416706988u,
388358526u,366317931u,334837076u,308590901u,267667741u,230919406u,216231131u,196284618u,
162690211u,143798409u,156350597u,168975533u,174235840u,107100314u,224583817u,138710319u,
104975644u,6u,0u,0u,0u,0u,96509952u,198340738u,
353677555u,392530270u,452351366u,472320445u,470221251u,473366976u,452392387u,405162400u,
356879729u,334828874u,310690105u,288648481u,261359881u,255046897u,244561136u,195247329u,
146963621u,127019145u,190988406u,174230701u,193136806u,134380715u,270760088u,129242426u,
95501512u,0u,0u,0u,0u,0u,118543374u,232972440u,
373633299u,378905958u,410375533u,427188632u,452372895u,473370041u,435598778u,390465937u,
340086118u,323282236u,296000813u,267660562u,236172530u,241402074u,228822245u,178454738u,
157447327u,136455309u,172125331u,195211433u,229878978u,174248122u,325313709u,127095076u,
37775463u,0u,0u,0u,0u,11534336u,132199461u,253954210u,
378878242u,376808814u,395691369u,384150897u,397787500u,436625799u,409355675u,366323063u,
321191247u,299140390u,271857940u,237221111u,219371738u,216213705u,210980047u,183689413u,
175279267u,161621141u,195209380u,230893761u,251911393u,201509057u,354706635u,135441674u,
5u,0u,0u,0u,0u,48235520u,129057839u,241369248u,
374664460u,372610407u,355822947u,342173006u,323282240u,331667764u,345315650u,329581895u,
297051444u,272901391u,250859772u,226717924u,209923283u,219356357u,226719961u,193144028u,
157443231u,179471508u,259202230u,259248356u,256112890u,213048526u,349507805u,137524448u,
0u,0u,0u,0u,0u,40911872u,132197435u,217235604u,
302264565u,362110270u,337976649u,332718392u,307538228u,290748708u,261357835u,257149171u,
256104694u,241411309u,235110625u,220424415u,202579145u,204673216u,227752135u,197343443u,
164785315u,180527253u,253981884u,272894204u,237237495u,202564806u,329626865u,173176009u,
0u,0u,0u,28316683u,11545633u,71360534u,112272439u,210944143u,
254004455u,274985200u,288634124u,278140170u,267657489u,245614842u,239315177u,221467865u,
199430349u,196275387u,197328061u,193130686u,189977781u,209923260u,187880641u,195216560u,
158498985u,187863197u,267633868u,291780860u,201556203u,180555964u,285595874u,254972069u,
0u,0u,13631488u,138553445u,103936117u,112305229u,116486250u,216179845u,
237209823u,235109601u,227764447u,219367637u,221466834u,207825103u,204676293u,195226814u,
193126584u,192079033u,191028406u,192075957u,196270262u,230907079u,221472987u,218331350u,
163752127u,204646562u,272912603u,305442062u,213075189u,177422534u,240475351u,217240730u,
0u,0u,5242880u,157439061u,208897205u,145897616u,138522734u,202545304u,
266593510u,243519740u,216224992u,203626700u,197327040u,196276411u,195225785u,195225786u,
196274362u,194176186u,195225785u,194175161u,194176184u,226701501u,203628755u,197323966u,
170042551u,223525027u,290754819u,255067390u,248773846u,175306970u,198493376u,148026516u,
0u,0u,17825792u,154285125u,210994371u,149068974u,142729332u,227740833u,
276037877u,240370945u,217272540u,212018379u,198376644u,199424189u,198373565u,198373564u,
201522366u,204669119u,202574020u,205720769u,198373570u,199419068u,208869574u,204680392u,
177379515u,239279278u,243500253u,233030876u,280250602u,178473225u,160685224u,153288863u,
0u,0u,57671680u,193081449u,239335659u,162726080u,139592844u,232970395u,
301246730u,266611987u,214123750u,210972875u,207818950u,207820999u,200476868u,201521342u,
213065924u,218312908u,217273555u,206769350u,198386888u,193126587u,191026358u,183683251u,
187874478u,229851325u,230911194u,271810779u,308600111u,181635365u,160655527u,173250770u,
3145728u,49315840u,102800399u,202519694u,255040744u,174257345u,154295451u,200448157u,
264489179u,241418493u,230907098u,240348383u,279190774u,237223165u,206777557u,202572994u,
203622593u,204674243u,205721796u,206770370u,209920200u,200478919u,197323965u,207817920u,
236153036u,255052005u,267651309u,341083393u,355827042u,208927036u,161646761u,193161445u,
184616965u,145858615u,154279058u,197291160u,316931303u,205727992u,184728756u,205713588u,
247694538u,229871849u,227761370u,213070040u,212019403u,209920202u,223561933u,236153046u,
260292841u,278141185u,280242442u,293882126u,282349847u,291783947u,314872092u,289687842u,
297021708u,331652392u,350545224u,406163803u,409351554u,245624112u,162696388u,247718126u,
196235372u,206721199u,172150972u,179477684u,380966102u,237219125u,231963871u,229862622u,
227763418u,250835159u,222524647u,230908113u,251896036u,295974142u,342154537u,386241878u,
417730937u,441875862u,452378027u,453436851u,448177579u,452377004u,431404466u,394661262u,
366330231u,410364259u,438716812u,460775847u,417791428u,218346820u,166889717u,269802740u,
304275577u,218293510u,209929402u,204698852u,236147904u,236162276u,235110623u,231962846u,
229863645u,226715866u,244548826u,280227056u,332707102u,412464471u,484890016u,556268006u,
620292644u,635010652u,609829463u,570992182u,543707673u,496476662u,470224330u,467074495u,
452385207u,518456746u,538455543u,488076792u,344301960u,216255767u,191009967u,264634685u,
377726109u,247749027u,266619097u,227794142u,240344276u,246657259u,247700717u,245604585u,
249802988u,266586352u,359974163u,483831170u,524769743u,611887632u,675927648u,694831754u,
695887513u,683297429u,649714306u,632918630u,583592523u,526922269u,473379294u,495392199u,
540518888u,516440610u,440852944u,358986118u,309661005u,204724489u,228757677u,267864443u,
521654514u,323376593u,272901395u,244582661u,261344497u,265546998u,286537989u,319083802u,
333757735u,379942230u,485937548u,574108139u,647584317u,703215227u,741011118u,726329024u,
716881585u,699039397u,680148629u,641318525u,598290009u,556298794u,530054658u,560473590u,
517462534u,523740652u,449250787u,365280641u,294962498u,194187500u,300064947u,392699236u,
674780422u,412601947u,302271798u,325359907u,308575537u,332716323u,370487602u,461784429u,
472314313u,530005427u,636030500u,690624113u,720019103u,736818872u,743114431u,731578052u,
705340083u,690643613u,673852045u,646560377u,621370974u,594083400u,555256360u,524811780u,
470239715u,426157491u,419849621u,371574154u,286565698u,178430133u,291688620u,405319132u,
537275642u,346526181u,476552522u,474468809u,409337220u,441870716u,458664348u,505878958u,
545770984u,624484893u,687468141u,742058666u,778795728u,749424351u,735775429u,723181242u,
708483755u,699039393u,685392532u,667549319u,667550334u,646557302u,611931747u,563660352u,
485987835u,419852736u,377874828u,385205604u,222598483u,176332969u,295892140u,395944440u,
262413529u,284425470u,648543630u,604587666u,706296326u,587830913u,604547601u,637086280u,
672774762u,700063368u,706378405u,709537443u,745203369u,781942482u,767267563u,762011352u,
750467793u,737872582u,725282495u,710583981u,700087971u,689592985u,632937093u,576239172u,
498602531u,525874662u,543721001u,409403864u,183791944u,178430120u,338897085u,476631587u,
177380551u,296968369u,618129807u,744208094u,690626201u,703223460u,649698943u,599332459u,
545787425u,587763225u,578344503u,606661160u,645494352u,656002670u,662291053u,695873151u,
728412833u,750455484u,784041687u,778807021u,727404256u,665461403u,667538036u,711603838u,
725281473u,690668205u,546931330u,345379281u,176338171u,182624424u,389263544u,519649778u,
268692749u,417680672u,642331079u,572042815u,563642916u,539500045u,531078652u,541580794u,
541598216u,538451458u,480733681u,488055228u,513243608u,534244853u,547882493u,578321941u,
601414191u,626606663u,632904279u,658089568u,624532084u,574128701u,533227049u,477574625u,
429297084u,364239243u,290770244u,191061234u,176332968u,176332968u,285408431u,526981519u
);

// Compress the far field so the first few kilometres get most of the texels.
vec2 unpackXZ(vec2 u){return u/(1.-abs(u)/2800.);}
float lattice(int x,int z){
 uint word=heights[z*32+x/3];
 return 1.5*float((word>>uint(10*(x%3)))&1023u);
}
vec2 address(vec2 p){
 return clamp(p/(1.+abs(p)/2800.)/48.+47.5,1.01,93.99);
}
float lowHeight(vec2 p){
 vec2 q=address(p);
 ivec2 i=ivec2(floor(q));
 vec2 f=fract(q);
 return mix(mix(lattice(i.x,i.y),lattice(i.x+1,i.y),f.x),
            mix(lattice(i.x,i.y+1),lattice(i.x+1,i.y+1),f.x),f.y);
}
vec4 cubic(float x){
 float b=x*x,c=b*x;
 return .5*vec4(2.*b-c-x,2.-5.*b+3.*c,x+4.*b-3.*c,c-b);
}
vec4 tangent(float x){
 float b=x*x;
 return .5*vec4(4.*x-3.*b-1.,-10.*x+9.*b,1.+8.*x-9.*b,3.*b-2.*x);
}
// Height and local gradient from the same sixteen survey samples.
vec3 survey(vec2 p){
 vec2 q=address(p);
 ivec2 i=ivec2(floor(q));
 vec2 f=fract(q);
 vec4 a=cubic(f.x),b=cubic(f.y),ax=tangent(f.x),bz=tangent(f.y);
 vec3 v=vec3(.0);
 for(int j=0;j<4;j++){
    int z=i.y-1+j;
    vec4 row=vec4(lattice(i.x-1,z),lattice(i.x,z),lattice(i.x+1,z),lattice(i.x+2,z));
    float h=dot(row,a);
    v+=vec3(h*b[j],dot(row,ax)*b[j],h*bz[j]);
 }
 vec2 r=1.+abs(p)/2800.;
 return vec3(max(.0,v.x),v.yz/(48.*r*r));
}
float ridges(vec2 p){
 vec2 u=p*.0106;
 u+=.31*vec2(N(u*.86),N(u*.49+11.));
 float g=.0,w=.56;
 for(int i=0;i<5;i++){
   g+=w*(ridge(u)-.625);
   u=rot*u*2.18+4.23;
   w*=.493;
 }
 return g;
}
vec4 terrain(vec2 p){
 vec3 data=survey(p);
 float h=data.x,dist=length(p);
 float sun=1.;
 vec2 grad=data.yz;
 float steep=length(grad);
 float heightMask=st(1.4,29.,h);
 float foot=st(352.,554.,dist);
 // Leave the shore and the built-up blocks clear. Close the eastern
 // edge of the plateau where the scale model meets the true valley floor.
 float clear=1.-st(-193.,19.,edgeCity(p));
 float ground=st(80.,491.,p.x)*st(455.,557.,dist);
 float treeLine=1.-st(899.,1175.,h);
 vec2 w=p+vec2(18.*N(.009*p),11.*N(.011*p+8.));
 float relief=ridges(w);
 float grove=fb(w*.072);
 float crown=st(.265,.742,grove);
 float woods=(1.-st(.71,1.28,steep))*treeLine;
 float detail=heightMask*(relief*(6.+12.*min(steep,1.))+woods*(1.5+8.1*crown+4.31*N(p*.209)));
 float y=max(ground*(6.1+4.9*grove),h+detail)*foot*clear;
 if(y<.075)return vec4(0.,0.,0.,0.);
 for(int i=0;i<9;i++){
    float t=13.*exp2(float(i)*1.03);
    float dh=lowHeight(p+sunDir.xz*t)-h;
    sun=min(sun,1.-st(sunDir.y-.061,sunDir.y+.085,(dh-2.)/t));
    if(sun<.005)break;
 }
 vec3 n=normalize(vec3(-grad.x,1.,-grad.y));
 float incidence=sat(dot(n,sunDir));
 float light=incidence*sun;
 return vec4(encodeDepth(y/2400.),sat(steep*.71),sat(light));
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
// Long high cirrus and a broken bank of cumulus. The sun itself, and 
// therefore the small glints on the water, are resolved in the view pass.
vec3 skyBox(vec3 d){
 float h=max(0.,d.y);
 float m=sat(dot(d,sunDir));
 float east=pow(m,3.);
 float glow=pow(m,8.);
 float ds=length(d-sunDir);
 float low=exp(-4.15*h);
 vec3 sky=mix(vec3(.032,.112,.197),vec3(.871,.623,.462),low);
 sky+=vec3(.219,.136,.098)*exp(-1.9*h);
 sky+=vec3(.364,.142,.034)*east;
 vec2 v=d.xz/(h+.139);
 vec2 p=v*vec2(.707,1.83);
 float drift=puff(p*1.14+2.81);
 float filaments=puff(v*vec2(1.33,5.31)+drift*1.43);
 float cl=puff(p+drift*.64);
 float d0=cl*.888+.157*filaments;
 float density=st(.474,.647,d0)*st(.018,.18,h);
 float dark=st(.428,.755,.84*d0+.16*drift);
 vec3 body=mix(vec3(.832,.532,.377),vec3(.121,.175,.249),dark);
 float rim=1.-st(.476,.623,d0);
 body+=vec3(.481,.219,.084)*rim*(.51+.72*east);
 body+=vec3(.172,.074,.032)*east;
 sky=mix(sky,body,density);
 sky+=vec3(.221,.126,.084)*st(.503,.78,filaments)*(.53+.47*east);
 sky=mix(sky,vec3(.945,.586,.31),exp(-ds*4.88)*.726);
 return sky;
}
void mainImage(out vec4 fragColor,in vec2 fc){
 vec2 uv=fc/iResolution.xy;
 pixelAngle=.00009;
 if(uv.y>=.5){
   vec2 a=(uv-vec2(.5,.5))*vec2(TAU,PI);
   vec3 d=vec3(sin(a.x)*cos(a.y),sin(a.y),cos(a.x)*cos(a.y));
   fragColor=vec4(skyBox(d),1.);
 }else if(uv.x<.5)fragColor=terrain(unpackXZ((2.*uv-.5)*worldSize));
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

