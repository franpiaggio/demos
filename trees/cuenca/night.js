// The last daylight leaves the valley before it touches the streams.
// Sample phase in world units, so the front follows the same bend even
// while the eye is dropping from 500 m down to the surface.
export const dusk=`
const vec2 spring=vec2(3.,327.);
// A wider, deeper channel where the camera settles. Blend the inlet
// into the original field while the front is still high above it.
float inlet(vec2 pos){
    vec2 p=pos-spring;
    return length(p-vec2(-.82,-7.))-23.-1.31*(noise(.14*p)-.5);
}
float evening(){return smoothstep(24.,28.85,uTime);}
float pulse(vec2 p) {
   vec2 v=p-spring;
   float d=length(v);
   float curl=.53*noise(.018*v)+.22*noise(.08*v)+.25*noise(.006*v)-.5;
   return uTime-31.76+sqrt(d+.002)*(.425+.134*curl);
}
vec3 blueHour(vec3 c,vec2 p,vec3 view,float dist){
   if(uTime<=24.)return c;
   float grey=dot(c,vec3(.4,.43,.17));
   vec3 shaded=c*vec3(.244,.179,.327)+vec3(.025,.045,.109)+grey*vec3(.02,.059,.19);
   float range=length(p-spring);
   float wave=pulse(p);
   float glow=exp(-1.14*abs(wave-.17));
   float day=evening();
   float haze=1.-smoothstep(.015,.22,-view.z);
   float distanceMist=haze*smoothstep(28.,176.,dist);
   vec3 distant=vec3(.215,.226,.356)+vec3(.213,.088,.03)*exp(-abs(view.x+.14)*2.);
   shaded=mix(shaded,distant,distanceMist);
   float warm=(.61+.39*cos(.092*p.x+.084*p.y))*(.7+.3*noise(p*.33));
   shaded+=vec3(.171,.051,.015)*warm*(glow+smoothstep(31.,36.,uTime)*(1.-smoothstep(17.,48.,range)));
   return mix(c,shaded,day);
}
`;
export const currents=`
float stars(vec2 p,float seed,float chance){
    vec2 cell=floor(p),x=fract(p)-.5;
    float k=hash(cell+seed);
    if(k<chance)return 0.;
    vec2 offset=.55*(vec2(hash(cell+124.7),hash(cell-324.))-.5);
    vec2 delta=x-offset;
    float r=dot(delta,delta);
    float width=.00063+.0025*pow(hash(cell+78.),3.);
    float aa=pow(max(.0,23./(uView.y*uView.z)),2.);
    float gain=width/(width+aa);
    return (exp(-r/(width+aa))*gain+.108*exp(-r/.031))*(.62+.38*hash(cell-213.));
}
vec3 nocturne(vec3 v){
   float z=v.z;
   float a=atan(v.x,v.y);
   vec2 plane=vec2(a,asin(clamp(z,-.99,.99)));
   vec3 top=vec3(.023,.048,.143),low=vec3(.207,.227,.472);
   vec3 sky=mix(top,low,exp(-max(z,0.)*3.4));
   float glow=exp(-abs(a+.12)*1.09);
   sky+=vec3(.731,.266,.155)*(.48+.52*glow)*exp(-max(0.,z-.06)*9.41);
   if(z>.06){
     vec2 u=vec2(a*.39+z*1.1,a*.91-z*.52);
     float v0=noise(u*4.3+15.);
     float v1=noise(u*10.4+v0);
     float v2=noise(u*24.1+v1);
     float v3=noise(u*73.5+v1);
     float dust=(.41*v0+.24*v1+.27*v2+.08*v3);
     float band=exp(-4.7*abs(u.x-.6+.19*(v0-.5)));
     sky+=vec3(.181,.145,.269)*band*(.05+smoothstep(.31,.8,dust));
     float light=stars(plane*64.,91.,.946)+stars(plane*31.,118.,.95)+.44*stars(plane*129.,347.,.908);
     sky+=vec3(.94,.9,1.)*light*(.58+band*.5)*smoothstep(.097,.35,z);
     float haze=noise(vec2(a*2.+uTime*.024,z*21.)+dust*.65);
     sky+=vec3(.24,.091,.096)*smoothstep(.56,.87,haze)*exp(-z*7.5);
   }
   if(z>.36)return sky;
   // Dusk outlines the same mountain chain, with light held on the high rock.
   vec3 outCol=sky;
   float side=abs(a-.055);
   for(int i=0;i<4;i++){
      float j=float(i),drop=j/3.;
      float rise=smoothstep(.012,.36+.38*drop,side);
      float height=.061+.112*rise-.089*drop;
      height+=(.019*max(0.,1.-side*9.)+.076*max(0.,1.-abs(a-.342)*7.1)
             +.044*max(0.,1.-abs(a+.342)*5.8))*(1.-drop);
      vec2 peaks=sierraRidge(a,13.+37.*j);
      height+=peaks.x;
      float diff=height-z;
      float rock=noise(vec2(a*88.+j,z*44.));
      vec3 tint=mix(vec3(.297,.273,.453),vec3(.051,.079,.157),drop);
      tint+=vec3(.146,.083,.108)*(rock-.37)+vec3(.127,.082,.078)*glow;
      tint+=vec3(.287,.123,.114)*smoothstep(.17,.65,peaks.y)*exp(-55.*abs(diff))*(.26+.74*rock);
      tint+=vec3(.092,.065,.138)*smoothstep(.0,.11,diff);
      outCol=mix(outCol,tint,smoothstep(-.0013,.0013,diff));
   }
   float fog=noise(v.xy*vec2(12.3,4.87)+z*6.2+uTime*.018);
   vec3 lowHaze=vec3(.215,.226,.356)+vec3(.213,.088,.03)*exp(-abs(v.x+.14)*2.);
   return mix(lowHaze,outCol,smoothstep(-cloudBase(v),.032+.048*(fog-.5),z));
}
vec3 stillWater(vec3 base,vec2 p,vec3 view,float coast,float w,float eddy,float nearTrees,float dist,float aa){
    vec2 v=p-spring;
    float d=length(v),z=-view.z;
    float phase=pulse(p);
    float broad=smoothstep(-.59,.21,phase)*(1.-smoothstep(.36,3.36,phase));
    float core=exp(-3.7*abs(phase-.11));
    float pool=smoothstep(29.,31.,uTime)*(1.-smoothstep(5.,24.,d));
    float stripe=exp(-2.*abs(phase-1.2));
    float head=1.-smoothstep(-2.,.02,coast);
    float glancing=1.-smoothstep(.0,.68,z);
    float t=uTime;
    float broadWave=noise(p*vec2(.17,.66)+t*.23);
    float drop=noise(p*vec2(1.51,3.2)+vec2(.62,-1.)*t);
    float rough=(w-.5)*.41+(broadWave-.5)*.40+(drop-.5)*.23;
    vec3 laguna=mix(vec3(.014,.124,.212),vec3(.082,.397,.484),exp(.17*min(0.,coast))*(.64+.62*eddy));
    laguna+=vec3(.034,.082,.112)*rough;
    vec3 mirror=mix(vec3(.099,.194,.375),vec3(.731,.368,.395),exp(-z*7.)+.16);
    mirror*=.79+.48*rough;
    laguna=mix(laguna,mirror,glancing*(1.-.67*nearTrees));
    laguna=mix(laguna,vec3(.091,.075,.182),glancing*nearTrees*.77);
    float glints=smoothstep(.58,.91,w+.27*rough);
    laguna+=vec3(.264,.288,.349)*glints;
    float ember=.23+.71*eddy+.31*rough;
    // Flow separates into finer ropes as the camera approaches.
    float swirl=noise(vec2(d*.37-t*1.2,v.x*.19+eddy)*vec2(.9,2.81));
    ember*=.79+.29*sin(1.7*swirl+.1*v.x+rough)+.44*rough;
    vec3 amber=mix(vec3(1.,.201,.143),vec3(1.,.682,.163),.18+.78*head);
    vec3 fire=amber*(.89*broad+.47*stripe)*ember+vec3(1.,.89,.643)*core*(.85+.27*w);
    float star=(.28*stripe+.09*broad)*smoothstep(.39,.81,eddy);
    fire+=vec3(.948,.31,.394)*star;
    laguna+=fire*smoothstep(24.,25.8,t)*(.97-.26*smoothstep(29.,31.,t));
    laguna+=vec3(1.,.38,.213)*pool*exp(-.9*abs(t-31.05))*(.53+.56*swirl);
    // A first ring marks the impact, then smaller ones recur at the roots.
    if(t>30.6){
       float q=d+.38*rough+.06*sin(dot(v,vec2(4.,1.))+.6*t);
       float live=smoothstep(30.6,31.8,t);
       float ring=q-5.35*(t-31.65);
       float blast=exp(-abs(ring)*.92);
       float mark=exp(-abs(ring)*5.7);
       float swell=(.5+.5*cos(5.*q-t*8.));
       float halo=live*exp(-q*.25);
       float edge=exp(-q*.086)*smoothstep(31.57,33.,t);
       laguna+=vec3(1.,.417,.191)*(blast*.36+mark*.27)*(.68+.66*w);
       laguna+=vec3(1.,.414,.199)*halo*(.55+.17*swell+.69*glints);
       laguna+=vec3(.936,.548,.305)*edge*(.069+.20*pow(swell,12.))*(.44+.65*w);
       laguna+=vec3(.823,.148,.242)*edge*(.109+.65*glints)*smoothstep(34.,39.,t);
    }
    vec3 land=blueHour(base,p,view,dist);
    return mix(laguna,land,smoothstep(-aa,aa,coast));
}
`;
