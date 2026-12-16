float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float sq(float x) {
    return x*x;
}

mat2 rot(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

uvec2 hashCell(ivec2 cell) {
    uvec2 i = uvec2(cell)*uvec2(2246822519u, 3266489917u);
    i = (i ^ i.yx >> 13u)*uvec2(2246822519u, 668265263u);
    return (i ^ i.yx >> 15u)*2246822519u;
}

float hash(ivec2 c) {
    return float(hashCell(c).x)*2.32830644e-10;
}

float valueNoise(vec2 p) {
    ivec2 v = ivec2(floor(p));
    vec2 u = fract(p);
    u = u*u*(3.0 - 2.0*u);
    return mix(mix(hash(v), hash(v + ivec2(1, 0)), u.x), mix(hash(v + ivec2(0, 1)), hash(v + 1), u.x),
        u.y) - 0.5;
}

float fbm(vec2 p) {
    float a = 0.0, w = 1.0;
    for (int i = 0; i < 5; i++) {
        a += w*valueNoise(p);
        p = mat2(1.61, 1.23, -1.23, 1.61)*p + 13.051;
        w *= 0.53;
    }
    return a;
}

// Drop bands narrower than a pixel.
float radial(float r, float freq, float width) {
    float a = freq*r;
    int i = int(floor(a));
    return (mix(hash(ivec2(i, 955)), hash(ivec2(i + 1, 955)), smoothstep(0.0, 1.0, fract(a)))
        - 0.5)*(1.0 - smoothstep(0.35, 1.8, width*freq));
}

float section(float r, float edge, float w, float x) {
    return 1.0 - smoothstep(x - w, x + w, abs(r - edge));
}

vec3 starLayer(vec2 p, float th, float rad) {
    ivec2 i = ivec2(floor(p));
    float fade = hash(i);
    if (fade < th) return vec3(0.0);
    float k = (fade - th)/(1.0 - th);
    vec2 v = fract(p) - 0.14 - 0.72*vec2(hashCell(i + 15))*2.32830644e-10;
    float q = dot(v, v)/sq(rad);
    return mix(vec3(1.0, 0.61, 0.3), vec3(0.36, 0.63, 1.0), hash(i - 50))*(exp(-q)
        + 0.068*exp(-q*0.099))*k*k*k;
}

const vec3 sunColor = vec3(1.0, 0.89, 0.80);
const vec3 scatter = vec3(0.19, 0.42, 1.0);
const vec3 sun = vec3(-0.958, 0.283, -0.044);

vec3 sky(vec3 ray) {
    vec2 p = ray.xz / (1.0 - ray.y);
    float dust = fbm(9.5*p) + 0.33*fbm(52.0*p);
    float band = exp(3.8*dust - 6.0*abs(p.x - 0.24 - p.y*0.42 - dust*0.10));
    vec3 tint = mix(vec3(0.06, 0.21, 0.42), vec3(0.51, 0.25, 0.21), sat(0.5+dust));
    vec3 c = vec3(0.00036, 0.00055, 0.00185) + tint * 0.013 * band;
    c += starLayer(p*298.0, 0.82, 0.074) * 0.19;
    c += starLayer(p*121.0, 0.956, 0.048) * 0.87;
    c += starLayer(p*48.0, 0.987, 0.024) * 4.7;
    return c;
}

float profile(float r, float w) {
    float h = 0.028*section(r, 1.32, w+0.081, 0.18)
            + 0.24*section(r, 1.395, w+0.004, 0.028)
            + 0.63*section(r, 1.455, w, 0.005)
            + 0.53*section(r, 1.661, w+0.002, 0.12)
            + 0.26*section(r, 1.842, w, 0.036)
            + 0.13*section(r, 1.922, w, 0.026)
            + 0.52*section(r, 2.118, w, 0.091)
            + 0.38*section(r, 2.239, w, 0.005)
            + 0.64*section(r, 2.267, w, 0.003)
            + 0.06*section(r, 2.55, w+0.13, 0.16);
    h *= 1.0 - 0.89*section(r, 1.669, w, 0.008);
    h *= 1.0 - 0.63*section(r, 1.583, w, 0.010);
    h *= 1.0 - 0.91*section(r, 2.09, w, 0.006);
    float grain = radial(r, 19.0, w) + 0.81*radial(r, 72.0, w)
        + 0.77*radial(r, 201.0, w) + 0.54*radial(r, 411.0, w)
        + 0.36*radial(r, 999.0, w);
    return h * exp2(2.25*grain);
}

vec3 ice(vec3 c, vec3 x, vec3 dir, float radius, float w) {
    float d = profile(radius, w);
    float shade = length(x - sun*min(0.0, dot(x, sun)));
    float onDaySide = smoothstep(0.981, 1.032, shade);
    float opacity = 1.0 - exp(-d*2.4/max(0.03, abs(dir.y)));
    float iron = sat(0.40 + 0.61*sin(radius*13.0 + 2.7) + 0.29*radial(radius, 41.0, w));
    vec3 dust = mix(vec3(0.26, 0.45, 0.72), vec3(0.70, 0.47, 0.32), iron);
    float grain = valueNoise(rot(0.08*iTime)*x.xz * 289.0);
    vec3 albedo = dust * (0.16 + sqrt(d)*0.43 + 0.051*grain);
    vec3 light = sunColor*onDaySide + 0.04*scatter;
    return mix(c, albedo*light, opacity);
}

vec2 eddy(vec2 p, vec2 center, float diameter, float turns) {
    vec2 delta = p - center;
    return center + rot(turns*exp(-dot(delta, delta)/sq(diameter)))*delta;
}

// Equal-area coordinates keep the flow continuous across the pole.
vec3 weather(vec3 n) {
    vec2 p = rot(0.080*iTime) * n.xz * sqrt(2.0/(1.0+n.y));
    p = eddy(p, vec2(0.84, -0.11), 0.151, 3.75);
    p = eddy(p, vec2(-0.24, 0.72), 0.065, -3.8);
    p = eddy(p, vec2(-0.62, 0.76), 0.123, 4.0);
    p = eddy(p, vec2(-0.21, -0.65), 0.08, 5.6);
    float r = length(p);
    float core = exp(-5.2*r*r);
    float phase = r*(3.8 + 5.5*core) + 2.6*atan(3.8*r) + 0.21*sin(iTime*0.37 + r*10.0);
    vec2 q = rot(phase)*p;
    float a = fbm(p*8.0);
    float b = fbm(q*5.6 - a*0.91);
    vec2 warp = vec2(a, b);
    float drift = fbm(19.0*p + warp*2.12);
    float lace = fbm(24.0*p + warp*2.76 + drift*1.15);
    float lat = r + 0.055*b + 0.018*a + 0.011*drift + 0.006*lace;
    float spiral = (1.0 + (q.x*0.71+q.y*0.71)/max(r, 0.01))*0.5;
    float belts = 0.41 + 0.135*sin(lat*22.0) - 0.096*sin(lat*68.5)
        + 0.15*valueNoise(vec2(4.0, lat*62.0)) + 0.09*valueNoise(vec2(5.0, lat*175.0));
    float eye = exp(-sq((r + 0.023*a - 0.085)*37.0));
    float v = belts + b*0.44 + drift*0.23 + lace*0.16 + core*(0.48*spiral - 0.11) + 0.42*eye;
    vec3 cloud = mix(vec3(0.007,0.016,0.07), vec3(0.04,0.107,0.41), smoothstep(-0.13,0.49,v));
    cloud = mix(cloud, vec3(0.39,0.28,0.65), smoothstep(0.23,0.73,v));
    cloud = mix(cloud, vec3(0.86,0.86,1.05), smoothstep(0.54,0.99,v));
    cloud *= 0.06 + 0.94*smoothstep(0.041, 0.067, r+0.020*a);
    cloud += (0.04+0.20*sat(a+0.5))*scatter*exp(-155.0*r*r);
    return cloud*(1.04 + 0.39*lace + 0.19*drift);
}

// Intersect nested shells to give the auroral curtains height.
vec3 aurora(vec3 foot, vec3 ray) {
    float rr = dot(foot, foot);
    vec3 emission = vec3(0.0);
    mat2 spin = rot(iTime*0.115);
    float t0 = sqrt(max(1.0 - rr, 0.0));
    float t1 = sqrt(max(1.10*1.10 - rr, 0.0));
    if (foot.y - ray.y*t1 < 0.56) return vec3(0.0);
    float dt = (t1 - t0) / 20.0;
    for (int k=0; k<20; ++k) {
        vec3 x = foot - ray*(t0 + dt*(float(k)+0.5));
        float h = 10.0*(length(x)-1.0);
        vec2 q = spin*x.xz - vec2(0.043, -0.041);
        float d = length(q);
        vec2 v = q / max(d, 0.001);
        float arc = valueNoise(v*5.5 + iTime*0.25) + 0.41*valueNoise(v*17.0 - iTime*0.39);
        float u = d-0.55 - 0.085*h + arc*0.089;
        float lines = valueNoise(v*59.0 + arc*5.0 + 0.47*iTime);
        float curtain = exp(-sq(u*105.0)) + 0.36*exp(-sq((u+0.034)*142.0));
        float streak = exp2(2.3*lines - 4.7*h + 1.36*arc);
        float glow = exp(-abs(u)*20.0);
        vec3 emissionColor = mix(vec3(0.031,1.0,0.38),vec3(0.08,0.50,1.0),h);
        float weight = smoothstep(0.56,0.69,x.y)*smoothstep(0.0,0.15,h);
        emission += weight*emissionColor*(curtain*streak + glow*0.071*(1.0-h));
    }
    return emission*min(0.35,dt*50.0);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float s = 0.5 + 0.5*sin(iCameraTime*0.333 - 1.16);
    float tilt = min(1.56,1.31 - s*0.55+iCamera.y);
    float yaw = -0.34 + 0.83*s+iCamera.x;
    float dist = 5.01 - 1.82*s;
    float f = 1.45*exp(iCamera.z);
    vec3 back = vec3(sin(yaw)*cos(tilt),sin(tilt),cos(yaw)*cos(tilt));
    vec3 right = vec3(cos(yaw),0.0,-sin(yaw));
    vec3 up = cross(back,right);
    vec2 q = rot(0.065 + 0.738*s)*(uv - vec2(-0.1+0.33*s,0.046-0.125*s));
    vec3 ro = dist*back;
    vec3 rd = normalize(q.x*right + q.y*up - f*back);
    float t = -dot(ro,rd);
    vec3 foot = ro + rd*t;
    float b = length(foot);
    float aa = 0.70*t/(f*iResolution.y);
    float hit = t - sqrt(max(0.0,1.0-b*b));

    float plane = -ro.y/min(-0.0001,rd.y);
    vec3 x = ro+rd*plane;
    float r = length(x);
    float w = 0.59*fwidth(r);

    vec3 c = vec3(0.0);
    if (b > 1.0-aa) c = sky(rd);
    if (b < 1.0+aa) {
        vec3 n = normalize(ro+rd*hit);
        float mu = dot(n,sun);
        float facing = sat(-dot(rd,n));
        vec3 planet = weather(n);
        float shadow = 1.0;
        if (n.y < 0.0) shadow = exp(-3.2*profile(length(n - sun*n.y/sun.y),0.008));
        vec3 ambient = vec3(0.012,0.021,0.039) + 0.027*scatter*exp(-6.0*abs(n.y));
        vec3 light = 1.74*sunColor*pow(max(mu+0.075,0.0),0.76)*shadow;
        planet *= (light + ambient)*(0.5 + 0.5*pow(facing,0.30));
        planet += (scatter*0.46*sat(mu+0.18)+scatter*0.029)*pow(1.0-facing,3.2);
        c = mix(planet,c,smoothstep(1.0-aa,1.0+aa,b));
    }
    float rim = sat(dot(foot/max(b,1e-6),sun)+0.24);
    c += 1.04*mix(scatter,sunColor,0.28)*exp(-123.0*abs(b-1.0))*(rim+0.011);
    c += 0.103*scatter*exp(-17.0*abs(b-1.0))*sq(rim);
    if ((plane<hit || b>1.0) && r>1.04 && r<2.91) c = ice(c,x,rd,r,w);
    if (b < 1.10) c += aurora(foot,rd);
    c *= max(0.26,1.12-0.48*dot(uv,uv));
    fragColor = vec4(pow(1.0-exp(-1.64*max(c,0.0)),vec3(0.467)),1.0);
}
