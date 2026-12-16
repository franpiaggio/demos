// LÁCAR  |  San Martín de los Andes, Neuquén, Argentina
// Coordinates in projected metres, y up. No data files or input imagery.
const float TAU=6.283185307;
const float horizon=.658, lens=1.24, altitude=227.;
const float ASPECT=1.77777778;
const vec2 solar=vec2(.233,.789);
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
vec2 screen(vec3 p){return vec2(.5,horizon)+lens*vec2(p.x/ASPECT,p.y-altitude)/p.z;}
vec3 rayAt(vec2 uv){return vec3((uv.x-.5)*ASPECT/lens,(uv.y-horizon)/lens,1.);}
float shoreX(float z){
 float a=z-1020.;
 return 13.+.263*a-.000328*a*a- .00125*sq(max(0.,z-1310.)) - 29.*blob(z,1481.,29.)+7.*blob(z,1340.,51.)+2.6*sin(z*.031)+.7*sin(.094*z);
}
float bank(float x){
 return .575-.066*st(.0,.175,.206-x)-.032*st(.164,.266,x)-.062*st(.31,.45,x);
}
vec3 daySky(vec2 uv){
 float h=uv.y-.65;vec2 q=(uv-solar)*vec2(1.62,1.);
 float dist=length(q);
 float g=bell((uv.x-.22)/.47);
 vec3 c=mix(vec3(.91,.754,.592),vec3(.216,.429,.623),st(.008,.43,h));
 c=mix(c,vec3(1.,.7,.414),g*(1.-st(.10,.298,h))*.59);
 c+=vec3(.21,.127,.033)*g*bell((h-.14)/.17);
 c+=vec3(.40,.40,.31)*exp(-8.*dist)+vec3(.26,.47,.56)*exp(-39.*dist);
 return c;
}
// The profiles run from the Andean divide to the nearer Cerro Curruhuinca.
// The light grazes the folds from the west. Noise is evaluated in slope space.
float crinkle(vec2 p){
 float a=.55, h=0.,fall=0.;
 for(int i=0;i<7;i++){
   float n=ridge(p);
   h+=a*(n-.5)/(1.+fall);
   fall+=.18*n; p=rot*p*2.09+7.13;a*=.53;
 }
 return h;
}
float rangeTop(float x,int k){
 float e=0.;
 if(k==0)e=.684+.030*blob(x,.31,.18)+.054*blob(x,.452,.088)+.021*blob(x,.10,.07);
 if(k==1)e=.648+.048*blob(x,.055,.083)+.019*blob(x,.341,.047)+.04*blob(x,.49,.09);
 if(k==2)e=.586+.101*st(.155,.414,x)+.018*sin(x*35.2)+.017*blob(x,.3,.037)-.035*blob(x,.198,.04);
 if(k==3)e=.595+.158*st(.23,.84,.38-x)+.033*blob(x,.078,.05)+.13*st(.1,.25,.2-x)-.07*st(.13,.199,x);
 if(k==4)e=.560+.104*st(.22,.41,x)+.113*blob(x,.568,.161)+.031*blob(x,.364,.041);
 if(k==5)e=.504+.075*st(.325,.397,x)+.145*st(.488,.716,x)+.062*blob(x,.445,.053)+.092*blob(x,.72,.103)+.164*blob(x,.972,.200)+.012*sin(42.*x+1.);
 float seed=float(k)*53.7+1.;
 float n=crinkle(vec2(x*(k==0?31.:17.)+.81,seed));
 float tree=(N(vec2(1543.*x,seed))-.5)*.0038;
 return e+n*(k==0?.036:.039)+.009*(fb(vec2(86.*x,seed))-.5)+tree*(k>=3?1.2:.2);
}
float crags(vec2 p){
 vec2 q=vec2(p.x-.46*p.y,p.y);
 float f=0.;
 float a=.58;
 for(int j=0;j<5;j++){
   float v=ridge(q);
   f+=a*v;
   q=mat2(.905,.425,-.425,.905)*q*2.12+21.5;a*=.51;
 }
 return f;
}
vec3 rangeColor(vec2 uv,float top,float base,int k){
 float id=float(k);
 vec2 p=uv*vec2(1.76,1.);
 float height=sat((uv.y-base)/max(.03,top-base));
 float d=top-uv.y;
 vec2 r=p*vec2(10.5,5.2)+id*23.;
 r+=vec2(fb(r*1.3),fb(r*2.+7.1))*.47;
 vec2 q=vec2(r.x+.45*sin(p.x*9.+p.y*13.+id),r.y);
 float hills=crags(q);
 float shine=sat(.49+3.42*(crags(q-vec2(.044,.012))-hills));
 float walls=crags(vec2(1.63*p.x+.42*p.y,.6*p.y)*26.+r*1.31);
 float sh=st(.18,.91,shine*.7+.62*fb(4.12*p+id));
 float mist=exp(-max(uv.y-base,0.)*14.);
 vec3 warm=vec3(1.,.589,.314);
 float sun=bell((uv.x-solar.x)/.238);
 if(k==0){
   vec3 rock=mix(vec3(.341,.410,.536),vec3(.847,.606,.489),sh);
   float snow=st(.704,.756,uv.y+.042*(walls-.52)+.068*(hills-.41)+.019*(N(p*553.)-.5));
   vec3 shade=mix(vec3(.553,.602,.694),vec3(1.,.843,.677),shine);
   vec3 c=mix(rock,shade,snow*st(.26,.34,walls+.16*shine));
   return mix(c,vec3(.838,.694,.591),.26+.28*mist)+sun*vec3(.105,.085,.065);
 }
 vec3 haze=vec3(.449,.554,.697);
 vec3 low=mix(vec3(.087,.159,.223),vec3(.034,.073,.088),sat((id-2.)/3.));
 vec3 c=low+vec3(.097,.096,.076)*hills;
 float light=st(.29,.93,sh*.63+.26*walls+.2*fb(r*.73)+.12*height);
 c+=light*vec3(.222,.147,.070);
 if(k>=3){
   float leafPatch=fb(p*63.+id*17.);
   vec2 u=vec2(1.15*p.x,p.y)*vec2(373.,279.);
   float forest=fb(u);
   float tree=.61*forest+.39*ridge(2.3*u+2.*forest);
   float fleck=st(.16,.85,.21*leafPatch+.44*walls+.55*tree);
   vec3 pigment=mix(vec3(.018,.062,.062),vec3(.162,.157,.063),st(.25,.70,leafPatch+.25*(fb(r)-.5)));
   float valley=fb(p*vec2(4.11,3.04)+.42*cos(r*.93)+.31*walls);
   float shadow=st(.31,.67,valley+.27*height-.24*u.x/746.);
   float lambert=pow(sat(.34*shine+.52*fb(r*1.19)+.26*height+.12*(tree-.5)),2.)*(.16+.84*shadow);
   vec3 woods=mix(vec3(.021,.066,.065),pigment,.72)*(.35+.95*tree);
   woods+=vec3(.393,.231,.081)*lambert*(.36+1.26*fleck);
   woods*=.52+.84*tree+.17*ridge(4.41*u);
   woods+=vec3(.03,.036,.021)*st(.4,.63,tree);
   float scars=st(.59,.717,.42*walls+.35*fb(p*vec2(24.,34.)+id)+.23*fb(p*7.))*st(.28,.75,height);
   vec3 stone=mix(vec3(.193,.168,.154),vec3(.694,.448,.256),sat(.59*shine+.39*walls));
   c=mix(woods,stone*(.49+.76*walls)*(.22+.78*shadow),scars);
   c+=vec3(.063,.043,.018)*exp(-d*142.)*(.3+shine);
 }
 float air=(k==1?.69:(k==2?.45:(k==3?.32:(k==4?.37:.094))));
 float v=air+mist*.139;
 c=mix(c,haze,v);
 c+=vec3(.225,.110,.062)*sun*(.41+air+.5*mist);
 if(k==5||k==3)c=mix(c,vec3(.78,.62,.447),.45*bell(d*868.)*shine);
 return c;
}
vec4 landscape(vec2 uv){
 float x=uv.x,y=uv.y;
 float coast=bank(x);
 vec4 water=vec4(mix(vec3(.11,.235,.241),vec3(.513,.461,.379),st(.39,.58,y)),0.);
 if(y<coast-.044)return water;
 // Each spur has a distinct waterline. The lake continues behind the
 // toes of the hills, opening narrow strips of reflected sky between them.
 vec3 color=daySky(uv);
 for(int i=0;i<min(int(iResolution.x),6);i++){
  int k=5-i;
  float base=.577;
  float a=0.;
  if(k==5){
   a=x-.301;
   if(a<0.)continue;
   base=.506-.018*st(.316,.488,x)-.014*st(.467,.576,x)-.122*st(.58,1.1,x)
        +.002*sin(118.*x)+.0013*blob(x,.365,.021)-.0043*blob(x,.43,.014);
  }
  if(k==4){
   a=x-.191;
   if(a<0.)continue;
   base=.551-.008*st(.196,.263,x)+.0018*sin(136.*x)-.005*blob(x,.307,.024);
  }
  if(k==3){
   a=.203-x;
   if(a<0.)continue;
   base=.506+.029*st(.021,.193,x)-.008*blob(x,.098,.041)+.0013*sin(192.*x);
  }
  if(k==2){
   a=x-.149;
   if(a<0.)continue;
   base=.564-.001*sin(93.*x);
  }
  if(k>1)base+=.0022*(fb(vec2(255.*x,17.*float(k)))-.5);
  if(y<base)continue;
  float top=rangeTop(x,k);
  if(k>1){
   float spur=base+(.71+float(k)*.027)*a+.014*st(.015,.046,a)+
     .005*st(.0,.023,a)*sin(200.*a)+.011*(fb(vec2(x*151.,float(k)))-.42);
   if(k==3)spur-=.015*blob(x,.158,.041)+.007*blob(x,.076,.027);
   if(k==5)top=max(top,base+.025*st(.001,.063,a)+.004*fb(vec2(x*191.,1.)));
   if(k==4)spur-=.029*blob(a,.073,.034);
   if(k==2)spur-=.011*blob(a,.036,.026);
   spur=base+(spur-base)*st(-.003,.018,a);
   top=min(top,max(base+.0005,spur));
  }
  if(y<top){
   color=rangeColor(uv,top,base,k);
   if(k>1){
     float dist=y-base;
     float trees=fb(uv*vec2(582.,291.));
     color*=1.-(.37+.24*trees)*exp(-dist*(61.+92.*trees));
     color+=vec3(.53,.423,.285)*exp(-dist*964.)*(.45+.27*trees);
   }
   return vec4(color,1.);
  }
 }
 if(y<.577)return water;
 return vec4(color,.66);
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
void caLot(vec3 ro,vec3 rd,vec2 sz,float wall,float key,float kind,vec3 light,inout float t,inout vec3 rgb){
 vec3 iv=1./(rd+mix(vec3(-1.e-8),vec3(1.e-8),greaterThanEqual(rd,vec3(0.))));
 float H=wall+7.6;
 vec3 slab=-(ro-vec3(0.,.5*H,0.))*iv,reach=vec3(sz.x,.5*H,sz.y)*abs(iv);
 vec3 a=slab-reach,b=slab+reach;
 if(max(max(a.x,a.z),max(0.,a.y))>=min(min(b.x,b.z),min(t,b.y)))return;
 float id=key*177.3+5.351;
 float roofH=min(5.9,mix(.44,.82,caSeed(id+3.))*sz.x);
 float ridge=wall+roofH,slope=roofH/sz.x;
 float eave=min(.568,min(sz.x,sz.y)*.14);
 vec4 hit=vec4(0.);
 caShell(ro,rd,iv,sz,ridge,slope,.224,eave,1.,t,hit);
 // A narrower intersecting gable, dormer or full-height wing.
 float side=rd.x<0.?1.:-1.;
 float wingZ=(caSeed(id+14.)-.5)*.85*sz.y;
 vec2 wing=vec2(min(2.41,.35*sz.y),.33*sz.x);
 vec3 wingC=vec3(side*.636*sz.x,0.,wingZ);
 float wingY=wall+.62*roofH;
 bool dormer=caSeed(id+7.)<.58||kind>.5;
 if(dormer){
  vec4 h=vec4(0.);
  caShell((ro-wingC).zyx,rd.zyx,iv.zyx,wing,wingY,.72,.178,.18,3.,t,h);
  if(h.w>0.)hit=h.zyxw;
 }
 vec3 flue=vec3(-.17*sz.x,ridge-.45,(caSeed(id+13.)-.5)*1.38*sz.y);
 if(caSeed(id+6.)<.80||kind>.5){
  caBox(ro-flue,iv,vec3(.369,1.46,.431),5.,t,hit);
  caBox(ro-flue-vec3(0.,1.46,0.),iv,vec3(.476,.113,.523),6.,t,hit);
 }
 if(hit.w==0.)return;
 vec3 p=ro+t*rd;
 vec3 n=normalize(hit.xyz);
 float left=max(0.,dot(light,n));
 float facingY=max(0.,n.y);
 float warmth=smoothstep(.0,.22,left);
 vec3 ambient=vec3(.47,.55,.65)*(.60+.40*facingY);
 vec3 direct=vec3(1.,.668,.325)*left*1.04;
 vec3 irradiance=ambient+direct;
 float roofKey=caSeed(id+2.56),varnish=caSeed(id+1.31);
 vec3 wood=mix(vec3(.28,.149,.083),vec3(.575,.33,.19),varnish);
 vec3 plaster=mix(vec3(.68,.56,.42),vec3(.95,.853,.72),varnish);
 vec3 pigment=mix(vec3(.238,.248,.275),vec3(.60,.615,.618),caSeed(id+11.));
 if(roofKey<.145)pigment=mix(vec3(.44,.095,.044),vec3(.588,.152,.081),varnish);
 else if(roofKey<.25)pigment=mix(vec3(.117,.215,.197),vec3(.295,.396,.337),varnish);
 else if(roofKey<.33)pigment=vec3(.27,.186,.164);
 if(kind>.5)pigment=vec3(.35,.235,.195);
 float houseLight=.72+.28*caSeed(id+91.);
 vec3 c;
 if(hit.w>4.5){
  c=(hit.w>5.5?vec3(.205,.19,.17):vec3(.62,.419,.285))*irradiance;
  c*=.83+.17*caSeed(floor(p.y*4.)+id);
 }else if(hit.w==2.||hit.w==4.){
  bool crossRoof=hit.w>3.;
  vec3 q=crossRoof?(p-wingC).zyx:p;
  vec2 ext=crossRoof?wing:sz;
  float d=abs(q.x);
  float seam=abs(fract(q.z*1.44)-.5);
  float rim=min(ext.x-d,ext.y-abs(q.z));
  float strip=caSeed(id+floor(q.z*1.44));
  float v=.962+.076*strip;
  c=pigment*irradiance*v;
  c*=.945+.055*smoothstep(.02,.115,seam);
  c+=vec3(.058,.069,.078)*facingY;
  // Long, gently varied highlights on folded sheet metal.
  float glint=max(0.,dot(reflect(normalize(rd),n),light));
  c+=vec3(1.,.82,.63)*(.08+.5*pow(glint,18.))*facingY*(.6+.4*strip);
  c+=vec3(.13,.115,.086)*warmth*(1.-smoothstep(.04,.18,d));
  if(!crossRoof){
   vec2 qf=p.xz-flue.xz;
   float shadow=length(qf-light.xz*clamp(dot(qf,light.xz),-3.4,0.));
   if(caSeed(id+6.)<.80||kind>.5)c*=.56+.44*smoothstep(.35,.65,shadow);
   if(dormer&&side*p.x>.12)c*=.65+.35*smoothstep(.0,.6,abs(q.z-wingZ)-wing.x);
  }
  if(facingY<.01)c=mix(.62*wood,.83*plaster,.57)*irradiance;
  else if(rim<.105)c+=vec3(.14,.13,.12);
 }else{
  bool gable=hit.w==3.;
  vec3 q=gable?(p-wingC).zyx:p;
  vec2 ext=gable?wing:sz;
  vec3 axis=gable?n.zyx:n;
  float yTop=(gable?wingY:ridge)-(gable?.72:slope)*abs(q.x);
  bool endWall=abs(axis.z)>.5;
  float halfW=endWall?ext.x:ext.y;
  float u=endWall?q.x:q.z;
  float levels=max(1.,floor(wall/3.+.23));
  float dy=wall/levels;
  float row=floor(p.y/dy),attic=step(wall,p.y);
  float center=(row+.53)*dy;
  float cols=max(1.,floor(halfW*.61));
  if(gable||attic>.5)cols=1.;
  float bay=2.*(halfW-.39)/cols;
  float cell=floor(u/bay+cols*.5);
  float x=(fract(u/bay+cols*.5)-.5)*bay;
  float y=p.y-mix(center,wall+.365*roofH,attic);
  float slat=caSeed(id+floor(p.y*4.33))-.5;
  bool timber=kind>.5||caSeed(id+41.)<.445||p.y>=wall-.12;
  c=timber?wood*(.985+.165*slat):plaster;
  if(p.y<1.1){
   vec2 rock=floor(vec2(u*1.54+.44*floor(p.y*3.),p.y*3.));
   c=vec3(.414,.385,.325)*(.75+.4*caSeed(id+dot(rock,vec2(1.,17.))));
  }
  if(halfW-abs(u)<.69||abs(fract(p.y/dy)-.5)>.464||abs(x)>.5*bay-.112)c=wood*.69;
  float soffit=smoothstep(.2,1.13,yTop-p.y);
  c*=irradiance*mix(.45,1.,soffit);
  float randomWindow=caSeed(id+cell*1.45+row*73.3+axis.x*55.+axis.z*7.);
  vec2 halfWin=vec2(min(.834,bay*.28),min(.84,.27*dy));
  if(attic>.5)halfWin*=.81;
  if(kind>.5)halfWin.x=bay*.363;
  vec2 edge=halfWin-abs(vec2(x,y));
  float inside=min(edge.x,edge.y);
  if(inside>-.115&&yTop-p.y>.32&&randomWindow>.055){
   c=wood*irradiance*.77;
   if(inside>.0){
    c=vec3(.076,.119,.145)+vec3(.085,.091,.093)*randomWindow;
    if(randomWindow>.648){
     c=mix(vec3(.92,.44,.123),vec3(1.,.835,.461),smoothstep(.61,1.,randomWindow));
     c*=.87+.13*smoothstep(.08,.38,inside);
    }
    if(abs(x)<.052||abs(y-.33)<.058)c*=.39;
   }else if(y<0.&&edge.y<.0)c=plaster*irradiance;
  }
  c*=.58+.42*smoothstep(0.,1.8,p.y);
 }
 rgb=clamp(c*houseLight,0.,1.);
}
void casa(vec3 ro,vec3 rd,vec2 sz,float wall,float key,float kind,inout float t,inout vec3 rgb){
 caLot(ro,rd,sz,wall,key,kind,vec3(-.89,.43,.23),t,rgb);
}
void casa90(vec3 ro,vec3 rd,vec2 sz,float wall,float key,float kind,inout float t,inout vec3 rgb){
 caLot(ro,rd,sz,wall,key,kind,vec3(.23,.43,.89),t,rgb);
}
// A view-oriented crown rooted in world space, with an explicit leader,
// successive whorls of needles, and clumps at two different scales.
vec3 canopy(vec2 p,float key,float cone,float shade,out float cover){
 float y=p.y;
 float x=p.x + (.5-key)*.25*y*y;
 float q=abs(x);
 float trunk=(1.-st(.024,.064,q))*(1.-st(.21,.89,y));
 float rnd=N(vec2(x*8.2+key*201.,y*22.)); 
 float detail=N(vec2(x*28.+91.,y*71.+key*247.));
 float rough=.43*rnd+.57*detail-.5;
 float r=0.;
 float shadeLeaf=0.;
 float seed=key*133.;
 if(cone>.45){
   float branch=fract(y*(9.+5.*key)+q*.95+.165*rnd+seed);
   float layer=.69+.35*exp(-branch*3.3)+.10*sin(y*43.+seed);
   r=(1.-y)*layer*(.955+.12*rnd)+rough*.237*sqrt(max(.0,1.-y));
   r*=st(.04,.22,y);shadeLeaf=.6*branch+.4*detail;
 }else{
   float w=.316+.084*key;
   float d=(y-.605)/w;
   r=sqrt(max(0.,1.-d*d))*(.866+.165*sin(18.*y+seed+x)+rough*.32);
   r+=.14*(N(vec2(x*2.7,seed+9.*y))-.47);
   shadeLeaf=.46+.33*d-.20*x+.81*rough;
 }
 float leaf=st(-.026,.035,r-q)*st(.07,.17,y);
 cover=sat(leaf+trunk);
 vec3 wood=vec3(.097,.061,.044)+.088*st(.0,.03,-x);
 vec3 dark=vec3(.018,.065,.069);
 float autumn=st(.77,.99,key)*(1.-st(.2,.73,cone));
 vec3 hue=mix(vec3(.143,.223,.095),vec3(.41,.251,.051),autumn);
 hue=mix(hue,vec3(.07,.158,.103),.58*cone);
 float sunward=st(-.37,.96,-x+.4*y+.18*shadeLeaf+.7*rough);
 float rim=st(0.,.95,1.-(r-q)*4.35)*sunward;
 float sunlit=sat(.45*shadeLeaf+.49*sunward+.52*rough);
 vec3 leafCol=mix(dark,hue,.22+.77*sunlit);
 leafCol+=vec3(.423,.235,.062)*shade*(pow(sunlit,2.75)+.37*rim);
 leafCol*=(.48+.68*sat(y+.19)+.50*rough)*(.75+.37*shade);
 return mix(wood,leafCol,leaf);
}
void arbol(vec3 ro,vec3 rd,vec2 at,float high,float span,float key,float cone,float light,inout float dist,inout vec3 col){
 vec2 v=rd.xz;
 float u=dot(at-ro.xz,v)/dot(v,v);
 if(u>dist+span||u<0.)return;
 vec3 p=ro+rd*u;
 vec2 offset=p.xz-at;
 float s=length(v);
 float x=dot(offset,vec2(v.y,-v.x))/(s*span);
 float y=p.y/high;
 if(abs(x)>1.25||y<-.015||y>1.032)return;
 float a;
 vec3 c=canopy(vec2(x,y),key,cone,light,a);
 float depth=u-.79*span*sqrt(max(0.,1.-x*x))*(1.-.33*y)/s;
 if(a>.24&&depth<dist){dist=depth;col=mix(col,c,st(.15,.75,a));}
}
vec3 hazeTown(vec3 c,vec2 p){
 float shade=fb(p*.0061+4.7);
 float warm=.58+.42*st(.37,.65,shade);
 c*=mix(vec3(.80,.91,1.07),vec3(1.13,1.01,.89),warm);
 float a=st(348.,2150.,p.y)*.46;
 return mix(c,vec3(.405,.516,.593),a)+vec3(.082,.033,.016)*st(560.,1810.,p.y);
}
// An oblique survey of the lake end of town. A small grid traversal
// limits ray intersections to the sites crossed below the tree canopy.
const mat2 axes=mat2(.913089,.407760,-.407760,.913089);
const vec2 origin=vec2(-6.,747.);
const float plot=28.;
vec2 mapTown(vec2 p){return axes*(p-origin);}
vec2 world(vec2 q){return q*axes+origin;}
float forestEdge(float x){return 1548.-211.*bell((x-314.)/231.)+.349*x+106.*sin((x+21.)*.006);}
float channel(vec2 p){return abs(p.y-1467.-.132*p.x-20.*sin(p.x*.013)-5.*sin(p.x*.048));}
bool plaza(vec2 lot){
 vec2 block=floor(lot*.25);
 return (block.x==4.&&block.y==1.)||(block.x==8.&&block.y==2.);
}
vec3 ground(vec2 p,vec2 q,float coast,float creek){
 float detail=N(p*1.5);
 vec2 d=abs(mod(q+2.*plot,4.*plot)-2.*plot);
 float road=min(d.x,d.y);
 float hall=1.-st(.0,.1,abs(q.y-112.)-8.);
 float width=4.76+hall*3.;
 float cover=fb(p*.012);
 vec3 grass=mix(vec3(.060,.11,.074),vec3(.271,.241,.103),cover);
 grass*=.71+.46*detail;
 vec3 c=grass;
 if(road<width+1.91){
   c=vec3(.344,.311,.282)*(.81+.22*detail);
   if(road>width)c=vec3(.49,.432,.356);
   if(road<.105&&fract(max(d.x,d.y)*.26)>.38)c+=.256;
   if(road<width&&road>width-1.7&&max(d.x,d.y)>10.){
     float k=hsh(floor(p/5.));
     if(k>.59)c=mix(vec3(.06,.064,.071),vec3(.73,.689,.617),st(.74,.96,k));
   }
 }
 if(road<width+4.&&max(d.x,d.y)>6.){
   vec2 lamp=vec2(road-width-.81,mod(max(d.x,d.y)+8.,24.)-12.);
   float lum=dot(lamp,lamp);
   float lit=st(.34,.67,hsh(floor((q+5.)/24.)));
   c+=vec3(1.,.475,.115)*lit*(1.26*exp(-lum*1.81)+.17*exp(-lum*.129));
 }
 if(coast<55.){
   c=mix(vec3(.068,.129,.088)*(.67+detail),c,st(49.,57.,coast));
   float w=coast-33.;
   if(abs(w)<5.8){
     c=vec3(.38,.346,.306)*(.67+.35*detail);
     if(abs(w)<.23)c+=.36;
   }
   float beach=22.+4.75*sin(p.y*.016)+3.*sin(p.y*.069)+2.4*detail;
   if(coast<beach){
     float ramp=st(.4,6.,coast);
     float wet=.03*cos(2.2*coast);
     c=mix(vec3(.25,.25,.232),vec3(.655,.548,.431),ramp)*(.838+.245*detail+wet);
   }
   c+=vec3(.32,.31,.264)*bell((coast-1.)*2.);
 }
 if(creek<7.&&d.x>7.)c=vec3(.049,.157,.196);
 return c;
}
vec4 pueblo(vec2 uv,vec4 bg){
 if(uv.y>.579||uv.x<.017)return bg;
 vec3 dw=rayAt(uv);
 float plane=-altitude/dw.y;
 vec2 pos=plane*dw.xz;
 float coast=pos.x-shoreX(pos.y);
 float maxZ=forestEdge(pos.x);
 if(coast< -65.||pos.y>maxZ*1.23||pos.y<380.)return bg;
 vec2 q=mapTown(pos);
 vec2 cityEye=mapTown(vec2(0.));
 vec2 cityDir=axes*dw.xz;
 vec3 ro=vec3(cityEye.x,altitude,cityEye.y),rd=vec3(cityDir.x,dw.y,cityDir.y);
 float riv=channel(pos);
 bool land=coast>=0.&&pos.y<maxZ;
 vec3 shade=land?ground(pos,q,coast,riv):bg.rgb;
 float best=plane;
 float enter=(altitude-34.)/(-rd.y);
 vec2 cell=floor((cityEye+cityDir*enter)/plot);
 vec2 direction=sign(cityDir);
 vec2 delta=plot/max(abs(cityDir),vec2(.0000001));
 vec2 nearT=((cell+.5+.5*direction)*plot-cityEye)/cityDir;
 for(int i=0;i<min(int(iResolution.x),22);i++){
  vec2 center=(cell+.5)*plot;
  vec2 loc=world(center);
  float edge=loc.x-shoreX(loc.y);
  float river=channel(loc);
  bool park=plaza(cell);
  if(edge>13.&&loc.y<forestEdge(loc.x)+20.){
    vec3 key=seeds(cell+31.1);
    vec3 more=seeds(cell+124.94);
    vec2 b=mod(cell,4.);
    vec2 front=step(vec2(2.),b)*2.-1.;
    vec2 shift=vec2(b.x==0.?3.25:(b.x==3.?-3.25:0.),b.y==0.?3.25:(b.y==3.?-3.25:0.));
    bool block=!park&&edge>61.&&river>11.&&more.y>.091;
    float density=st(.5,2.7,key.x+1.86*more.z);
    vec2 off=center+shift+(key.xy-.5)*3.1;
    vec2 sz=vec2(4.93+2.86*key.x,5.51+3.05*more.z);
    float wall=3.18*(1.+floor(3.44*more.x));
    if(more.y>.81){sz=vec2(8.5,9.4);wall=10.24+3.*key.x;}
    if(block){
      vec3 o=ro-vec3(off.x,0.,off.y);
      if(more.z>.56)casa(o,rd,sz,wall,key.z,0.,best,shade);
      else casa90(vec3(o.z,o.y,-o.x),vec3(rd.z,rd.y,-rd.x),sz,wall,key.z,0.,best,shade);
      vec2 sh=q-off;
      if(land&&best==plane&&abs(sh.y+.11*sh.x)<sz.y+2.&&sh.x>0.&&sh.x<sz.x+2.*wall)shade*=vec3(.41,.51,.64);
    }
    vec2 tree=block?center-front*vec2(8.7,9.2):center+(key.xy-.5)*6.;
    float height=block?mix(8.,19.,key.y):mix(17.,32.,key.x);
    float con=block?step(.6,more.x):step(.75,key.z);
    if(edge>49.||edge<30.){
     if(river>5.){
       float span=(con>.5?.235:.35)*height;
       if(land&&best==plane&&length((q-tree-vec2(.56,-.16)*height)*vec2(.57,1.))<span)shade*=vec3(.34,.42,.64);
       arbol(ro,rd,tree,height,span,key.x,con,.35+.63*more.z,best,shade);
     }
    }
    if(!block||more.x>.55){
      tree=center+vec2(7.8,-7.9)*(key.y<.5?-1.:1.);
      arbol(ro,rd,tree,12.+14.*key.z,5.1+2.4*more.x,more.z,.11,.89,best,shade);
    }
  }
  if(min(nearT.x,nearT.y)>best)break;
  bool east=nearT.x<nearT.y;
  if(east){cell.x+=direction.x;nearT.x+=delta.x;}else{cell.y+=direction.y;nearT.y+=delta.y;}
 }
 if(!land&&best>=plane)return bg;
 float cloud=fb(best*dw.xz*.0034);
 shade*=.76+.34*st(.29,.69,cloud);
 return vec4(hazeTown(shade,best*dw.xz),1.);
}
// Port and the line of sailing dinghies off the promenade.
vec4 puerto(vec2 uv,vec4 bg){
 if(uv.y>.51||uv.y<.056||uv.x>.575||uv.x<.051)return bg;
 vec3 d=rayAt(uv);
 vec2 at=-altitude*d.xz/d.y;
 float delta=at.x-shoreX(at.y);
 if(delta>89.||delta< -315.)return bg;
 float nearZ=-altitude/d.y;
 vec3 c=bg.rgb;
 vec2 moor=vec2(-144.,619.);
 const mat2 port=mat2(.88,.475,-.475,.88);
 vec2 eye=port*(-moor);
 vec2 v=port*d.xz;
 vec3 ro=vec3(eye.x,altitude,eye.y),rd=vec3(v.x,d.y,v.y);
 // Three timber buildings, projecting eaves, terminal and boat shed.
 if(uv.y>.109&&uv.y<.311&&uv.x>.20&&uv.x<.475){
   casa(ro-vec3(13.,0.,-49.),rd,vec2(7.,20.6),5.1,.762,1.,nearZ,c);
   casa(ro-vec3(12.,0.,-9.),rd,vec2(7.8,16.9),6.8,.878,1.,nearZ,c);
   casa(ro-vec3(13.,0.,33.),rd,vec2(6.8,21.9),4.2,.526,1.,nearZ,c);
   casa(ro-vec3(10.,0.,73.),rd,vec2(5.7,12.),4.,.336,1.,nearZ,c);
 }
 vec2 p=eye+v*((2.12-altitude)/d.y);
 float x=p.x,y=p.y;
 float dock=max(max(-100.-x,x-5.),abs(y)-2.28);
 float arm=max(abs(x+94.)-5.9,max(-42.-y,y-28.));
 float quay=min(dock,arm);
 float inner=arm<dock?abs(x+94.)-5.9:abs(y)-2.28;
 if(quay<.04){
    vec3 slats=vec3(.57,.472,.37)*(.78+.33*hsh(floor(vec2(x,y)*2.)));
    if(inner>-.45)slats=vec3(.88,.852,.715);
    return vec4(slats,1.);
 }
 if(min(max(abs(y+2.35)-.7,abs(x+45.)-39.),max(abs(x+100.)-.75,abs(y+7.)-35.))<0.)
    return vec4(.12,.135,.133,1.);
 if(x<2.&&x> -88.){
   float f=abs(fract((x-.47)*.126)-.5)*7.94;
   if(abs(abs(y)-2.1)<.4||((abs(y-3.35)<2.&&f<.26)))return vec4(.86,.86,.825,1.);
 }
 if(nearZ< -altitude/d.y)return vec4(c,1.);
 // The excursion boat alongside the pier.
 if(abs(x+108.)<12.&&abs(y+5.)<26.){
    vec2 q=p+vec2(107.,6.);
    float keel=max(abs(q.x)-5.+.011*q.y*q.y,abs(q.y)-19.);
    if(keel<0.){
      vec3 hull=vec3(.98,.941,.817);
      if(keel>-.98&&q.y< -9.)hull=vec3(.121,.161,.183);
      if(abs(q.x)<3.6&&abs(q.y)<13.3){
        if(abs(q.x)>3.||q.y< -11.)hull=vec3(.042,.092,.149);
        if(abs(q.x)<2.4&&abs(q.y)<5.)hull=vec3(.591,.143,.076);
      }
      return vec4(hull,1.);
    }
 }
 if(bg.a<.1&&delta< -22.){
  for(int i=0;i<19;i++){
   vec3 k=seeds(vec2(float(i),41.2));
   float z=722.+26.*float(i)+12.*k.x;
   vec2 place=vec2(shoreX(z)-50.-117.*k.y,z);
   vec2 a=screen(vec3(place.x,0.,place.y));
   float size=(.61+.75*k.z)*lens/z;
   vec2 b=(uv-a)*vec2(ASPECT,1.)/size;
   if(abs(b.x)>8.||b.y< -1.7||b.y>15.2)continue;
   float base=abs(b.x)*.084;
   if(length(vec2(b.x*.21,b.y-.42+base))<.84){
      vec3 hull=mix(vec3(.966,.966,.89),vec3(.64,.068,.049),step(.81,k.x));
      return vec4(mix(vec3(.12,.136,.175),hull,st(-.37,.22,b.y)),1.);
   }
   if(k.z>.24&&b.y>0.&&b.y<11.){
      if(abs(b.x+.5)<.19||abs(b.x+3.3-b.y*.254)<.095)
           return vec4(.942,.857,.766,1.);
   }
  }
 }
 // Tall poplars and coihues cast uneven shadows across the paths.
 if(at.y>505.&&at.y<1490.&&delta>0.){
   float t0=nearZ;
   for(int j=0;j<11;j++){
     float n=floor(at.y/15.)-float(j);
     vec3 k=seeds(vec2(n,8.));
     float z=15.*n+4.+7.*k.x;
     if(z<486.||z>1443.||k.z<.11)continue;
     float x=shoreX(z)+((k.y<.46&&z>720.)?21.:43.)+6.*k.x;
     float height=10.+16.*k.y;
     float width=k.z>.72?height*.18:height*.36;
     arbol(vec3(0.,altitude,0.),d,vec2(x,z),height,width,k.x,.16,.82,t0,c);
   }
   if(t0<nearZ)return vec4(hazeTown(c,at),1.);
 }
 return bg;
}
// Alpha carries a material tag: water 0, sky 0.66 and opaque terrain 1.
void mainImage(out vec4 color,in vec2 fc){
 vec2 uv=fc/iResolution.xy;
 vec4 base=landscape(uv);
 color=puerto(uv,pueblo(uv,base));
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
