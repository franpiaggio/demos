// SURCO. A spiral, seen from inside. Coordinates on the deck in mm.
// Shadertoy Image pass. No channels. One camera and one continuous timeline.
// @render time=37.6
// STUDY 1 plays the breakdown from screen coordinates to the full assembly.
#ifndef STUDY
#define STUDY 0
#endif
#if STUDY
float elapsed,lift;
vec3 normalMap(vec3 n){vec3 v=.5+.5*n;return .83*v*v+.005;}
#endif
// CINEMA 0: interactive. CINEMA 1: multisample the aperture and shutter.
#ifndef CINEMA
#define CINEMA 0
#endif
const float PIv=3.14159265359, TAU=6.28318530718;
const vec3 tip=vec3(107.,0.,33.);
const float pitch=.132;
const vec3 tungsten=vec3(1.,.535,.218), skyBlue=vec3(.34,.62,1.);
float t,px,spin,zoom;
vec2 tangent,radial;
float sat(float x){return clamp(x,0.,1.);}
float sq(float x){return x*x;}
float pulse(float x){return exp(-x*x);}
float s(float a,float b,float x){return smoothstep(a,b,x);}
float band(float a,float b,float e,float x){return s(a-e,a+e,x)*(1.-s(b-e,b+e,x));}
mat2 turn(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
float h2(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float vn(vec2 p){
 vec2 a=floor(p),u=fract(p);u=u*u*(3.-2.*u);
 return mix(mix(h2(a),h2(a+vec2(1,0)),u.x),mix(h2(a+vec2(0,1)),h2(a+1.),u.x),u.y);
}
float ridged(vec2 p){
 float f=0.;
 for(int i=0;i<4;i++){
  f+=abs(vn(p)-.5)*exp2(-float(i));
  p=mat2(1.5,-1.37,1.37,1.5)*p+13.5;
 }
 return f;
}
vec3 fromLocal(vec3 p){vec2 q=p.x*radial+p.z*tangent;return vec3(q.x,p.y,q.y);}
vec3 toLocal(vec3 d){return vec3(dot(d.xz,radial),d.y,dot(d.xz,tangent));}
float lineD(vec2 p,vec2 a,vec2 b){
 vec2 e=b-a;
 return length(p-a-e*sat(dot(p-a,e)/dot(e,e)));
}

// The foreground is the vinyl itself. Work in groove pitches close to
// the stylus to keep sub-millimetre intersections numerically stable.
float wave(float z){
 return (.026+.23*s(2.,5.2,z))*sin(z*1.063)+(.008+.028*s(3.,6.,z))*sin(z*2.39)+.004*sin(z*4.93);
}
float groundH(vec2 q){
 float u=q.x+.000589*q.y*q.y-wave(q.y)*exp(-.07*q.x*q.x);
 float f=abs(fract(u+.5)-.5);
 float side=sqrt(f*f+.00028)-.01673;
 float lip=.485-.052*pulse(9.*(f-.50));
 float section=.5*(side+lip-sqrt(sq(side-lip)+.00068));
 float height=1.50*section;
 float wear=.034*vn(vec2(8.7*q.x,2.26*q.y))+.015*vn(q*vec2(19.,14.));
 height+=s(.06,.36,side)*(wear-.021+.17*(vn(q*vec2(4.7,3.31))-.35)*s(2.6,6.,q.y));
#if STUDY
 height*=.015+.985*s(4.17,5.55,elapsed);
#endif
 return height;
}
// Reflection of the same two strip lights seen on the rest of the disc.
vec3 grooveSkin(vec3 p,vec3 d,vec3 n,float dist){
 float q=p.y+.018*sin(p.z*3.6)+.007*vn(p.xz*9.);
 vec2 uv=vec2(p.z+.23*p.x,q);
 float under=vn(uv*vec2(6.8,13.));
 float cut=vn(uv*vec2(.3,71.)+.12*under);
 float fibre=vn(uv*vec2(8.,194.)+.5*under);
 float pits=vn(p.xz*vec2(73.,104.));
 float carve=.23*(cut-.52)+.154*(under-.48)+.09*(fibre-.5);
 vec3 nn=normalize(n+vec3(.36*carve,carve,.063*(pits-.48)));
 vec3 r=reflect(d,nn);
 float grazing=pow(1.-sat(-dot(d,nn)),4.);
 float oc=.33+.67*s(.001,.54,p.y);
 vec3 upper=vec3(.51,.694,1.);
 vec3 copper=vec3(1.,.525,.23);
 float a=dot(r,normalize(vec3(-.82,.69,-.31)));
 float b=dot(r,normalize(vec3(.68,.77,-.39)));
 float edge=s(.43,.673,p.y);
 float gloss=.52+.48*under;
 vec3 coat=.045*upper+.047*copper*s(-.8,.8,r.x);
 coat+=copper*(.14*pulse((r.x-.14)*4.9)+.98*pulse((r.x-.26)*15.))*s(-.27,.78,r.y);
 coat+=upper*(.27*pulse((r.x+.54)*6.8)+1.18*pulse((r.x+.52)*31.));
 coat+=copper*(.36*pulse((r.y-.46-.4*r.x)*6.)+.53*pulse((r.y-.46-.4*r.x)*31.));
 coat+=vec3(.96,.876,.69)*(.83*pow(sat(a),25.)+.63*pow(sat(b),11.));
 vec3 col=vec3(.004,.005,.007)+coat*(.09+.46*grazing)*gloss;
 col+=edge*(.032*upper+.069*copper*pulse((r.y-.41)*8.));
 col+=.017*upper*fibre*cut+.013*copper*under;
 col*=oc*(.672+.35*cut+.22*fibre+.14*pits);
 // A narrow, smooth highlight at the bottom follows the engraved line.
 float floorLight=1.-s(.001,.011,p.y);
 col=mix(col,vec3(.009,.013,.021)+.218*copper*pulse((r.x-.08)*5.)+.037*upper*cut,floorLight);
 float contact=length(p.xz);
 col*=.16+.84*s(.03,.79,contact);
#if STUDY
 if(elapsed<7.50){
  float a=abs(fract(p.y*14.+.5)-.5);
  float b=abs(fract(p.z*5.+.5)-.5);
  float c=abs(fract(p.x*7.+.5)-.5);
  float mask=exp(-.29*dist);
  float w=.041+.013*dist;
  float line=(1.-s(.015,w,min(b,c)))+1.57*(1.-s(.013,w,a))*s(.05,.17,p.y);
  vec3 mesh=vec3(.01,.024,.059)+vec3(.19,.82,1.)*mask*(line+.09*n.y);
  vec3 body=mix(mesh,normalMap(n),s(5.25,6.,elapsed));
  col=mix(body,col,s(6.12,7.5,elapsed));
 }
#endif
 return col;
}
bool traceCut(vec3 o,vec3 d,float limit,out float z,out vec3 n){
 const float top=.815;
 z=0.;
 if(o.y>top){
   if(d.y>=-.0001)return false;
   z=(top-o.y)/d.y;
 }
 float endD=min(limit,z+14.);
 if(z>=endD)return false;
 float slope=.88/max(.78,-d.y+1.81*(abs(d.x)+.449*abs(d.z)));
 float old=z;
 for(int i=0;i<91;i++){
  vec3 p=o+d*z;
  float h=p.y-groundH(p.xz);
  if(h<.00020+.085*px*z){
   float hi=z;
   if(h<0.){
    for(int j=0;j<6;j++){
     float mid=.5*(hi+old);
     vec3 q=o+d*mid;
     if(q.y<groundH(q.xz))hi=mid;else old=mid;
    }
    z=.5*(old+hi);
    p=o+d*z;
   }
   float eps=clamp(.48*px*z,.0017,.026);
   vec2 e=vec2(eps,0.);
   n=normalize(vec3(groundH(p.xz-e)-groundH(p.xz+e),2.*eps,groundH(p.xz-e.yx)-groundH(p.xz+e.yx)));
   return true;
  }
  old=z;
  z+=max(.012+.006*z,h*slope);
  if(z>endD||(p.y>top+.001&&d.y>=0.))break;
 }
 return false;
}

// A low-pass integral of a square wave keeps the groove train stable as
// hundreds of revolutions collapse into a single pixel.
float filteredStripes(float x, float w) {
    w = max(w, 1e-4);
    float a = x + 0.5 * w, b = x - 0.5 * w;
    float ia = floor(a) * 0.5 + max(fract(a) - 0.5, 0.0);
    float ib = floor(b) * 0.5 + max(fract(b) - 0.5, 0.0);
    return (ia - ib) / w;
}
vec3 fresnelSchlick(float u, vec3 f0) {
    float m = clamp(1.0 - u, 0.0, 1.0);
    float m2 = m * m;
    return f0 + (1.0 - f0) * (m2 * m2 * m);
}
float armShade(vec2 p){
 float u=lineD(p,vec2(107.,29.),vec2(107.,-9.));
 float v=lineD(p,vec2(107.,-9.),vec2(191.,-107.));
 float k=lineD(p,vec2(94.,39.),vec2(96.,12.));
 return (1.-.68*pulse(u*.083))*(1.-.38*pulse(v*.061))*(1.-.61*pulse(k*.070));
}
// Two-colour letterpress label. The little orbit and offset sun show the rotation.
vec3 labelInk(vec2 p,float r,float e){
 vec3 vermilion=vec3(.68,.061,.017),ochre=vec3(.98,.278,.031);
 vec3 ivory=vec3(.874,.695,.432),carbon=vec3(.011,.009,.009);
 float ring=length(p-vec2(-14.,-13.));

 vec3 paper=mix(ochre,vermilion,s(-45.,22.,p.y));
 paper=mix(paper,ivory,1.-s(16.-e,16.+e,ring));
 float valley=p.y+12.-.11*p.x-3.5*sin(.162*p.x)+2.4*sin(.26*p.x+3.);
 float ridge=p.y+5.+.41*p.x+4.2*sin(.111*p.x+4.)-1.5*sin(.34*p.x);
 paper=mix(paper,vec3(.39,.031,.014),s(-e,e,valley));
 float bank=p.y-4.-.16*p.x+4.*sin(.153*p.x+.56)+2.*cos(.23*p.x);
 paper=mix(paper,carbon,s(-e,e,ridge));
 paper=mix(paper,vermilion,s(-e,e,bank));
 float strip=filteredStripes((bank-.35)/1.79,e*1.15);
 paper=mix(paper,carbon,strip*band(0.,14.,e,bank));
 paper=mix(paper,carbon,s(13.5-e,13.5+e,bank));
 // Small registration ornament on the dark half.
 vec2 v=p-vec2(0,33);
 float mark=abs(length(v)-4.1);
 float mote=length(v-vec2(1.65,1.35));
 paper=mix(paper,ivory,max(1.-s(.43-e,.43+e,mark),1.-s(1.6-e,1.6+e,mote)));
 float rule=band(8.,22.,e,abs(v.x))*band(-.34,.34,e,v.y);
 paper=mix(paper,ochre,rule);
 paper=mix(paper,carbon,s(47.-e,47.+e,r));
 paper=mix(paper,ivory,band(47.35,47.88,e,r));
 paper*=.88+.19*h2(floor(p*12.))+.062*vn(p*1.75);
 paper*=1.-.28*pulse((r-32.25)*2.8)+.15*pulse((r-32.85)*3.3)-.32*pulse((r-12.7)*3.9);
 return paper;
}
vec3 record(vec2 p,vec3 d,float dist){
 float r=length(p);
 vec2 u=p/max(r,.0001);
 vec2 v=vec2(-u.y,u.x);
 vec2 local=turn(-spin)*p;
 float da=atan(local.y,local.x+.000001);
 float inc=max(-d.y,.0001);
 float dx=px*dist*sqrt(1.+sq(dot(u,d.xz)/inc));
 float e=clamp(dx*.57,.0005,.69);
 float h=vn(local*.18);
 float shade=armShade(p);
 vec3 col=vec3(0.);
 float topLight=s(-179.,152.,p.x-.32*p.y);
 if(r<50.8){
  col=labelInk(local,r,e)*(.74+.37*topLight);
  col*=.44+.56*s(2.4,6.6,r);
  col*=1.-.40*exp(-sq((p.y-5.)*.27)-sq((p.x+1.6)*.38));
  col+=(.002+.015*topLight)*fresnelSchlick(inc,vec3(.22));
  col*=1.-.45*s(49.84-e,50.78+e,r);
  return col;
 }
 float zt=dot(p-tip.xz,tangent)/pitch;
 float cuts=(r-length(tip.xz))/pitch;
 cuts-=wave(zt)*exp(-.07*cuts*cuts)*(1.-s(9.5,30.,abs(zt)))*(1.-s(9.,16.,t));
 float groove=cuts+(atan(p.y,p.x+.000001)-spin-.2992)/TAU;
 float width=dx/pitch;
 float thin=1.-s(.09,.77,width);
 float contour=(filteredStripes(groove+.25,min(12.,width))-.5);
 float valley=s(.08,.384,abs(fract(groove+.5)-.5));
 // Four land bands of blank vinyl separate the tracks.
 float band1=min(abs(r-73.3),abs(r-91.2));
 float band2=min(abs(r-115.7),abs(r-131.8));
 float run=min(band1,band2);
 float music=band(59.85,146.10,e,r)*s(.56-e,.96+e,run);
 float pattern=.51*vn(vec2(r*2.,4.6))+.32*vn(vec2(r*6.53,7.12))+.17*vn(vec2(r*.62,6.13));

 float comb=1.+.17*(filteredStripes(.323*cuts,min(17.,width*.32))-.5);
 float track=mix(.067+.18*pulse((r-54.)*23.),(.6+.74*pattern)*comb,music);
 track*=.87+.165*vn(vec2(r*1.182,da*1.06))+thin*(.67*valley-.225);
 // A brushed-vinyl lobe is narrow across the tangent and broad radially.
 // The two strip lights have different angular widths and temperatures.
 vec3 view=-d;
 vec3 key=normalize(vec3(-.83,.74,-.68)+view);
 vec3 fill=normalize(vec3(.91,.78,.1)+view);
 vec3 high=normalize(vec3(.23,.57,-1.)+view);
 float hk=dot(v,key.xz),hf=dot(v,fill.xz),hs=dot(v,high.xz);
 float k=.53*pulse(hk*5.2)+1.12*pulse(hk*18.)+.19*pulse(hk*63.);
 float b=.23*pulse(hf*4.5)+.62*pulse(hf*14.)+.12*pulse(hf*43.);
 float g=.16*pulse(hs*7.)+.23*pulse(hs*29.);
 float f=.044+.56*pow(sat(1.-inc),4.4);
 vec3 light=vec3(.835,.90,1.1)*k+vec3(1.2,.66,.32)*b+vec3(.85,.93,1.25)*g;
 float spill=.17*pulse((p.x-p.y*.38+89.)*.021);
 float border=band(146.58,148.4,e,r);
 vec3 base=vec3(.0038,.004,.0055)+vec3(.012,.016,.021)*topLight*.19;
 col=base+(.85+1.2*f)*(.095*light*track+vec3(.015,.028,.049)*spill);
 col*=1.+.46*contour*music+.18*(h-.51);
 col+=.35*vec3(.3,.41,.56)*f*(.34+.48*track)*(.57+.43*pulse(2.*d.x));
 // Dark reflection and warm reflected light from the cartridge.
 vec2 pp=p+d.xz*min(28.,6./inc);
 float glowS=exp(-sq((pp.x-107.)/7.6)-sq((pp.y-29.)/11.));
 col=mix(col,vec3(.009,.005,.005)+.081*vec3(1.,.11,.03)*pulse((pp.y-32.)*.15),glowS*.87);
 col*=shade;
 col+=vec3(.009,.013,.017)*border;
 col+=vec3(.8,.75,.69)*(.042+.18*k)*pulse((r-148.03)/(.13+e));
 col+=.09*pulse((r-58.8)/(.05+e))+.035*pulse((r-53.9)/(.07+e));
 // sparse inclusions attached to the disc, with distant particles filtered
 vec2 dust=local*1.35;
 vec2 cell=floor(dust);
 float fleck=length(fract(dust)-vec2(.35,.62));
 float mote=s(.956,.992,h2(cell))*pulse(fleck/(.062+.63*e))/(1.+sq(13.*e));
 col+=vec3(.6,.54,.425)*mote*(.1+k+b);
 float stylus=length(p-tip.xz);
 col*=.11+.89*s(0.,.214,stylus);
 col*=1.-.5*pulse(lineD(p,tip.xz,tip.xz-vec2(.67,2.51))*4.3);
 col+=.016*pulse((r-146.31)*5.4);
 col*=.87+.13*s(-141.,136.,p.x);
 col+=.022*vec3(.93,.7,.36)*pulse((p.x-.54*p.y-111.)*.038)*(.4+track);
 if(t<12.9){
   // Finely spaced scratches and reflected amber strip on the lead-in.
   float fall=1.-s(9.3,12.9,t);
   col*=1.+.19*fall*(vn(vec2(dot(local,tangent)*1.21,r*113.))-.5);
   col+=fall*thin*vec3(.014,.023,.036)*pulse((valley-.80)*8.);
 }
#if STUDY
 if(elapsed>14.4&&elapsed<19.14){
   float width=s(14.4,15.73,elapsed)*(1.-s(17.44,19.14,elapsed));
   float rings=abs(fract(.217*r+.5)-.5);
   float az=abs(fract(atan(p.y,p.x)*32./TAU+.5)-.5);
   vec3 diagram=vec3(.004,.019,.036)+vec3(.26,.76,1.)*
       (.27*pulse(az*21.)+.42*pulse(rings*17.)+.072*light.g);
   diagram+=vec3(1.,.43,.087)*pulse(run*1.8);
   col=mix(col,diagram,width);
 }
#endif
 return col;
}

// Intersect the caps and rolled lip of a part turned about the vertical.
void lathe(vec3 o,vec3 d,vec2 center,float h,float low,float radius,float bevel,int type,
           inout float z,inout vec3 rgb){
#if STUDY
 if(type<4||(type==4&&radius<8.)||(type==5&&radius<4.)){
  float height=type==2?9.:type==3?-43.:type==1?59.:70.;
  o.y-=lift*height;
 }
#endif
 vec2 org=o.xz-center;
 float a=dot(d.xz,d.xz),b=dot(org,d.xz);
 float cr=org.x*d.z-org.y*d.x;
 float disc=radius*radius*a-cr*cr;
 if(disc<0.)return;
 float near=(-b-sqrt(disc))/max(a,.000000001);
 float top=(h-o.y)/d.y;
 float at=max(near,top);
 if(at<.00001||at>=z)return;
 vec3 p=o+d*at;
 if(p.y<low||p.y>h+.002)return;
 vec2 q=p.xz-center;
 float r=length(q);
 if(r>radius+.006)return;
 z=at;
 if(type==1&&top>=near){
   rgb=record(q,d,z);
   return;
 }
 vec2 unit=q/max(r,.00001);
 float rim=s(0.,bevel,bevel-(radius-r)-(h-p.y)*.46);
 float cap=top>=near?1.:0.;
 vec3 n=normalize(mix(vec3(unit.x,.0,unit.y),vec3(0.,1.,0.),
             mix(.43*rim,1.-.58*rim,cap)));
 vec3 v=reflect(d,n);
 float ang=atan(unit.y,unit.x+.0000001);
 float side=dot(unit,normalize(vec2(-.7,.3)));
 float shine=.04+.13*s(-.6,.86,side)+.62*pulse((side-.355)*5.2)+.91*pulse((side+.335)*12.)+.54*pulse((side+.75)*29.);
 vec3 steel=(vec3(.82,.89,1.04)*(.45+.55*sat(v.y+.5)))*shine;
 steel+=tungsten*(.41*pulse((v.x-.5)*6.)+.28*pulse((v.z+.81)*4.1));
 steel+=vec3(1.,.9,.68)*.35*pulse((v.y-.693)*19.);
 float grain=h2(floor(vec2(ang*400.,p.y*8.)));
 steel*=.90+.16*grain;
 float y=p.y;
 if(type==1||type==2)rgb=steel*.027+vec3(.003,.003,.004);
 if(type==3){
   float lat=(y+21.8)/3.55;
   float ix=floor(lat);
   float phase=ang/TAU-spin/TAU;
   float f=fract(phase*(ix==1.?172.:154.));
   vec2 spot=vec2(f-.5,fract(lat)-.5);
   vec2 l=spot*vec2(1.,.81);
   float m=length(l);
   float perforated=band(0.,3.,.025,lat);
   float hole=perforated*(1.-s(.22,.317,m));
   rgb=steel*(.34+.66*s(-27.,-24.,y));
   float shineDot=sat(.43+1.72*spot.y-.44*spot.x);
   rgb=mix(rgb,rgb*(.065+.47*shineDot)+.065*pulse((m-.216)*33.)*shineDot,hole);
   rgb*=1.-.78*band(-24.35,-22.92,.18,y)-.89*band(-10.3,-9.26,.13,y);
   rgb+=vec3(.13,.118,.107)*pulse((y+7.6)*2.);
 }
 if(type==4||type==5||type==6||type==7){
   rgb=steel;
   if(cap>.5)rgb=mix((vec3(.083,.087,.088)+steel*.22)*(.86+.20*grain)+
     vec3(.64,.66,.7)*(.07+.57*pulse(dot(unit,vec2(.73,.685))*4.7)+.24*pulse(dot(unit,vec2(.5,-.866))*9.3))*(.83+.33*grain),steel,rim);
   if(type==4)rgb*=.114;
   if(type==6)rgb*=vec3(.91,.63,.32);
   if(type==7){
     rgb*=.28+.48*cap;
     float etch=band(6.,15.8,.18,r)*(1.-s(.26,.48,abs(q.x+q.y*.35)))*step(q.y,0.);
     rgb=mix(rgb,vec3(.005),etch);
     if(cap<.5)rgb*=.81+.21*sin(ang*108.);
   }
 }
}
void platter(vec3 o,vec3 d,inout float z,inout vec3 col){
 if(d.y>-.00001)return;
 lathe(o,d,vec2(0.),.0,-1.9,149.,.25,1,z,col);
 if(t>11.){
  lathe(o,d,vec2(0.),-1.9,-6.7,151.,.51,2,z,col);
  lathe(o,d,vec2(0.),-6.7,-28.85,152.6,.68,3,z,col);
  lathe(o,d,vec2(0.),.79,-.2,6.12,.37,4,z,col);
  lathe(o,d,vec2(0.),9.13,.75,3.49,.87,5,z,col);
 }
}
// Chamfer the walnut block by clipping a convex solid with corner planes.
void chop(vec3 o,vec3 d,vec3 n,float limit,inout vec2 span,inout vec3 normal){
 float den=dot(d,n),h=limit-dot(o,n);
 if(abs(den)<1.e-7){ if(h<0.)span.y=-1.;return; }
 float q=h/den;
 if(den>0.)span.y=min(span.y,q);
 else if(q>span.x){span.x=q;normal=n;}
}
float woodGrain(vec2 uv){
 float warp=vn(uv*vec2(.012,.038))+.29*vn(uv*vec2(.018,.148));
 float v=uv.y+warp*3.2+uv.x*.038;
 float growth=vn(vec2(uv.x*.033,v*.47));
 float veins=vn(vec2(uv.x*.083,v*1.72));
 float l=vn(vec2(uv.x*.006,v*.098));
 return (.4+.35*l+.21*growth+.23*veins+.12*warp+.073*sin(v*1.8+growth*4.))*(1.-.24*pow(sat(1.-veins),3.));
}
float slats(vec2 p,float height){
 float a=p.x+.46*p.y-height*.62;
 return .7+.3*s(-.21,.39,sin(.030*a-.6))+.18*s(-67.,-45.,a);
}
vec3 surfaceTable(vec2 p){
 vec2 q=p-vec2(31.,0.);
 float dist=length(max(abs(q)-vec2(198.,171.),0.))-18.;
 float dropShadow=length(max(abs(q-vec2(-27.,38.))-vec2(191.,167.),0.))-23.;
 float shadow=(.1+.9*s(0.,94.,dist))*(.19+.81*s(-16.,24.,dropShadow));
 float softSpot=exp(-sq((p.x-133.)*.0026)-sq((p.y+121.)*.0022));
 float grain=1.+(.14*vn(p*.31)+.143*vn(p*1.41)-.138)*(1.-s(265.,719.,length(p)));
 vec3 c=mix(vec3(.004,.006,.009),vec3(.028,.034,.052),softSpot);
 float line=p.x+.46*p.y-32.;
 c+=tungsten*.064*pulse((line-241.)*.009);
 return c*grain*shadow*mix(1.,slats(p,-93.),1.-s(475.,1040.,length(p)));
}
void consoleBody(vec3 ro,vec3 d,inout float z,inout vec3 col){
 const vec3 ctr=vec3(30.,-51.,0.);
 if(d.y>=-.00001)return;
 float floorZ=(-90.-ro.y)/d.y;
 if(floorZ>0.&&floorZ<z){
  z=floorZ;
  col=surfaceTable(ro.xz+d.xz*z);
 }
 vec3 o=ro-ctr;
 vec3 inv=1./(d+vec3(1.e-9));
 vec3 a=(-vec3(215.,22.,192.)-o)*inv;
 vec3 b=( vec3(215.,22.,192.)-o)*inv;
 vec3 m=min(a,b), M=max(a,b);
 float h=max(m.x,max(m.y,m.z));
 vec2 bounds=vec2(h,min(z,min(M.x,min(M.y,M.z))));
 if(h>=bounds.y)return;
 vec3 n=-sign(d)*step(vec3(h),m);
 vec3 p=o+h*d;
 vec3 side=vec3(sign(p.x),0.,sign(p.z));
 if(abs(p.x)>203.&&abs(p.z)>180.){
  for(int k=1;k<5;k++){
   float theta=float(k)*.31415927;
   vec3 w=vec3(cos(theta),0.,sin(theta));
   chop(o,d,w*side,10.+dot(w,vec3(205.,0.,182.)),bounds,n);
  }
 }
 vec3 hside=vec3(side.x,.0,0.);
 vec3 front=vec3(.0,.0,side.z);
 vec3 high=vec3(0.,1.,0.);
 chop(o,d,normalize(hside+high),235.1*.70710678,bounds,n);
 chop(o,d,normalize(front+high),212.1*.70710678,bounds,n);
 if(bounds.x>=bounds.y)return;
 z=bounds.x;
 p=ro+z*d;
 vec3 mirror=reflect(d,n);
 float edge=sat((n.y-.01)*2.)*(1.-s(.77,.99,n.y));
 float sideV=abs(n.x);
 vec2 coord=p.xz;
 if(n.y<.99)coord=vec2(mix(p.x,p.z,sideV),p.y);
 float gr=woodGrain(coord);
 vec3 c=vec3(.112,.047,.025)*pow(gr,1.88);
 c*=mix(.49,.95,n.y);
 float rim=abs(p.x-30.);
 float grain=h2(floor(coord*5.));
 if(n.y>.995){
  float r=length(p.xz);
  float oc=s(152.,173.,r);
  c*=.18+.82*oc;
  c*=1.-.75*pulse(length(p.xz-vec2(191.,-107.))*.028);
  c*=.5+.5*s(-173.,-101.,p.x)+.36*s(-10.,112.,p.x);
  float outline=max(rim-201.,abs(p.z)-178.);
  c*=1.-.65*pulse(outline*2.75);
  c+=.017*pulse((outline+.61)*3.4);
  float contact=length(p.xz-vec2(-147.,139.));
  c*=.38+.62*s(16.,27.,contact);
  float gap=length(p.xz-vec2(191.,117.));
  c*=.41+.59*s(17.,32.,gap);
  c*=1.-.67*pulse(length(p.xz-vec2(185.,63.))*.088);
  c*=1.-.65*pulse(length(p.xz-vec2(181.,124.))*.058);
  c*=1.-.61*pulse(length(p.xz-vec2(-153.,144.))*.067);
  c*=1.-.73*pulse(lineD(p.xz,vec2(185.,-91.),vec2(153.,-49.))*.041);
  c*=1.-.50*pulse(lineD(p.xz,vec2(183.,-98.),vec2(207.,-138.))*.022);
  c*=.86+.14*s(-177.,-65.,p.z);
  c*=1.-.14*pulse((p.x-.69*p.z+106.)*.014);
  float dropShadow=length(p.xz-vec2(-9.,9.));
  c*=.38+.62*s(151.,166.,dropShadow);
  c+=.015*pulse((r-156.5)*2.);
  c+=vec3(.049,.054,.067)*(.92+.18*grain)*s(165.,203.,r)*pulse((p.x+.48*p.z-217.)*.019);
  // A row of radial speed marks and a small pilot lamp.
  vec2 l=p.xz-vec2(191.,117.);
  float b=atan(l.x,-l.y+.00001);
  float k=abs(fract(b*4.2+.5)-.5);
  float etch=(1.-s(.037,.088,k))*band(22.,25.1,.28,gap)*(1.-s(1.83,1.87,abs(b)));
  c=mix(c,vec3(.56,.33,.137),etch);
  vec2 lamp=p.xz-vec2(-147.,106.);
  float rr=length(lamp);
  c*=.2+.8*s(3.,4.,rr);
  c+=vec3(2.5,.086,.004)*(.16*pulse(rr*.14)+1.6*(1.-s(1.52,2.3,rr)));
  c+=vec3(.26,.15,.08)*pulse((rr-3.15)*3.);
  c+=vec3(.053,.065,.085)*pulse(27.*(mirror.x+.61))*s(147.,162.,r);
 }else{
  c*=1.-.83*s(-39.2,-38.1,p.y)*(1.-s(-37.,-35.1,p.y));
  c*=.93-.82*band(-69.,-65.,.28,p.y);
  c*=.54+.46*s(-77.,-51.,p.y);
  c+=vec3(.088,.064,.035)*pulse((p.y+66.)*4.);
 }
 c+=edge*(.022+.25*pulse(3.5*(mirror.x+.42)))*vec3(.98,.79,.53);
 c*=slats(p.xz,p.y)*(.9+.17*grain);
 col=c;
}
void deck(vec3 ro,vec3 d,inout float z,inout vec3 col){
 if(t<10.0||d.y>=-.000001)return;
 lathe(ro,d,vec2(-147.,139.),-25.7,-29.1,19.2,.61,4,z,col);
 lathe(ro,d,vec2(-147.,139.),-24.98,-25.72,17.3,.33,6,z,col);
 lathe(ro,d,vec2(-147.,139.),-19.,-25.2,15.8,1.12,5,z,col);
 lathe(ro,d,vec2(191.,117.),-25.,-29.01,19.32,.88,4,z,col);
 lathe(ro,d,vec2(191.,117.),-23.6,-25.1,17.91,.76,6,z,col);
 lathe(ro,d,vec2(191.,117.),-9.,-23.9,16.96,.81,7,z,col);
 lathe(ro,d,vec2(191.,59.),-26.,-29.01,9.1,.69,4,z,col);
 lathe(ro,d,vec2(191.,59.),-17.5,-26.1,7.71,.66,5,z,col);
 for(int i=0;i<4;i++){
   vec2 p=vec2(30.+(i<2?-174.:174.),i%2==0?-154.:154.);
   lathe(ro,d,p,-72.9,-81.4,24.,1.1,5,z,col);
   lathe(ro,d,p,-81.,-90.,22.,.5,4,z,col);
 }
 consoleBody(ro,d,z,col);
}

// Moving-coil cartridge. Millimetres relative to the diamond's contact point.
// All parts clip a primary ray; no mesh, texture or marching loop.
struct ndHit{float depth; int kind; vec3 normal;};
vec2 ndBounds(vec3 o,vec3 ray,vec3 extent){
 vec3 a=(-extent-o)/ray,b=(extent-o)/ray;
 vec3 l=min(a,b),h=max(a,b);
 return vec2(max(l.x,max(l.y,l.z)),min(h.x,min(h.y,h.z)));
}
void ndPlane(vec3 o, vec3 ray, vec3 n,float radius,inout vec2 range,inout vec3 normal){
 float slope=dot(n,ray),v=radius-dot(n,o);
 if(abs(slope)<1e-8){if(v<0.)range.y=-1.;return;}
 float t=v/slope;
 if(slope>0.)range.y=min(range.y,t);
 else if(t>range.x){range.x=t;normal=n;}
}
// A ring with two ground faces and flat end caps in its own local frame.
void ndBar(vec3 org,vec3 ray,vec3 center,mat3 basis,float radius,float halfLen,int id,inout ndHit best){
 vec3 o=(org-center)*basis,v=ray*basis;
 float a=dot(v.xy,v.xy),b=dot(o.xy,v.xy),k=o.x*v.y-o.y*v.x;
 float det=radius*radius*a-k*k;
 if(det<=0.)return;
 float t=(-b-sqrt(det))/max(1.e-12,a);
 vec3 n=vec3(o.xy+v.xy*t,0.)/radius;
 if(abs(v.z)>1.e-8){
  float cap=(-sign(v.z)*halfLen-o.z)/v.z;
  if(cap>t){t=cap;n=vec3(0.,0.,-sign(v.z));if(length(o.xy+t*v.xy)>radius)return;}
 }
 if(t<=0.||t>=best.depth||abs(o.z+t*v.z)>halfLen+.0001)return;
 vec3 q=o+t*v;
 float roll=.14*min(radius,halfLen);
 float f=1.-smoothstep(0.,roll,max(halfLen-abs(q.z),radius-length(q.xy)));
 vec3 roundN=vec3(q.xy/radius,sign(q.z));
 best=ndHit(t,id,normalize(basis*mix(n,roundN,f)));
}
void ndBody(vec3 org,vec3 ray,vec3 center,vec3 ext,float cut,float bevel,int kind,inout ndHit best){
 vec3 o=org-center;
 vec2 h=ndBounds(o,ray,ext);
 if(h.y<h.x||h.y<=0.||h.x>best.depth)return;
 vec3 s=o+ray*h.x;
 vec3 n=sign(s)*step(ext-vec3(.0001),abs(s));
 for(int i=0;i<4;i++){
  float x=i<2?-1.:1.,z=(i==0||i==2)?-1.:1.;
  ndPlane(o,ray,vec3(x,0,z),ext.x+ext.z-cut,h,n);
  ndPlane(o,ray,vec3(0,x,z),ext.y+ext.z-bevel,h,n);
  ndPlane(o,ray,vec3(x,z,0.),ext.x+ext.y-bevel,h,n);
  ndPlane(o,ray,vec3(x,-1.,z),ext.x+ext.y+ext.z-cut-bevel,h,n);
 }
 if(kind==4||kind==3){
  float clip=kind==4?2.51:1.15;
  ndPlane(o,ray,vec3(-1.,-.68,0.),ext.x+ext.y*.68-clip,h,n);
  ndPlane(o,ray,vec3(1.,-.68,0.),ext.x+ext.y*.68-clip,h,n);
  ndPlane(o,ray,vec3(0.,-.84,1.),ext.z+ext.y*.84-clip,h,n);
 }
 if(h.x>0.&&h.x<=h.y&&h.x<best.depth){
  vec3 p=o+h.x*ray,q=abs(p);
  vec3 g=normalize(n);
  float fillet=min(.135,bevel*.59);
  vec3 flatF=1.-smoothstep(vec3(0.),vec3(fillet),ext-q);
  vec3 oblique=1.-smoothstep(vec3(0.),vec3(fillet),
   ext.yzx+ext.zxy-vec3(bevel,cut,bevel)-q.yzx-q.zxy);
  vec3 blend=sign(p)*(flatF+(.7*(oblique.yzx+oblique.zxy)));
  if(kind==4||kind==3){
   float clip=kind==4?2.51:1.15;
   float wall=1.-smoothstep(0.,fillet,ext.x-q.x+.68*(ext.y+p.y)-clip);
   float lip=1.-smoothstep(0.,fillet,ext.z-p.z+.84*(ext.y+p.y)-clip);
   blend+=vec3(sign(p.x)*wall,-.68*wall-.84*lip,lip);
  }
  if(dot(blend,blend)>.35)g=normalize(blend+g*.07);
  best=ndHit(h.x,kind,g);
 }
}
// Ground diamond in its own frame. Radii are elliptical in the plane of
// the record, with a small rake in the direction of play.
vec3 crystalFrame(vec3 p){return vec3(p.x,p.y+.0025,(p.z+.062*p.y)*1.285);}
vec3 crystalNormal(vec3 n){return normalize(vec3(n.x,n.y+.07967*n.z,1.285*n.z));}

// Intersect the convex cut. Along the shank, squared radius is linear
// in height. Below the shoulder the tip rounds off to a finite radius.
float crystalHit(vec3 p,vec3 v,float side,out vec3 normal){
 vec3 o=crystalFrame(p);
 vec3 d=vec3(v.x,v.y,(v.z+.062*v.y)*1.285);
 float best=10.;
 normal=vec3(0.,1.,0.);
 for(int j=0;j<3;j++){
  // y in mm. The three sections share tangent planes at their joins.
  float y0=j==0?0.:(j==1?.079:.114);
  float y1=j==0?.079:(j==1?.114:.30);
  float a=j==0?.140:(j==1?-.538:0.);
  float b=j==0?.018:(j==1?.04012:.00246);
  float c=j==0?0.:(j==1?.00229574:.00304089);
  float y=o.y-y0;
  float A=dot(d.xz,d.xz)-a*d.y*d.y;
  float B=dot(d.xz,o.xz)-(a*y+.5*b)*d.y;
  float C=dot(o.xz,o.xz)-(a*y+b)*y-c;
  float disc=B*B-A*C;
  if(disc<0.)continue;
  float root=sqrt(disc)*side;
  float den=B*side>0.?A:-B+root;
  if(abs(den)<1.e-12)continue;
  float q=(B*side>0.?-B-root:C)/den;
  float h=y+q*d.y;
  if(q>.000002&&q<best&&h>=-.0000004&&h<=y1-y0+.0000004){
    best=q;
    normal=crystalNormal(vec3(o.x+q*d.x,-a*h-.5*b,o.z+q*d.z));
  }
 }
 if(side<0.&&d.y>.0001){
   float roof=(.265-o.y)/d.y;
   if(roof<best){best=roof;normal=vec3(0.,1.,0.);}
 }
 return best;
}
void ndGem(vec3 o,vec3 v,inout ndHit h){
 vec3 n;
 float z=crystalHit(o,v,1.,n);
 if(z<min(9.,h.depth))h=ndHit(z,8,n);
}
// Thin-wall cantilever with a formed, rounded end. The tube flattens
// at the seat, so the underside flows into the bond around the stone.
const mat3 shaftAxes=mat3(1.,0.,0.,0.,.927184,.374607,0.,-.374607,.927184);
const vec3 seat=vec3(0.,.304,-.016);
void ovalSeat(vec3 o,vec3 v,vec3 center,vec3 radii,mat3 axes,int id,inout ndHit h){
 vec3 p=((o-center)*axes)/radii,d=(v*axes)/radii;
 float a=dot(d,d),b=dot(d,p);
 vec3 cr=cross(p,d);
 float k=a-dot(cr,cr);
 if(k<=0.)return;
 float z=(-b-sqrt(k))/a;
 if(z>.000001&&z<h.depth)h=ndHit(z,id,normalize(axes*((p+z*d)/radii)));
}
void cantilever(vec3 origin,vec3 ray,inout ndHit h){
 vec3 o=(origin-seat)*shaftAxes,v=ray*shaftAxes;
 // Taper from the ferrule to the flattened end.
 vec3 p=vec3(o.x,o.y*1.5,-o.z);
 vec3 d=vec3(v.x,v.y*1.5,-v.z);
 float slope=.0087;
 float t0=.097+slope*p.z,t1=slope*d.z;
 float a=dot(d.xy,d.xy)-t1*t1;
 float b=dot(d.xy,p.xy)-t0*t1;
 float c=dot(p.xy,p.xy)-t0*t0;
 float det=b*b-a*c;
 if(det>=0.&&abs(a)>.00000001){
  float z=(-b-sqrt(det))/a;
  float u=p.z+z*d.z;
  if(u>=0.&&u<7.03&&z>.000001&&z<h.depth){
   vec2 q=p.xy+z*d.xy;
   vec3 n=vec3(q.x,1.5*q.y,slope*(.097+slope*u));
   h=ndHit(z,6,normalize(shaftAxes*n));
  }
 }
 ovalSeat(origin,ray,seat,vec3(.097,.0646667,.099),shaftAxes,6,h);
 ovalSeat(origin,ray,vec3(0.,.244,-.015),vec3(.067,.026,.064),shaftAxes,10,h);
 ndGem(origin,ray,h);
}

float ndGrain(vec3 p){
 p=fract(p*vec3(.1031,.1030,.0973));
 p+=dot(p,p.yzx+33.33);
 return fract((p.x+p.y)*p.z);
}
// Finite studio cards provide streaks on the rods and strips along the chamfers.
vec3 ndCards(vec3 r,float rough){
 float u=r.y+.12*r.x+.04*r.z;
 vec3 c=mix(vec3(.014,.011,.011),vec3(.14,.16,.19),smoothstep(-.45,.73,u));
 float w=.025+rough*.075;
 c+=vec3(.74,.84,1.)*(.72+3.2*(1.-rough))*exp(-abs(u-.32)/w);
 c+=vec3(1.,.57,.22)*(.36+3.*(1.-rough))*exp(-abs(u+.29-.36*r.z)/w);
 float strip=abs(r.z+.6*r.x-.03*r.y);
 c+=vec3(1.,.9,.71)*1.9*(1.-smoothstep(.044,.066+.21*rough,strip))*smoothstep(.14,.65,u);
 c+=vec3(.75,.86,1.)*.67*(1.-smoothstep(.07,.18+.2*rough,abs(r.x-.4*r.y-.28)));
 c+=vec3(1.,.48,.22)*.47*smoothstep(.71,.99,-r.z);
 c+=vec3(.28,.33,.44)*smoothstep(.71,.99,r.x);
 return c;
}
// Softbox reflections and the dark band reflected off the record.
// Long sources keep the contour readable as the camera moves past it.
vec3 closeLight(vec3 r,float blur){
 float h=r.y+.08*r.x-.12*r.z;
 float u=r.x+.28*r.z-.12*r.y;
 vec3 c=mix(vec3(.010,.014,.022),vec3(.26,.274,.30),s(-.42,.925,h));
 c+=vec3(.94,.55,.28)*(.31*pulse((u+.71)/(.27+blur))+1.99*pulse((u+.74)/(.064+blur)))*s(-.92,-.04,h);
 c+=vec3(.68,.85,1.)*(.67*pulse((u-.81)/(.172+blur))+1.44*pulse((u-.883)/(.037+blur)));
 c+=vec3(1.,.9,.76)*1.36*pulse((h-.68)/(.107+blur))*s(-.78,.21,r.z);
 c+=vec3(.81,.93,1.)*(.22*pulse((h+.24)/(.17+blur))+1.94*pulse((h+.26)/(.035+blur)))*s(-.39,.44,r.x);
 c+=vec3(.75,.41,.21)*pulse((r.z-.36*r.x+.06)/(.135+blur))*s(-.42,.2744,h);
 c+=vec3(1.,.44,.20)*.62*pulse((h+.61)/(.049+blur))*s(-.34,.6,-r.x);
 return c;
}
// Resolve a distorted image of the adjacent cuts in the transmitted ray.
// The finite footprint of the polishing tool softens the narrow reflections.
vec3 gemWorld(vec3 q,vec3 w){
 float sky=s(-.18,.055,w.y);
 vec3 env=closeLight(w,.016);
 vec3 copper=vec3(1.,.515,.195),ice=vec3(.6,.812,1.);
 vec3 skyLight=.018*ice+.16*copper*s(-.6,.8,w.x);
 skyLight+=ice*.77*pulse((w.x+.33*w.y+.56)*12.);
 skyLight+=copper*.91*pulse((w.y-.23*w.x-.18)*20.);
 float u=min(2.,(.004-q.y)/min(-.012,w.y));
 vec3 h=q+w*u;
 float line=dot(h.xz,radial)/pitch+.045*sin(h.z*23.);
 float shift=.31*sin(1.14+line*TAU)*(1.-s(.21,.73,u));
 float groove=w.x+.23*w.z+shift;
 vec3 disc=.009*ice+ice*(.29*pulse((groove+.48)*8.)+.62*pulse((groove+.37)*20.));
 disc+=copper*(.36*pulse((groove-.18)*11.)+.56*pulse((groove-.19)*23.));
 return .74*mix(disc,skyLight,sky)+env*mix(.31,.72,sky);
}
vec3 ndDiamond(vec3 p,vec3 v,vec3 n){
 vec3 clean=n;
 float facing=sat(dot(v,n));
 vec3 k=crystalFrame(p);
 vec2 xy=normalize(k.xz+vec2(.000001,0.));
 float polish=vn(vec2(p.y*1236.,xy.y*8.+xy.x*5.))-.5;
 float score=vn(vec2(p.y*187.,xy.x*162.+xy.y*184.))-.5;
 float detail=1.-s(.00042,.004,px*zoom);
 n=normalize(n+vec3(.011*score,.021*polish,-.014*score)*detail);
 vec3 refl=reflect(-v,n);
 vec3 F=fresnelSchlick(facing,vec3(.17,.174,.18));
 vec3 c=closeLight(refl,.009)*F*.83;
 vec3 a=refract(-v,clean,1./2.41);
 vec3 throughput=(1.-F)*vec3(.82,.89,.94);
 vec3 q=p;
 for(int j=0;j<3;j++){
   vec3 N;
   float z=crystalHit(q,a,-1.,N);
   if(z>1.)break;
   q+=a*z;
   float mu=sat(dot(N,a));
   vec3 outRay=refract(a,-N,2.41);
   float exitWeight=s(.9099,.935,mu)*(1.-s(.202,.245,q.y));
   throughput*=exp(-z*vec3(3.9,3.25,2.93));
   vec3 room=gemWorld(q,outRay);
   c+=throughput*(.001+.94*exitWeight*room+.004*closeLight(N,.049));
   throughput*=.72*(1.-exitWeight);
   a=reflect(a,N);
 }
 float seatShade=1.-s(.165,.236,p.y);
 c+=vec3(.003,.007,.015)*(.32+.68*sat(n.z))+.01*throughput;
 c*=.19+.81*seatShade;
 c+=vec3(.76,.88,1.)*(.17*pulse((facing-.29)*8.)+.47*pulse((facing-.22)*38.));
 c+=vec3(.96,.58,.31)*.43*pulse((refl.y+.72+.34*refl.x)*25.)*s(.0,.03,p.y);
 c+=vec3(1.,.59,.33)*.21*pulse((p.y-.058)*48.)*pulse((refl.x+.63)*6.);
 // Raking light on the extremely small contact radius.
 c+=vec3(1.,.65,.33)*.24*pulse((p.y-.009)*120.)*pulse((refl.x+.56)*2.6);
 c+=vec3(.63,.80,1.)*.42*pulse((p.y-.027)*68.)*pulse((refl.x-.48)*6.7);
 c*=.67+.33*s(.0,.016,p.y);
 return c*(1.+detail*(.105*polish+.071*score));
}
vec3 shaftShade(vec3 p,vec3 v,vec3 n,int id){
 vec3 q=(p-seat)*shaftAxes;
 vec3 r=reflect(-v,n);
 float mu=sat(dot(n,v));
 if(id==10){
   vec3 resin=vec3(.018,.007,.003)+closeLight(r,.052)*fresnelSchlick(mu,vec3(.071));
   return resin*(.35+.65*s(.05,.075,length(q.xz)));
 }
 float phi=q.x*107.+q.y*133.;
 float grain=vn(vec2(phi*19.,q.z*13.))-.5;
 float brushed=vn(vec2(phi*4.7,q.z*5.15))-.5;
 float fade=1.-s(.001,.015,px*zoom);
 vec3 wrinkle=shaftAxes*vec3(-q.y,q.x,0.);
 n=normalize(n+(.33*grain+.32*brushed)*fade*wrinkle);
 r=reflect(-v,n);
 vec3 env=closeLight(r,.046);
 vec3 metal=vec3(.35,.32,.294);
 vec3 c=metal*(.040+.52*env)+.039*vec3(.78,.86,1.)*sat(n.y+.5);
 c+=.078*vec3(.80,.39,.21)*s(.18,.74,r.y);
 c+=.018*vec3(.9,.62,.35)*s(.07,.77,1.-mu);
 c*=1.+(.15*grain+.13*brushed)*fade;
 c*=.34+.66*s(.058,.127,length(q.xz)+.67*(q.y+.065));
 return c*(1.-.78*s(3.6,4.95,-q.z));
}

vec3 ndShade(vec3 p,vec3 v,vec3 n,int id){
 float eta=.5,rough=.61,grain=ndGrain(floor(p*vec3(121.,182.,123.)))-.5;
 vec3 base=vec3(.036,.041,.049);
 if(id==1){base=vec3(.072,.083,.091);eta=.85;rough=.4;}
 if(id==2){base=vec3(.022,.023,.028);eta=.54;rough=.3;}
 if(id==3){base=vec3(.051,.055,.060);eta=.63;rough=.56;}
 if(id==4){base=vec3(.492,.017,.004);eta=.05;rough=.195;}
 if(id==5){base=vec3(.94,.49,.17);eta=.91;rough=.29;}
 if(id==7){base=vec3(.009,.01,.012);eta=.14;rough=.42;}
 if(id==9){base=vec3(.67,.66,.61);eta=.91;rough=.35;}
 float f=max(0.,dot(n,v));
 vec3 r=reflect(-v,n);
 if(id==8)return ndDiamond(p,v,n);
 if(id==6||id==10)return shaftShade(p,v,n,id);
 vec3 key=normalize(vec3(-.53,.66,.56));
 float mainL=max(0.,dot(n,key)),rim=max(0.,dot(n,normalize(vec3(.65,.31,-.7))));
 vec3 illum=vec3(.19,.209,.24)+vec3(.94,.87,.77)*mainL+vec3(1.,.56,.32)*rim;
 vec3 spec=mix(vec3(.044),base,eta);
 spec+=(1.-spec)*pow(max(0.,1.-f),4.);
 vec3 c=base*illum*(1.-eta*.87)+spec*ndCards(r,rough);
 if(id==3){
  // Recessed front and side panels. Fine brushed finish along the flats.
  vec2 j=abs(n.z)>.9?vec2(p.x,p.y-9.9):vec2((p.z+6.4)*.55,p.y-9.9);
  float d=max(abs(j.x)-3.53,abs(j.y)-1.26);
  if(max(abs(n.x),abs(n.z))>.9){
   c*=.61+.39*smoothstep(-.024,.009,d);
   if(d<-.18&&abs(n.x)>.9){
    float fl=abs(fract((j.x+.37*j.y)*3.72)-.5);
    c*=.62+.38*smoothstep(.07,.29,fl);
   }
   c+=vec3(.10,.089,.075)*exp(-85.*abs(d-.045));
   c*=.91+.16*ndGrain(vec3(floor(p.y*66.),0,0));
  }
 }
 if(id==4){
  c*=.61+.39*smoothstep(2.8,5.3,p.y);
  c*=.54+.46*smoothstep(0.,.54,abs(p.y-7.18));
  c*=.28+.72*smoothstep(.44,2.,length((p.xz+vec2(0.,6.))*vec2(1.,.66)));
  if(n.z>.36){
   float vee=abs(p.x)-1.51*(p.y-4.67);
   float glint=exp(-23.*abs(vee));
   c*=.54+.46*smoothstep(-.09,.09,vee);
   c+=vec3(.18,.031,.003)*glint;
  }
  c+=vec3(.163,.022,.004)*pow(max(0.,1.-f),2.);
 }
 if(id==9||id==5){
  float z=dot(p-vec3(0.,.39,0.),vec3(0.,.374607,-.927184));
  float lathe=ndGrain(vec3(floor(z*235.),21.,32.));
  c*=.92+.13*lathe;
  if(id==9){
   c*=1.-.63*exp(-310.*abs(z+.089));
   c*=1.-.63*exp(-260.*abs(z-.23));
  }
 }
 if(id==7){
  if(p.z>3.91&&abs(dot(vec2(abs(p.x)-2.53,p.y-9.98),vec2(.84,.54)))<.054)c*=.08;
 }
 c*=.68+.32*smoothstep(0.,2.2,abs(p.y-15.));
 c*=1.+grain*(id<4?.18:.065);
 c*=.55+.45*smoothstep(0.,.35,abs(p.y-12.78));
 return c;
}
void needle(vec3 ro,vec3 rd,inout float dist,inout vec3 rgb){
 vec3 o=ro-vec3(107.,0.,33.);
 vec3 v=rd+mix(vec3(1.e-9),vec3(-1.e-9),lessThan(rd,vec3(0.)));
 vec2 range=ndBounds(o-vec3(0.,7.5,-6.5),v,vec3(6.01,7.501,10.51));
 if(range.y<max(0.,range.x)||range.x>dist)return;
 ndHit h=ndHit(dist,0,vec3(0.));
 vec2 micro=ndBounds(o-vec3(0.,2.,-3.4),v,vec3(1.2,2.01,4.));
 if(micro.y>max(0.,micro.x)){
  cantilever(o,v,h);
  ndBar(o,v,seat-shaftAxes[2]*5.8,shaftAxes,.213,1.1,5,h);
  ndBar(o,v,seat-shaftAxes[2]*6.19,shaftAxes,.409,.804,7,h);
  ndBar(o,v,seat-shaftAxes[2]*6.74,shaftAxes,.644,.907,9,h);
  ndBar(o,v,seat-shaftAxes[2]*6.93,shaftAxes,.708,.78,2,h);
  ndBar(o,v,seat-shaftAxes[2]*6.08,shaftAxes,.66,.036,5,h);

 }
 vec2 large=ndBounds(o-vec3(0.,8.95,-6.5),v,vec3(6.01,6.06,10.51));
 if(large.y>max(0.,large.x)&&large.x<h.depth){
  ndBody(o,v,vec3(0.,14.53,-6.5),vec3(6.,.47,10.5),1.05,.12,1,h);
  ndBody(o,v,vec3(0.,13.39,-6.45),vec3(5.85,.74,10.37),1.56,.17,2,h);
  ndBody(o,v,vec3(0.,12.65,-6.45),vec3(5.68,.108,10.19),1.72,.024,5,h);
  ndBody(o,v,vec3(0.,10.04,-6.46),vec3(5.85,2.52,10.34),1.82,.27,3,h);
  ndBody(o,v,vec3(0.,7.42,-6.48),vec3(4.89,.28,9.23),1.55,.12,2,h);
  ndBody(o,v,vec3(0.,5.18,-5.85),vec3(4.94,2.27,8.52),1.63,.17,4,h);
  ndBody(o,v,vec3(0.,7.18,-5.86),vec3(4.98,.076,8.57),1.65,.053,5,h);
  for(int j=0;j<2;j++){
    float side=j==0?-1.:1.;
    vec3 pos=vec3(side*2.53,9.98,3.88);
    ndBar(o,v,pos,mat3(1.),.554,.048,7,h);
    ndBar(o,v,pos+vec3(0.,0.,.056),mat3(1.),.415,.027,5,h);
    ndBar(o,v,pos+vec3(0.,0.,.08),mat3(1.),.285,.012,7,h);

  }
 }
 if(h.kind==0)return;
 dist=h.depth;
 rgb=ndShade(o+rd*h.depth,-rd,h.normal,h.kind);
#if STUDY
 float profile=(s(3.3,5.,elapsed)*(1.-s(6.12,7.5,elapsed))+s(9.33,10.4,elapsed))*(1.-s(12.71,14.47,elapsed));
 float sweep=s(11.26,12.89,elapsed);
 vec3 unlit=normalMap(h.normal);
 vec3 clay=vec3(.66,.72,.79)*(.09+.91*sat(dot(h.normal,normalize(vec3(-.63,.8,.43)))));
 rgb=mix(rgb,mix(unlit,clay,sweep),profile);
#endif
}

// Surco — headshell, curved aluminium tonearm, bearings and counterweight.
// All dimensions in mm. Cull groups before testing the finite cylinders.
const vec3 arY=vec3(0.,1.,0.), arZ=vec3(0.,0.,1.);
const vec3 arAxis=vec3(.68783249,0.,-.72586946);
const vec3 arSide=vec3(.72586946,0.,.68783249);
const vec3 arP=vec3(191.,19.,-107.);
vec3 arO=vec3(0.),arD=vec3(0.),arInv=vec3(0.),arNorm=vec3(0.),arLocal=vec3(0.);
float arNear=0.;
int arMat=0;
bool arIn(vec3 bmin,vec3 bmax){
 vec3 a=(bmin-arO)*arInv,b=(bmax-arO)*arInv;
 vec3 l=min(a,b),h=max(a,b);
 return max(0.,max(l.x,max(l.y,l.z)))<min(arNear,min(h.x,min(h.y,h.z)));
}
// A lathed part from station lo to hi. The edge normal blends toward the end face.
void arTurn(vec3 o,vec3 ax,float lo,float hi,float r,int mat){
 vec3 q=arO-o;
 float h=dot(q,ax), v=dot(arD,ax);
 vec3 x=q-ax*h,y=arD-ax*v;
 float a=max(1.e-10,dot(y,y)),b=dot(x,y);
 vec3 cr=cross(x,y);
 float f=a*r*r-dot(cr,cr);
 if(f<0.)return;
 float t0=(-b-sqrt(f))/a;
 float end=(v<0.?hi:lo);
 float tc=(end-h)/(abs(v)>.0000001?v:1.e-7);
 float z=h+t0*v;
 bool cap=z<lo||z>hi;
 float d=cap?tc:t0;
 if(d<=.00001||d>=arNear)return;
 vec3 w=x+y*d;
 if(cap&&(mat==7||dot(w,w)>r*r))return;
 float fillet=min(.42,min(r*.22,(hi-lo)*.24));
 float edge=cap?r-length(w):min(hi-z,z-lo);
 float s=.5+.5*smoothstep(0.,fillet,edge);
 vec3 n=w/r, e=ax*(cap?(v<0.?1.:-1.):(z>(hi+lo)*.5?1.:-1.));
 arNorm=mat==7?n:normalize(mix(n,e,cap?s:1.-s));
 arNear=d; arMat=mat==7?1:mat;
 vec3 right=abs(ax.y)>.99?vec3(1.,0.,0.):cross(ax,arY);
 arLocal=vec3(dot(w,right),dot(w,cross(ax,right)),h+d*v-lo);
}
void arBlock(vec3 p,vec3 b,float fillet,int mat){
 vec3 q=arO-p;
 vec3 l=-q*arInv-abs(arInv)*b,h=-q*arInv+abs(arInv)*b;
 float d=max(l.x,max(l.y,l.z));
 if(d<=.00001||d>=arNear||d>min(h.x,min(h.y,h.z)))return;
 vec3 k=q+arD*d;
 // Clip the sheet stock with two oblique cuts for the front shoulders.
 if(b.x>8.){
   for(int i=0;i<2;i++){
     vec3 side=vec3(i==0?-1.:1.,0.,1.);
     float limit=b.x+b.z-2.08;
     float miss=dot(k,side)-limit;
     if(miss>0.){
       float approach=-dot(arD,side);
       if(approach<.00001)return;
       d+=miss/approach;
       if(d>=arNear||d>min(h.x,min(h.y,h.z)))return;
       k=q+arD*d;
     }
   }
 }
 arNorm=sign(k)*max(abs(k)-b+fillet,vec3(0.));
 if(b.x>8.){
   float f=clamp(1.-(b.x+b.z-2.08-abs(k.x)-k.z)/fillet,0.,1.);
   if(f>0.){
     vec3 cut=vec3(sign(k.x)*.707107,0.,.707107);
     arNorm+=fillet*cut*f;
   }
 }
 arNorm=normalize(arNorm);
 arLocal=k; arMat=mat; arNear=d;
}
// Only a 43.46 degree arc of a torus is used between the straight sections.
void arBend(){
 vec3 a=(vec3(102.,14.,-31.)-arO)*arInv,b=(vec3(120.,24.,-5.99)-arO)*arInv;
 vec3 l=min(a,b),h=max(a,b);
 float d=max(.00001,max(l.x,max(l.y,l.z))),farD=min(arNear,min(h.x,min(h.y,h.z)));
 if(d>=farD)return;
 for(int j=0;j<32;j++){
   vec3 p=arO+arD*d-vec3(138.,19.,-6.);
   float r=length(p.xz);
   vec2 radial=vec2(r-31.,p.y);
   float gap=length(radial)-4.05;
   float clipper=max(dot(p,arAxis),p.z);
   if(clipper>.001){d+=max(clipper,gap);continue;}
   if(gap<.002){
     if(length(radial)>4.044){
       arNear=d; arMat=1; arLocal=vec3(0.);
       arNorm=normalize(vec3(radial.x*p.x/r,p.y,radial.x*p.z/r));
     }
     break;
   }
   // A curvature bound of 1/18 over the box also covers grazing rays.
   float slope=(dot(p.xz,arD.xz)*(radial.x/r)+p.y*arD.y)/(gap+4.05);
   d+=max(gap,2.*gap/(sqrt(slope*slope+gap/9.)-slope));
   if(d>farD)break;
 }
}
void arShell(){
 vec3 h=vec3(107.,19.,0.);
 arBlock(vec3(107.,16.55,26.),vec3(8.65,1.55,11.95),.44,8);
 arBlock(vec3(107.,15.34,26.),vec3(8.68,.14,11.98),.13,3);
 arBlock(vec3(107.,17.62,15.2),vec3(6.9,2.48,4.25),.78,2);
 arTurn(h,arZ,-6.02,13.,4.05,7);
 arTurn(h,arZ,-1.8,2.2,4.98,2);
 arTurn(h,arZ,2.1,2.95,5.04,3);
 arTurn(h,arZ,2.94,10.35,5.37,6);
 arTurn(h,arZ,9.64,10.4,5.51,1);
 arTurn(h,arZ,10.31,15.33,5.15,2);
 arTurn(h,arZ,14.95,17.8,4.87,4);
 for(int i=0;i<2;i++){
   vec3 s=vec3(100.65+float(i)*12.70,18.10,27.9);
   arBlock(s-vec3(0.,.01,1.3),vec3(1.45,.029,4.52),.025,4);
   arTurn(s,arY,0.,.32,2.07,3);
   arTurn(s,arY,.31,1.47,1.75,5);
 }
 // Lift tab with a thin upturned end.
 arBlock(vec3(117.,17.88,20.),vec3(3.4,.65,2.),.35,2);
 arTurn(vec3(119.,18.,20.),normalize(vec3(.828,.56,0.)),0.,14.,.87,1);
 arTurn(vec3(130.,25.44,20.),normalize(vec3(.974,.104,.201)),-.15,9.,1.08,2);
}
void arBearing(){
 // Vertical VTA adjuster, dial, bearing and cap.
 arTurn(arP,arY,-48.1,-45.,26.,2);
 arTurn(arP,arY,-45.,-42.5,24.,1);
 arTurn(arP,arY,-42.5,-25.,21.,2);
 arTurn(arP,arY,-36.,-30.,22.,6);
 arTurn(arP,arY,-26.,-24.,21.55,3);
 arTurn(arP,arY,-24.,-16.,18.,1);
 arTurn(arP,arY,-16.,-14.,19.5,4);
 arTurn(arP,arY,-14.,13.,15.5,2);
 arTurn(arP,arY,13.,14.,14.7,3);
 arTurn(arP,arY,14.,16.8,13.79,2);
 arTurn(arP,arY,16.7,17.3,8.2,4);
 arTurn(arP,arY,17.3,18.4,5.4,5);
 arTurn(arP,arSide,-20.,20.,10.,1);
 for(int j=0;j<2;j++){
   vec3 side=j==0?arSide:-arSide;
   arTurn(arP,side,14.9,19.33,12.2,2);
   arTurn(arP,side,19.3,20.2,9.74,3);
   arTurn(arP,side,20.1,21.9,8.93,4);
   arTurn(arP,side,21.8,22.85,5.15,5);
 }
}
// Rectangular and strip sources reflected in the milled metals.
float arBeam(float x){return exp(-x*x);}
vec3 arLight(vec3 p){
 vec3 n=arNorm;
 float r=length(arLocal.xy);
 float ao=1.;
 int id=arMat;
 if(id==8){
   id=2;
   float cut=6.;
   if(n.y>.68){
     float dx=abs(p.x-107.);
     float dz=abs(p.z-26.);
     cut=length(vec2(abs(dx-1.89),max(0.,dz-4.17)))-.78;
     float tick=abs(fract((p.x-107.)/1.54+.5)-.5);
     if(dx<4.9&&p.z>34.05&&p.z<34.7+.53*(1.-step(.74,dx)))
       ao*=.98+1.48*(1.-smoothstep(.031,.073,tick));
     ao*=.44+.56*smoothstep(19.52,24.5,p.z);
   }else if(abs(n.x)>.79){
     vec2 uv=vec2(p.y-16.75,p.z-24.);
     cut=length(vec2(uv.x,max(0.,abs(uv.y)-7.4)))-.27;
   }else if(n.z>.81){
     float dx=abs(p.x-107.);
     cut=length(vec2(dx,max(0.,abs(p.y-16.59)-.87)))-.079;
   }
   ao*=.095+.905*smoothstep(-.061,.049,cut);
   ao+=1.16*arBeam((cut-.085)*22.);
   float grain=fract(52.982*fract(dot(floor(p*vec3(31.,124.,29.)),vec3(.06711056,.00583715,.0234235))));
   ao*=.91+.18*grain;
 }
 if(id==5){
   float slot=abs(dot(arLocal.xy,vec2(.82,.572)));
   if(slot<.17&&r<min(3.5,arLocal.z*2.54))return vec3(.004,.003,.003);
   if(slot<.24&&r<min(3.5,arLocal.z*2.62))ao=.47;
 }
 if(id==6){
   float angle=atan(arLocal.y,arLocal.x+.000001);
   float tooth=fract(angle*(r>8.?22.91831:10.18592));
   float side=smoothstep(16.21,16.28,r);
   ao*=.54+.46*smoothstep(.03,.32,abs(tooth-.5));
   if(r>8.&&r<=16.31){
     float tick=fract(angle*11.459156);
     float wide=step(.83,fract(angle*1.909859+.833));
     float line=1.-smoothstep(.015,.10,abs(tick-.5));
     ao*=mix(.35+line*2.*smoothstep(11.2-wide*2.,13.,r),1.,side);
   }
 }
 if(id==1||id==5||id==3){
   float lathe=r*23.+arLocal.z*13.;
   ao*=.98+.02*cos(lathe);
 }
 vec3 v=reflect(arD,n);
 float graz=1.-clamp(dot(-arD,n),0.,1.);
 float rim=graz*graz*graz;
 float s=v.x+.23*v.z;
 float k=v.y+.24*v.x;
 vec3 env=vec3(.031,.037,.051)*(.72+.55*v.y);
 env+=vec3(.19,.25,.32)*arBeam((k-.76)*2.64);
 env+=vec3(.64,.80,1.)*(1.12*arBeam((s+.67)*7.2)+1.46*arBeam((s+.35)*32.))*smoothstep(-.5,.1,v.y);
 env+=vec3(1.,.73,.41)*(2.06*arBeam((k-.31)*9.)+1.23*arBeam((k-.527)*49.))*(.68+.32*v.x);
 env+=vec3(1.,.82,.57)*1.6*arBeam((s-.83)*14.)*smoothstep(-.72,.03,v.y);
 env+=vec3(.34,.17,.086)*arBeam((k+.087)*11.);
 vec3 tint=id==3?vec3(.95,.51,.19):vec3(.78,.815,.85);
 float refl=id==2?.074:id==4?.029:id==6?.39:.84;
 vec3 base=(id==2?vec3(.022,.021,.023):id==4?vec3(.0045):vec3(.054))*(.59+.41*n.y);
 if(p.y>12.&&p.z< -62.){
   float radius=length(p.xz-arP.xz);
   if(p.y>35.77&&id==2)ao*=.34+.66*smoothstep(8.2,11.55,radius);
   float head=dot(p-arP,arAxis);
   // The bearing head occludes the base of the balancing shaft.
   ao*=1.-.58*smoothstep(8.,14.,head)*(1.-smoothstep(14.,26.,radius));
   if(id==2&&p.y>34.&&radius>9.){
     float edge=arBeam((radius-11.69)*8.);
     ao*=1.-.59*edge;
   }
 }
 if(p.z>10.&&p.z<38.&&p.y>18.04){
   float hole=length(vec2(abs(p.x-107.)-6.35,p.z-27.9));
   if(id==2)ao*=.46+.54*smoothstep(1.83,3.86,hole);
 }
 vec3 c=base+env*mix(tint*refl,vec3(.76),rim*.78);
 return c*ao*(.28+.72*smoothstep(-29.,-15.,p.y));
}
void tonearm(vec3 ro,vec3 rd,inout float dist,inout vec3 rgb){
 arO=ro; arD=rd; arNear=dist;
 arInv=1./mix(rd,vec3(1.e-8),lessThan(abs(rd),vec3(1.e-8)));
 if(!arIn(vec3(97.,-29.2,-170.),vec3(249.,40.,39.)))return;
 arMat=0;
 if(arIn(vec3(97.,13.,-6.1),vec3(142.,28.,39.)))arShell();
 arBend();
 if(arIn(vec3(110.,12.,-109.),vec3(196.,26.,-22.))){
   arTurn(arP,arAxis,-109.79,-10.,4.05,7);
   arTurn(arP,arAxis,-28.,-12.,5.43,2);
   arTurn(arP,arAxis,-26.,-24.8,5.56,3);
   arTurn(arP,arAxis,-19.,-10.,6.43,1);
 }
 if(arIn(vec3(164.,-29.2,-134.),vec3(218.,39.,-80.)))arBearing();
 if(arIn(vec3(191.,-1.,-170.),vec3(249.,39.,-101.))){
   arTurn(arP,arAxis,11.,67.,5.46,2);
   arTurn(arP,arAxis,27.,33.,16.3,6);
   arTurn(arP,arAxis,32.8,35.,17.,1);
   arTurn(arP,arAxis,35.,60.,18.9,2);
   arTurn(arP,arAxis,38.,39.1,19.,3);
   arTurn(arP,arAxis,54.,55.,19.,1);
   arTurn(arP,arAxis,59.,62.,17.1,1);
 }
 if(arMat!=0){dist=arNear; rgb=arLight(arO+arD*dist);}
}

float easeRamp(float x,float r){float a=clamp(x+r,0.,2.*r);return max(x-r,0.)+a*a/(4.*r);}
void camera(vec2 fc,vec2 pupil,out vec3 ro,out vec3 rd,out vec3 localPos){
 float ratio=iResolution.x/iResolution.y;
 float mobile=1.-s(.68,1.48,ratio);
 float sec=t*2.;
 // Track the bottom of the cut without copying its microscopic vibration.
 float z=3.28+.408*easeRamp(11.2-sec,2.05);
 float track=.251*sin(z*1.063)+.016*sin(z*2.39);
 localPos=vec3(track-.000589*z*z,.341+.014*sin(z*.94)+.10*s(4.,11.,sec),z);
 vec3 tangentView=vec3(-.19*cos((z-.86)*1.063),-.473+.501*s(1.6,9.6,sec),-1.);
 float k=s(5.,13.,sec);
 float a=-.345-.61*s(9.,24.,sec)+.625*s(23.,45.,sec);
 float b=.30-.17*s(12.6,20.,sec)+.14*s(20.,30.,sec)+.55*s(30.,47.,sec);
 // Constant fractional speed through the middle; ease in and out in log space.
 zoom=.481*exp(.2708*(easeRamp(sec-12.3,3.2)-easeRamp(sec-38.65,4.15)));
 zoom*=1.+.082*mobile*s(29.,41.,sec);
 float aimY=.111+.161*zoom*s(16.,23.,sec)*(1.-s(25.,30.9,sec))+6.8*s(23.5,30.5,sec);
 vec3 goal=tip+vec3(0.,aimY,-min(4.,.059*zoom));
 goal=mix(goal,vec3(20.,-19.,33.),s(29.,40.5,sec));
#if STUDY
 b-=lift*.366;
 zoom*=1.+lift*.20;
 goal.y+=lift*26.;
#endif
 vec3 back=vec3(sin(a)*cos(b),sin(b),cos(a)*cos(b));
 vec3 pos=goal+zoom*back;
 vec3 f=normalize(mix(fromLocal(tangentView),-back,k));
 localPos=mix(localPos,toLocal(pos-tip)/pitch,k);
 ro=tip+pitch*fromLocal(localPos);
 vec3 right=normalize(cross(f,vec3(0,1,0))),up=cross(right,f);
 // Keep the top edge of the opening shot fixed on tall screens.
 // Widen only once the view has cleared the bend.
 float fullHeight=iResolution.y;
 float fit=min(fullHeight,iResolution.x*.932);
 float focus=1.099*mix(fullHeight,fit,s(4.32,12.7,sec));
 px=1./focus;
 vec2 offset=(fc-.5*iResolution.xy)*px;
 rd=normalize(f+right*offset.x+up*offset.y);
#if CINEMA
 float lensSize=.00235*(1.-s(22.,31.,sec))+.00087*s(24.,30.,sec);
 float focalPlane=mix(.117,dot(tip-ro,f),s(3.5,11.,sec));
 focalPlane=mix(focalPlane,zoom,s(20.,28.,sec));
 vec3 pinhole=rd*(max(.02,focalPlane)/dot(f,rd));
 vec3 delta=lensSize*zoom*(pupil.x*right+pupil.y*up);
 ro+=delta;
 localPos+=toLocal(delta)/pitch;
 rd=normalize(pinhole-delta);
#endif
}

vec3 studioBG(vec3 rd){
 float a=dot(rd.xz,vec2(.88,.42));
 vec3 c=mix(vec3(.013,.021,.039),vec3(.038,.022,.016),s(-.44,.26,a));
 c*=.48+.86*s(-.12,.75,rd.y);
 c+=tungsten*.24*pulse(4.6*(rd.x-.35))*pulse(3.2*rd.y);
 c+=vec3(.067,.109,.179)*pulse((a+.29)*13.);
 // Out-of-focus lights in the listening room.
 vec2 a2=vec2(atan(rd.x,-rd.z+.00001),rd.y);
 for(int i=0;i<10;i++){
  float id=float(i);
  vec2 coord=a2-vec2(-.44+.201*id,.044+.24*h2(vec2(id,14.)));
  float u=length(coord);
  float w=.013+.044*h2(vec2(id,9.));
  float b=.25*pulse(u/(1.7*w))+.58*(1.-s(w*.69,w*1.23,u))+.16*pulse((u-w)*53.);
  c+=mix(tungsten,skyBlue,s(.33,.98,h2(vec2(id,7.))))*b*(.045+.61*h2(vec2(id,3.)));
 }
 return c;
}
vec3 film(vec3 ro,vec3 rd,vec3 localPos,vec2 aperture){
 vec3 d=toLocal(rd);
 vec3 bg=studioBG(rd);
 float z=10000.;
 vec3 c=bg;
#if STUDY
 if(elapsed>=3.24&&elapsed<7.5)bg=mix(vec3(.008,.017,.041),bg,s(5.65,7.5,elapsed));
 c=bg;
#endif
 float closeZ=0.;
 vec3 normal=vec3(0.,1.,0.);
 bool relief=false;
 float footprint=0.;
 if(zoom<14.2){
  relief=traceCut(localPos,d,112.,closeZ,normal);
  if(relief){
   z=closeZ*pitch;
   footprint=s(4.8,22.,closeZ);
   c=grooveSkin(localPos+closeZ*d,d,normal,closeZ);
  }
 }
 if(!relief||footprint>0.){
  float farZ=10000.;
  vec3 base=bg;
  platter(ro,rd,farZ,base);
#if STUDY
  vec3 deckEye=ro;deckEye.y+=lift*91.;
  deck(deckEye,rd,farZ,base);
#else
  deck(ro,rd,farZ,base);
#endif
  if(farZ>ro.y*1.4+28.&&t<15.){
    if((ro+rd*farZ).y< -10.)base=mix(bg,base,s(10.,14.,t));
  }
  float planeZ=-ro.y/min(rd.y,-.0000001);
  if(rd.y<0.&&abs(planeZ-farZ)<.008&&farZ<500.&&zoom>.95){
   vec3 hit=ro+rd*farZ;
   if(length(hit.xz-tip.xz)<45.){
    vec3 image=vec3(0.);
    float refl=88.;
    vec3 ray=vec3(rd.x,-rd.y,rd.z);
#if CINEMA
    vec2 bands=normalize(hit.xz);
    ray.xz+=bands*(.028*aperture.x);
    ray.y+=.024*aperture.y;
    ray=normalize(ray);
#endif
    needle(hit+vec3(0.,.00003,0.),ray,refl,image);
    if(refl<88.){
     float amp=(.049+.15*pow(sat(1.+rd.y),3.))*(1.-s(0.,34.,refl));
     base=mix(base,min(image,vec3(.52)),amp*s(.95,2.7,zoom));
    }
   }
  }
  base=mix(base,bg,s(784.,1675.,farZ));
  if(relief){
    c=mix(c,base,footprint);
    // Decrease the occluding relief with the same filter as its color.
    if(rd.y<0.&&abs(planeZ-farZ)<.008&&farZ<500.)z=mix(z,farZ,footprint);
  }
  else{z=farZ;c=base;}
 }
 // Ray depth resolves the diamond as the camera rises over the ridge.
 float dist=z;
 vec3 stylus=vec3(0.);
#if STUDY
 ro.y-=lift*119.;
#endif
 // Cull at the far bend to prevent a subpixel glint at the edge.
 if(t>=0.)needle(ro,rd,dist,stylus);
 if(t>7.2)tonearm(ro,rd,dist,stylus);
 if(dist<z){
  if(dist>45.&&t<14.)stylus=mix(bg,stylus,s(10.97,14.,t));
  c=stylus;
  z=dist;
 }
 // Near-field scatter, including the same reflected light on every solid.
 float air=(1.-s(.53,5.70,zoom))*s(.32,2.55,z);
 vec3 scatter=mix(vec3(.020,.035,.069),vec3(.098,.048,.023),s(-.31,.57,rd.x));
 c=mix(c,scatter,air*(.61-.46*s(7.,40.,z)));
 return c;
}

void mainImage(out vec4 fragColor,in vec2 fragCoord){
 float sec=mod(iTime,56.);
#if STUDY
 // Let the mesh fold into the cut before introducing the stylus.
 elapsed=.5*(sec-8.*s(8.,28.,sec));
 t=elapsed<3.24?14.87+1.05*elapsed:24.*max(0.,elapsed-3.5)/20.5;
 lift=s(19.1,20.89,elapsed)*(1.-s(21.88,23.57,elapsed));
#else
 // Start further down the groove. Match the original pullback with
 // continuous position and speed at 18 s, after the diamond is visible.
 float lead=max(0.,18.-sec);
 t=.5*(sec-8.+.018*lead*lead);
#endif
 radial=normalize(tip.xz); tangent=vec2(-radial.y,radial.x);

 vec3 rgb=vec3(0.);
#if CINEMA
 int samples=t<3.5?3:(t<10.6?4:2);
#else
 int samples=1;
#endif
 for(int i=0;i<samples;i++){
  vec2 sub=vec2(0.);
  vec2 pupil=vec2(0.);
  float tau=t;
#if CINEMA
  float id=float(i);
  float u=(id+.5)/float(samples);
  float q=h2(fragCoord);
  float angle=TAU*(.618033989*id+q);
  pupil=sqrt(u)*vec2(cos(angle),sin(angle));
  sub=fract(vec2(.75487766,.56984029)*id+vec2(q,h2(fragCoord.yx+61.)))-.5;
  // Exposure is shorter than the frame interval to retain the print detail.
  tau+=(u-.5)*.009;
#endif
  spin=TAU*(.298*easeRamp(tau-16.47,3.17)+.006*easeRamp(tau-10.1,2.13));
  vec3 ro,rd,origin;
  camera(fragCoord+sub,pupil,ro,rd,origin);
  rgb+=film(ro,rd,origin,pupil);
 }
 rgb/=float(samples);
 vec2 v=fragCoord/iResolution.xy-.5;
 rgb*=1.16-.88*dot(v,v);
 rgb=max(rgb,vec3(0.));
 rgb=clamp((rgb*(2.51*rgb+.03))/(rgb*(2.43*rgb+.59)+.14),0.,1.);
 rgb=pow(rgb,vec3(.454545));
 rgb=mix(rgb,vec3(dot(rgb,vec3(.235,.674,.091))),.118);
 float grain=fract(52.982*fract(dot(fragCoord+floor(t*60.)*4.1,vec2(.06711056,.00583715))));
 rgb+=.022*(grain-.5);
#if STUDY
 if(elapsed<4.76){
  vec2 uv=fragCoord/iResolution.xy;
  float wave=length((uv-vec2(.44,.52))*vec2(1.5,1.))-.01-(elapsed-2.00)*1.16;
  vec3 init=vec3(uv,.5+.5*sin(1.75*(elapsed-3.)));
  float cover=(1.-s(-.09,.085,wave))*(1.-s(3.95,4.75,elapsed));
  rgb=mix(rgb,init+.006*(grain-.5),cover)+vec3(1.,.64,.32)*.25*pulse(wave*68.);
 }
#endif
 fragColor=vec4(rgb*(1.-s(23.5,23.998,t)),1.);
}

/*
filteredStripes and fresnelSchlick from shader-art-coding.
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
