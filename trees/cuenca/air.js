// Loose petals share the position of a twig at release and drift in
// world space. Estimate the angle of attack from each seed's tumble.
export function scatter(tree){
  let seed=8007;
  function rand(){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296;}
  const data=[];
  for(let i=0;i<360;i++){
    const id=tree.flowers[8*Math.floor(rand()*tree.flowers.length/8)+7];
    data.push(id,-4.5+14.35*rand(),rand(),rand(),rand(),rand(),rand(),rand());
  }
  tree.petals=Float32Array.from(data);
}

export function drift(vertex,frag){
  const vert=vertex+`
out vec2 st;
flat out vec3 shade;
flat out float alpha;
void main(){
    float age=uTime-a.y;
    if(age<0.||age>7.1){gl_Position=vec4(3.);return;}
    vec3 pivot=joint(a.x).xyz*vec3(1.,-1.,1.);
    float k=6.283*a.z;
    float lean=age*(1.78+b.y);
    float curl=.9*sin(3.*age+k)+.4*sin(5.5*age+k);
    float q=smoothstep(.0,.38,age);
    vec3 d=vec3(.29*age+.35*sin(k+lean),.32*age+.21*cos(k+lean),
                -(.78+.66*a.w)*age+.088*cos(k+lean*2.));
    vec3 center=camSpace(pivot+q*d);
    if(center.z<.39){gl_Position=vec4(3.);return;}
    vec2 p=corner();
    float turn=k+1.5*age+curl;
    float tilt=.16+.84*abs(sin(lean+k*2.));
    vec2 offset=rot(turn)*(p*vec2(.62*tilt,1.));
    float width=(.021+.021*b.x);
    vec3 pos=center+vec3(offset*width,0.);
    gl_Position=positionOf(pos);
    st=p;
    shade=mix(vec3(.93,.252,.395),vec3(1.,.819,.729),b.w)*(.86+.31*tilt);
    alpha=.93*q*(1.-smoothstep(5.2,7.05,age))*smoothstep(.38,.91,center.z);
}`;
  const pixel=frag+`
in vec2 st;
flat in vec3 shade;
flat in float alpha;
void main(){
    vec2 p=st;
    p.x-=.12*p.y*p.y;
    p.x*=1.-.26*p.y;
    float d=length(p)+.16*exp(-54.*p.x*p.x)*smoothstep(.54,.89,p.y);
    float aa=min(.54,.061+fwidth(d)*.55);
    float a=1.-smoothstep(.806-aa,.806+aa,d);
    color=vec4(shade*(.93+.13*p.y+.08*cos(4.*p.x)),alpha*a);
}`;
  return {name:'petals',instanced:true,depth:true,noWrite:true,blend:true,vert,frag:pixel,skip:t=>t>11.7};
}

export function lens(pass,frag){
  return {...pass,frag:frag+`
uniform sampler2D uImage;
void main(){
   vec2 p=gl_FragCoord.xy/uView.xy;
   float wet=0.,crest=0.;
   if(uTime>31.72) {
     vec3 rd=ray(uv());
     if(rd.z<-.02){
       vec2 hit=uEye.xy-vec2(3.,327.)-rd.xy*(uEye.z/rd.z);
       float d=length(hit);
       // The incidence plane moves with the orbit, while the wind keeps
       // the crests aligned in world space. Restrict distortion to water.
       float towardEye=-dot(hit,uLook.xy);
       wet=smoothstep(.21,3.6,towardEye)*(1.-smoothstep(16.,20.,d))*smoothstep(32.53,33.85,uTime);
       if(wet>.0001){
         float t=uTime;
         float h0=noise(hit*vec2(1.3,1.97)-t*.47)-.5;
         float h1=noise(hit*vec2(.62,5.6)+vec2(-.29,t*.72)+h0*.73)-.5;
         float h2=noise(hit*vec2(2.1,10.82)+vec2(-t*.31,t*1.1)+h1*.8)-.5;
         float wave=cos(4.93*d-7.71*t+1.1*h0);
         float brush=noise(vec2(dot(hit,uRight.xy)*.63,towardEye*7.2-t*1.5))-.5;
         vec2 delta=vec2(.22*h0+.57*h1+.42*brush+.31*h2,
                   .33*wave+.42*h1+.88*brush+.33*h2);
         p+=wet*(.010+.008*smoothstep(2.,12.,d))*delta*vec2(uView.y/uView.x,1.);
         crest=wet*smoothstep(.44,.97,brush+.72*h1+.64*h2+.22*wave);
       }
     }
   }
   vec4 raw=textureLod(uImage,p,0.);
   vec3 a=textureLod(uImage,p,.86).rgb;
   float L=log2(uView.y/640.);
   float flight=smoothstep(13.,19.,uTime);
   float z=clamp((.73-raw.a)*1.6,0.,1.)*(1.-smoothstep(6.,7.,uTime));
   vec2 px=1./uView.xy;
   vec3 soft=.25*(textureLod(uImage,p+px*vec2(.61,.26),0.).rgb
      +textureLod(uImage,p+px*vec2(-.26,.61),0.).rgb
      +textureLod(uImage,p+px*vec2(-.61,-.26),0.).rgb
      +textureLod(uImage,p+px*vec2(.26,-.61),0.).rgb);
   vec3 c=mix(mix(raw.rgb,soft,.5+.23*flight),a,.13+.074*flight);
   if(wet>.001){
     vec3 refracted=textureLod(uImage,p,max(.79,1.37+L)).rgb;
     c=mix(c,refracted,wet*.52)+vec3(.35,.368,.45)*crest;
     c=mix(c,vec3(.071,.185,.318),.085*wet);
   }
   if(z>.002){
     vec3 near=textureLod(uImage,p,max(.0,log2(1.+.008*z*uView.y))).rgb;
     c=mix(c,near,.87*smoothstep(.0,.21,z));
   }
   vec3 small=textureLod(uImage,p,max(.0,2.72+L)).rgb;
   vec3 broad=textureLod(uImage,p,max(.0,4.6+L)).rgb;
   vec2 q=uv()-uSun.xy;
   float glow=exp(-dot(q,q)*6.5);
   if(glow>.005 && uTime<=24.){
      vec2 toLight=-q*vec2(uView.y/uView.x,1.);
      float rays=0.;
      for(int i=0;i<8;i++) {
         float along=(float(i)+hash(gl_FragCoord.xy))*.11;
         vec3 b=textureLod(uImage,p+toLight*along,max(1.,L+1.86+along)).rgb;
         rays+=smoothstep(.71,.97,b.g)*(.96-.62*along);
      }
      c+=vec3(1.,.652,.391)*glow*(.0082*rays+.034);
   }
   c+=max(vec3(0.),small-.49)*.128+max(broad-.444,vec3(0.))*.18;
   if(uTime>24.){
      vec3 air=textureLod(uImage,p,max(.0,6.28+L)).rgb;
      vec3 lights=vec3(.343,.36,.32)*max(vec3(0.),broad-.264);
      lights+=vec3(.37,.38,.33)*max(vec3(0.),air-.263);
      c+=lights*smoothstep(24.,28.,uTime);
   }
   c+=broad*vec3(.036,.031,.032);
   c=mix(c,broad,.043*flight);
   c*=vec3(1.018,1.009,1.);
   c=c*.965+.036*smoothstep(vec3(.041),vec3(.85),c);
   c+=vec3(.0,.005,.011);
   vec3 hi=max(vec3(0.),c-.79);
   c=min(vec3(.79),c)+.21*(1.-exp(-4.98*hi));
   vec2 corners=(p-.5)*1.26;
   c*=1.-(.16-.073*flight)*dot(corners,corners);
   c+=.007*(hash(gl_FragCoord.xy)-.5);
   color=vec4(c,1.);
}`};
}
