float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float sq(float x) {
    return x*x;
}

float beam(float x) {
    return exp2(-x*x);
}

float hashCell(vec2 a) {
    uvec2 k = uvec2(ivec2(a));
    uint n = k.x*2571333667u + k.y*723635617u;
    n = (n ^ (n >> 16))*2246822519u;
    n = (n ^ (n >> 13))*3266489917u;
    return float(n ^ (n >> 16))*2.328306437e-10;
}

float noise2(vec2 v) {
    vec2 p = floor(v), u = fract(v);
    u = u*u*(3.0 - 2.0*u);
    return mix(mix(hashCell(p), hashCell(p + vec2(1, 0)), u.x),
        mix(hashCell(p + vec2(0, 1)), hashCell(p + 1.0), u.x), u.y) - 0.5;
}

float track(float z) {
    return 1.18*sin(0.53*z) + 0.58*sin(0.96*z + 1.33);
}

float caves(vec3 p, out vec2 optical) {
    float z = p.z, y = p.y;
    float x = p.x - track(z) - 0.19*sin(1.87*y + 0.92*z) - 0.27*y*sin(z*0.87 + 1.3);
    float arch = 1.33 + 0.26*sin(z*0.93 + y*2.11) + 0.17*cos(2.31*z - 3.73*y + 0.8*sin(z));
    arch += 0.073*sin(7.63*y + 3.56*z + 2.0*x) + 0.038*sin(13.1*y - 4.2*z - 3.56*x);
    float side = arch - abs(x) - 0.34*smoothstep(1.0, 3.0, y);
    float roof = 2.21 - 0.48*abs(x) + 0.31*sin(0.65*z + x) + 0.14*sin(z*2.13 - y*2.0 + x*4.4) - y;
    float slope = 0.17 + 0.25*sin(z*0.71 - 0.6);
    float crack = slope - abs(x - 0.33*cos(z*0.71) - 0.13*sin(z*2.6));
    optical = vec2(x + 0.24*y - 0.04*z + 0.32, slope);
    roof = max(roof, crack);
    float k = max(0.6 - abs(side - roof), 0.0);
    return min(side, roof) - k*k*0.416;
}

float cave(vec3 p) {
    vec2 tmp;
    return caves(p, tmp);
}

vec3 normalAt(vec3 p, float e) {
    vec2 k = vec2(e, -e);
    return normalize(k.xyy*cave(p + k.xyy) + k.yyx*cave(p + k.yyx) + k.yxy*cave(p + k.yxy)
        + k.xxx*cave(p + k.xxx));
}

vec3 ice(vec3 p, vec3 n, vec3 rd, float d, float t) {
    vec2 q = vec2(p.z, p.y) + p.x*vec2(0.18, 0.31)
        + vec2(0.086*sin(4.27*p.x + 3.0*p.y), 0.063*sin(8.32*p.x - 1.7*p.z));
    float a = noise2(q*2.3), b = noise2(q*5.9 + a), c = noise2(q*14.9 + b);
    float v = noise2(q*35.7 + c), m = noise2(q*75.3 + v);
    float j = noise2(q*167.0 + m);
    float fb = a + 0.51*b + 0.24*c + 0.12*v + 0.064*m + 0.034*j;
    float f = p.y + 0.25*sin(0.88*p.z + p.x*0.51) + 0.12*cos(p.z*1.91 - p.x) + 0.132*fb;
    float band = noise2(vec2(p.z*1.61, f*12.0)) + 0.31*noise2(vec2(p.z*2.6, f*45.0))
        + 0.11*noise2(vec2(p.z*10.1, f*114.0));
    float vein = beam(18.0*(fb + 0.13)) + 0.54*beam(44.0*(b + 0.32*c + 0.12*v));
    float frost = smoothstep(0.19, 0.64, band + 0.34*fb + 0.21*m);
    float crevasse = beam((f - 0.48 + 0.078*sin(q.x*3.4))*15.0) + beam((f + 0.19)*25.0)*0.64;
    float fracture = beam(46.0*(noise2(vec2(q.x*4.32 + q.y*0.4, q.y*1.22) + fb*0.21) + 0.079*c));
    float face = sat(0.56*cave(p + n*0.45) + 0.39)*sat(0.61*cave(p + n*0.91) + 0.35);
    float depth = sat(p.y*0.39 + 0.45);
    float blue = 0.45 + 0.34*cos(p.z*1.35 - p.x*1.1) + 0.24*fb;
    n = normalize(n + (0.104 + 0.074*a)*vec3(c + v*0.36, b + m*0.19, v + c*0.74));
    vec3 R = reflect(rd, n);
    float rim = pow(1.0 - sat(-dot(n, rd)), 3.0);
    float key = sat(dot(n, normalize(vec3(0.18, 0.89, 0.27))));
    float light = exp(-0.85*abs(p.y - 2.0) + 0.85*cos(1.2*p.z) + 1.94*fb);
    float slope = 0.48 + 0.48*sin(0.74*p.z - 0.8);
    float thin = sq(sat(0.65 + band*0.55 + fb*0.39));
    float calve = 0.22 + 0.85*thin + 0.16*vein + 0.42*crevasse + frost;
    vec3 base = vec3(0.00061, 0.006, 0.032)*(0.43 + blue + 0.62*band);
    base += vec3(0.00042, 0.091, 0.35)*light*calve;
    base += vec3(0.004, 0.067, 0.14)*blue*calve*(0.1 + key);
    base += vec3(0.13, 0.57, 0.64)*light*light*calve*slope;
    base *= 0.25 + 1.14*face;
    base += vec3(0.35, 0.91, 1.0)*(fracture*0.15 + 0.013*beam(11.0*band))*(0.42 + 0.68*vein + 0.23*v);
    base *= 0.86 + 0.24*m + 0.19*j;
    float striation = beam(10.0*(fract(f*7.3 + p.z*0.19 + 0.061*c + 0.034*m) - 0.5))*smoothstep(-0.21,
        0.31, b);
    base += vec3(0.18, 0.75, 0.87)*striation*(0.15 + 0.15*v)*sat(0.49 + 0.66*light);
    vec3 pale = vec3(0.33, 0.81, 1.0);
    float slit = beam((R.x + 0.4*cos(p.z*0.69 + R.z*2.3))*5.0)*sat(R.y + 0.22);
    float spec = 1.45*slit + 0.29*beam((R.y - 0.56)*15.0) + 0.35*beam((R.y + 0.62)*9.0)*0.53;
    spec *= 1.03 + 0.61*v + 0.72*band + 0.34*m;
    float flow = noise2(vec2(p.z*7.3, p.y*12.0) + 0.19*t + fb*0.93) + 0.43*noise2(q*22.0 - t*0.21);
    float caustic = beam((flow + 0.084)*14.0)*exp(-1.43*p.y);
    base += pale*(0.18 + face*0.82)*(spec*(0.072 + rim*0.93) + 0.097*rim + 0.038*frost);
    float highlight = pow(sat(dot(R, normalize(vec3(0.13, 0.71, -0.33)))), 47.0)
        + 0.68*pow(sat(dot(R, normalize(vec3(-0.57, 0.65, 0.37)))), 37.0);
    base += vec3(0.38, 0.78, 1.0)*highlight*(0.93 + 0.84*band + 0.31*v);
    base += vec3(0.012, 0.39, 0.56)*(0.147*caustic + 0.045)*sat(blue + key)*exp(-1.31*p.y);
    base += vec3(0.41, 0.91, 1.0)*(0.11*vein + 0.17*pow(sat(0.54 + j + 0.21*v + 0.26*b), 18.0))*(0.05
        + frost + 0.42*rim);
    return base;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float t = iTime + 0.25;
    float z = 2.48*t + 0.35*sin(t*0.83) + 0.35;
    vec3 ro = vec3(track(z), 0.61 + 0.21*sin(t*1.61), z);
    float ahead = z + 1.86;
    vec3 front = normalize(vec3(track(ahead), 1.04 + 0.26*cos(t*1.34), ahead) - ro);
    vec3 right = normalize(cross(vec3(0, 1, 0), front));
    vec3 up = cross(front, right);
    float roll = 0.287*sin(z*0.67 - 0.72);
    vec2 s = mat2(cos(roll), sin(roll), -sin(roll), cos(roll))*uv;
    vec3 rd = normalize(right*s.x + up*s.y + front*0.66);
    float river = rd.y < -0.001 ? -ro.y/rd.y : 100.0;
    bool water = false;
    float d = 0.025, mist = 0.0, fres = 1.0, waterline = 0.0;
    vec3 c = vec3(0.041, 0.213, 0.37);
    for (int i = 0; i < 89; i++) {
        vec3 p = ro + rd*d;
        vec2 opt;
        float f = caves(p, opt);
        if (d > river && !water) {
            p = ro + rd*river;
            vec2 q = p.xz + vec2(0.14, 0.92)*t;
            float b = noise2(q*vec2(3.0, 10.0));
            float a = noise2(q*vec2(7.0, 24.0) + b + t*0.23);
            float v = noise2(q*vec2(32.0, 74.0) + a);
            float u = 0.66*b + 0.36*a + 0.21*v;
            vec3 n = normalize(vec3(0.077*(a + v), 1.0, 0.139*u));
            fres = 0.11 + 0.89*pow(1.0 - sat(-dot(n, rd)), 3.0);
            rd = reflect(rd, n);
            rd.y = abs(rd.y);
            ro = p - rd*river;
            d = river + 0.001;
            water = true;
            waterline = cave(p);
            continue;
        }
        if (f < 0.00068*d + 0.0015 || i == 88) {
            c = ice(p, normalAt(p, 0.0012*d + 0.001), rd, d, t);
            break;
        }
        if (p.y > 3.53) {
            c = vec3(2.29, 3.4, 3.81);
            break;
        }
        if (d > 20.0) break;
        float stepD = f*0.495;
        float l = opt.x;
        mist += stepD*(beam(l*4.3) + 0.62*beam((l - 0.16)*23.0)
            + 0.15*beam((l + 0.41)*12.0))*sq(sat(0.63 + opt.y*1.15))*exp(-0.173*d);
        d += stepD;
    }
    c = mix(c, vec3(0.072, 0.46, 0.69), 1.0 - exp(-0.0021*d*d));
    c += vec3(0.045, 0.108, 0.126)*mist;
    if (water) c = c*(0.27 + 0.71*fres) + vec3(0.002, 0.035, 0.053)*waterline;
    for (int i = 0; i < 4; i++) {
        float k = float(i), f = fract(k*0.25 + t*0.42);
        vec2 p = s*(24.0 - f*16.0) + vec2(k*32.17, 0.27*t);
        vec2 id = floor(p), v = fract(p) - 0.17 - 0.66*vec2(hashCell(id), hashCell(id + 7.0));
        float size = 0.015 + 0.021*f*f;
        c += vec3(0.66, 0.89, 1.0)*pow(hashCell(id - 29.0), 7.0)*sin(f*3.14)*(1.39*beam(length(v)/size)
            + 0.037*beam(length(v)/0.13));
    }
    c *= max(0.28, 1.07 - dot(uv, uv)*0.5);
    c = clamp(c*(2.51*c + 0.03)/(c*(2.43*c + 0.59) + 0.14), 0.0, 1.0);
    fragColor = vec4(pow(c, vec3(0.534, 0.552, 0.524)), 1.0);
}
