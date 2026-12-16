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

float t;
float px;
float level;
vec3 cam;
float aur;
float scope;
// Aurora curtain folds travel north over the ridge. The fainter red
// emission comes from above the sharper green lower edge.
vec3 ribbon(vec2 a, float k){
 float x=a.x,y=a.y;
 float w=.084*t+1.97*k;
 float u=x+.134*sin(x*4.+w)+.28*y+.045*cos(x*12.7-t*.142+k);
 u+=.013*sin(37.*u+.38*t)+.016*sin(5.*w+21.*u);
 float p=.58+.26*sin(5.37*u+w)+.16*sin(13.8*u+1.78*w);
 float h=.415-.117*k+.213*sin(2.95*u+1.2*w)+.057*p+.037*sin(14.*u+w);
 float v=y-h;
 float threads=.33+.66*N(vec2(u*153.+k,t*.213))+.42*N(vec2(413.*u,.087*t));
 float waves=st(.17,.89,p);
 float gauze=bell((v-.034)/.11);
 float curtain=st(-.041,.044,v)*exp(-max(v,0.)*7.47);
 float fold=st(.11,.66,p)*(.26+.74*threads)*curtain+.106*gauze;
 vec3 base=mix(vec3(.018,.774,.501),vec3(.17,.503,.792),sat(.21-.69*x+.4*k));
 vec3 glow=mix(base,vec3(.701,.152,.415),st(.041,.303,v));
 return glow*(fold+.17*gauze*waves)*(.28+.61*waves)*(.56+.44*bell(x/.632));
}
vec3 meteor(vec2 a,float start,vec2 origin,vec2 dir){
 float s=(t-start)*.787;
 if(s<=0.||s>=1.)return vec3(0.);
 vec2 diff=a-(origin+s*dir);
 vec2 axis=normalize(dir);
 float r=-dot(diff,axis);
 float w=abs(dot(diff,vec2(axis.y,-axis.x)));
 float f=bell(w/max(.00056,.82*px))*st(-.002,0.,r)*exp(-max(r,0.)*26.);
 f+=.84*bell(length(diff)/.0022)+.29*bell(length(diff)/.0076);
 return vec3(.646,.909,1.)*f*st(.0,.27,s)*(1.-st(.59,1.,s));
}
// Project the horizon and waterfront at separate radii.
vec3 vault(vec2 a,float blur){
 float h=max(.005,a.y);
 vec2 uv=vec2(.5+a.x/2.56,1./3.+h/1.92);
 vec4 layer=textureLod(iChannel0,uv,blur);
 vec3 c=layer.rgb;
 if(layer.a>.3){
   float air=bell((h-.058)/.047);
   c+=vec3(.036,.061,.083)*air;
   if(h<.22){
     float fog=fb(vec2(a.x*7.3-t*.079,h*63.)+.874*fb(a*8.+.011*t));
     c+=vec3(.099,.158,.213)*st(.411,.786,fog)*air;
   }
   return c;
 }
 if(h>.123){
   vec3 curtains=ribbon(a,0.)+.538*ribbon(a,1.);
   c+=aur*curtains*(1.-st(.05,.343,layer.a))*st(.119,.258,h);
   c+=meteor(a,6.07,vec2(-.18,.629),vec2(-.422,-.349));
   c+=meteor(a,21.19,vec2(.51,.55),vec2(-.346,-.313));
 }
 return c;
}
vec4 village(vec2 q,float blur){
 if(q.x<-.294||q.y<-.001||q.y>.186)return vec4(0.);
 vec2 p=vec2((q.x+.32)/1.632,(q.y+.009)/1.224);
 vec4 b=textureLod(iChannel0,p,blur);
 vec4 halo=textureLod(iChannel0,p,max(3.24,blur+.41));
 vec3 light=vec3(.58,.206,.046)*max(.0,halo.r-halo.b*.75);
 b.rgb+=light;
 b.a=max(b.a,halo.a*.22);
 return b;
}
float shore(float x){
 return 1080.-672.*st(-.271,.948,x)+68.*cos(x*6.42+.73);
}
vec3 panorama(vec2 a,float blur){
 vec2 plane=vec2(sin(a.x),cos(a.x));
 float advance=dot(plane,cam.xz);
 float lateral=dot(plane,vec2(-cam.z,cam.x));
 float distanceTown=shore(a.x);
 float correction=max(245.,distanceTown-advance);
 float cityAngle=a.x+atan(lateral,correction);
 float factor=correction/distanceTown;
 vec2 q=vec2(cityAngle,(a.y+cam.y/correction)*factor);
 vec2 ridgeA=a+vec2(lateral,cam.y)*(.000193-.000085*st(.15,.4,a.y));
 vec3 sky=vault(ridgeA,blur);
 if(q.y<.20&&q.x>-.29){
   vec4 town=village(q,max(0.,blur+.35));
   sky=sky*(1.-town.a)+town.rgb;
 }
 return sky;
}

// Water waves driven by gravity, resolved only up to the pixel footprint.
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
 float footprint=px*dist/max(.016,grazing);
 vec2 wind=vec2(N(.094*hit+t*.074),N(.185*hit-t*.11));
 vec2 g=waves(hit+wind*1.24,footprint);
 float small=1.-st(.03,.7,footprint);
 vec2 na=vec2(N(hit*3.62+.49*t),N(hit*6.07-.78*t))-.5;
 vec2 b=hit*vec2(.84,1.57);
 vec2 chaos=vec2(N(b+.431*t),N(b*2.2-.243*t))-.5;
 float s=.47+.74*wind.x;
 float distant=st(.26,6.,footprint);
 vec2 farChop=vec2(N(hit*vec2(.096,.31)+.17*t),N(hit*vec2(.046,.18)+.348*t))-.5;
 return s*(.098*g+.018*na*small+.034*chaos*(1.-distant)+.027*farChop*distant)*(1.-.77*st(12.,113.,footprint));
}
vec3 lake(vec2 a,vec2 slopes,float depth){
 float y=-a.y;
 float x=a.x;
 float flick=sat(.51+13.*slopes.y+6.*slopes.x);
 float angular=.33+1.2*y;
 vec2 shift=vec2(slopes.x*angular,slopes.y*1.79);
 vec2 r=vec2(x,y)+shift;
 float path=exp(-abs(y-.3)*7.);
 float smoothWater=st(.02,1.25,depth*px);
 float blur=level+.64+.78*st(.02,.616,y)+.96*smoothWater;
 vec3 ref=vault(vec2(r.x,abs(r.y)),blur);
 float fres=fresnelSchlick(sat(sin(y)+slopes.y),vec3(.021)).r;
 vec3 body=vec3(.006,.071,.106)+vec3(.013,.046,.05)*flick;
 vec3 c=mix(body,ref*vec3(.813,.935,.991),.39+.49*fres);
 // The lights stretch down the wave crests, with broken amber highlights.
 float dist=shore(x);
 float lateral=sin(x)*(-cam.z)+cos(x)*cam.x;
 float advance=dot(vec2(sin(x),cos(x)),cam.xz);
 float nearX=x+atan(lateral,max(245.,dist-advance));
 float dy=max(0.,y-cam.y/max(245.,dist-advance));
 if(nearX>-.26&&dy<.472){
   float height=abs(dy+shift.y)*.676;
   vec4 town=village(vec2(nearX+shift.x*1.46,height),level+1.168+.885*smoothWater);
   c=c*(1.-town.a*.86)+town.rgb*(.5+.44*flick);
   vec3 lamps=village(vec2(nearX+shift.x*.62,.005+.004*flick),level+1.54+.91*smoothWater).rgb;
   c+=lamps*(.127+.766*flick*flick)*exp(-dy*10.86);
 }
 float moon=x+.412;
 float g=bell((moon+slopes.x*2.)/(.017+.084*y));
 float shine=g*bell((y-.315+shift.y)/.162);
 c+=vec3(.72,.952,1.)*shine*pow(flick,4.)*.8;
 c+=vec3(.063,.117,.153)*bell(moon/.16)*(.4+.6*flick)*path;
 c+=vec3(.237,.361,.467)*bell((moon+slopes.x*1.61)/(.032+.052*y))*flick*flick*bell((y-.22)/.235);
 c=mix(c,ref*.77,.31*smoothWater);
 c+=vec3(.009,.071,.081)*st(.12,.48,y)*(.5+flick);
 c+=vec3(.028,.069,.091)*bell((y-.055)/.05)*flick;
 return c;
}

// Two spans, one aligned to the end of the pier and one to the beach.
// Intersect each sightline with a vertical plane in lake coordinates.
float wedge(vec2 u,vec2 v){return u.x*v.y-u.y*v.x;}
vec3 embarcadero(vec3 c,vec3 ray,vec2 slope,vec2 start,vec2 endPt,float corner){
 vec2 dir=endPt-start;
 float span=length(dir);
 dir=dir/span;
 float denom=wedge(ray.xz,dir);
 if(abs(denom)<.00001)return c;
 float tHit=wedge(start-cam.xz,dir)/denom;
 if(tHit<=5.)return c;
 float x=dot(cam.xz+tHit*ray.xz-start,dir);
 float y=cam.y+tHit*ray.y;
 float aa=px*tHit*.72;
 if(x< -6.||x>span+6.||y>14.||y< -33.)return c;
 bool mirror=y<0.;
 float under=mirror?exp(y*.128)*.87:1.;
 if(mirror){
   x+=slope.x*84.;
   y=abs(y-slope.y*151.);
 }
 float lamppost=mod(x+10.,20.)-10.;
 float pile=mod(x+2.,4.)-2.;
 float mask=st(-aa,aa,x)*(1.-st(-aa,aa,x-span));
 float lit=bell(lamppost/4.7);
 vec3 paint=mix(vec3(.063,.073,.087),vec3(.197,.118,.074),N(vec2(x*.47,1.)));
 float a=(1.-st(.38-aa,.38+aa,abs(pile)))*(1.-st(1.7,2.14,y));
 float deck=(1.-st(.46-aa,.46+aa,abs(y-1.72)));
 paint=mix(paint,vec3(.069,.048,.037)+vec3(.264,.113,.043)*lit,deck);
 paint+=vec3(.721,.443,.124)*bell((y-2.09)/(.08+aa))*(.21+.84*lit);
 a=max(a,deck);
 float pole=1.-st(.094-aa,.094+aa,abs(lamppost));
 a=max(a,pole*(1.-st(6.21,6.46,y)));
 float bar=1.-st(.048-aa,.048+aa,abs(y-3.2));
 a=max(a,bar);
 c=mix(c,paint,a*mask*under);
 if(x>-.67&&x<span+1.){
   vec2 d=vec2(lamppost,y-6.24);
   float glow=.12*bell(length(d)/4.07)+.55*bell(length(d)/1.22)+1.68*bell(length(d)/(.29+.47*aa));
   vec3 hue=x<6.&&corner>.5?vec3(1.,.16,.058):vec3(1.,.568,.201);
   c+=hue*glow*under;
   if(mirror)c+=hue*bell(lamppost/1.31)*exp(-.072*y)*.416*st(-.011,.023,slope.y);
 }
 return c;
}

// Sailboats are anchored in the horizontal plane. We project the reflected
// rays from an eye mirrored across the waterline, then disturb the surface.
vec3 mooring(vec3 c,vec3 ray,vec2 slopes,vec2 center,float beam,float key,float side){
 vec2 r=center-cam.xz;
 float dist=length(r);
 vec2 front=r/dist;
 float v=dot(front,ray.xz);
 if(v<.14)return c;
 float z=dist/v;
 float u=dot(vec2(front.y,-front.x),ray.xz)*z;
 float sway=.017*sin(1.37*t+key)+.024*sin(.788*t+3.*key);
 float off=ray.y*z+cam.y-.071*sin(t*1.89+key);
 bool mirror=off<.0;
 vec2 local=vec2(u,abs(off));
 
 if(abs(local.x)>beam*.81||local.y>beam*1.6)return c;
 float gl=0.;
 if(mirror){
   local+=slopes*vec2(.59,1.41)*min(z,3.6*beam);
   gl=bell(local.x/(.13*beam))*exp(off*.351);
   local.y=abs(local.y);
 }
 vec2 uv=mat2(1.,sway,-sway,1.)*local/beam;
 uv.x*=side;
 uv+=vec2(.5,.04);
 float lod=max(0.,log2(px*z*float(textureSize(iChannel0,0).x)*.113/beam));
 if(uv.x>.003&&uv.y>.003&&uv.x<.997&&uv.y<.997){
   vec2 at=vec2(.4125+.125*(uv.x+step(.5,key)),(1.+uv.y)/6.);
   vec4 boat=textureLod(iChannel0,at,min(3.4,lod+(mirror?.54:.0)));
   vec3 color=boat.rgb;
   color*=mix(vec3(.682,.788,.913),vec3(.954,1.,1.),st(.042,.153,uv.y));
   float b=length(uv-vec2(.48,.145));
   color+=vec3(.379,.135,.021)*exp(-13.*b);
   vec2 d=uv-vec2(.446,.966);
   color+=(key<.5?vec3(1.,.035,.002):vec3(.02,.952,.274))*.59*bell(length(d)/.015);
   float opacity=mirror?.741*exp(off*.17):1.;
   c=c*(1.-boat.a*opacity)+color*opacity;
 }
 if(mirror)c+=vec3(.742,.362,.109)*gl*st(-.01,.026,slopes.y);
 return c;
}
vec3 fleet(vec3 c,vec3 ray,vec2 slopes){
 if(ray.y<.186){
   for(int i=0;i<7;i++){
     float j=float(i);
     vec3 r=seeds(vec2(j,71.));
     c=mooring(c,ray,slopes,vec2(-126.+j*62.+44.*r.z,400.-31.*j+21.*r.y),11.+r.x*8.,r.y,r.x>.5?-1.:1.);
   }
 }
 if(ray.y<.084){
    c=embarcadero(c,ray,slopes,vec2(144.,251.),vec2(390.,394.),0.);
    c=embarcadero(c,ray,slopes,vec2(79.,267.),vec2(144.,251.),1.);
 }
 c=mooring(c,ray,slopes,vec2(-49.,146.),9.2,.782,-1.);
 c=mooring(c,ray,slopes,vec2(20.6,49.),13.2,.18,1.);
 return c;
}
vec3 grove(vec3 c,vec3 ray,vec2 where,float height,float key,float root){
 if(where.y<=cam.z)return c;
 vec2 r=where-cam.xz;
 vec2 n=normalize(r);
 float v=dot(ray.xz,n);
 if(v<=.034)return c;
 float depth=length(r)/v;
 float dx=dot(ray.xz,vec2(n.y,-n.x))*depth;
 float dy=cam.y-root+ray.y*depth;
 vec2 a=vec2(dx/(.55*height)+.5,dy/height);
 if(a.y>.998||a.y<=.001)return c;
 a.x+=.006*sq(a.y)*sin(1.024*t+.07*dy+key);
 if(a.x<.004||a.x>.996)return c;
 float id=mod(key,6.);
 a=vec2(.06875*(id+a.x),(1.+a.y)/6.);
 vec4 ink=textureLod(iChannel0,a,clamp(log2(float(textureSize(iChannel0,0).x)*.125*px*depth/height)+.41,.34,2.4));
 return c*(1.-ink.a)+ink.rgb;
}
vec3 onShore(vec3 c,vec3 ray){
 if(cam.z>3.)return c;
 c=grove(c,ray,vec2(-31.,2.),48.,4.,-24.);
 c=grove(c,ray,vec2(21.,-.8),42.,2.,-24.);
 c=grove(c,ray,vec2(-28.15,-3.),42.,0.,-21.);
 c=grove(c,ray,vec2(-24.72,-6.3),27.9,3.,-19.);
 c=grove(c,ray,vec2(-8.14,-11.),29.7,5.,-13.);
 c=grove(c,ray,vec2(2.5,-13.),32.,2.,-11.);
 c=grove(c,ray,vec2(-23.916,-14.41),28.,1.,-8.);
 c=grove(c,ray,vec2(-24.7,-18.),25.,2.,-6.);
 c=grove(c,ray,vec2(-4.99,-19.7),25.,0.,-6.);
 return c;
}

void mainImage(out vec4 fragColor,in vec2 fc){
 t=mod(iTime,28.);
 vec2 view=fc/iResolution.xy;
 vec2 p=(fc-.5*iResolution.xy)/iResolution.y;
 float ratio=iResolution.x/iResolution.y;
 float narrow=1.-st(.63,1.619,ratio);
 float pass=st(3.,17.,t);
 float up=st(16.,29.,t);
 float pitch=.134-.048*pass+.112*st(10.,17.,t)+.076*up;
 float yaw=-.095+.226*st(.0,11.5,t)-.229*st(12.,22.,t)+.042*up;
 yaw+=narrow*(.197*st(1.,9.,t)*(1.-st(12.8,18.,t))-.026*up);
 float roll=.016*sin(.42*t)+.024*st(8.,14.,t)-.024*st(14.,21.,t);
 float z=-29.+3.1*t+.067*t*t;
 float y=6.14-4.11*st(.0,14.,t)+18.7*up;
 float x=-14.+20.*st(-4.,13.,t)-11.*up;
 cam=vec3(x,y,z);
 aur=.68+.46*st(11.,23.,t);
 scope=(1.115+.058*st(.0,10.,t)-.192*st(11.,20.,t))*(1.-.356*narrow);
 scope=max(scope,.496*ratio);
 p=mat2(cos(roll),sin(roll),-sin(roll),cos(roll))*p;
 vec3 f=vec3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch));
 vec3 r=vec3(cos(yaw),0.,-sin(yaw));
 vec3 ray=normalize(f*scope+r*p.x+cross(f,r)*p.y);
 px=1./(scope*iResolution.y);
 level=max(.0,log2(px*float(textureSize(iChannel0,0).x)/2.56)-.37);
 vec2 a=vec2(atan(ray.x,ray.z),asin(ray.y));
 float farEdge=mix(3620.,shore(a.x)-dot(cam.xz,normalize(ray.xz)),st(-.31,-.159,a.x));
 float h=-cam.y/max(188.,farEdge);
 vec3 color;
 vec2 slope=vec2(.0);
 if(a.y>h){
    color=panorama(a,level);
 }else{
    float zWater=-cam.y/ray.y;
    vec2 pos=cam.xz+ray.xz*zWater;
    slope=waterNormal(pos,zWater,-ray.y);
    color=lake(a,slope,zWater);
 }
 color=fleet(color,ray,slope);
 color=onShore(color,ray);
 float edge=dot(view-.5,view-.5);
 color*=1.034-.714*edge;
 color=1.24*color/(.948+.323*color);
 color+=vec3(.197,.171,.135)*(hsh(fc)-.5)*.029;
 color*=1.-st(26.81,27.995,t);
 fragColor=vec4(color,1.);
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

