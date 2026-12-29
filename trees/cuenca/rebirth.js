// Mirrored geometry is projected through the same camera as the tree.
// The surface then refracts its reflected image in the final lens pass.
const shared=`
float treeDepth(float z){return z<16. ? depthFor(z) : 1.-1./(200.+.64*(z-16.));}
vec3 driftWood(vec3 v) {
   float a=.723*uTime+.28*v.z+.21*v.x+.26*v.y;
   vec2 breeze=vec2(.141,.072)*(.68*sin(a)+.32*cos(1.57*a+.32*v.x));
   v.xy+=breeze*smoothstep(3.,12.,v.z);
   return v;
}
vec3 reflected(vec3 rgb,float height){
   return rgb*mix(vec3(.74,.55,.53),vec3(.44,.32,.41),smoothstep(.1,10.,height))
          +vec3(.048,.078,.149);
}
`;
export function rebirth(vertex,frag){
  const trunk=vertex+shared+`
flat out vec4 line;
flat out vec4 size;
flat out vec4 info;
flat out vec3 world;
flat out vec3 axis;
void main(){
  float start=floor(a.w)*.001+30.,end=floor(b.w)*.001+30.;
  float age=uTime-start;
  if(age<=0.){gl_Position=vec4(3.);return;}
  float f=smoothstep(start,max(start+.003,end),uTime);
  float reflectSign=vertexID<6.?1.:-1.;
  vec3 l=driftWood(a.xyz);
  vec3 r=mix(l,driftWood(b.xyz),f);
  if(max(l.z,r.z)<.0){gl_Position=vec4(3.);return;}
  l.z=max(l.z,0.);
  r.z=max(r.z,0.);
  world=l;
  axis=r-l;
  vec3 x=camSpace(vec3(l.xy+vec2(3.,327.),l.z*reflectSign));
  vec3 y=camSpace(vec3(r.xy+vec2(3.,327.),r.z*reflectSign));
  vec2 p=x.xy*uView.z/x.z,q=y.xy*uView.z/y.z;
  float r0=fract(a.w)*(.11+.9*smoothstep(0.,.837,age));
  float r1=fract(b.w)*(.11+.9*smoothstep(.0,.837,uTime-end));
  vec2 radii=vec2(r0,r1)*uView.z/vec2(x.z,y.z);
  line=vec4(p,q); size=vec4(radii,x.z,y.z);
  info=vec4(age,uTime-end,reflectSign,max(r0,r1));
  vec2 D=q-p,dir=length(D)<1.e-6?vec2(1.,0.):normalize(D);
  vec2 k=corner();
  vec2 pos=mix(p,q,k.x*.5+.5)+(dir*k.x+vec2(-dir.y,dir.x)*k.y)*(max(radii.x,radii.y)+1.4/uView.y);
  gl_Position=vec4(pos*2.*vec2(uView.y/uView.x,1.),0.,1.);
}`;
  const wood=frag+shared+`
flat in vec4 line;
flat in vec4 size;
flat in vec4 info;
flat in vec3 world;
flat in vec3 axis;
void main(){
  vec2 d=line.zw-line.xy;
  vec2 p=uv()-line.xy;
  float t=clamp(dot(p,d)/max(dot(d,d),1.e-12),0.,1.);
  vec2 x=p-t*d;
  float r=mix(size.x,size.y,t);
  float px=r*uView.y;
  float a=smoothstep(-.74,.74,(r-length(x))*uView.y)*min(1.,px*1.9);
  if(a<.014)discard;
  float z=1./mix(1./size.z,1./size.w,t);
  vec2 q=x/max(1.e-8,r);
  float nz=sqrt(max(.001,1.-dot(q,q)));
  gl_FragDepth=treeDepth(z*(1.-r*nz/uView.z));
  float h=t*z/size.w;
  vec3 pos=world+axis*h;
  float age=mix(info.x,info.y,h);
  vec3 n=uRight*q.x+uUp*q.y-uLook*nz;
  n.z*=info.z;
  vec3 body=pos+n*r*z/uView.z;
  float rim=pow(1.-nz,2.);
  float grooves=0.;
  float vein=.0;
  if(px>1.2){
    // Grain follows rising, twisting fibres rather than the camera.
    vec2 coord=vec2(body.x*.83-body.y*.62,body.z);
    coord.x+=.061*sin(4.1*body.z)+.025*sin(8.3*body.z+body.x);
    float m=noise(coord*vec2(12.8,1.93));
    float g=noise(coord*vec2(49.,8.73)+m);
    float f=noise(coord*vec2(85.,33.)+.64*m);
    grooves=m*.46+g*.28+f*.26-.5;
    vein=exp(-107.*abs(m+.22*(g-.52)-.47))*smoothstep(1.2,4.,px);
  }
  float light=.23+.37*max(.0,dot(n,normalize(vec3(-.5,.1,.82))))+.19*nz;
  float flame=exp(-max(.0,age)*1.82);
  float honey=exp(-max(.0,age)*.34);
  float core=exp(-abs(pos.z-.15)*2.1);
  vec3 bark=mix(vec3(.115,.039,.091),vec3(.408,.128,.111),light+grooves);
  bark*=.68+1.38*grooves;
  bark+=vec3(.713,.234,.141)*(rim*.41+.19*max(0.,n.z))+.16*vec3(.38,.42,.75);
  vec3 colorW=bark+vec3(.863,.252,.065)*(honey*.74+core*.46);
  colorW+=vec3(1.,.823,.429)*flame*(1.63-.72*rim)+vec3(1.,.401,.073)*vein*(honey*.43+.32);
  colorW+=vec3(.356,.078,.086)*smoothstep(36.,40.,uTime)*smoothstep(3.,9.,pos.z);
  if(info.z<0.)colorW=reflected(colorW,pos.z);
  color=vec4(colorW,a);
}`;
  const bud=vertex+shared+`
out vec2 st;
flat out vec4 unroll;
flat out vec4 pigment;
void main(){
  float birth=34.8+1.24*(b.x-34.8);
  float age=uTime-birth;
  if(age<.0){gl_Position=vec4(3.);return;}
  vec3 world=driftWood(a.xyz);
  float signM=vertexID<6.?1.:-1.;
  float size=smoothstep(-.058,.874,age);
  vec3 c=camSpace(vec3(world.xy+vec2(3.,327.),world.z*signM));
  float r=a.w*size;
  float px=r*uView.z*uView.y/c.z;
  vec2 k=corner()*(1.1+.8/max(px,.3));
  float turn=b.z*6.283+.113*sin(1.5*uTime+b.w*6.1);
  vec2 delta=rot(turn)*vec2(k.x,k.y*(.57+.43*b.w))*r;
  gl_Position=positionOf(c+vec3(delta,0.));
  float side=.5+.5*sin(.72*world.x+.84*world.z-.5*world.y);
  pigment=vec4(b.y+.19*(side-.44),b.z,world.z,r);
  unroll=vec4(px,age,signM,c.z);
  st=k;
}`;
  const flowers=frag+shared+`
in vec2 st;
flat in vec4 unroll;
flat in vec4 pigment;
void main(){
   float r=length(st);
   if(r>1.31)discard;
   float a=atan(st.y,st.x+1.e-7);
   float lobe=cos(a*5.+.38*r+.34*sin(a*3.+pigment.y));
   float rad=.81+.125*lobe+.038*cos(a*11.);
   float aa=min(.8,.87/max(.1,unroll.x));
   float coverage=(1.-smoothstep(rad-aa,rad+aa,r))*min(1.,unroll.x*1.32);
   if(coverage<.012)discard;
   gl_FragDepth=treeDepth(unroll.w-pigment.w*min(r*r*.33,.37));
   float tone=pigment.x+.08*lobe+.139*(r-.5)+.16*(pigment.y-.5);
   tone+=.12*cos(1.15*pigment.z+.36*pigment.x)-.045;
   float wave=exp(-1.55*abs(unroll.y-.45));
   float pulse=.5+.5*sin(3.53*unroll.y+pigment.x*9.);
   vec3 c=mix(vec3(.243,.017,.167),vec3(.831,.147,.341),smoothstep(.0,.71,tone));
   c=mix(c,vec3(1.,.566,.673),smoothstep(.55,1.09,tone));
   c=mix(c,vec3(1.,.837,.763),smoothstep(.91,1.44,tone));
   c+=vec3(.31,.389,.129)*wave+vec3(.07,.068,.047)*pulse;
   c+=vec3(.962,.633,.253)*exp(-4.8*r)*smoothstep(1.8,4.,unroll.x);
   c*=.916+.084*min(1.,tone);
   c+=vec3(.056,.034,.086);
   if(unroll.z<0.)c=reflected(c,pigment.z);
   color=vec4(c,coverage);
}`;
  const drift=vertex+shared+`
out vec2 st;
flat out vec3 tint;
flat out float gain;
void main(){
   float age=uTime-a.w;
   float life=2.6+b.y*5.;
   if(age<0.||age>life){gl_Position=vec4(3.);return;}
   float phase=6.283*b.z;
   bool low=a.z<.21;
   vec3 p=a.xyz;
   float t=age*.87;
   float breeze=.45*t+.76*sin(.73*t+phase);
   p.xy+=vec2(.38*breeze,.21*t)+vec2(sin(phase+t)-sin(phase),cos(phase+t)-cos(phase))*(.21+.36*b.w);
   p.z+=t*(.53+.72*b.y)+.32*sin(t*1.78+phase);
   if(!low)p.z-=.254*t*t*(.71+.62*b.x);
   if(p.z<0.){gl_Position=vec4(3.);return;}
   vec3 center=camSpace(p+vec3(3.,327.,0.));
   vec2 k=corner();
   float r=.029+.033*b.w+.079*b.x*b.x*b.x;
   r=max(r,1.86*center.z/(uView.y*uView.z));
   vec2 q=k*r*1.61;
   gl_Position=positionOf(center+vec3(q,0.));
   gl_Position.z=(treeDepth(center.z)*2.-1.)*center.z;
   st=k;
   tint=mix(vec3(1.,.29,.218),vec3(1.,.819,.387),b.w);
   gain=smoothstep(.0,.37,age)*(1.-smoothstep(.56*life,life,age))*(.63+.33*sin(phase+2.21*t));
   gain*=low?.77:.69;
}`;
  const light=frag+`
in vec2 st;
flat in vec3 tint;
flat in float gain;
void main(){
   float r=dot(st,st);
   float glint=exp(-54.*r)+.27*exp(-5.8*r);
   color=vec4(tint,glint*gain);
}`;
  return [
    {name:'sap',vert:trunk,frag:wood,instanced:true,depth:true,count:12,blend:true,skip:t=>t<31.63},
    {name:'lantern',vert:bud,frag:flowers,instanced:true,depth:true,count:12,blend:true,skip:t=>t<34.6},
    {name:'motes',vert:drift,frag:light,instanced:true,depth:true,noWrite:true,additive:true,skip:t=>t<30.7}
  ];
}
