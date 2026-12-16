#version 300 es
precision highp float;
#define V vec3
#define S smoothstep
#define E exp
uniform highp sampler3D M;
uniform vec4 r;
out vec4 C;
float N(V p){return textureLod(M,p/128.,0.).r-.5;}
mat2 R(float a){float s=sin(a),c=cos(a);return mat2(c,s,-s,c);}
float H(vec2 a){
  float z=a.y,x=abs(a.x+2.*sin(.41*z));
  V p=V(a*.24,23.);
  p+=N(p*.73);
  float f=0.;
  for(float i=1.;i>.03;i*=.46){
    f+=i*(.2-length(vec2(N(p),.05)));
    p=p.yzx*2.1+.37;
  }
  return 4.3*f+max(max(min(.37*(z-56.),.8+.1*x),min(.85*x-9.+2.*sin(z*.33),9.+2.4*sin(z*.43)-.3*x)),4.8-length(V(max(a.x,-.48*a.x-.7),1.2*(z-17.3+.18*a.x),1.1)));
}
float F(V p){
  float h=2.18-p.y-.41*p.z;
  for(float i=1.;i>.05;i*=.53){
    h+=i*N(p)*2.3;p=p.yzx*2.21;
  }
  return h;
}
void main(){
  vec2 u=(2.*gl_FragCoord.xy-r.xy)/r.y;
  float t=r.z-pow(max(0.,r.z-44.),2.)/8.,m=t<28.?r.w:-1.,a=r.x/r.y,b=S(13.,28.,t),v=sin(3.1416*b),k=S(29.,43.,t),z=-5.+.4*t+6.*S(6.,16.,t)+15.*b+6.*S(23.,37.,t);
  V o=V(6.*m*v*v,4.45+.6*S(0.,5.,t)+.41*sin(.29*t)-4.*S(12.,26.,t)+(1.3-2.8*m)*v,z);
  V d=V(R(.097*m*sin(6.283*b))*u,(1.8+.22*cos(.37*t))*min(1.,sqrt(a)));
  V P=d;d.yz=R(.157+.04*sin(.32*t)-.135*S(15.,22.,t)-.19*k-.04*m*v)*d.yz;
  d.xz=R(-.44*m*sin(6.283*b))*d.xz;
  d=normalize(d);
  V l=normalize(V(.15-.004*t,.163-t*.005,1)),g=V(1,.52,.23),c=V(0),p=o,O=o,B=d;
  float h,D=.01,w=0.,W=0.;
  for(int i=0;i<210;i++){
    p=o+D*d;
    if(p.y<0.&&w==0.){
      w=D=-o.y/d.y;
      p=o+D*d;
      W=N(p*V(1,1,5))+.73*N(p*V(7,1,30));
      d.y=abs(d.y+.032*W*S(.0,.08,-d.y));
      o=p-D*d;
    }
    h=p.y-H(p.xz);
    if(h<.002*D||D>68.||p.y>13.)break;
    D+=.22*h+.002*D;
  }
  float q=length(d-l),s=E(-3.4*q),e=E(-3.*abs(d.y));
  V A=mix(V(.1,.24,.5),V(1,.635,.436),e)+g*(.62*s+E(-24.*q)+(1.-S(.019,.023,q)));
  V Z=d*V(5,1,9)/(.16+abs(d.y));A+=.18*S(.01,.32,d.y)*(N(Z)+.5*N(Z*2.5)+.25*N(Z*5.));
  V y=V(.01,.015,.07)+V(.25,.09,.21)*e;
  V Q=d*65.;
  y+=pow(max(0.,N(floor(Q*7.)+.5)+.5),265.)*S(.04,.28,d.y)+V(.21,.23,.5)*(.65+N(Q*.28))*E(-abs(d.y-.36*d.x-.28)*9.);
  c=mix(A,y,k);
  if(h<.002*D){
    vec2 a=vec2(.024+.002*D,0);
    V n=normalize(V(p.y-h-H(p.xz+a),a.x,p.y-h-H(p.xz+a.yx)));
    float L=S(-.3,.7,dot(n,V(.8,.3,.6))),f=N(p*V(34,13,34)),i=S(3.2,4.7,p.y+n.y+f)*S(.22,.64,n.y+f*.3);
    V B=V(.16,.22,.32)*(.57+.47*n.y-.55*n.x+f*.35)+i*V(.48,.58,.64)*n.y+g*L*.43*S(1.,4.,p.y);
    B*=(1.-.76*k)*S(-1.,1.,p.y);
    c=mix(c,mix(B,mix(V(.32,.39,.56)+g*(1.4*s+.17),V(.13,.09,.22),k),1.-E(-D*.042)),1.-S(39.,68.,D));
  }
  if(w>0.)c=mix(c,mix((V(.16,.22,.32)+.12*W)*(1.-k),c*.94,.43+.35*e),1.-S(12.,48.,w));
  c=mix(c,mix(V(.87,.61,.47),V(.1,.1,.2),k),.23*E(-abs(p.y))*S(6.,36.,D));
  if(z<11.){
    float T=1.;V W=V(0);
    float j=max(.27,.73*B.z-B.y);
    for(float i=.11*fract((O.y-.73*O.z)/.11);i<12.;i+=.11){
      float z=i/j;
      if(z>D||w>0.&&z>w||T<.01)break;
      p=O+B*z;
      float f=F(p);
      if(f>0.){
        float A=1.-E(-f/j);
        V B=V(.13,.18,.34)+V(1,.68,.45)*E(-2.3*max(0.,F(p+l*.54)));
        W+=B*T*A;T*=1.-A;
      }
    }
    c=W+c*T;
  }
  if(t>30.&&d.z>.4){
    float b=S(30.,42.,t);
    vec2 U=(d.xy/d.z-vec2(0,.04+.194*b))/(.026+.33*b);
    float y=U.y,x=abs(U.x),f=y-x*(.61+.33*sin(.69*t+.42)+.21*sin(5.*x+.2));
    float l=E(-12.*abs(f))*(.64+.36*cos(f*152.+32.*x+4.*sin(33.*f+t-4.*x)));
    l+=.83*E(-25.*abs(f+.17*sin(x*4.)))*(.5+N(V(U*65.,t)));
    l*=1.-S(.76,1.15,x);
    l+=E(-8.*length(U))+E(-11.*abs(x+.35*y+.08*sin(7.*y+t*.9)))*pow(.61+.39*sin(158.*x+33.*y+12.*sin(y*8.-t*.5-3.*x)),3.)*(1.-S(.14,.67,abs(y+.24)));
    l+=2.3*E(-5.*abs(f)-x)*pow(.5+N(V(U*86.,t*.32)),4.);
    c+=S(0.,.38,b)*(1.-S(.66,1.,abs(y)))*l*mix(V(1.7,.74,.39),V(.3,.62,1.5),S(.12,.69,x));
  }
  if(t<34.)for(float i=-1.;i<2.;i+=2.){
    float e=t*.67+1.57*(1.+i),D=cos(e),z=sin(t+i),L=S(27.,34.,t);
    vec2 U=P.xy/P.z/min(1.,a*1.5)-mix(vec2(i*(.22-.19*v)+(i-m)*v+.14*sin(e-i),.106*z-.123*D-.027),vec2(0,.047),L);
    U=R(.5*cos(e-i))*U/((.12+.048*D)*(1.-.78*L));
    float p=8.8*t+i,r=S(-.27,.93,sin(1.8*t+i)),q=r*sin(p);
    U.y+=.028*q;
    vec2 W=R(-.56*q-.11*z)*vec2(abs(U.x),U.y),A=vec2(.43,.09);
    W=R(.42*r*cos(p-.4)*S(.24,.67,W.x))*(W-A)+A;
    float x=W.x,y=U.y*1.2,X=abs(U.x+.17*y*z),d=length(vec2(X,.42*y));
    float f=W.y-x*(.34-.56*x)-.061*S(.18,.5,x),m=fract(15.*x-5.*f)*S(.08,.29,X);
    float h=min(min(d-.086,length(vec2(X,y-.15))-.056),min(max(X+.3*y+.17*y*y-.02,-X-.68*(y+.25)),max(-x,abs(f)-(.105+.009*cos(13.*x)-.014*m*step(f,0.))*(1.-x*x*x)))),a=.59*fwidth(h);
    V G=i<0.?V(.3,.6,1):V(1,.6,.3);
    c=mix(c,.067+G*(.14+.2*x*x+.26*S(0.,.1,f)+.22*E(-18.*d))+.37*E(-48.*abs(y+.164)-16.*X)-.052*m+V(1,.8,.6)*(.17+.3*S(-.1,.1,f))*E(-abs(h)*59.),(1.-S(-a,a,h))*(1.-S(.7,1.,L)));
  }
  c=mix(c,c*c*(3.-2.*min(c,V(1))),.21);
  C=vec4(c*(1.-.083*dot(u,u)),1);
}
