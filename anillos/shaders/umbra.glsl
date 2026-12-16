const vec3 sun = vec3(-0.464, 0.253, -0.849);
const vec3 skyBlue = vec3(0.041, 0.346, 1.0);
const vec3 beacon = vec3(1.0, 0.417, 0.099);

float sat(float a) {
    return clamp(a, 0.0, 1.0);
}

float sq(float x) {
    return x*x;
}

vec2 turn(vec2 p, float a) {
    return vec2(p.x*cos(a)-p.y*sin(a), p.x*sin(a)+p.y*cos(a));
}

uint gridKey(ivec2 p) {
    return uint(p.x)*11717419u + uint(p.y)*20799961u;
}

float seed(uint a) {
    uint k = (a ^ (a >> 16u))*0x7feb352du;
    k = (k ^ (k >> 15u))*0x846ca68bu;
    return float(k ^ (k >> 16u))*2.32830643654e-10;
}

float terrain(vec3 p) {
    ivec3 ip = ivec3(floor(p));
    uint k = gridKey(ip.xy)+919433u*uint(ip.z);
    uint l = k+919433u;
    vec3 u = fract(p);
    vec3 f = u*u*(vec3(3.0)-2.0*u);
    vec4 a = vec4(seed(k), seed(k+11717419u), seed(k+20799961u), seed(k+32517380u));
    vec4 b = vec4(seed(l), seed(l+11717419u), seed(l+20799961u), seed(l+32517380u));
    vec4 q = mix(a,b,f.z);
    vec2 w = mix(q.xz,q.yw,f.x);
    return mix(w.x,w.y,f.y)-0.5;
}

float fbm(vec3 p, int octaves) {
    vec3 v = p;
    float h = 0.0;
    float amp = 1.0;
    for (int i=0; i<octaves; i++) {
        h += amp*terrain(v);
        v = 2.07*v.zxy+vec3(3.96,-9.62,0.327);
        amp *= 0.548;
    }
    return h;
}

vec3 starfield(vec2 p, float rad, float amount) {
    uint h = gridKey(ivec2(floor(p)));
    float k = seed(h);
    if (k > amount) {
        return vec3(0.0);
    }
    vec2 center = vec2(0.15)+0.7*vec2(seed(h+5u),seed(h+1u));
    vec2 d = fract(p)-center;
    float r = dot(d,d)/sq(rad);
    vec3 tint = mix(vec3(1.0,0.64,0.34),vec3(0.26,0.62,1.0),seed(h+7u));
    return tint*sq(k/amount)*(exp(-r)+0.056*exp(-0.081*r));
}

vec3 space(vec3 ray) {
    vec2 uv = ray.xy/(1.03-ray.z);
    float dust = fbm(ray*7.3,5);
    float band = abs(ray.x+0.32*ray.z+0.37*ray.y+0.31*dust);
    vec3 sky = vec3(0.00038,0.00055,0.0018);
    sky += vec3(0.0023,0.0062,0.0124)*exp(3.5*dust-7.9*band);
    sky += 0.18*starfield(uv*247.0,0.077,0.106);
    sky += 0.84*starfield(uv*77.0,0.043,0.105);
    sky += 2.36*starfield(uv*32.0,0.022,0.031);
    return sky;
}

// The intersections of three districts concentrate the brightest lights.
vec2 network(vec2 p, float px) {
    ivec2 base = ivec2(floor(p));
    vec2 f = fract(p);
    float d1 = 9.0;
    float d2 = 9.0;
    float d3 = 9.0;
    for (int y=-1; y<=1; y++) {
        for (int x=-1; x<=1; x++) {
            ivec2 i = ivec2(x,y);
            uint k = gridKey(base+i);
            vec2 node = vec2(i)+vec2(0.09)+0.82*vec2(seed(k),seed(k+3u));
            float d = dot(node-f,node-f);
            d3 = min(d3,max(d2,d));
            d2 = min(d2,max(d1,d));
            d1 = min(d1,d);
        }
    }
    float road = (sqrt(d2)-sqrt(d1));
    float city = (sqrt(d3)-sqrt(d1));
    float highway = exp(-sq(road/(0.021+px)))*0.027/(0.021+px);
    float hub = exp(-sq(city/(0.067+px)))*0.081/(0.067+px);
    return vec2(highway+0.093*exp(-road*8.0),hub+0.082*exp(-city*5.3));
}

vec3 settlements(vec3 p, float height, float px) {
    vec2 ll = vec2(atan(p.x,p.z),asin(clamp(p.y,-1.0,1.0)));
    vec2 bend = vec2(fbm(11.0*p,4),fbm(9.6*p+vec3(7.51),4));
    vec2 q = ll+0.018*bend;
    vec2 routes = network(q*7.8,px*7.8);
    vec2 local = network(q*19.2,px*19.2);
    float coast = exp(-8.2*abs(height-0.035));
    float valley = fbm(10.0*p+vec3(14.35),5);
    float density = smoothstep(-0.03,0.43,valley+0.29*coast+0.09*bend.x);
    float warmth = sat(0.34+1.26*terrain(63.0*p));
    float blocks = fbm(128.0*p,3);
    float sparks = 0.079+5.5*smoothstep(0.113,0.62,blocks);
    float roads = 1.26*routes.x+0.39*local.x;
    float towns = 6.0*routes.y+1.57*local.y;
    float sprawl = 0.293*sq(density)+0.222*coast*coast;
    float lights = ((towns+roads)*(0.53+sparks*0.71)+sprawl*sparks)*density;
    float night = smoothstep(-0.022,0.031,height)*(1.0-smoothstep(0.55,0.84,height));
    vec3 city = mix(vec3(1.0,0.238,0.034),vec3(1.0,0.72,0.31),warmth);
    vec3 glow = vec3(1.0,0.28,0.019)*(towns*0.142+0.117*sprawl);
    float seam = 1.0-smoothstep(2.85,3.14,abs(ll.x));
    return (city*lights+glow*density)*night*seam;
}

float stripe(float r, float pos, float width, float aa) {
    return sat(width/aa)*(1.0-smoothstep(width-aa,width+aa,abs(r-pos)));
}

float shadow(vec3 n) {
    float r = length(n-sun*n.y/sun.y);
    float s = 0.57*stripe(r,1.267,0.008,0.012);
    s += 0.82*stripe(r,1.483,0.041,0.012);
    s += 0.58*stripe(r,1.604,0.009,0.012);
    s += 0.78*stripe(r,1.906,0.049,0.012);
    s += 0.61*stripe(r,2.231,0.009,0.012);
    return 1.0-s*(1.0-step(0.0,n.y));
}

float lightning(vec3 p, float t) {
    vec3 f = p*6.8;
    ivec3 i = ivec3(floor(f));
    uint k = gridKey(i.xy)+1747u*uint(i.z);
    vec3 d = fract(f)-vec3(0.5);
    float zone = exp(-18.0*dot(d,d));
    float ph = fract(t*0.184+seed(k));
    float flicker = exp(-sq((ph-0.23)*59.0))+0.63*exp(-sq((ph-0.273)*49.0));
    return zone*flicker;
}

vec3 globe(vec3 n, vec3 rd, float t, float px) {
    vec2 spin = turn(n.xz,-0.038*t);
    vec3 p = vec3(spin.x,n.y,spin.y);
    float mu = dot(sun,n);
    float direct = sat(mu)*shadow(n);
    float face = sat(-dot(n,rd));
    float land = fbm(p*4.19+vec3(8.9),7)+0.06;
    vec3 ocean = vec3(0.001,0.0045,0.017);
    vec3 continent = vec3(0.0049,0.0083,0.011)*exp(1.35*land);
    vec3 soil = mix(ocean,continent,smoothstep(-0.019,0.016,land));
    vec3 c = soil*(1.0+direct*16.0);
    float cityView = (1.0-smoothstep(-0.38,0.04,mu))*smoothstep(0.058,0.47,face);
    if (land > -0.022 && cityView > 0.0) {
        c += settlements(p,land,px/max(face,0.2))*cityView;
    }
    vec2 flowDir = turn(rd.xz,-0.038*t);
    vec3 high = p-(sqrt(face*face+0.026)-face)*vec3(flowDir.x,rd.y,flowDir.y);
    vec2 slide = turn(high.xz,0.007*t+0.058*sin(11.0*high.y));
    vec3 w = vec3(slide.x,1.35*high.y,slide.y);
    float flow = fbm(w*7.8,5);
    float vapor = fbm(w*18.0+vec3(flow*2.32),5);
    float cloudy = smoothstep(0.038,0.58,flow+0.58*vapor);
    float diffuse = lightning(w,t);
    vec3 cloud = vec3(0.018,0.046,0.093)*(1.0+vapor);
    cloud += vec3(1.0,0.827,0.69)*direct*(2.06+1.6*vapor);
    cloud += vec3(0.52,0.61,1.0)*diffuse*(4.3+2.3*vapor);
    c = mix(c,cloud,0.87*cloudy);
    float rim = pow(1.0-face,3.9);
    vec3 haze = skyBlue*(0.033+1.05*sat(mu+0.16))*rim;
    return c+haze;
}

vec3 station(vec3 c, float r, float a, float px, float da, float center, float width, float rate, float light) {
    float x = (r-center)/width;
    float d = abs(x);
    float aa = px/width;
    if (d>3.8+aa) {
        return c;
    }
    float phase = a+rate*iTime;
    float bay = phase*44.0;
    uint index = uint(floor(fract(phase)*44.0));
    float arc = abs(fract(bay)-0.5);
    float panel = abs(fract(phase*396.0)-0.5);
    float duty = seed(index);
    float bayAa = min(0.15,44.0*da);
    float panelAa = min(0.41,396.0*da);
    float segment = 1.0-smoothstep(0.36+0.1*duty-bayAa,0.39+0.1*duty+bayAa,arc);
    float ribs = 1.0-smoothstep(0.39-panelAa,0.48+panelAa,panel);
    float spots = sq(1.0-smoothstep(0.0,0.121+panelAa,panel))*0.121/(0.121+panelAa);
    float shade = 0.16+0.84*light;
    float seam = stripe(d,0.923,0.064,aa);
    float fin = stripe(d,0.0,1.12,aa);
    float deck = stripe(d,0.0,0.84+0.3*duty,aa)*segment;
    float track = stripe(d,0.33,0.104,aa);
    float collector = stripe(d,1.44,0.24,aa)*smoothstep(0.12-bayAa,0.18+bayAa,arc)*segment;
    float strobe = 1.0-smoothstep(0.001,0.048,abs(fract(phase*15.0+0.34*iTime)-0.5));
    float mast = deck*(1.0-smoothstep(0.0,0.038+bayAa,arc))*0.038/(0.038+bayAa);
    float bus = stripe(d,0.0,0.06,aa);
    vec3 steel = vec3(0.055,0.067,0.093)*(0.28+0.42*ribs)*(0.096+light)*(0.17+duty);
    vec3 rail = beacon*(0.48+1.53*duty*segment)*seam*shade;
    rail += beacon*(0.21+2.91*spots)*track*segment;
    rail += vec3(0.24,0.66,1.0)*(0.11+4.37*strobe)*spots*deck;
    rail += vec3(0.39,0.65,1.0)*mast*(0.02+2.23*duty);
    rail += beacon*(0.24+3.47*strobe)*bus;
    vec3 halo = beacon*(0.026+0.132*strobe+0.053*duty*segment)*exp(-0.43*d*d);
    vec3 col = mix(c,steel*0.33,fin*0.69);
    col = mix(col,steel,deck);
    col = mix(col,vec3(0.21,0.153,0.086)*light*duty*(0.23+ribs),collector);
    return col+rail+halo;
}

vec3 orbitals(vec3 c, vec3 p, float px, float da) {
    float r = length(p);
    float a = atan(p.x,p.z)/6.283185307;
    float cone = length(p-sun*min(0.0,dot(p,sun)));
    float light = smoothstep(0.979,1.021,cone);
    vec3 col = station(c,r,a,px,da,1.267,0.008,0.017,light);
    col = station(col,r,a,px,da,1.483,0.041,0.011,light);
    col = station(col,r,a,px,da,1.604,0.009,0.009,light);
    col = station(col,r,a,px,da,1.906,0.049,0.007,light);
    col = station(col,r,a,px,da,2.231,0.009,0.005,light);
    return col;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = iTime;
    float aspect = iResolution.x/iResolution.y;
    vec2 uv = (fragCoord-0.5*iResolution.xy)/iResolution.y;
    vec3 camera = iCamera.xyz;
    if (max(abs(camera.x),max(abs(camera.y),abs(camera.z)))>0.95) {
        camera = vec3(0.0);
    }
    float phase = sin(0.27*(iCameraTime-3.5));
    float yaw = -0.019+0.37*phase+camera.x;
    float elev = max(0.086,0.493+0.263*phase+camera.y);
    float dist = 3.83+0.76*phase;
    float focal = 1.37*min(1.0,0.95*aspect)*exp(camera.z);
    vec3 eye = vec3(sin(yaw)*cos(elev),sin(elev),cos(yaw)*cos(elev));
    vec3 right = vec3(cos(yaw),0.0,-sin(yaw));
    vec3 up = cross(eye,right);
    vec2 offset = vec2(-0.098*phase*min(aspect,1.0),0.043*phase);
    vec2 q = turn(uv-offset,0.234+phase*0.62);
    vec3 ro = dist*eye;
    vec3 rd = normalize(q.x*right+q.y*up-focal*eye);
    float along = -dot(ro,rd);
    vec3 foot = ro+along*rd;
    float hit = length(foot);
    float px = along/(focal*iResolution.y);
    float nearHit = along-sqrt(max(0.0,1.0-hit*hit));
    float plane = -ro.y/min(-0.00001,rd.y);
    vec3 pos = ro+plane*rd;
    float r = length(pos);
    float w = max(0.0001,0.53*fwidth(r));
    float da = 0.54*length(fwidth(pos.xz))/max(1.0,6.283185*r);
    float cover = 1.0-smoothstep(1.0-px,1.0+px,hit);
    vec3 c = vec3(0.0);
    if (cover < 1.0) {
        c = space(rd);
    }
    if (cover > 0.0) {
        vec3 n = normalize(ro+nearHit*rd);
        c = mix(c,globe(n,rd,t,px),cover);
    }
    float rim = sat(dot(sun,foot)/max(hit,0.001)+0.37);
    float h = abs(hit-1.0);
    c += skyBlue*exp(-128.0*h)*(0.137+2.9*rim);
    c += skyBlue*exp(-25.0*h)*(0.009+0.31*rim*rim);
    c += vec3(0.96,0.77,0.5)*sq(sq(rim))*exp(-191.0*h)*0.84;
    c += 0.005*skyBlue*exp(-h*3.5);
    if (r>1.05 && r<2.6) {
        float visibility = 1.0-cover;
        if (plane<nearHit) {
            visibility = 1.0;
        }
        c = mix(c,orbitals(c,pos,w,da),visibility);
    }
    c *= max(0.274,1.05-0.27*dot(uv,uv));
    fragColor = vec4(pow(vec3(1.0)-exp(-c*1.53),vec3(0.467)),1.0);
}
