// WebGL 2. Materials use a shared camera, depth range and wind field.
const common = `#version 300 es
precision highp float;
precision highp int;
uniform vec4 uCam;   // eye.xy, vanishing point y, roll
uniform vec4 uView;  // width, height, focal length, horizontal shift
uniform vec3 uSun;   // position in frame, backlight
uniform vec3 uSky;
uniform vec3 uWood;  // radius scale, relief, tree ID
uniform float uTime;
uniform vec3 uRay; // world light XY, camera altitude
uniform vec3 uDark,uBody,uLit,uTip,uLeaf,uFresh;

mat2 rot(float t){
    float c=cos(t),s=sin(t);
    return mat2(c,s,-s,c);
}
vec2 frame(){return vec2(uView.w,uCam.z);}
vec2 project(vec3 p){
    return frame()+rot(uCam.w)*(p.xy-uCam.xy)*uView.z/(p.z-uRay.z);
}
// A moving gust front with slow changes in strength. All endpoints
// refer to their *rest* position, including shared forks and petioles.
float windPhase(vec3 p){
    return 1.51*uTime-.82*p.x-.37*p.y-.31*p.z;
}
float gust(vec3 p){
    float t=windPhase(p);
    float envelope=.51+.30*sin(.37*t+.21*p.y)+.19*sin(.83*t+1.7);
    return envelope*(.64+.34*sin(t)+.17*sin(1.81*t+.59*p.y));
}
vec3 breeze(vec3 p){
    float t=windPhase(p);
    float w=smoothstep(6.,11.8,p.z)*(.74+.26*smoothstep(.1,3.1,length(p.xy)));
    float g=gust(p);
    return p+w*vec3(.172*(g-.26)+.024*sin(.69*t),
                    .048*g*sin(.88*t+p.y*.4)+.012*cos(1.31*t),
                    -.043*g+.017*sin(.64*t+p.x*.4));
}
float hash(vec2 id){
    uvec2 p=uvec2(ivec2(id));
    uint n=(p.x*51787217u)^(p.y*2654435761u);
    n^=n>>16; n*=2246822519u; n^=n>>13; n*=3266489917u; n^=n>>16;
    return float(n)*(1./4294967296.);
}
float noise(vec2 p){
    vec2 q=floor(p), f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(q),hash(q+vec2(1,0)),f.x),
               mix(hash(q+vec2(0,1)),hash(q+1.),f.x),f.y);
}
`;

const fullscreen = common+`
void main(){
    vec2 v=vec2(gl_VertexID==1?3.:-1.,gl_VertexID==2?3.:-1.);
    gl_Position=vec4(v,0.,1.);
}`;
const fragment=common+`
out vec4 color;
vec2 uv(){return (gl_FragCoord.xy-.5*uView.xy)/uView.y;}
`;
const instances=common+`
layout(location=0) in vec4 a;
layout(location=1) in vec4 b;
layout(location=2) in float vertexID;
vec2 corner(){
    int i=int(vertexID)%6;
    return vec2((i==1||i==2||i==4)?1.:-1.,(i==2||i==4||i==5)?1.:-1.);
}
vec4 clip(vec2 p,float z){
    return vec4(p*2.*vec2(uView.y/uView.x,1.),z*.1-1.,1.);
}
`;
const sky=fragment+`
void main(){
    vec2 p=uv();
    vec2 l=p-uSun.xy;
    float halo=exp(-dot(l,l)*2.2);
    float haze=noise(p*3.6+uTime*.004)*.018;
    vec3 c=uSky*(.89+.23*(p.y+.4)) + vec3(.118,.138,.134)*halo*(.57+uSun.z);
    c+=vec3(.51,.39,.28)*uSun.z*exp(-length(l)*7.);
    if(uWood.z==4.)c+=vec3(1.,.944,.788)*exp(-length(l)*38.)*2.;
    color=vec4(c+haze,1.);
}`;

const stemVertex=instances+`
flat out vec4 line;
flat out vec4 widths;
void main(){
    vec3 p0=breeze(a.xyz),p1=breeze(b.xyz);
    vec2 x=project(p0),y=project(p1);
    line=vec4(x,y);
    vec2 depth=vec2(p0.z,p1.z)-uRay.z;
    widths=vec4(vec2(a.w,b.w)*uView.z/depth,depth);
    vec2 d=y-x;
    vec2 f=d/max(length(d),1.e-8);
    vec2 k=corner();
    float w=max(widths.x,widths.y)+1.2/uView.y;
    vec2 p=mix(x,y,k.x*.5+.5)+w*(f*k.x+vec2(-f.y,f.x)*k.y);
    gl_Position=clip(p,depth.x);
}`;
const stem=fragment+`
flat in vec4 line;
flat in vec4 widths;
void main(){
    vec2 q=uv()-line.xy, d=line.zw-line.xy;
    float h=clamp(dot(q,d)/max(1.e-12,dot(d,d)),0.,1.);
    vec2 v=q-h*d;
    float r=mix(widths.x,widths.y,h);
    float dist=length(v)*uView.y, rad=r*uView.y;
    float alpha=smoothstep(-.65,.65,rad-dist)*min(1.,rad*2.2);
    if(rad>1.25) {
        if(dist>rad)discard;
        alpha=1.;
    } else if(alpha<.09)discard;
    float z=mix(widths.z,widths.w,h);
    vec2 n=v/max(r,1.e-7);
    float nz=sqrt(max(0.,1.-dot(n,n)));
    gl_FragDepth=(z-r*nz*z/uView.z)/20.;
    vec2 axis=d/max(1.e-7,length(d));
    vec2 side=n-axis*dot(n,axis);
    float light=max(0.,dot(side,normalize(rot(uCam.w)*uRay.xy))+.08*nz);
    float edges=.12+pow(light,2.)*(.31+uSun.z);
    float grit=1.;
    if(rad>1.8){
        vec2 f=rot(-uCam.w)*(uv()-frame())*z/uView.z+uCam.xy;
        grit=.32+noise(f*66.)*.80+noise(f*174.)*.53;
        edges*=.71+.55*noise(f*7.);
    }
    vec3 base=mix(vec3(.184,.114,.073),vec3(.115,.073,.046),smoothstep(1.,17.,rad));
    vec3 c=base*grit*(.68+1.55*edges)+vec3(.012,.012,.015);
    color=vec4(c,alpha);
}`;

const flowerVertex=instances+`
out vec2 st;
flat out vec4 params;
void main(){
    vec3 p=breeze(a.xyz);
    vec2 k=corner(),c=project(p);
    float z=p.z-uRay.z;
    float r=a.w*uView.z/z;
    // Corollas keep the orientation of the raceme in world space. Wind
    // bends the shoot and gently tips the open face toward the sky.
    float tilt=.72+.26*b.z+.045*gust(a.xyz);
    vec2 pos=c+rot(uCam.w+b.y*6.283)*k*r*vec2(1.,tilt);
    gl_Position=clip(pos,z);
    st=k;
    float glow=exp(-4.*distance(c,uSun.xy))*uSun.z;
    params=vec4(b.x+.13*glow,b.y,r*uView.y,glow);
}`;
const flower=fragment+`
in vec2 st;
flat in vec4 params;
void main(){
    float r=length(st);
    if(r>1.)discard;
    float a=atan(st.y,st.x+1.e-8);
    float fold=cos(5.*a+.67*sin(a*3.)+.4*r);
    float rad=.819+.114*fold+.042*cos(a*13.+params.y*6.)+.024*sin(a*25.);
    float aa=min(.42,.65/max(params.z,.25));
    float alpha=smoothstep(-aa,aa,rad-r);
    if(alpha<.17)discard;
    // Curled lobes filter the blue from the skylight. The throat stays warm.
    float k=params.x+.084*fold+.196*(r-.45)+.034*cos(16.*a+r*3.);
    k-=.19*(1.-smoothstep(.01,.36,r));
    vec3 c=mix(uDark,uBody,smoothstep(-.24,.54,k));
    c=mix(c,uLit,smoothstep(.47,.99,k));
    c=mix(c,uTip,smoothstep(.89,1.33,k)*(.59+.4*params.w));
    color=vec4(c,min(1.,alpha*1.16));
}`;

const leafVertex=instances+`
out vec2 st;
out float sunlight;
flat out float id;
void main(){
    vec2 k=corner();
    float h=(floor(vertexID/6.)+.5+.5*k.y)/4.;
    vec3 root=breeze(a.xyz);
    vec3 axis=normalize(b.xyz-a.xyz);
    float len=length(b.xyz-a.xyz);
    vec3 lateral=normalize(vec3(-axis.y,axis.x,.0));
    vec3 up=cross(axis,lateral);
    // Torsion about the midrib and delayed flex increase from base to tip.
    float energy=gust(a.xyz),phase=windPhase(a.xyz);
    float flutter=sin(phase*(1.85+.81*a.w)+a.w*18.-h*.83);
    float twist=(a.w-.5)*2.05+.32*(h-.34)+(.092+.38*energy)*flutter*h;
    vec3 side=cos(twist)*lateral+sin(twist)*up;
    vec3 normal=cross(axis,side);
    float sag=(.19+.08*a.w)*h*(1.-h)-.085*h*h;
    vec3 wind=vec3(1.,.28,-.16)*(.22*energy+.047*flutter)*h*h;
    wind-=axis*dot(axis,wind);
    vec3 p=root+len*(axis*h+up*sag+wind)+side*k.x*b.w;
    gl_Position=clip(project(p),p.z-uRay.z);
    vec3 light=normalize(vec3(uRay.xy,1.));
    float back=abs(dot(normal,light));
    sunlight=.11+.39*back+.26*a.w+.19*h+.084*k.x*tanh(4.*twist);
    st=vec2(k.x,h);
    id=a.w;
}`;
const leaf=fragment+`
in vec2 st;
in float sunlight;
flat in float id;
void main(){
    float t=st.y;
    float x=st.x+.116*sin(6.28*t)*sin(12.*id);
    float blade=clamp((t-.08)/.92,0.,1.);
    float profile=sin(3.1415926*pow(blade,1.14));
    float w=.91*pow(max(0.,profile),.84)*(.99+.016*sin(123.*t+id));
    w=max(.044*(1.-t),w);
    float aaf=clamp(fwidth(x)*.53,.012,.32);
    float edge=1.-smoothstep(w-aaf,w+aaf,abs(x));
    if(edge<.06)discard;
    float vein=1.-smoothstep(.006,.022+aaf*.45,abs(x));
    float ribs=pow(.5+.5*cos(54.*t-6.*abs(x)-1.5*x*x),18.);
    float rim=smoothstep(.71,1.,abs(x)/max(.01,w));
    float light=sunlight+.09*vein+.08*ribs+.09*rim-.105*abs(x);
    vec3 rgb=mix(uLeaf,uFresh,smoothstep(.17,1.04,light));
    rgb*=.91+.15*noise(st*vec2(14.,37.)+id*19.);
    if(uWood.z==5.)rgb=mix(vec3(.034,.086,.014),vec3(.44,.58,.126),pow(clamp(light,0.,1.),1.63));
    color=vec4(rgb,edge);
}`;

const trunk=fragment+`
// A warped field of long plates. The distance to the second closest
// nucleus defines the fracture. Shorter scales break the exposed lip.
vec2 plate(vec2 p){
    vec2 cell=floor(p),f=fract(p);
    float best=8.,second=9.,age=0.;
    for(int j=-1;j<=1;j++) for(int i=-1;i<=1;i++){
        vec2 k=vec2(i,j),id=cell+k;
        vec2 pos=.13+.74*vec2(hash(id),hash(id+14.));
        vec2 diff=(f-k-pos);
        float d=dot(diff,diff);
        if(d<best){second=best;best=d;age=hash(id-29.);}
        else second=min(second,d);
    }
    return vec2(sqrt(second)-sqrt(best),age);
}
vec2 axis(float z) {
    float f=uWood.z==5.?1.:0.;
    return vec2(.008*sin(z*3.)-.008 +f*.076*sin(1.05*z),.016*sin(2.1*z));
}
vec4 bark(vec2 p){
    float rough=uWood.y;
    // longitudinal stripping
    float wrinkle=noise(p*vec2(9.,4.))-.5;
    float flake=noise(p*38.)-.5;
    float grit=noise(p*128.)-.5;
    float dust=noise(p*397.)-.5;
    vec2 q=p+.026*wrinkle+.014*flake+.004*grit+.0014*dust;
    q.x+=.015*(noise(p*vec2(14.,1.))-.5);
    vec2 fissure=plate(q*vec2(14.1,1.18)+.2);
    vec2 small=plate(q*vec2(42.,11.6));
    float w=fissure.x+.034*grit+.024*flake+.028*dust;
    float crown=smoothstep(.029,.178,w);
    float chip=smoothstep(.02,.088,small.x+.058*grit);
    float pore=noise(q*vec2(310.,72.))-.5;
    float ridges=noise(q*vec2(62.,12.))-.5;
    float fiber=grit*.45+flake*.22+dust*.24+pore*.24+ridges*.29;
    float high=rough*(.016*crown+.011*smoothstep(.03,.39,w)
                +.006*fissure.y+.004*small.y+.005*chip)+.005*fiber;
    float ao=mix(1.,.153+.70*crown+.15*chip,rough);
    float grain=1.+1.61*fiber+.38*(small.y-.5)+.35*dust;
    return vec4(high,ao,grain,fissure.y);
}

vec4 wrappedBark(vec2 p,float wrap){
    vec4 v=bark(p);
    if(wrap>0.)v=mix(v,bark(p-vec2(1.884955592,0.)),wrap);
    return v;
}
void main(){
    vec2 dir=rot(-uCam.w)*(uv()-frame())/uView.z;
    // Intersect one local cone. Sample its axis and outer lip near the
    // tangent, so adjacent rays see the same silhouette at grazing angles.
    float d2=dot(dir,dir);
    float closest=-dot(uCam.xy,dir)/max(1.e-7,d2);
    if(closest<=0.||closest>16.) discard;
    vec2 eye=uCam.xy-axis(uRay.z+closest*.76);
    float lip=.012*(noise(vec2(closest*18.,sign(dir.x)))-.5)
              +.006*(noise(vec2(closest*67.,1.))-.5);
    float root=(.33-.016*uRay.z)*uWood.x;
    float taper=-.016*uWood.x;
    float A=d2-taper*taper;
    float B=dot(eye,dir)-taper*root;
    float C=dot(eye,eye)-root*root;
    float disc=B*B-A*C;
    if(A<1.e-6||disc+2.*A*root*lip<0.)discard;
    float z=(-B-sqrt(max(0.,disc)))/A;
    if(z+uRay.z>6.33||z<0.)discard;
    vec2 pos=eye+dir*z;
    vec2 n=normalize(pos);
    float angle=atan(n.x,n.y);
    if(angle< -2.3)angle+=6.2831853;
    vec2 p=vec2(angle*.30,z+uRay.z);
    float wrap=smoothstep(.91,1.19,p.x);
    p.x+=.033*sin(p.y*1.36)+uWood.z*1.56;
    vec4 surface=wrappedBark(p,wrap);
    if(z+uRay.z>6.19+surface.x*2.)discard;
    gl_FragDepth=z/20.;
    // Estimate the tangent gradient at a fixed physical distance.
    float dp=.0009+.0008*z;
    vec2 slope=vec2(wrappedBark(p+vec2(dp,0.),wrap).x,wrappedBark(p+vec2(0.,dp),wrap).x)-surface.x;
    slope=clamp(slope/dp,vec2(-3.),vec2(3.));
    vec3 normal=normalize(vec3(n-vec2(n.y,-n.x)*slope.x*.72,-slope.y*.72));
    vec2 facing=normalize(uCam.xy);
    vec2 local=vec2(dot(n,vec2(facing.y,-facing.x)),dot(n,facing));
    vec3 sun=normalize(vec3(uRay.x*1.51,.35,.95));
    float incidence=max(.0,dot(normal,sun));
    vec2 barkUV=vec2(n.x*1.45+n.y*.59,p.y);
    float dapple=noise(barkUV*vec2(1.,1.4)+.038*sin(.61*uTime));
    float light=(.30+.032*uRay.z+.92*incidence)*(.54+.61*max(.0,local.y));
    light*=.73+.37*dapple+.52*uSun.z*smoothstep(.43,.73,dapple);
    float ao=surface.y;
    vec3 base=mix(vec3(.44,.33,.231),vec3(.59,.49,.386),surface.w);
    base=mix(base,vec3(.59,.46,.37),uSun.z*.82);
    float grain=surface.z;
    grain*=1.+.23*(noise(barkUV*238.)-.5);
    // Filtered sky light reaching the plates through the branches.
    float patches=noise(barkUV*vec2(2.,4.)+.038*sin(uTime))*.68+noise(barkUV*6.)*.32;
    light*=.75+.56*smoothstep(.32,.68,patches);
    light*=1.-.54*smoothstep(.3,.86,abs(local.x));
    float foot=1.-.52*smoothstep(2.6,6.3,z+uRay.z);
    float focus=uWood.z==3.?1.-.76*(1.-smoothstep(.52,1.65,z)):1.;
    if(uWood.z==2.)focus=1.-.59*(1.-smoothstep(.4,2.,z));
    if(uWood.z==4.)light*=1.38;
    vec3 rgb=base*ao*light*max(.11,grain)*foot*focus;
    color=vec4(rgb+vec3(.023,.020,.019),min(.64,z*.18));
}`;

const post=fragment+`
uniform sampler2D uImage;
void main(){
    vec2 p=gl_FragCoord.xy/uView.xy;
    vec2 stepUV=1./uView.xy;
    vec4 scene=texture(uImage,p);
    vec3 c=scene.rgb;
    vec3 near=vec3(0.), bloom=vec3(0.);
    for(int i=0;i<4;i++){
        vec2 dir=rot(float(i)*1.5707963)*vec2(1.,.42);
        near+=texture(uImage,p+dir*.76*stepUV).rgb;
        bloom+=texture(uImage,p+dir*.004*uView.y*stepUV).rgb;
    }
    c=mix(c,.25*near,.43);
    if(scene.a<.58 && uWood.z>=1.5) {
        float radius=(.58-scene.a)*(uWood.z==5.?.003:.016)*uView.y;
        vec3 sum=c;
        for(int j=0;j<14;j++){
            float t=float(j);
            vec2 delta=rot(t*2.39996)*vec2(sqrt((t+.5)/14.)*radius,0.);
            sum+=texture(uImage,p+stepUV*delta).rgb;
        }
        c=mix(c,sum/15.,.85);
    }
    c+=max(.25*bloom-vec3(.45),vec3(0.))*.122;
    vec2 corner=(p-.5)*1.36;
    c*=1.-(.102+.085*uSun.z)*dot(corner,corner);
    if(uWood.z==4.) {
        float d=distance(uv(),uSun.xy);
        c+=vec3(.44,.304,.13)*exp(-9.*d);
    }
    c+=.017*(hash(gl_FragCoord.xy)-.5);
    color=vec4(c,1.);
}`;

export const passes=[
  {name:'sky',vert:fullscreen,frag:sky},
  {name:'flowers',vert:flowerVertex,frag:flower,depth:true,blend:true,instanced:true},
  {name:'branches',vert:stemVertex,frag:stem,depth:true,blend:true,instanced:true},
  {name:'leaves',vert:leafVertex,frag:leaf,depth:true,blend:true,instanced:true,count:24},
  {name:'trunk',vert:fullscreen,frag:trunk,depth:true},
  {name:'post',vert:fullscreen,frag:post}
];
