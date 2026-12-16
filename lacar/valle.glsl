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

// Exposure is stored in perceptual RGB. The star sizes here are angular.
const vec2 luna=vec2(-.412,.325);
vec3 cluster(vec2 a, float freq,float threshold,float rad){
 vec2 p=a*freq;
 vec2 cell=floor(p);
 vec3 k=seeds(cell+freq);
 if(k.z<threshold)return vec3(0.);
 vec2 q=(fract(p)-.17-.66*k.xy)/freq;
 float d=dot(q,q);
 float f=sat((k.z-threshold)/(1.-threshold));
 float r=rad*(.45+.63*f*f);
 float core=exp(-d/(r*r));
 float glow=exp(-d/(r*r*14.));
 vec3 tint=mix(vec3(.51,.72,1.),vec3(1.,.848,.65),k.x);
 return tint*(core*1.65+glow*.126)*(.17+1.2*f*f*f);
}
float dust(vec2 p){
 float f=0.,a=.52;
 for(int i=0;i<8;i++){
   f+=a*N(p);p=rot*p*2.17+33.;a*=.535;
 }
 return f;
}
vec3 heavens(vec2 a){
 float h=max(0.,a.y);
 float last=bell((a.x+.58)/.49);
 vec3 c=mix(vec3(.015,.035,.116),vec3(.058,.255,.428),exp(-3.9*h));
 c+=vec3(.378,.149,.195)*exp(-6.4*h);
 c+=vec3(.841,.262,.064)*last*exp(-6.5*h);
 c+=vec3(.264,.089,.072)*bell((h-.112)/.08)*last;
 vec2 g=vec2(a.x-.84*a.y+.274,a.y*.51+a.x*.37);
 g.x+=.142*sin(5.*g.y+1.2);
 float s=dust(g*6.+10.71);
 float fog=dust(g*vec2(35.,18.)+3.*s);
 float spots=dust(g*153.+7.*fog);
 float drift=g.x+.281*(s-.5)+.066*(fog-.5);
 float cloud=bell(drift/.23)*(.22+.78*bell((g.y-.44)/.43));
 float lane=bell((drift-.027)/.051)*st(.14,.616,s-.12+.31*fog);
 float birth=cloud*sat((.12+1.75*s-1.26*fog+.74*spots)*.965);
 float core=bell(drift/.118)*bell((g.y-.43)/.27);
 float trans=st(.11,.386,h);
 vec3 neb=mix(vec3(.241,.237,.421),vec3(.878,.584,.351),sat(.68*core+.47*s));
 c+=trans*neb*(birth*.43+.18*core)*(.27+1.1*fog)*(.67+spots)*(1.-lane*.89);
 c+=trans*vec3(.219,.034,.068)*st(.56,.752,fog+.17*spots)*cloud;
 c*=1.-.49*lane*trans;
 vec3 stars=cluster(a+34.,59.,.68,.00067)+cluster(a,136.,.842,.000514)*.71;
 stars+=cluster(a-1.4,19.,.84,.00113)*1.42;
 stars+=cluster(a-5.1,297.,.73,.00049)*(.09+1.49*birth);
 c+=stars*(.26+.89*trans)*(1.-lane*.65);
 c+=vec3(.278,.374,.423)*sat(.35+1.6*birth)*pow(hsh(floor(a*1914.)),13.)*trans;
 // Copper-edged bands of high ice cloud above the pass.
 vec2 p=a*vec2(5.,46.);
 p.y+=.69*cos(a.x*6.)+1.22*(s-.48);
 float hi=dust(p+.8*fb(p*.80));
 float cirrus=st(.47,.714,hi)*bell((h-.238)/.087);
 c=mix(c,vec3(.121,.119,.212)+vec3(1.,.418,.151)*last*(1.04-st(.19,.291,h))*(1.3-hi),cirrus*.92);
 vec2 b=(a-luna)*vec2(.95,1.);
 float d=length(b);
 float moon=.0249;
 c+=vec3(.338,.475,.597)*exp(-10.42*d)+vec3(.49,.48,.409)*exp(-46.*d);
 if(d<moon+.001){
    vec2 q=b/moon;
    float land=dust(q*3.7+.41);
    float f=sqrt(max(0.,1.-dot(q,q)));
    float maria=st(.31,.54,.62*land+.38*dust(q*1.35+10.7));
    float lit=st(-.05,.07,dot(vec3(q,f),normalize(vec3(-1.,-.61,-.353))));
    vec3 disc=vec3(.406,.519,.676)+vec3(.063,.073,.097)*(maria-.5)+.084*(land-.5);
    disc+=vec3(.596,.489,.30)*lit*(.77+.25*maria+.17*land);
    c=mix(c,disc,1.-st(moon-.00043,moon+.00039,d));
 }
 return c;
}

// Sweep rays into a folded mountain range in azimuth / depth space.
// Ridge erosion, slope snow, lee shadows and thin bands of valley haze.
float fold(vec2 p){
 float v=0.,w=.54,amp=1.;
 for(int i=0;i<7;i++){
   float n=ridge(p);
   v+=w*n*amp;
   amp=mix(.53,1.,n);
   p=rot*p*2.13+6.59;w*=.503;
 }
 return v;
}
float mountain(vec2 p){
 float x=p.x,y=p.y;
 float span=.106+.048*sin(6.*x+.3)+.124*blob(x,.38,.151)+.152*blob(x,-.085,.121)
           +.088*blob(x,-.73,.16)+.096*blob(x,.85,.091);
 float center=.54+.12*sin(12.*x)+.082*sin(23.*x+1.);
 float slope=abs(y-center);
 vec2 s=vec2(x*6.-.26*y,y*2.36);
 float spine=fold(s+vec2(16.2,7.6));
 return span-.35*slope+.222*spine-.039-.23*(1.-st(0.,.18,y))-.14*st(.82,1.,y);
}
vec3 glacier(vec2 a,vec2 p){
 float h=mountain(p);
 float dx=.0011, dz=.0028;
 vec2 d=vec2((mountain(p+vec2(dx,0.))-h)/dx,(mountain(p+vec2(0.,dz))-h)/dz);
 vec3 n=normalize(vec3(-d.x,1.,-2.22*d.y));
 vec3 light=normalize(vec3(-.917,.39,.17));
 float incidence=dot(n,light);
 float sky=sat(n.y*.77+.16);
 float shade=1.;
 for(int i=0;i<7;i++){
    float l=.006*exp2(float(i)*.91);
    float occl=mountain(p+vec2(-1.,.48)*l)-h-l*.441;
    shade=min(shade,1.-st(-.071,.14,occl/(.0005+l)));
 }
 float veins=fold(vec2(a.x*79.+a.y*35.,a.y*36.)+5.*fb(p*12.));
 float snow=st(.351,.647, .42*sky+1.43*(h-.104)+.34*veins+.17*fb(p*226.));
 vec3 rock=vec3(.051,.083,.145)*(.59+.92*veins);
 vec3 albedo=mix(rock,vec3(.405,.608,.832),snow);
 float rim=sat(incidence)*(.072+.928*shade);
 vec3 c=albedo*(.19+.41*sky+.098*incidence)+vec3(.031,.053,.092);
 c+=vec3(.791,.676,.608)*rim*(.159+snow*.78);
 float coral=st(.2,.31,h);
 c+=vec3(.461,.129,.046)*coral*rim;
 c=mix(c,vec3(.17,.258,.413),.28*p.y);
 c+=vec3(.362,.159,.133)*bell((a.x+.54)/.482)*exp(-5.*h);
 c+=vec3(.261,.332,.425)*exp(-10.*h);
 return c;
}
// Two forested headlands leave an opening on the left of the lake.
float shoulder(float x,float k){
 float a=(k<.5?.058+.144*st(-.532,.046,x)+.113*st(.674,1.27,-x)
         +.113*blob(x,.76,.205)+.08*blob(x,.024,.121)
         : .023+.084*st(-.286,.27,x)+.156*st(.481,1.,x)+.135*st(.573,1.052,-x)
         +.074*blob(x,-.12,.093)+.054*blob(x,.482,.157));
 a+=.061*(fb(vec2(x*9.,53.7*k+7.8))-.49)+.012*(N(vec2(89.*x,k))-.5);
 a+=.0082*(hsh(floor(vec2(x*1752.,k)))-.5);
 return max(.014,a);
}
vec3 treeline(vec2 a,float h,float k){
 float u=a.y/max(.024,h);
 float v=fb(a*vec2(19.,7.)+k*52.);
 float b=fb(a*82.+1.86*v);
 float needles=N(a*vec2(956.,562.));
 float woods=st(.28,.754,.48*b+.37*needles+.37*v);
 float trough=fb(a*vec2(5.,8.)+v*.82);
 vec3 c=mix(vec3(.012,.036,.059),vec3(.049,.147,.169),woods*(.31+.84*trough));
 float air=k<.5?.63:.12;
 c+=vec3(.086,.169,.32)*air;
 c+=vec3(.17,.297,.44)*(.17+.7*air)*exp(-10.*a.y);
 c+=vec3(.724,.254,.159)*bell((a.x+.53)/.476)*(.23+air)*exp(-6.84*a.y);
 c+=vec3(.074,.068,.091)*exp(-123.*(h-a.y))*(.26+.78*woods);
 float mist=fb(vec2(a.x*10.+k*32.,a.y*67.+1.35*v));
 c+=vec3(.32,.381,.537)*st(.392,.771,mist)*(.22+.56*air)*bell((u-.312)/.284);
 return c;
}
vec4 cordillera(vec2 a){
 for(int j=1;j>=0;j--){
    float k=float(j);
    float top=shoulder(a.x,k);
    if(a.y<top)return vec4(treeline(a,top,k),.73+.27*k);
 }
 float threshold=.30+.058*sin(6.*a.x+.3)+.147*blob(a.x,.38,.151)+.17*blob(a.x,-.085,.126)+.108*blob(a.x,-.73,.16)+.116*blob(a.x,.85,.091);
 if(a.y<threshold){
   float z=.016;
   for(int j=0;j<104;j++){
     if(z>1.)break;
     float gap=a.y-mountain(vec2(a.x,z));
     if(gap<=.0){
       float q=max(.0,z-.0099);
       for(int i=0;i<6;i++){
         float s=.5*(q+z);
         if(mountain(vec2(a.x,s))>=a.y)z=s;
         else q=s;
       }
       return vec4(glacier(a,vec2(a.x,z)),.45);
     }
     z+=.0099;
   }
 }
 if(a.y<.064)return vec4(vec3(.135,.158,.261)+vec3(.33,.135,.067)*bell((a.x+.5)/.29),.52);
 return vec4(heavens(a),.0);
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
    if(randomWindow>.481){
     c=mix(vec3(.92,.44,.123),vec3(1.,.835,.461),smoothstep(.61,1.,randomWindow));
     c*=.87+.13*smoothstep(.08,.38,inside);
    }
    if(abs(x)<.052||abs(y-.33)<.058)c*=.39;
   }else if(y<0.&&edge.y<.0)c=plaster*irradiance;
  }
  c*=.58+.42*smoothstep(0.,1.8,p.y);
 }
 float lightOn=st(.694,.85,c.r)*st(.185,.39,c.r-c.b);
 vec3 moonlight=vec3(.131,.262,.506)*(.23+.31*left+.74*facingY)*(.36+.73*c.r);
 rgb=clamp(mix(moonlight+.08*c,c*1.38*houseLight,lightOn),0.,1.);
}
void casa(vec3 ro,vec3 rd,vec2 sz,float wall,float key,float kind,inout float t,inout vec3 rgb){
 caLot(ro,rd,sz,wall,key,kind,vec3(-.89,.43,.23),t,rgb);
}
void casa90(vec3 ro,vec3 rd,vec2 sz,float wall,float key,float kind,inout float t,inout vec3 rgb){
 caLot(ro,rd,sz,wall,key,kind,vec3(.23,.43,.89),t,rgb);
}

// The waterfront is drawn in azimuth and elevation. Curved tiers of lots
// progress from the piers and boathouses to clearings in the forest.
vec4 costanera(vec2 a){
 float x=a.x;
 float nearCity=st(-.26,.45,x);
 float hill=.024+.036*nearCity+.082*blob(x,.64,.174)+.026*blob(x,.04,.064)+.038*blob(x,.295,.058)+.042*blob(x,1.022,.23);
 hill+=.028*(fb(vec2(x*12.,7.))-.56);
 hill*=st(-.243,-.063,x);
 float y=a.y;
 if(y<.0||y>hill+.014||x<-.246)return vec4(0.);
 float ledge=x+.019*sin(x*21.);
 vec3 color=vec3(.0);
 float alpha=0.;
 float size=.000813+.00118*nearCity;
 float busy=fb(vec2(12.*x,65.*y));
 if(y<hill+.00085){
   float woods=fb(a*vec2(581.,217.));
   color=vec3(.013,.036,.079)+vec3(.059,.085,.112)*woods;
   color+=vec3(.143,.051,.029)*busy*exp(-7.08*y);
   alpha=1.;
 }
 for(int i=0;i<23;i++){
   float j=float(i);
   float d=.032*j+.00059*j*j;
   float base=.0027+.137*d*d+.019*d+.003*cos(x*26.+d)*d;
   float unit=size/(1.+2.93*d);
   float height=(y-base)/unit;
   if(height< -1.15||height>25.)continue;
   float phaseX=(x*(1.1-.54*nearCity)+.068*st(.17,.52,x))*(1.+2.93*d)/.0332+j*.36;
   float lot=floor(phaseX);
   vec3 seed=seeds(vec2(lot,j)+74.);
   vec3 more=seeds(vec2(lot,j)+127.);
   float dx=(fract(phaseX)-.5)*26.3;
   float localHill=hill-(.025+.127*seed.y)*unit*18.;
   bool terminal=j<.5&&x>.118&&x<.242;
   float k=terminal?1.:0.;
   if(base>localHill||x<-.22)continue;
   if((seed.z<.245||more.x>.71||j<1.||y>hill)&&!terminal){
     float h=10.+14.*seed.y;
     float r=abs(dx+.62*sin(j+lot));
     float f=sat((h-height)/h);
     float g=.41+.53*N(vec2(dx*1.69,height*2.29))+.15*sin(4.*height+r);
     float crown=(more.y>.51?7.8*pow(f,.64):6.2*sqrt(max(0.,1.-sq((f-.42)/.412))))*g;
     if((r<crown||r<.51)&&height<h&&height>-.5){
       color=vec3(.006,.019,.033)+vec3(.028,.056,.081)*g*(.55+.49*seed.x);
       color+=vec3(.191,.073,.015)*g*exp(-.067*sq(4.-height))*(.3+.71*seed.z);
       alpha=1.;break;
     }
     continue;
   }
   float dd=.187*seed.x+.12+.26*sin(x*8.62);
   vec3 rd=normalize(vec3(dd,-.079,1.));
   vec3 ro=vec3(dx,height,0.)-rd*61.;
   vec2 dim=vec2(6.7+3.5*more.z,6.2+1.21*seed.z);
   float best=1000.;
   vec3 paint=vec3(.0);
   float floors=terminal?2.:(1.+floor(4.6*more.y));
   casa(ro,rd,dim,3.3*floors,seed.y,k,best,paint);
   if(best<999.){
      color=paint;
      color+=vec3(.17,.046,.005)*seed.x*bell((height-1.72)/3.);
      color+=vec3(.048,.061,.093)*d;
      alpha=1.;break;
   }
 }
 if(y<hill&&x>-.21){
   vec2 b=vec2(1.08*ledge,y);
   float stripe=b.y+.009*sin(b.x*12.3);
   vec2 local=vec2(b.x*98.+11.*b.y,stripe*116.);
   vec3 rand=seeds(floor(local)+5.);
   vec2 p=fract(local)-.5-(rand.xy-.5)*.51;
   float sizeLamp=.05+.134*rand.z;
   float d=length(p);
   float lamp=bell(d/sizeLamp)*1.31+.26*bell(d/(sizeLamp*2.9));
   float streets=st(.28,.68,busy+.37*rand.x);
   if(rand.y>.43&&y>.013)color+=mix(vec3(1.,.455,.143),vec3(1.,.838,.58),rand.x)*streets*lamp;
   color+=vec3(.131,.051,.017)*st(.48,.67,busy);
 }
 if(y<.018&&x>-.161){
   float width=.021;
   float r=(x+.207)/width;
   vec3 z=seeds(vec2(floor(r),11.));
   float h=.0068+.003*z.x;
   float b=abs(fract(r)-.5)*width;
   float dist=length(vec2(b,y-h));
   if(y<.0023){color=vec3(.144,.102,.093);alpha=1.;}
   if(y<h&&b<.00031){color=vec3(.051,.043,.04);alpha=1.;}
   float glow=.39*bell(dist/.0044)+1.87*bell(dist/.00105);
   color+=mix(vec3(1.,.553,.174),vec3(.934,.889,1.),step(.874,z.z))*glow*(.66+.43*z.y);
   color+=vec3(.42,.19,.042)*bell(b/.005)*bell((y-.002)/.003);
   alpha=max(alpha,sat(3.*glow));
 }
 return vec4(color,alpha);
}

// Austrocedrus. Coordinates in tree heights, looking through the foliage.
float cpSpine(float y,float key){
 float u=clamp(y/.97,0.,1.);
 return u*(1.-u)*(.041*sin(5.*u+key)+.014*sin(13.*u+1.7*key)+.005*sin(33.*u+key));
}
// A tapered shoot. At this scale fine twigs are narrower than a pixel.
void cpMark(vec2 p,vec2 a,vec2 b,float ra,float rb,float tone,inout vec2 ink){
 vec2 v=b-a;
 float t=sat(dot(p-a,v)/max(dot(v,v),1.e-10));
 vec2 d=p-a-v*t;
 float r=mix(ra,rb,t);
 float sd=length(d)-r;
 if(sd>.0011)return;
 float cover=1.-st(-.0011,.0011,sd);
 float light=sat(dot(d,vec2(-.72,.69))/max(.0006,r));
 float glint=tone*(.15+.85*light*light)*st(-.002,.0001,sd);
 ink=vec2(max(ink.x,cover),max(ink.y,glint*cover));
}
vec2 cpShoot(float u,float w,float rise,float sag,float side){
 return vec2(side*w*u,w*(rise*u-sag*u*(1.-u)));
}
vec4 pine(vec2 uv,float seed){
 vec2 p=vec2(.55*(uv.x-.5),uv.y);
 float h=p.y;
 if(h<0.||h>.99)return vec4(0.);
 float key=1.8+seed*45.31;
 vec3 form=seeds(vec2(key,3.13));
 float ground=.128+.129*form.z;
 float crown=.97-ground;
 float width=.189+.039*form.x;
 float shaft=cpSpine(h,key);
 float barkN=N(p*vec2(113.,178.)+key);
 float dx=p.x-shaft;
 float r=(.0118+.003*form.y)*max(0.,1.-h/.975)+.00042+.008*bell(h*42.);
 r*=.946+.11*barkN;
 float trunk=(1.-st(-.00083,.00083,abs(dx)-r))*(1.-st(.967,.973,h));
 vec2 ink=vec2(trunk,trunk*st(.47,.97,-dx/r)*(.3+.4*barkN));
 // Wind-pruned limbs under the crown.
 for(int i=0;i<9;i++){
  vec3 k=seeds(vec2(key,24.4+float(i)));
  float y=.05+(.08+ground)*k.z;
  float side=k.y>.5?1.:-1.;
  vec2 a=vec2(cpSpine(y,key),y);
  vec2 b=a+vec2(side*(.012+.035*k.x),.043*(k.y*2.-1.));
  cpMark(p,a,b,.00238,.0005,.16,ink);
  cpMark(p,mix(a,b,.7),b+vec2(.011*side,.016*k.x),.0008,.00019,.28,ink);
 }
 // Alternating boughs. Each one has its own bend, reach and missing fans.
 for(int i=0;i<65;i++){
  float id=float(i);
  vec3 rand=seeds(vec2(id+4.72,key));
  float tier=floor(id/3.);
  float u=(tier*3.+1.34+2.88*(rand.z-.5))/65.;
  u=clamp(u,.002,.996);
  float y=ground+crown*u;
  if(abs(p.y-y)>.236)continue;
  float side=i%3==2?(rand.x<.53?1.:-1.):(i%3==0?1.:-1.);
  vec2 root=vec2(cpSpine(y,key),y);
  float span=width*(.63+.37*rand.x)*pow(1.-u,.704)*(.68+.32*st(.0,.22,u));
  vec3 bend=seeds(vec2(key+3.89,id+1.));
  if(bend.x<.19&&u<.65)span*=.24+.39*rand.y;
  float reach=span*(.64+.33*st(.12,.79,rand.x));
  if(i%3==2)reach*=.18+.38*bend.z;
  float slope=-.275+.65*rand.y+.74*u+.47*u*u;
  float sag=.18+.5*bend.z;
  vec2 tip=cpShoot(1.,reach,slope,sag,side);
  vec2 q=p-root;
  if(q.x*side<-.074||q.x*side>reach+span*.46+.009)continue;
  if(q.y<min(0.,tip.y)-span*.52-.004||q.y>max(tip.y,0.)+span*.73+.004)continue;
  float thick=.0031*sqrt(1.-u)+.00029;
  float light=(.47+.53*rand.y)*(side<0.?1.:.7);
  vec2 a=root;
  for(int j=0;j<11;j++){
   float stepB=float(j);
   float t=(stepB+1.)/11.;
   vec3 twig=seeds(vec2(id*12.31+stepB,key+.47));
   vec2 b=root+cpShoot(t,reach,slope,sag,side);
   b.y+=span*.038*(twig.z-.5);
   cpMark(p,a,b,thick*(1.09-t)+.00014,thick*(1.-t)+.00014,.46*light,ink);
   a=b;
   if(t<.09+.19*bend.y&&u<.5&&i%3!=2)continue;
   float len=span*(.17+.257*twig.x)*(1.07-.51*t);
   if(length(p-b)>len*1.59+.005)continue;
   float ang=(j%3==0?-.68:.78)+1.13*(twig.y-.5)+.41*slope;
   if(i%3==2)ang+=1.19;
   vec2 axis=vec2(side*cos(ang),sin(ang));
   vec2 perp=vec2(-axis.y,axis.x)*side;
   vec2 head=b+len*(axis+vec2(-.14*side,.23));
   cpMark(p,b,head,.00142*(1.-u*.57),.00031,light,ink);
   // Flattened sprays of scale leaves branch from both sides of every twig.
   for(int k=0;k<9;k++){
    float v=(float(k)+1.)*.1;
    vec3 bud=seeds(vec2(id+stepB*61.71,float(k)+key*2.));
    float hand=k%2==0?1.:-1.;
    vec2 x=mix(b,head,v);
    float l=len*(.27+.34*bud.y)*(1.-.66*v);
    vec2 leaf=x+l*(axis*.59+perp*hand*(.54+.48*bud.x)+vec2(0.,.25));
    if(length(p-x)>l*1.62+.003)continue;
    float size=.00061+.0024*min(1.,l*71.);
    float tint=(.46+.54*bud.z)*light;
    cpMark(p,x,leaf,size,.00023,tint,ink);
    vec2 off=perp*hand*(.23+.36*bud.x)*l;
    cpMark(p,mix(x,leaf,.51),leaf+off,size*.67,.00019,tint,ink);
    cpMark(p,mix(x,leaf,.35),leaf-off,size*.63,.00019,tint,ink);
   }
  }
 }
 if(ink.x<=0.)return vec4(0.);
 float holes=N(p*vec2(343.,475.)+key);
 vec3 base=vec3(.012,.025,.043)*(.77+.28*holes);
 vec3 moon=vec3(.044,.136,.181)*(.42+.58*holes);
 return vec4(base*ink.x+moon*ink.y,ink.x);
}

// At the mooring. All dimensions below are in fractions of the vessel's length.
// Premultiplied strokes preserve the fine shrouds through atlas minification.
void yaPaint(inout vec4 c,vec3 dye,float weight){
 c=mix(c,vec4(dye,1.),sat(weight));
}
float yaEdge(float d){return 1.-st(-.0014,.0014,d);}
float yaRope(vec2 p,vec2 a,vec2 b,float w){
 float d=lineD(p,a,b);
 return sat((w+.00118-d)*423.)*min(1.,w*1220.);
}
float yaSheer(float x){
 return .117+.101*sq(x-.60)+.0015*x;
}
vec4 yacht(vec2 uv,float seed){
 vec2 p=uv;
 float x=p.x,y=p.y;
 vec4 c=vec4(0.);
 vec3 metal=vec3(.44,.57,.67);
 vec3 rim=vec3(.76,.87,.92);
 vec3 blue=vec3(.045,.094,.139);
 vec3 black=vec3(.012,.024,.043);
 vec3 amber=vec3(1.,.563,.178);
 if(y<.033||y>.996||x<.003||x>.997)return c;
 // Furled headsail, backstay, halyards and a mast with a gentle aft rake.
 float mx=.428+.028*(y-.16);
 vec2 head=vec2(.4503,.958);
 if(y>.107){
  yaPaint(c,metal*.64,yaRope(p,head,vec2(.936,.149),.00087));
  yaPaint(c,metal*.59,yaRope(p,head,vec2(.698,.262),.00074));
  yaPaint(c,metal*.64,yaRope(p,vec2(.447,.857),vec2(.298,.139),.0009));
  float foil=lineD(p,vec2(.045,.157),vec2(.449,.917));
  float roll=.0032+.00166*st(.60,.725,1.-y)+.00055*sin(y*179.);
  float sun=sat((y-.157-(x-.045)*1.881)*73.);
  vec3 canvas=mix(vec3(.107,.157,.206),vec3(.468,.567,.638),sun);
  yaPaint(c,canvas*(.95+.05*sin(y*237.)),yaEdge(foil-roll));
  yaPaint(c,metal*.51,yaRope(p,vec2(.458,.944),vec2(.444,.166),.001));
  for(int i=0;i<2;i++){
   float f=float(i);
   float a=.482+.247*f;
   vec2 base=vec2(.428+.028*(a-.16),a);
   vec2 saddle=base+vec2(.063-.017*f,.004);
   vec2 farEnd=base-vec2(.052-.015*f,.004);
   yaPaint(c,metal,yaRope(p,farEnd,saddle,.00174-.0003*f));
   yaPaint(c,blue,yaRope(p,saddle,i==0?vec2(.457,.16):vec2(.500016,.486),.00092));
   yaPaint(c,metal*.70,yaRope(p,farEnd,i==0?vec2(.408,.166):vec2(.385016,.478),.00091));
   if(i==1){
    yaPaint(c,metal*.73,yaRope(p,saddle,head,.00095));
    yaPaint(c,metal*.55,yaRope(p,farEnd,head,.00093));
   }
  }
  // Cylindrical spar with a highlight on its port edge and track in shade.
  float mr=.0073-.0034*y;
  vec3 mast=metal*(.38+.42*st(-.006,.005,mx-x))+.51*rim*bell((x-mx+.49*mr)/.0019);
  mast*=1.-.38*st(.43,.83,(x-mx)/mr);
  yaPaint(c,mast,yaEdge(max(abs(x-mx)-mr,max(y-.962,.154-y))));
  yaPaint(c,metal*.59,yaRope(p,head,head+vec2(.001,.028),.00086));
  yaPaint(c,metal,yaRope(p,head-vec2(.011,.006),head+vec2(.014,-.005),.00167));
  yaPaint(c,blue,yaRope(p,vec2(.414,.158),vec2(.441,.89),.001));
  vec2 mastLamp=head+vec2(-.004,.008);
  float r=length(p-mastLamp);
  vec3 lamp=fract(seed*.764+.169)<.58?vec3(1.,.12,.055):vec3(.089,.896,.53);
  yaPaint(c,lamp,.33*bell(r/.013)+.67*bell(r/.0057));
  yaPaint(c,mix(lamp,vec3(1.),.58),yaEdge(r-.0025));
 }
 if(y>.31){
  yaPaint(c,metal*.75,yaRope(p,vec2(.441,.632),vec2(.346,.132),.00093));
  yaPaint(c,metal*.68,yaRope(p,vec2(.500016,.486),vec2(.535,.119),.00103));
  return c;
 }
 // Raised stern rail, lifebuoy, wheel and bimini frame.
 float deck=yaSheer(x);
 yaPaint(c,metal,yaRope(p,vec2(.742,.132),vec2(.768,.205),.0016));
 yaPaint(c,metal*.68,yaRope(p,vec2(.794,.13),vec2(.768,.205),.0013));
 yaPaint(c,metal,yaRope(p,vec2(.712,.141),vec2(.737,.199),.00156));
 yaPaint(c,blue,yaRope(p,vec2(.727,.201),vec2(.781,.207),.0054));
 yaPaint(c,metal*.64,yaRope(p,vec2(.806,.122),vec2(.814,.15),.0031));
 yaPaint(c,metal,yaEdge(abs(length((p-vec2(.815,.157))*vec2(1.57,1.))-.0217)-.0016));
 yaPaint(c,metal*.8,yaRope(p,vec2(.838,.166),vec2(.969,.183),.00143));
 yaPaint(c,metal*.83,yaRope(p,vec2(.963,.126),vec2(.969,.183),.002));
 yaPaint(c,metal*.82,yaRope(p,vec2(.911,.154),vec2(.917,.221),.0018));
 yaPaint(c,vec3(.637,.19,.10),yaEdge(abs(length(p-vec2(.939,.157))-.014)-.0041));
 // Fibreglass hull. The near transom is foreshortened. Both paint and
 // gunwale follow the sheer line instead of extending straight across.
 float dry=.04+.005*sq(2.*x-1.)+.018*st(.791,.915,x);
 float yHull=(y-dry)/max(.025,deck-dry);
 float prow=.019+.58*(.15-y)+.018*bell((y-.043)/.022);
 float stern=.962-.62*(.14-y)-.017*st(.03,.113,.136-y);
 float endX=.877+.48*(y-.085);
 float hull=max(max(prow-x,x-stern),max(dry-y,y-deck-.015*st(.83,.95,x)));
 if(hull<.002){
  float cool=.26+.38*st(.02,.87,yHull)+.25*blob(yHull,.77,.31);
  cool*=.42+.57*blob(x,.224,.314)+.15*blob(x,.73,.127);
  cool*=1.-.51*st(endX-.013,endX+.03,x);
  vec3 paint=cool*vec3(.72,.829,.925);
  paint+=vec3(.036,.080,.125)*blob(yHull,.247,.098);
  paint+=rim*.19*blob(x,.124,.057)*blob(yHull,.739,.123);
  paint+=amber*.09*blob(x,.511,.147)*st(.39,1.,yHull);
  paint*=.962+.038*N(vec2(x*179.,y*694.));
  paint=mix(paint,vec3(.032,.105,.168),.86*yaEdge(abs(yHull-.135)*.073-.0039));
  paint=mix(paint,blue,yaEdge(abs(deck-y-.0086)-.0033));
  paint=mix(paint,rim*(.34+.58*blob(x,.141,.354)),yaEdge(abs(y-deck)-.0025));
  paint*=.38+.62*st(0.,.007,y-dry);
  yaPaint(c,paint,yaEdge(hull));
  for(int i=0;i<3;i++){
   float at=.325+.123*float(i);
   float port=length((p-vec2(at,yaSheer(at)-.027))*vec2(.54,1.));
   yaPaint(c,metal,yaEdge(port-.0071));
   yaPaint(c,blue*.72,yaEdge(port-.0055));
  }
 }
 if(y>.106){
  // Low coachroof, varnished trim, glazed ports and illuminated saloon.
  float roofY=.184-.29*sq(x-.55);
  float cabin=max(max(.257+.96*(y-.136)-x,x-.725+.43*(y-.134)),max(deck-.001-y,y-roofY));
  float lit=blob(x,.508,.13);
  yaPaint(c,vec3(.27,.337,.40)+amber*.34*lit,yaEdge(cabin));
  if(cabin<.002){
   float wtop=roofY-.013;
   float xo=(x-.313-.38*(y-.14))/.074;
   float pane=max(abs(fract(xo)-.5)*.074-.029,abs(y-wtop+.012)-.0115);
   pane=max(pane,max(-xo,xo-5.)*.074);
   float iv=floor(xo);
   float intensity=.42+.58*fract(.78*seed+.719*iv);
   yaPaint(c,black,yaEdge(pane-.0031));
   vec3 glass=mix(vec3(.058,.098,.14),vec3(1.,.669,.273),intensity);
   glass+=vec3(.24,.162,.09)*st(wtop-.018,wtop-.003,y);
   yaPaint(c,glass,yaEdge(pane));
   yaPaint(c,rim*(.62+.26*lit),yaEdge(abs(y-roofY+.002)-.0026));
   yaPaint(c,vec3(.168,.088,.051),yaEdge(abs(y-deck-.007)-.003));
  }
  // Furled mainsail over the boom. Clipped straps and little folds.
  float axis=.236+.033*(x-.428);
  float q=sat((x-.439)/.32);
  yaPaint(c,metal*.79,yaRope(p,vec2(.427,.234),vec2(.777,.246),.0043));
  yaPaint(c,blue,yaRope(p,vec2(.438,.183),vec2(.602,.237),.0022));
  yaPaint(c,metal*.79,yaRope(p,vec2(.681,.131),vec2(.708,.244),.0021));
  float fold=N(vec2(x*67.,seed+4.));
  float thick=(1.-.55*q)*(.038+.011*fold);
  float z=(y-axis)/thick;
  float bundle=max(max(.435-x,x-.763),max(axis-y,y-axis-thick));
  vec3 sail=mix(vec3(.055,.087,.138),vec3(.284,.390,.486),st(.39,.964,z));
  sail*=.76+.35*fold+.08*sin(287.*x+z*2.);
  sail*=.30+.70*st(.002,.005,abs(fract(13.2*x)-.65)/13.2);
  yaPaint(c,sail,yaEdge(bundle));
  yaPaint(c,blue,yaRope(p,vec2(.056,.151),vec2(.215,.136),.0054));
  // Rod rigging and lifelines, foreground.
  yaPaint(c,metal*.75,yaRope(p,vec2(.441,.632),vec2(.346,.132),.00093));
  yaPaint(c,metal*.68,yaRope(p,vec2(.500016,.486),vec2(.535,.119),.00103));
  for(int i=0;i<=8;i++){
   float at=.048+.108*float(i);
   float ht=yaSheer(at);
   yaPaint(c,metal*.78,yaRope(p,vec2(at,ht),vec2(at-.003,ht+.049),.00109));
  }
  float wire=deck+.047+.003*cos(58.17*(x-.048));
  yaPaint(c,metal*.89,yaEdge(max(max(.045-x,x-.94),abs(y-wire)-.00089)));
  yaPaint(c,metal,yaRope(p,vec2(.044,.198),vec2(.027,.147),.00194));
  yaPaint(c,metal*.65,yaRope(p,vec2(.916,.180),vec2(.929,.123),.0021));
 }
 // Fenders in front of the hull and a warm leak from the companionway.
 for(int j=0;j<3;j++){
  float tx=.633+.028*float(j)+.121*step(1.5,float(j));
  float yy=yaSheer(tx);
  yaPaint(c,metal,yaRope(p,vec2(tx,yy+.04),vec2(tx-.007,yy-.011),.0011));
  yaPaint(c,blue,yaRope(p,vec2(tx-.003,yy-.005),vec2(tx-.006,yy-.033),.0092));
  yaPaint(c,mix(blue,rim*.7,blob(x,tx-.009,.005)),yaRope(p,vec2(tx-.003,yy-.005),vec2(tx-.006,yy-.033),.0079));
 }
 c.rgb+=c.a*vec3(.278,.129,.037)*blob(x,.53,.193)*blob(y,.15,.032);
 c.rgb=min(c.rgb,vec3(c.a));
 return c;
}

// All imagery below is computed locally. The 4:3 render target holds
// mountain and sky radiance, three tree profiles, sailboats and town.
void mainImage(out vec4 c, in vec2 fc){
 vec2 uv=fc/iResolution.xy;
 if(uv.y>=1./3.){
  vec2 a=vec2((uv.x-.5)*2.56,(uv.y-1./3.)*1.92);
  c=cordillera(a);
 }else if(uv.y<1./6.){
  c=costanera(vec2(uv.x*1.632-.32,uv.y*1.224-.009));
 }else{
  float h=6.*uv.y-1.;
  if(uv.x<.4125){
    float id=uv.x/.06875;
    c=pine(vec2(fract(id),h),fract(.182+.619*floor(id)));
  }else if(uv.x<.6625){
    float id=(uv.x-.4125)*8.;
    c=yacht(vec2(fract(id),h),id>1.?.91:.312);
  }else{
    vec2 p=vec2((uv.x-.6625)/.3375,h);
    c=vec4(fb(p*vec2(47.,13.)),fb(p*vec2(40.,80.)+11.1),N(p*vec2(442.,264.)),N(p*vec2(194.,110.)));
  }
 }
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

