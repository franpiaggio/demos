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
// Looped capillary and wind waves. The wavenumbers follow a geometric
// series. Snap phase velocities to full periods over the shot.
vec3 fresnelSchlick(float u, vec3 f0) {
    float m = clamp(1.0 - u, 0.0, 1.0);
    float m2 = m * m;
    return f0 + (1.0 - f0) * (m2 * m2 * m);
}
float phase;
vec3 cloudSky(vec2 uv,vec3 sky){
 vec2 rel=(uv-solar)*vec2(ASPECT,1.);
 float d=length(rel);
 vec2 q=vec2(uv.x*7.6,uv.y*17.4-5.)+vec2(.132*cos(phase),.06*sin(phase));
 q.y+=.14*sin(q.x*2.2)+.41*uv.x;
 float wisp=fb(q*vec2(.75,1.6)+8.);
 vec2 f=q+.42*wisp+.12*vec2(cos(phase),sin(phase));
 float pile=.60*fb(f)+.23*fb(f*2.74)+.12*fb(f*8.37)+.05*N(f*44.);
 float clear=st(.0,.269,d);
 float a=st(.43,.61,pile)*(.52+.49*clear)*st(.679,.76,uv.y);
 float glow=exp(-5.*d);
 vec3 lo=mix(vec3(.286,.326,.436),vec3(.816,.521,.362),glow+.13);
 vec3 hi=mix(vec3(.893,.592,.434),vec3(1.,.912,.633),glow);
 float edge=st(.476,.635,pile+clamp(.04*(q.y-11.),-.02,.10));
 vec3 c=mix(sky,mix(hi,lo,edge),a*.76);
 c+=vec3(.059,.043,.031)*st(.46,.73,wisp);
 c+=vec3(.34,.22,.07)*exp(-10.*d);
 return c;
}
vec2 ripples(vec2 p,float texel,float grazing){
 float angle=1.283;
 float wavenumber=.421;
 float steep=.46;
 vec2 slope=vec2(0.);
 for(int j=0;j<10;j++){
   float fi=float(j);
   vec2 dr=vec2(cos(angle),sin(angle));
   float footprint=texel*length(vec2(dr.x,dr.y/max(.052,grazing)));
   float resolve=1.-st(1.2,4.2,footprint*wavenumber);
   float omega=floor(5.093*sqrt(9.81*wavenumber)+.5);
   float th=wavenumber*dot(p,dr)-omega*phase+13.34*fi;
   float w=sin(th);
   float slopeValue=cos(th)*exp(.97*(w-1.));
   slope+=dr*(steep*resolve*slopeValue);
   p+=.49*slopeValue*dr/(wavenumber+.1);
   wavenumber*=1.548;angle+=1.92477;steep*=.912;
 }
 return slope;
}
vec3 lake(vec2 uv,vec3 body,float pix){
 vec3 r=rayAt(uv);
 vec2 p=-altitude*r.xz/r.y;
 float t=altitude/(-r.y);
 float texel=t*pix/lens;
 float y=uv.y;
 float distToEdge=abs(shoreX(min(t,1510.))-p.x)+max(0.,t-1510.)*2.;
 
 vec2 drift=vec2(cos(phase),sin(phase));
 float eddy=fb(p*vec2(.011,.021)+drift*.55);
 float wind=.34+.78*st(.24,.81,eddy);
 vec2 warped=p+9.2*vec2(eddy-.5,fb(p*.016+12.)-.5);
 vec2 slope=ripples(warped,texel,-r.y);
 vec2 fine=vec2(N(p*vec2(.39,.253)+.87*drift),N(.60*p-1.36*drift))-.5;
 vec2 chop=(slope+.26*fine*min(1.,1.23/texel))*wind;
 vec2 n=normalize(vec3(chop*.092,1.)).xy;
 float dy=max(.0,bank(uv.x)-y);
 float mirrorLine=bank(uv.x);
 float skyY=2.*mirrorLine-y;
 vec2 projected=vec2(uv.x+.055*chop.x+.012*(eddy-.5),skyY+min(1.,dy*79.)*(.113*chop.y+.053*chop.x+.046*(eddy-.5)));
 vec3 reflectSky=textureLod(iChannel0,projected,2.38).rgb;
 float facing=sat(dot(normalize(-r),normalize(vec3(n.x,1.,n.y))));
 float fres=fresnelSchlick(facing,vec3(.022)).x;
 vec3 water=mix(vec3(.016,.179,.236),vec3(.088,.322,.385),st(-.03,.59,y));
 water+=vec3(.024,.13,.121)*bell((distToEdge-24.)/31.)*st(.0,.38,.49-y);
 water+=vec3(.035,.042,.051)*(eddy-.48);
 float percent=sat(.128+.583*fres+.16*st(.37,.56,uv.y));
 water=mix(water,reflectSky,percent);
 water+=vec3(.041,.087,.107)*(chop.y+.42*chop.x);
 water=mix(water,vec3(.058,.126,.14),.41*exp(-dy*18.));
 water=mix(water,vec3(.125,.173,.148),.42*exp(-abs(distToEdge)*.03));
 // A field of microfacets forms the path of light, not a painted stripe.
 float lateral=uv.x-solar.x;
 float stretch=abs(skyY-solar.y);
 float sparkle=(chop.x*.9+chop.y*.44+.53*fine.y);
 float width=.022+.087*dy;
 float shine=bell((lateral+.007*sin(96.*y+.53*drift.x)+sparkle*.048)/width);
 float diffuse=bell(lateral/(width*2.6))*exp(-3.6*stretch);
 float scatter=bell((lateral+.042*sparkle)/(.228+dy*.217))*exp(-2.76*stretch);
 float glint=st(.068,.48,sparkle+.18*eddy);
 water=mix(water,vec3(.731,.564,.376),.53*scatter);
 water+=vec3(.38,.205,.091)*diffuse*(.61+.36*sparkle);
 water+=vec3(1.,.755,.402)*(glint*glint+.12)*shine*1.33*exp(-3.94*stretch)*(.96-.71*st(.43,.56,y));
 water+=vec3(.049,.085,.103)*st(.19,.54,sparkle)*wind;
 water*=mix(vec3(.792,.902,.997),vec3(1.),st(.023,.89,scatter+shine));
 water+=vec3(.006,.021,.028)*(N(p*vec2(.023,.210)+drift)-.5);
 // Near shore reflections are shorter than those of the mountains.
 vec4 pier=textureLod(iChannel0,uv+vec2(chop.x*.002,.0058+.011*chop.y),1.6);
 float occupancy=pier.a*max(st(.002,.03,dy),.55*st(.426,.495,y));
 float mist=st(.452,.61,y);
 water=mix(water,vec3(.606,.642,.661)+vec3(.287,.142,.022)*bell((uv.x-.23)/.119),.52*mist);
 return mix(water,vec3(.026,.073,.094)+.44*pier.rgb,occupancy*.61);
}
// A pair of wings, banking with the air currents above the lake.
vec3 flight(vec3 c,vec2 uv,float tm,float pixel){
 if(uv.y<.505||uv.y>.883)return c;
 for(int i=0;i<5;i++){
   float j=float(i);
   vec3 r=seeds(vec2(52.,j+3.));
   float s=fract(tm+.245+.067*r.x+(i>2?.42:0.));
   float k=TAU*s;
   float h=.693+.073*sin(2.*k+.47)+.077*(r.y-.5)+.018*sin(4.*k+j);
   vec2 rel=vec2((uv.x-1.134+1.28*s)*ASPECT,uv.y-h);
   float b=.0097+.0052*r.z;
   if(abs(rel.x)>b*1.21||abs(rel.y)>b*1.27)continue;
   float bankAngle=-.321*cos(2.*k+.47)-.17*cos(4.*k+j);
   vec2 p=mat2(cos(bankAngle),-sin(bankAngle),sin(bankAngle),cos(bankAngle))*rel/b;
   float beat=cos(53.*k+4.*j)*st(.02,.68,cos(6.*k+2.71*j));
   float a=abs(p.x);
   float joint=.138+.239*beat;
   float tip=.042+.60*beat+.067*sin(14.*k+j);
   float wing=mix(mix(0.,joint,min(1.,a*2.)),tip,st(.461,1.,a));
   float thickness=.026+.047*bell((a-.28)/.42)+.064*bell(a/.107);
   float d=max(abs(p.y-wing)-thickness,a-1.+.104*abs(beat));
   float aa=.72*pixel/b;
   float opacity=1.-st(-aa,aa,d);
   c=mix(c,vec3(.049,.06,.066)+.21*bell((uv.x-solar.x)/.15),opacity*.96);
 }
 return c;
}
// A launch on its way out of the bay. Kelvin wake projected into the shot.
vec3 lancha(vec3 c,vec2 uv,float tm,float pixel){
 float u=fract(tm-.3047);
 vec2 q=vec2(.193-.175*u,.391-.144*u+.012*sin(3.14159*u));
 vec2 a=(uv-q)*vec2(ASPECT,1.);
 if(a.x<-.02||a.x>.267||abs(a.y)>.176)return c;
 float slope=(.144-.0377*cos(3.14159*u))/(.175*ASPECT);
 float y=a.y-a.x*slope;
 float d=max(.0,a.x);
 float w=.0021+.136*d;
 if(abs(y)>.018+w)return c;
 float fade=st(.0,.048,u);
 vec3 wake=vec3(.914,.893,.77);
 if(d>0.&&abs(y)<1.56*w&&d<.252){
   float turbulence=fb(vec2(d*217.-u*172.,y*555.));
   float v=abs(y+.28*w*(turbulence-.5))/w;
   float peak=bell((v-.917)/(.081+min(.48,.46*pixel/w)));
   float swash=cos(541.*d-417.*u+4.*sin(v*4.)+turbulence*2.7);
   float foam=.62*peak+.26*bell((v-.68)/.31)*(.48+.49*swash)+.18*bell(v/.45);
   foam+=.43*exp(-72.*d)*bell(v/.67);
   float strength=(1.-st(.011,.252,d))*st(d,d+.019,u*.339);
   c=mix(c,wake,strength*fade*foam*(.57+.78*turbulence));
 }
 if(abs(a.x)<.017&&abs(a.y)<.017){
   float b=.0108+.0046*u;
   vec2 p=a/b;
   p.y-=.136*p.x;
   float aa=pixel/b;
   float hull=max(abs(p.y+.046)-.126+.22*max(0.,-p.x-.63),abs(p.x)-.883);
   float roof=max(abs(p.y-.205)-.126,abs(p.x-.053)-.452+.56*(p.y-.16));
   float glass=max(abs(p.y-.201)-.071,abs(p.x-.06)-.352);
   float occl=bell((p.y+.314)/.137)*bell(p.x/.85);
   c*=1.-fade*.68*occl;
   vec3 paint=mix(vec3(.997,.932,.771),vec3(.082,.124,.151),1.-st(-.5*aa,.5*aa,glass));
   if(p.y<-.021)paint=vec3(.285,.093,.061);
   c=mix(c,paint,(1.-st(-aa,aa,min(roof,hull)))*fade);
   c+=vec3(.74,.563,.31)*bell(length(p-vec2(-.20,.33))/.115)*fade;
 }
 return c;
}
// Backlit cypresses on the slope below the lookout. The branch tiers
// are asymmetric and the softer tips move a little farther in the wind.
vec3 overlook(vec3 c,vec2 uv,float pixel){
 if(uv.y>.371)return c;
 for(int k=0;k<2;k++){
   float row=float(k);
   float space=.052+.055*row;
   vec2 p=uv+vec2(.021*sin(phase),.009*(1.-cos(phase)))*(1.2+row);
   float grid=p.x*ASPECT/space+4.36*row;
   for(int j=-1;j<=1;j++){
     float idx=floor(grid)+float(j);
     vec3 seed=seeds(vec2(idx+1.23,7.9*row+8.));
     float originX=idx+.22+.54*seed.x;
     float gx=(originX-4.36*row)*space/ASPECT;
     float left=bell((gx-.034)/.061);
     float right=bell((gx-.978)/.074);
     float edge=max(left,right);
     float summit=-.056+.078*seed.z+.021*sin(gx*37.)+.036*bell((gx-.3)/.18);
     summit+=(.097+.183*seed.y)*edge+.071*row*seed.x;
     if(p.y>summit+.002)continue;
     float h=summit+.115+.187*row;
     float down=(summit-p.y)/max(h,.03);
     float x=(grid-originX)*space;
     float wind=sin(phase*4.+gx*31.)+.39*sin(phase*9.+gx*115.);
     x+=h*((seed.z-.5)*.082+.0033*wind)*sq(1.-down);
     float radius=max(.0001,.208*h*(.012+pow(max(.0,down),.84)));
     if(abs(x)>radius*1.48+.001)continue;
     vec2 coord=vec2(x,h*down)+seed.xy*35.;
     float bough=fb(coord*vec2(281.,203.));
     float twig=N(coord*vec2(1013.,806.));
     float grain=.58*twig+.42*N(coord*vec2(1731.,1405.));
     float radiusAt=abs(x)/radius;
     float whorl=down*(13.+10.*seed.y)-.53*radiusAt+.391*bough;
     float branch=fract(whorl+seed.x+.19*sign(x));
     float spaceY=sat(.79*branch+.68*bough+.49*grain-.39);
     float outline=.097+.891*spaceY+.46*(bough-.5)+.46*(grain-.5);
     float bole=(.00019+.0051*down)*(.66+.81*row);
     float d=min(abs(x)-bole,abs(x)-radius*outline);
     float a=(1.-st(-pixel,pixel,d))*st(-pixel,2.*pixel,summit-p.y);
     float edgeLight=st(.11,.94,radiusAt+.29*branch+.32*(grain-.5));
     float backLight=st(.22,.88,.49+.29*sign(x)*sign(.23-gx)+.63*(bough-.5));
     vec3 color=vec3(.011,.033,.034)+vec3(.028,.044,.034)*(grain+.46*spaceY);
     color+=vec3(.406,.216,.076)*edgeLight*backLight*sat(.31+.87*(bough-.42)+.6*(grain-.5));
     color*=.76+.21*seed.x+.21*(1.-row);
     color+=vec3(.074,.045,.012)*left*(1.-row*.75);
     c=mix(c,color,a);
   }
 }
 return c;
}
void mainImage(out vec4 fragColor,in vec2 fc){
 vec2 view=fc/iResolution.xy;
 float aspect=iResolution.x/iResolution.y;
 float clock=mod(iTime,32.)/32.;
 phase=TAU*clock;
 float rise=.5-.5*cos(phase);
 float zoom=.943-.323*rise;
 vec2 span=vec2(min(1.,aspect/ASPECT),min(1.,ASPECT/aspect))*zoom;
 float vertical=1.-st(.65,1.67,aspect);
 float arc=(.027+.161*rise)*sin(phase);
 vec2 point=vec2(.50+.94*arc-.047*rise*sq(cos(phase)),.50-.04*rise-.74*arc);
 point.x=mix(point.x,.444+.113*sin(phase),vertical);
 point.y-=vertical*rise*(.052+.047*sin(phase));
 point=clamp(point,span*.5+.001,1.-span*.5-.001);
 vec2 uv=point+(view-.5)*span;
 float pixel=span.y/iResolution.y;
 float mip=max(0.,log2(pixel*float(textureSize(iChannel0,0).y)));
 vec4 layer=textureLod(iChannel0,uv,mip);
 vec3 c=layer.rgb;
 if(uv.y<.595&&layer.a<.999){
    vec3 water=lancha(lake(uv,c,pixel),uv,clock,pixel);
    c=mix(water,c,st(.0,.79,layer.a));
 }else if(uv.y>.60&&layer.a<.999){
    c=mix(c,cloudSky(uv,c),st(.01,.28,1.-layer.a));
 }
 c=flight(c,uv,clock,pixel);
 c=overlook(c,uv,pixel);
 c*=1.073-.416*dot(view-.5,view-.5);
 c+=c*(1.-clamp(c,0.,1.))*(c-.47)*.23;
 c+=vec3(.006,.009,.015)*exp(-5.*max(c.r,c.g));
 fragColor=vec4(c,1.);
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
