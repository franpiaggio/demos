export const ranges=`// Angular ridgelines. Keep the slope as well as the height for the
// band of fractured rock along each crest.
vec2 sierraRidge(float x, float seed) {
    vec2 outcrop=vec2(0.);
    float amp=.07, freq=5.4;
    for(int i=0;i<7;i++) {
        float t=x*freq+seed+21.62*float(i), cell=floor(t);
        float a=hash(vec2(cell,seed));
        float b=hash(vec2(cell+1.,seed));
        outcrop+=amp*vec2(mix(a,b,fract(t))-.5,(b-a)*freq*max(0.,1.-.232*float(i)));
        amp*=.553;
        freq*=2.18;
    }
    return outcrop;
}
vec3 backdrop(vec3 rd) {
    const vec3 lower=vec3(.697,.673,.608);
    float foot=cloudBase(rd);
    if(rd.z< -foot-.001) return lower;
    vec3 sunDir=normalize(vec3(-.185,1.,.21));
    float z=rd.z;
    float ds=distance(rd,sunDir);
    float burn=exp(-ds*3.7);
    float low=exp(-z*4.2);
    vec3 sky=mix(vec3(.078,.302,.485),vec3(.369,.638,.771),1.-smoothstep(.08,1.,z));
    sky=mix(sky,vec3(1.,.807,.643),low);
    sky+=vec3(.42,.232,.097)*burn;
    if(z<.77 && z>.031) {
        // A thin sheet of wind-stretched, backlit cirrus.
        vec2 p=rd.xy/(z+.145);
        p.x+=.0055*uTime;
        p.y+=p.x*.124;
        p*=vec2(1.35,4.6);
        float a=noise(p);
        vec2 q=p+vec2(1.,.24)*a;
        float detail=.46*noise(q*2.8)+.265*noise(q*5.73)+.165*noise(q*13.)+.11*noise(q*26.);
        float wisps=noise(q*vec2(24.,34.));
        float body=.51*a+.455*detail+.035*wisps;
        float cloud=smoothstep(.557,.802,body)*(1.-smoothstep(.27,.77,z))*smoothstep(.031,.107,z);
        vec3 cotton=mix(vec3(.965,.795,.727),vec3(1.,.97,.842),detail);
        sky=mix(sky,cotton,cloud*.67);
    }
    sky+=vec3(1.,.738,.53)*(.265*exp(-ds*12.)+.56*exp(-ds*48.));
    sky+=vec3(1.,.92,.786)*(1.-smoothstep(.013,.015,ds));
    if(z>.32) return sky;
    float x=atan(rd.x,rd.y);
    float side=abs(x-.055);
    vec3 scene=vec3(0.);
    float openSky=1.;
    // Front to back: only the subpixel edge requires the next layer.
    for(int i=3;i>=0;i--){
        float layer=float(i);
        float seed=13.+37.*layer;
        float drop=layer/3.;
        float ramp=smoothstep(.012,.36+.38*drop,side);
        float height=.061+.112*ramp-.089*drop;
        height+=.019*max(0.,1.-side*9.)*(1.-drop);
        height+=.076*max(0.,1.-abs(x-.342)*7.1)*(1.-drop);
        height+=.044*max(0.,1.-abs(x+.342)*5.8)*(1.-drop);
        if(z>height+.081) continue;
        vec2 crest=sierraRidge(x,seed);
        if(i==3) crest.x+=.0023*hash(vec2(floor(x*891.),12.));
        height+=crest.x;
        float dist=height-z;
        if(dist<-.0012) continue;
        vec2 p=vec2(x,z);
        float flecks=noise(p*689.);
        float grain=.36*noise(p*246.)+.64*noise(p*83.);
        float skew=noise(p*17.+seed)-.5;
        float warp=.006*(grain-.50)+.0017*(flecks-.5)+.028*skew;
        float shear=(.405+.27*skew)*(2.*smoothstep(-.011,.126,x)-1.);
        float f=x+(.2*dist-.8*z)*shear+warp;
        vec2 q=vec2(f*42.,z*17.)+seed;
        float a=noise(q);
        float b=noise(q*2.42);
        float c=noise(q*6.1);
        float rift=.52*a+.29*b+.19*c;
        float light=smoothstep(.454,.755,rift+.18*(grain-.5));
        vec3 shadow=mix(vec3(.476,.488,.581),vec3(.105,.188,.199),drop);
        vec3 direct=mix(vec3(.84,.743,.673),vec3(.397,.413,.271),drop);
        vec3 face=mix(shadow,direct,light*.35);
        float rock=1.-smoothstep(.31,.86,drop);
        float d=smoothstep(.07,.5,crest.y+warp*21.);
        float edge=d*(1.-smoothstep(.0,.037,dist));
        float crags=smoothstep(.42,.81,b*.51+c*.24+grain*.25);
        float ledges=edge*(.25+.76*crags)+.27*crags*light;
        face+=ledges*vec3(.273,.187,.104)*(.35+.65*rock);
        face+=(grain+flecks-1.)*(.032+.081*drop);
        face+=vec3(.361,.207,.072)*burn;
        face=mix(face,vec3(.886,.799,.742),.53*smoothstep(.0,.105,dist));
        float aerial=(1.-smoothstep(.054,.27,side))*(1.-.65*drop);
        face=mix(face,vec3(.89,.793,.721),.37*aerial);
        float coverage=smoothstep(-.0012,.0012,dist);
        scene+=openSky*coverage*face;
        openSky*=1.-coverage;
        if(openSky<=0.) break;
    }
    float fog=noise(rd.xy*vec2(12.3,4.87)+rd.z*6.2+uTime*.018);
    float layerMask=smoothstep(-foot,.025+.042*(fog-.5),z);
    layerMask*=.74+.26*smoothstep(-foot,.061,z);
    return mix(lower+vec3(.152,.113,.086)*(fog-.5),scene+openSky*sky,layerMask);
}`;
