// One canopy per instance. Evaluate only detail that survives projection.
// The edge stays soft in pixels and the occluding surface follows a dome.
export function woodland(vertex,frag,common){
  const crowns=vertex+common+`
out vec2 coord;
flat out vec4 info;
flat out vec4 light;
flat out vec3 ahead;
flat out float bank;
void main(){
    vec3 center=a.xyz;
    float gust=sin(.73*uTime+.25*a.x+.15*a.y)*.65+.29*cos(1.54*uTime+.31*a.x+.27*a.y);
    center.xy+=vec2(.069,.037)*gust*a.w;
    vec3 p=camSpace(center);
    float span=a.w;
    vec2 q=corner();
    if((uTime>31.&&p.z<10.) || p.z<.5 || abs(p.x)>p.z/uView.z*.5*uView.x/uView.y+1.48*span ||
       abs(p.y)>p.z/uView.z*.5+1.36*span ||
       (uTime<31.&&uEye.z-center.z+span*1.36<.007*p.z) || (uTime>32.&&p.z>530.)) {
       gl_Position=vec4(3.,3.,3.,1.);return;
    }
    float tilt=abs(uLook.z);
    float pos=1.+.06*sin(b.z*21.+a.x);
    vec2 axes=vec2(1.14*pos,mix(.928,1.077,tilt))*span;
    vec4 stamp=textureLod(uField,fieldUV(a.xy+vec2(-.57,1.72)*span),1.);
    info=vec4(b.xyz,span*uView.y*uView.z/p.z);
    ahead=center-uEye;
    float fill=1.;
    if(uTime>25.){
       vec2 arm=a.xy-spring;
       float depthToPool=inlet(a.xy);
       float margin=depthToPool-span;
       float front=1.-smoothstep(-11.,-2.,arm.y);
       fill=mix(1.,smoothstep(-.2,3.9,margin-3.*front),smoothstep(25.,30.,uTime));
       if(fill<.01){gl_Position=vec4(3.);return;}
    }
    light=vec4(p.z,stamp.b,b.w,span);
    bank=fill;
    coord=q*1.21;
    p.xy+=coord*axes;
    gl_Position=positionOf(p);
}`;
  const leaves=frag+common+`
in vec2 coord;
flat in vec4 info;
flat in vec4 light;
flat in vec3 ahead;
flat in float bank;
void main(){
   float r2=dot(coord,coord);
   if(r2>1.44)discard;
   vec3 vista=normalize(ray(uv()));
   if(uTime<31. && vista.z>-.059 && vista.z>=-cloudBase(vista))discard;
   float radius=sqrt(r2);
   float k=info.z,px=info.w;
   vec2 g=coord+vec2(92.7*k,51.3*k);
   // Continuous octave weights prevent sparkling as individual trees
   // shrink. Even the finest layer has filtered, continuous coordinates.
   vec4 band=smoothstep(vec4(1.4,3.9,8.3,23.),vec4(6.5,14.,29.,75.),vec4(px));
   float broad=0.,medium=0.,small=0.,speck=0.;
   if(px>1.4)broad=(noise(g*3.7)-.5)*band.x;
   if(px>3.9)medium=(noise(g*8.17)-.5)*band.y;
   if(px>8.3)small=(noise(g*17.31)-.5)*band.z;
   if(px>23.)speck=(noise(g*46.6)-.5)*band.w;
   float bumps=.34*broad+.23*medium+.138*small+.12*speck;
   float dist=radius-bumps;
   float aa=clamp(.63/max(.1,px),.002,.29);
   float coverage=bank*(1.-smoothstep(.936-aa,.936+aa,dist));
   if(coverage<.012)discard;

   // A curved front avoids swapping whole overlapping crowns in one
   // frame. Match the trunk projection at 16 m, then use a longer depth
   // scale so the z buffer can still resolve centimetres at 500 m.
   float dome=sqrt(max(.0,1.-r2*.96));
   float z=light.x-light.w*(.90*dome+.38*bumps);
   gl_FragDepth=z<16. ? depthFor(z) : 1.-1./(200.+.64*(z-16.));

   vec3 n=vec3(coord,sqrt(max(.01,1.-dist*dist)));
   vec3 sun=normalize(vec3(-.32,1.,.45));
   vec3 ls=vec3(dot(uRight,sun),dot(uUp,sun),-dot(uLook,sun));
   float relief=.34*small+.32*speck+.24*medium+.11*broad*(1.-band.z);
   float value=dot(n,ls)+.47*bumps+relief;
   float lambert=.24+.76*smoothstep(-.51,.75,value);
   float rim=smoothstep(.54,1.02,dist)*max(0.,dot(coord,ls.xy)+.41);
   float shine=clamp(.66+.42*light.y+.23*(light.z-.5),.36,1.);
   float vib=info.y*(.62+.59*lambert)*(.976+.29*small+.34*speck+.1*medium*(1.-band.z));
   vec3 c;
   if(info.x>.5){
      vec3 red=mix(vec3(.275,.042,.141),vec3(.836,.206,.373),smoothstep(.52,.92,info.x));
      vec3 rose=mix(vec3(1.,.374,.573),vec3(1.,.715,.671),smoothstep(.61,1.,info.x));
      c=mix(red,rose,smoothstep(.18,1.02,lambert));
      c+=vec3(.41,.243,.157)*rim;
   }else{
      vec3 lo=mix(vec3(.028,.106,.105),vec3(.18,.25,.106),info.x*2.);
      vec3 hi=mix(vec3(.152,.312,.197),vec3(.614,.596,.219),info.x*2.);
      c=mix(lo,hi,smoothstep(.22,.94,lambert));
      c+=vec3(.32,.272,.09)*rim;
   }
   c*=vib*shine*(.985+.23*broad);
   c+=vec3(.025,.032,.048);
   float range=length(ahead);
   if(uTime>29.)coverage*=mix(1.,(1.-smoothstep(150.,375.,range))*smoothstep(10.,13.,light.x),smoothstep(29.,30.93,uTime));
   if(coverage<.008)discard;
   vec3 foliage=mix(atmos(c,range,vista),c,smoothstep(28.,29.8,uTime));
   c=blueHour(foliage,uEye.xy+ahead.xy,vista,range);
   color=vec4(c,coverage);
}`;
  return [{name:'grove',instanced:true,depth:true,blend:true,vert:crowns,frag:leaves,skip:t=>t<7.45}];
}
