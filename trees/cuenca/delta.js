import {dusk,currents} from './night.js';
import {build} from './river.js';
export function construct(m){Object.assign(m,build());}

export const common=dusk+`
uniform highp sampler2D uField;
vec2 fieldUV(vec2 p){return (p+vec2(512.25,100.25))/1024.;}
vec3 atmos(vec3 c,float d,vec3 rayD){
    float z=max(0.,-rayD.z);
    float sun=max(0.,dot(rayD,normalize(vec3(-.185,1.,.21))));
    float valley=1.-smoothstep(.0,.34,z);
    float haze=1.-exp(-d*(.000115+.0028*valley));
    if(z>.16){
       vec3 farColor=mix(vec3(.36,.483,.534),vec3(.843,.702,.567),pow(sun,6.));
       return mix(c,farColor,haze)+vec3(.36,.208,.102)*pow(sun,18.)*(.27+.43*haze);
    }
    float gust=noise(rayD.xy*vec2(12.3,4.87)+rayD.z*6.2+uTime*.018);
    float edge=cloudBase(rayD);
    float mist=1.-smoothstep(edge,edge+.034+.047*gust,z);
    mist*=.94+.06*(1.-smoothstep(edge,edge+.04,z));
    vec3 air=mix(vec3(.36,.483,.534),vec3(.843,.702,.567),pow(sun,6.));
    vec3 col=mix(c,air,haze);
    col+=vec3(.36,.208,.102)*pow(sun,18.)*(.27+.43*haze);
    return mix(col,vec3(.697,.673,.608)+vec3(.152,.113,.086)*(gust-.5),mist);
}
`;
export const valley=common+currents+`
void main(){
   vec3 r=normalize(ray(uv()));
   if(r.z>=-cloudBase(r)){color=vec4(uTime<27.?backdrop(r):nocturne(r),1.);return;}
   float d=-uEye.z/r.z;
   vec2 p=uEye.xy+r.xy*d;
   vec2 st=fieldUV(p);
   vec4 g=texture(uField,st);
   float inside=smoothstep(-.14,.035,min(min(st.x,st.y),1.-max(st.x,st.y)));
   float foliage=mix(.47,g.g,inside);
   float width=mix(20.,(g.r*255.-128.)/6.,inside);
   if(uTime>25.)width=mix(width,min(width,inlet(p)),smoothstep(25.,30.,uTime));
   float dx=d/(uView.y*uView.z);
   float dy=dx/max(.065,-r.z);
   float footprint=min(dy,dx*4.);
   vec3 filt=1.-smoothstep(vec3(.38),vec3(1.15),footprint*vec3(.34,1.14,4.71));
   float n=.5+.58*filt.x*(noise(p*.34)-.5)+.25*filt.y*(noise(p*1.14)-.5)+.17*filt.z*(noise(p*4.71)-.5);
   float coast=width+(n-.5)*1.23;
   float aa=max(.047,min(1.4,.37*fwidth(coast)));
   if(uTime>29.)aa=max(aa,.37*smoothstep(29.,31.,uTime));
   float shadow=mix(.74,g.b,inside);
   float moss=.77*foliage+.26*n;
   vec3 grass=mix(vec3(.214,.245,.103),vec3(.56,.521,.236),smoothstep(.26,.66,moss));
   grass=mix(grass,vec3(.168,.276,.153),smoothstep(.54,.76,moss));
   grass+=.063*filt.z*(hash(floor(p*6.5))-.5);
   vec3 earth=mix(vec3(.49,.416,.282),vec3(.85,.744,.511),smoothstep(.27,.73,n));
   float beach=1.-smoothstep(.47,1.7+.88*n,coast);
   grass=mix(grass,earth,beach);
   grass*=.36+.72*shadow;
   vec3 c=grass;
   if(coast<aa){
     float depth=-coast;
     float eddies=noise(p*.30+.57*noise(p*.11));
     float grazing=1.-smoothstep(.15,.87,-r.z);
     vec3 deep=vec3(.029,.269,.308);
     vec3 shoal=vec3(.244,.734,.675);
     vec3 water=mix(deep,shoal,exp(-.228*max(0.,depth+.62))*(.64+.51*eddies));
     water+=vec3(.017,.075,.058)*(n+eddies-1.);
     water+=vec3(.073,.152,.106)*smoothstep(9.,15.,depth);
     water=mix(water,mix(vec3(.26,.561,.649),vec3(.901,.821,.615),grazing),grazing*.68);
     float t=uTime;
     vec2 rip=vec2(1.21*p.x+.28*p.y,7.3*p.y);
     vec2 rippleGain=1.-smoothstep(vec2(.23),vec2(1.02),vec2(7.3,4.52)*dy);
     float w=.5+(noise(rip+t*vec2(.5,1.53))-.5)*.43*rippleGain.x+(noise(rip*.62-t*.63)-.5)*.57*rippleGain.y;
     w+=.106*(noise(p*vec2(.43,.9)+t*.42)-.5)*(1.-rippleGain.x);
     float glint=exp(-pow(abs((r.x+.179)*6.1),2.))*exp(-pow(abs(r.z+.21)*4.72,2.));
     water+=vec3(1.,.793,.527)*glint*(.27+.94*smoothstep(.55,.83,w));
     water+=vec3(.17,.21,.174)*smoothstep(.65,.89,w)*(.28+.72*grazing);
     water=mix(water,vec3(.738,.844,.728),.47*exp(-abs(coast)*3.74)*(.32+n));
     vec2 mirror=p+r.xy*((4.8+.53*w)/max(.072,-r.z))
                  +vec2(w-.5,eddies-.5)*1.84;
     vec4 refl=textureLod(uField,fieldUV(mirror),1.5+grazing*1.46);
     float treeline=smoothstep(.49,.548,refl.r)*(.69+.31*refl.b);
     vec3 reflected=mix(vec3(.107,.238,.188),vec3(.469,.182,.273),.78*refl.a+.11);
     water=mix(water,reflected,.56*grazing*treeline*(.90+.19*w));
     water*=.61+.39*shadow;
     c=mix(water,grass,smoothstep(-aa,aa,coast));
     if(uTime>24.){
        vec3 night=stillWater(c,p,r,coast,w,eddies,treeline,d,aa);
        color=vec4(mix(atmos(c,d,r),night,evening()),1.);
        return;
     }
   }
   color=vec4(blueHour(atmos(c,d,r),p,r,d),1.);
}`;

