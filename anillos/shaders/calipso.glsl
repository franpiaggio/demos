const vec3 solar = vec3(1.0, 0.912, 0.807), frost = vec3(0.18, 0.53, 1.0);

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

vec3 sky(vec3 dir, vec3 sun) {
    vec2 p = vec2(atan(dir.x, -dir.z), asin(dir.y));
    float n = fbm(p*vec2(13.0, 16.0));
    float y = abs(dir.y + 0.23*dir.x - 0.18 + 0.091*n);
    float a = exp(-7.2*y + 3.15*n + 1.2*fbm(p*44.0));
    vec3 space = vec3(0.00028, 0.00071, 0.0019)
        + a*mix(0.004*vec3(1.0, 0.78, 0.52), 0.014*frost, smoothstep(0.013, 0.23, y));
    space += starLayer(p*202.0, 0.891, 0.069)*(0.16 + 0.31*min(a, 1.0));
    space += starLayer(p*89.0, 0.94, 0.049)*0.72 + starLayer(p*29.0, 0.976, 0.024)*3.1;
    return space + solar*0.17*pow(sat(dot(dir, sun)), 17.0);
}

vec2 whirl(vec2 p, vec2 center, vec2 radius, float turn) {
    vec2 q = (p - center)/radius;
    return center + radius*(rot(turn*exp(-0.78*dot(q, q)))*q);
}

float opticalDepth(float r, float w) {
    float a = 0.13*section(r, 1.33, w + 0.07, 0.17);
    a += 0.30*section(r, 1.49, w, 0.051);
    a += 0.93*section(r, 1.716, w, 0.17);
    a += 0.33*section(r, 1.943, w, 0.028);
    a += 0.072*section(r, 2.021, w + 0.016, 0.071);
    a += 0.5*section(r, 2.202, w, 0.128);
    a += 0.23*section(r, 2.432, w, 0.009);
    a += 0.044*section(r, 2.471, w+0.036, 0.082);
    a += 0.13*section(r, 2.576, w, 0.004);
    a *= 1.0 - 0.96*section(r, 1.61, w, 0.008);
    a *= 1.0 - 0.76*section(r, 1.852, w, 0.014);
    a *= 1.0 - 0.93*section(r, 2.114, w, 0.006);
    a *= 1.0 - 0.9*section(r, 2.28, w, 0.013);
    float dust = 0.67*radial(r, 47.0, w) + 0.69*radial(r, 113.0, w)
        + 0.59*radial(r, 267.0, w) + 0.56*radial(r, 624.0, w) + 0.62*radial(r, 1571.0, w);
    return max(0.0, a*exp2(1.94*dust));
}

vec3 cloudTops(vec3 n, float t) {
    float u = atan(n.x, n.z) - 0.24*sin(t*0.18);
    vec2 p = vec2(u, n.y);
    float shear = 0.017*sin(22.0*p.y) - 0.013*cos(33.0*p.y);
    p.x += shear*sin(0.39*t);
    p = whirl(p, vec2(0.06, 0.294), vec2(0.27, 0.109), 5.04 + 0.84*sin(t*0.35));
    p = whirl(p, vec2(0.564, 0.225), vec2(0.119, 0.068), -4.35);
    p = whirl(p, vec2(-0.314, 0.213), vec2(0.108, 0.057), -4.65);
    p = whirl(p, vec2(-0.26, -0.167), vec2(0.226, 0.087), -4.9);
    p = whirl(p, vec2(0.71, -0.13), vec2(0.171, 0.077), 4.54);
    p = whirl(p, vec2(-0.468, 0.598), vec2(0.211, 0.07), 4.49);
    p.x += shear*2.5;
    vec2 wind = vec2(sin(t*0.32), cos(t*0.32));
    float zone = fbm(p*vec2(7.0, 17.0) + wind*0.16);
    vec2 q = p*vec2(21.0, 48.0) + 1.82*zone;
    float flow = fbm(q + 0.23*wind);
    float cirrus = fbm(q*3.5 + vec2(2.55, 3.75)*flow);
    float y = p.y + 0.028*zone + 0.016*flow + 0.007*cirrus;
    float cloud = 0.47 + 0.145*sin(21.0*y - 0.48) + 0.1*sin(54.0*y + 0.6);
    cloud += 0.36*valueNoise(vec2(3.0, y*28.0)) + 0.27*valueNoise(vec2(3.0, y*69.0))
        + 0.21*valueNoise(vec2(9.0, y*174.0)) + 0.12*valueNoise(vec2(2.0, y*407.0));
    cloud += 0.17*zone + 0.12*flow + 0.11*cirrus;
    float polar = smoothstep(0.38, 0.82, abs(y) - 0.14*flow);
    vec3 deep = mix(vec3(0.008, 0.043, 0.085), vec3(0.014, 0.029, 0.116), polar);
    vec3 pigment = mix(vec3(0.033, 0.39, 0.42), vec3(0.064, 0.159, 0.306), polar);
    vec3 albedo = mix(deep, pigment, smoothstep(0.16, 0.53, cloud));
    albedo = mix(albedo, vec3(0.42, 0.87, 0.81), smoothstep(0.47, 0.81, cloud));
    albedo = mix(albedo, vec3(1.0, 0.894, 0.69), smoothstep(0.605, 0.83, cloud));
    float ochre = 1.0 - smoothstep(0.019, 0.06, abs(y - 0.18));
    ochre += 1.0 - smoothstep(0.01, 0.036, abs(y + 0.34));
    albedo = mix(albedo, vec3(0.80, 0.44, 0.204), ochre*sat(0.65 + cloud + zone));
    return albedo*exp2(0.24*cirrus+0.30*flow+0.21*zone);
}

vec3 satellite(vec3 c, vec3 ro, vec3 rd, vec3 sun, vec3 center, float r, float farT, float pixel) {
    vec3 v = ro - center;
    float d = -dot(rd, v);
    vec3 p = v + rd*d;
    float b = length(p);
    float aa = pixel*d;
    if (d > r && d < farT && b < r+aa) {
        vec3 n = normalize(p - rd*sqrt(max(0.0, r*r-b*b)));
        vec2 uv = vec2(atan(n.x, n.z), asin(clamp(n.y, -1.0, 1.0)));
        float f = fbm(uv*5.0) + 0.46*fbm(uv*24.0);
        vec3 rock = mix(vec3(0.26, 0.202, 0.176), vec3(0.57, 0.46, 0.37), sat(f+0.5));
        vec3 nn = normalize(n+0.09*vec3(valueNoise(uv*95.0), f, fbm(uv*45.0)));
        float mu = sat(dot(nn, sun));
        float bounce = sat(dot(nn, -normalize(center)));
        vec3 lit = rock*exp2(0.72*f)*(solar*pow(mu, 0.71)+frost*(0.014+0.19*bounce));
        c = mix(lit, c, smoothstep(r-aa, r+aa, b));
    }
    return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = iTime;
    float s = 0.5 + 0.5*sin((iCameraTime-3.5)*0.284);
    float yaw = 0.31-0.51*s+iCamera.x;
    float tilt = max(0.052,0.39-0.238*s+iCamera.y);
    vec3 axis = vec3(sin(yaw)*cos(tilt), sin(tilt), cos(yaw)*cos(tilt));
    vec3 right = vec3(cos(yaw), 0, -sin(yaw));
    vec3 up = cross(axis, right);
    vec3 sun = normalize(vec3(1.0, 0.526, 0.31));
    float f = 1.55*exp(iCamera.z);
    vec3 ro = axis*(5.29 - 1.96*s);
    vec2 p = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    vec2 q = rot(0.39 - 0.53*s)*(p - vec2(0.097-0.266*s, 0.018*s));
    vec3 rd = normalize(q.x*right + q.y*up - f*axis);
    float pixel = 1.0/(f*iResolution.y);
    float d = -dot(ro, rd);
    vec3 foot = ro + rd*d;
    float b = length(foot);
    float aa = pixel*d*0.78;
    float farT = 100.0;
    float tRing = -ro.y/min(rd.y, -0.00001);
    vec3 pos = ro + tRing*rd;
    float r = length(pos);
    float w = max(0.00035, fwidth(r)*0.53);
    vec3 c = vec3(0.0);
    if (b > 1.0-aa) c = sky(rd, sun);
    if (b < 1.0+aa) {
        float nearT = d - sqrt(max(0.0, 1.0-b*b));
        if (b <= 1.0) farT = nearT;
        vec3 n = normalize(ro+nearT*rd);
        float mu = dot(n, sun);
        float limb = sat(1.0+dot(n,rd));
        float shadow = 1.0;
        if (n.y < 0.0) {
            float sr = length(n - n.y*sun/sun.y);
            shadow = exp(-opticalDepth(sr, 0.0056)*2.85);
        }
        vec3 day = solar*(1.68*pow(sat(mu+0.035),0.78)+0.044*exp(-7.0*abs(mu)))*shadow;
        vec3 night = vec3(0.009,0.022,0.053) + 0.047*frost*exp(-4.0*abs(n.y));
        vec3 surface = cloudTops(n,t)*(day+night)*(1.0-0.51*limb*limb);
        surface += mix(frost,solar,0.28)*(0.57*sat(mu+0.26)*shadow+0.035)*pow(limb,3.27);
        c = mix(surface,c,smoothstep(1.0-aa,1.0+aa,b));
    }
    float zenith = sat(dot(foot,sun)/max(0.001,b)+0.13);
    float h = abs(b-1.0);
    c += mix(frost,solar,0.36)*(0.044+1.17*zenith)*exp(-131.0*h);
    c += frost*(0.006+0.084*zenith*zenith)*exp(-17.0*h);
    if (r>1.045 && r<2.65 && tRing<farT) {
        float eclipsed = length(pos - sun*min(0.0, dot(pos,sun)));
        float lit = smoothstep(0.986,1.014,eclipsed);
        float tau = opticalDepth(r,w);
        float opacity = 1.0-exp(-tau*1.22/max(0.03,abs(rd.y)));
        vec3 tint = mix(vec3(0.62,0.35,0.203),vec3(0.817,0.868,0.92),
            sat(0.58+1.0*radial(r,15.0,w)+0.59*radial(r,145.0,w)));
        vec3 band = tint*((0.116+0.77*sqrt(tau))*solar*lit + frost*0.051);
        c = mix(c,band*(1.0+0.115*valueNoise(pos.xz*400.0)),opacity);
        if(opacity>0.43) farT=tRing;
    }
    c = satellite(c, ro, rd, sun, vec3(-1.78,0.65+0.058*sin(0.2*t),1.25), 0.163, farT, pixel);
    c = satellite(c, ro, rd, sun, vec3(1.26,1.1,0.62), 0.085, farT, pixel);
    c = satellite(c, ro, rd, sun, vec3(1.63,1.04,0.54), 0.029, farT, pixel);
    c *= max(0.36,1.07-0.35*dot(p,p));
    c = pow(1.0-exp(-max(c,0.0)*1.43), vec3(0.473));
    fragColor = vec4(c,1.0);
}
