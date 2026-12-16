const vec3 ember = vec3(1.0, 0.35, 0.095);
const vec3 sunlight = vec3(1.0, 0.83, 0.64);

float saturateSand(float x) {
    return clamp(x, 0.0, 1.0);
}

float sq(float x) {
    return x*x;
}

mat2 rotate2(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float grain(uint v) {
    uint n = (v ^ (v >> 16u))*0x7feb352du;
    uint m = (n ^ (n >> 15u))*0x846ca68bu;
    return float(m ^ (m >> 16u))*2.32830644e-10;
}

uint cellSeed(vec2 v) {
    ivec2 g = ivec2(floor(v));
    return uint(g.x) + 11971u*uint(g.y);
}

float sandNoise(vec2 p) {
    uint k = cellSeed(p);
    vec2 x = fract(p);
    vec2 y = x*x*(3.0-2.0*x);
    float h0 = mix(grain(k),grain(k+1u),y.x);
    float h1 = mix(grain(k+11971u),grain(k+11972u),y.x);
    return mix(h0,h1,y.y)-0.5;
}

float rough(vec2 uv, int count, float gain) {
    float amp = 1.0;
    float sum = 0.0;
    vec2 p = uv;
    for (int i = 0; i < count; i++) {
        sum += amp*sandNoise(p);
        p = mat2(1.694, 1.17, -1.17, 1.694)*p + 13.361;
        amp *= gain;
    }
    return sum;
}

vec3 stars(vec2 p, float width, float k) {
    uint id = cellSeed(p);
    float lum = grain(id+49u);
    if (lum > k) {
        return vec3(0.0);
    }
    vec2 d = (fract(p) - 0.08 - 0.84*vec2(grain(id+77u),grain(id+44u)))/width;
    float r = dot(d,d);
    vec3 color = mix(vec3(0.5,0.71,1.0),vec3(1.0,0.78,0.58),grain(id));
    return color*pow(1.0-lum/k,3.0)*(exp(-r)+0.05*exp(-0.069*r));
}

float band(float r, float a, float b, float w) {
    return smoothstep(a-w,a+w,r) - smoothstep(b-w,b+w,r);
}

float radial(float r, float scale, float w) {
    float x = scale*r;
    uint k = uint(floor(x));
    float n = mix(grain(k),grain(k+1u),smoothstep(0.0,1.0,fract(x)));
    return (n-0.5)*(1.0-smoothstep(0.34,1.2,scale*w));
}

float belts(float r, float w) {
    float a = 0.035*band(r,1.29,2.26,w+0.23);
    a += 0.12*band(r,1.49,1.61,w+0.018);
    a += 0.58*band(r,1.65,1.735,w);
    a += 0.084*band(r,1.758,1.798,w);
    a += 0.61*band(r,1.938,2.07,w);
    a += 0.79*band(r,2.11,2.141,w);
    a += 0.13*band(r,2.29,2.4,w+0.01);
    a += 0.18*band(r,2.64,2.655,w);
    a *= 1.0 - 0.84*band(r,1.986,2.011,w);
    float waves = radial(r,42.0,w) + radial(r,95.0,w) + radial(r,355.0,w);
    return a*exp2(1.92*waves);
}

vec3 sky(vec3 d, vec3 starPos) {
    vec2 p = vec2(atan(d.y,d.x),asin(clamp(d.z,-1.0,1.0)));
    float dust = rough(p*7.0,5,0.57);
    float s = abs(p.y-0.5*p.x-0.09 + 0.13*dust);
    float lane = exp(3.2*dust-7.2*s);
    vec3 c = vec3(0.00045,0.00116,0.0033) + lane*vec3(0.0031,0.0041,0.0064);
    c += stars(p*82.0,0.084,0.17)*0.32;
    c += stars(p*27.0,0.039,0.059)*0.96;
    float dSun = length(d-starPos);
    c += 4.0*sunlight*(1.0 - smoothstep(0.018,0.02,dSun));
    c += vec3(1.0,0.55,0.25)*0.00034/(dSun*dSun+0.00003);
    return c;
}

vec3 skyBelt(vec3 c, vec3 hit, vec3 d, vec3 key, float r, float w) {
    float op = belts(r,w);
    float daylight = smoothstep(0.963,1.037,length(hit-key*min(dot(hit,key),0.0)));
    float glint = pow(saturateSand(dot(key,d)),4.0);
    vec3 color = mix(vec3(0.62,0.51,0.43),vec3(0.92,0.75,0.57),0.5+radial(r,29.0,w));
    color *= daylight*(0.19 + 0.56*sqrt(op) + glint*0.46) + 0.081;
    return mix(c,color,1.0-exp(-1.04*op/max(0.04,abs(d.y))));
}

vec2 atlas(vec3 n) {
    return vec2(atan(n.x,n.z),asin(clamp(n.y,-1.0,1.0)));
}

// A rift curves across stepped beds of oxide and pale sulphur.
float fault(vec2 p) {
    vec2 q = vec2(p.x*9.5,p.y*6.5);
    float erosion = rough(q*1.21,6,0.52);
    float flank = 0.34*sin(q.y*2.22) + 0.21*sin(q.y*5.48);
    return abs(q.x - 2.41 + flank + 0.61*erosion);
}

float depthAt(float x) {
    float base = 0.25*smoothstep(0.081,0.159,x);
    base += 0.42*smoothstep(0.16,0.229,x);
    base += 0.33*smoothstep(0.26,0.38,x);
    base += 0.025*sin(89.0*x)*exp(-2.4*x);
    return 1.0-base;
}

vec2 cut(vec2 uv, vec2 dir) {
    float depth = depthAt(fault(uv));
    if (depth < 0.01) {
        return uv;
    }
    float lo = 0.0;
    float hi = 1.0;
    for (int i=0; i<9; i++) {
        float k = 0.5*(lo+hi);
        if (depthAt(fault(uv+k*dir)) > k) {
            lo = k;
        } else {
            hi = k;
        }
    }
    return uv+0.5*(lo+hi)*dir;
}

float strata(vec2 p) {
    vec2 z = p*vec2(23.0,31.0);
    float h = 0.0;
    float a = 0.85;
    for(int i=0; i<7; i++) {
        h += a*(0.13-abs(sandNoise(z)*0.93));
        z = mat2(1.44,-1.48,1.48,1.44)*z+2.22;
        a *= 0.61;
    }
    return h;
}

float ripples(vec2 p, float scale) {
    float drift = rough(p*vec2(27.0,37.0),4,0.47);
    float wav = p.x*716.0 + p.y*483.0 + 22.0*drift + 6.0*sin(p.y*61.0);
    float dunes = sin(wav) + 0.38*cos(2.0*wav);
    float small = sin(2.5*wav + 18.0*drift)*0.46;
    return (dunes + small*(1.0-smoothstep(0.0004,0.0012,scale)))*(1.0-smoothstep(0.001,0.0024,scale));
}

vec3 desert(vec2 uv, vec3 n, vec3 ray, float distancePx) {
    float f = max(dot(-ray,n),0.16);
    vec2 shift = atlas(normalize(n+ray*0.011/f))-uv;
    vec2 p = cut(uv,shift);
    float channel = fault(p);
    float rift = depthAt(channel);
    float grainSize = max(0.00039, 0.53*distancePx);
    vec2 u = vec2(0.78,-0.63)*grainSize;
    float bedrelief = strata(p);
    float fine = rough(p*291.0+2.4,4,0.57);
    float rock = (bedrelief-strata(p+u))*0.0051/grainSize;
    float diff = (depthAt(fault(p+u))-rift)*0.0062/grainSize;
    float sunlightSide = clamp(diff,-0.95,1.45);
    float roughLight = clamp(rock,-0.92,1.18);
    float cliffs = 1.0-smoothstep(0.36,0.6,channel);
    float basin = 1.0-smoothstep(0.045,0.14,channel);
    float rows = ripples(p,distancePx);
    float expanse = rough(p*11.7,5,0.49);
    float sand = smoothstep(-0.09,0.19,expanse);
    vec3 bed = mix(vec3(0.186,0.029,0.009),vec3(0.53,0.129,0.025),saturateSand(0.66+bedrelief));
    bed *= exp2(1.7*roughLight + 0.29*fine);
    vec3 dunes = vec3(0.56,0.195,0.057)*exp2(0.42*rows+0.45*roughLight+0.26*fine);
    bed = mix(bed,dunes,sand);
    vec3 mesa = mix(vec3(0.036,0.0048,0.0035),vec3(0.27,0.065,0.02),saturateSand(0.98-1.1*rift));
    float ledges = 0.31*rift+0.16*bedrelief+0.026*fine;
    float sulfur = exp(-sq((channel-0.269-0.071*bedrelief)*37.0));
    mesa += sulfur*vec3(0.31,0.215,0.036);
    mesa *= exp2(2.43*sunlightSide + 0.86*roughLight + 0.18*sin(ledges*174.0));
    vec3 bedrock = mix(bed,mesa,cliffs);
    return mix(bedrock,vec3(0.042,0.008,0.006)*exp2(fine+0.53*roughLight),basin);
}

float storm(vec2 p, float t) {
    vec2 v = p + vec2(-0.0028,0.005)*t;
    float head = rough(v*9.0,5,0.58);
    float detail = rough(v*vec2(25.0,62.0)+2.0*head,5,0.59);
    float drift = v.y + 0.49*v.x - 0.435 + head*0.107;
    float cloud = smoothstep(0.0,0.05,drift+0.036*detail)*exp(-10.0*abs(drift));
    return saturateSand(cloud*exp2(detail+head*0.8)*1.38);
}

vec3 world(vec3 n, vec3 d, vec3 key, float px, float t) {
    float face = saturateSand(-dot(n,d));
    float size = px/max(0.04,face);
    vec2 p = atlas(n);
    vec3 c = desert(p,n,d,size);
    float mu = dot(n,key);
    float light = 0.14 + 1.28*max(0.0,mu);
    c *= light*sunlight;
    vec2 skyUV = atlas(normalize(n-0.011*d/(face+0.16)));
    float wind = storm(skyUV,t);
    float shadow = storm(atlas(normalize(n+key*0.013)),t);
    c *= 1.0 - 0.81*shadow;
    vec3 cream = vec3(0.87,0.525,0.29)*(1.08-0.32*shadow)*light;
    float eddies = rough(skyUV*vec2(292.0,439.0)+vec2(-0.8,2.2)*t,4,0.53);
    c = mix(c,cream*exp2(0.34*eddies),wind);
    float fog = exp(-face*6.87);
    return mix(c,vec3(0.71,0.25,0.095),fog);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    
    float lon = iCamera.x + 0.153*sin(iCameraTime*0.222-0.72);
    float lat = 0.395 + iCamera.y + 0.072*cos(iCameraTime*0.34+0.46);
    float radius = 1.22 + 0.117*cos(iCameraTime*0.338+0.51);
    float portrait = 1.0 - smoothstep(0.59,1.35,iResolution.x/iResolution.y);
    float heading = -0.32 + 0.15*sin(iCameraTime*0.217-0.54);
    heading += portrait*(0.06 - 0.117*sin(iCameraTime*0.317-1.14));
    vec3 pole = vec3(sin(lon)*cos(lat),sin(lat),cos(lon)*cos(lat));
    vec3 east = vec3(cos(lon),0.0,-sin(lon));
    vec3 north = cross(pole,east);
    vec3 aim = cos(heading)*east + sin(heading)*north;
    vec3 right = cross(aim,pole);
    float focal = 1.03*exp(iCamera.z);
    float pitch = acos(1.0/radius)+0.147/focal;
    vec3 forward = aim*cos(pitch)-pole*sin(pitch);
    vec3 up = cross(right,forward);
    vec3 ro = pole*radius;
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float roll = 0.29*sin(iCameraTime*0.297-0.89);
    vec2 q = rotate2(roll)*uv;
    vec3 rd = normalize(q.x*right+q.y*up+focal*forward);
    vec3 key = normalize(vec3(0.76,0.29,0.52));
    vec3 starPos = normalize(vec3(0.827,-0.532,-0.187));
    float tc = -dot(ro,rd);
    vec3 foot = ro+rd*max(tc,0.0);
    float b = length(foot);
    float tp = tc - sqrt(max(0.0,1.0-b*b));
    float px = max(tc,0.01)/(focal*iResolution.y);
    float tr = -ro.y/min(-0.0001,rd.y);
    vec3 hit = ro+rd*tr;
    float r = length(hit);
    float w = max(0.0002,fwidth(r)*0.56);
    vec3 col = vec3(0.0);
    if (b > 1.0-px) {
        col = sky(rd,starPos);
        if (r > 1.14 && r < 2.73) {
            col = skyBelt(col,hit,rd,key,r,w);
        }
    }
    if (b < 1.0+px) {
        vec3 n = normalize(ro+rd*tp);
        vec3 planet = world(n,rd,key,tp/(focal*iResolution.y),iTime);
        col = mix(planet,col,smoothstep(1.0-px,1.0+px,b));
    }
    float edge = abs(b-1.0);
    float sunDist = length(rd-starPos);
    vec3 flare = vec3(1.0,0.56,0.23);
    float clear = smoothstep(0.99,1.015,length(ro-starPos*min(0.0,dot(ro,starPos))));
    col += clear*flare*(exp(-8.0*sunDist)*0.37 + exp(-39.0*sunDist)*1.84);
    vec3 filmUp = cos(roll)*up-sin(roll)*right;
    float lens = dot(filmUp,starPos)/max(0.01,dot(forward,starPos));
    float flareOffset = dot(filmUp,rd)-lens*dot(forward,rd);
    col += clear*flare*0.19*exp(-127.0*abs(flareOffset)-3.8*sunDist);

    float radiance = exp(-3.6*sunDist);
    col += ember*exp(-edge*46.0)*(0.12+0.94*radiance);
    col += sunlight*exp(-edge*129.0)*(0.66+1.45*radiance);
    col *= 1.0 - min(dot(uv,uv)*0.41,0.67);
    fragColor = vec4(pow(1.0-exp(-col*1.56),vec3(0.4545)),1.0);
}
