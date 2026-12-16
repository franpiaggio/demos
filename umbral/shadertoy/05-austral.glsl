float cameraTime() {
    float u = 6.5 - abs(mod(iTime + 0.25, 13.0) - 6.5);
    float easeIn = max(0.0, 0.25 - u);
    float easeOut = max(0.0, u - 6.25);
    return u + easeIn*easeIn - easeOut*easeOut;
}

float rnd(ivec2 p) {
    uint a = uint(p.x)*2550959463u + uint(p.y)*1373974723u;
    a = (a ^ (a >> 15u))*2246822519u;
    a = (a ^ (a >> 13u))*3266489917u;
    return float(a ^ (a >> 16u))/4294967296.0;
}

float noise2(vec2 p) {
    ivec2 cell = ivec2(floor(p));
    vec2 f = fract(p);
    f = f*f*(3.0 - 2.0*f);
    return mix(mix(rnd(cell), rnd(cell + ivec2(1, 0)), f.x),
        mix(rnd(cell + ivec2(0, 1)), rnd(cell + 1), f.x), f.y);
}

float fbm(vec2 p) {
    float f = 0.0;
    mat2 m = mat2(1.62, -1.33, 1.33, 1.62);
    float w = 0.525;
    for (int i = 0; i < 5; ++i) {
        f += w*noise2(p);
        p = m*p + 33.33;
        w *= 0.48;
    }
    return f;
}

float sq(float x) {
    return x*x;
}

float noise1d(float x) {
    int a = int(floor(x));
    float b = fract(x);
    return mix(rnd(ivec2(a, 3)), rnd(ivec2(a + 1, 3)), b*b*(3.0 - 2.0*b));
}

vec3 stars(vec2 p, float scale, float gain, float count, float radius) {
    vec2 g = p*scale;
    ivec2 i = ivec2(floor(g));
    float r = rnd(i + 23);
    if (r > count) return vec3(0.0);
    vec2 d = fract(g) - (0.16 + 0.68*vec2(rnd(i), rnd(i + 12)));
    float m = 1.0 - r/count;
    float f = length(d)/(scale*radius*(0.52 + 0.54*m));
    vec3 col = mix(vec3(0.38, 0.61, 1.0), vec3(1.0, 0.75, 0.52), rnd(i + 42));
    float light = exp2(-f*f) + 0.062*exp2(-f*0.52);
    return col*gain*(0.19 + m*m)*light;
}

vec3 cosmos(vec2 p, float t, bool reflected) {
    float v = 0.73*p.y + 0.68*p.x - 0.25;
    vec2 q = vec2(v*11.0,(p.y - 0.95*p.x)*4.0);
    float dust = fbm(q + vec2(9.0, 1.0));
    float lane = fbm(q*2.75 + 2.25*dust);
    float glow = exp(-6.5*abs(v + 0.147*(dust - 0.5)));
    float cloud = fbm(q*8.6 + 1.0*lane);
    float bank = glow*(0.14 + 0.77*dust + 0.79*lane + 0.72*cloud);
    float rift = exp(-31.0*abs(v + 0.21*(dust - 0.51) + 0.08*(lane - 0.48)));
    bank *= smoothstep(0.27, 0.64, lane*0.69 + dust*0.19 + 0.24*cloud)*(0.96 - 0.86*rift);
    vec3 c = vec3(0.025, 0.034, 0.085) + vec3(0.056, 0.086, 0.156)*exp(-4.0*p.y);
    c += vec3(0.103, 0.145, 0.248)*bank + vec3(0.138, 0.076, 0.051)*glow*pow(cloud, 0.89);
    c += vec3(0.24, 0.145, 0.086)*bank*bank*cloud;
    if (!reflected) {
        c += stars(p, 39.0, 2.0, 0.065, 0.0013);
        c += stars(p, 113.0, 0.63, 0.12 + 0.24*glow, 0.00072);
        c += stars(p, 264.0, 0.44, 0.051 + 0.45*glow, 0.00052);
        c += stars(p, 470.0, 0.22, 0.91*glow, 0.00043)*bank;
    }
    return c;
}

vec3 eclipse(vec2 p, vec3 c, float t, float aa, bool reflected) {
    vec2 v = p - vec2(0.123, 0.325);
    float R = 0.174;
    float r = length(v);
    vec2 d = v/max(r, 0.00001);
    vec2 axis = vec2(cos(0.39 + t*0.12), sin(0.39 + t*0.12));
    float light = dot(axis, d)*0.5 + 0.5;
    float limb = r - R;
    float phase = pow(light, 11.0);
    float seedRay = noise1d(d.y*450.0 + d.x*110.0 - t*1.5);
    vec3 rim = mix(vec3(0.225, 0.427, 0.88), vec3(1.0, 0.744, 0.434), light);
    c += rim*(0.09 + 0.56*phase)*exp(-abs(limb)*17.0);
    c += rim*(0.31 + 0.27*seedRay)*(0.28 + phase)*exp(-abs(limb)*65.0);
    if (limb < aa) {
        float z = sqrt(max(0.0, R*R - r*r));
        vec2 cord = v*26.0 + z*vec2(13.0, -18.0);
        float stone = fbm(cord) + 0.51*fbm(cord*6.8);
        float q = length(v + axis*0.009) - R;
        vec3 moon = vec3(0.024, 0.033, 0.078)
            + vec3(0.064, 0.095, 0.133)*stone*stone*(0.087 + 0.78*light);
        moon += vec3(0.174, 0.246, 0.422)*exp(-abs(limb)*45.0)*(0.19 + 0.81*light);
        moon += rim*1.43*pow(max(0.0, 2.0*light - 1.0), 2.0)*smoothstep(-aa - 0.001, aa
            + 0.001, q)*(0.48 + 0.71*stone);
        c = mix(moon, c, smoothstep(-aa, aa, limb));
    }
    c += rim*(0.296 + phase)*exp(-abs(limb)*469.0);
    float flare = length(v - axis*R);
    c += vec3(0.19, 0.122, 0.058)*exp(-abs(v.y - axis.y*R)*309.0 - flare*8.5);
    c += vec3(1.0, 0.826, 0.602)*(0.14/(0.11 + 38.0*flare) + 1.4*exp(-flare*85.0));
    return c;
}

// A ray can cross the same fold more than once.
vec3 aurora(vec2 p, float t, float phase) {
    float y = p.y;
    if (y < 0.071) return vec3(0.0);
    float u = (p.x - 0.07)/(1.135 - y*0.73) + 0.07;
    float tick = t*0.86;
    float fold = 0.31*sin(u*2.77 + tick) + 0.36*sin(u*5.11 - tick*0.74);
    float hm = 0.143 + 0.326*abs(u - 0.13) + 0.05*fold;
    float h = 0.081 + max(0.0, hm - 0.081 - 0.188);
    float end = min(h + 0.386, y + 0.029);
    if (h > end) return vec3(0.0);
    float stepZ = (end - h)/26.0;
    h += (0.496 + 0.021*phase)*stepZ;
    float broad = 0.79 + 0.18*sin(8.0*u - tick*1.2) + 0.16*sin(14.0*u + tick*1.71);
    float stri = 0.35 + 0.41*noise1d(u*55.0 + tick*1.47 + fold)
        + 0.5*noise1d(u*188.0 + tick*3.7 + fold*5.0);
    float brightness = broad*stri;
    vec3 result = vec3(0.0);
    for (int k = 0; k < 26; ++k) {
        float a = u*5.96 + tick*0.91 + fold*1.53 + h*12.16;
        float b = u*16.0 - tick*1.46 + h*24.2 + fold;
        float f = h - hm - 0.096*sin(a) - 0.035*cos(b) - 0.013*sin(a*4.0 + b*0.7 - tick);
        float density = exp2(-f*f*1810.0);
        float alt = (y - h)/(0.103 + 0.26*h);
        float e = smoothstep(-0.18, 0.09, alt)*exp(-max(alt, 0.0)*1.46);
        vec3 base = mix(vec3(0.075, 1.0, 0.673), vec3(0.027, 0.424, 1.0), 0.3 + 0.29*sin(8.0*u + tick));
        vec3 hue = mix(base, vec3(0.835, 0.043, 1.14), smoothstep(0.06, 1.03, alt));
        result += hue*density*e;
        h += stepZ;
    }
    return result*brightness*stepZ*38.0*(0.076 + 0.924*smoothstep(0.04, 0.42, abs(p.x - 0.13)));
}

vec3 horn(vec2 p, float center, float top, float lean, float width, float z) {
    float elev = top - p.y;
    float u = clamp(elev/top, 0.0, 1.0);
    float radius = width*(0.035 + 0.31*smoothstep(0.0, 0.16, u) + 0.57*u + 1.49*sq(u));
    float x = (p.x - center - lean*elev);
    float dx = abs(x) - radius;
    float crossSection = sqrt(max(0.0, radius*radius - x*x));
    return vec3(max(dx, -elev), z + crossSection, x/radius);
}

vec3 front(vec3 a, vec3 b) {
    if (a.x < 0.0 && b.x < 0.0) return a.y > b.y ? a : b;
    return a.x < b.x ? a : b;
}

vec3 cliffs(vec3 incoming, vec2 p, float aa, float t) {
    if (abs(p.x - 0.103) < 0.126 || p.y > 0.57) return incoming;
    float dir = sign(0.103 - p.x);
    vec2 u = vec2(p.x + 0.12*dir*p.y, p.y);
    float fault = fbm(u*vec2(29.0, 11.0));
    vec2 s = p;
    s.x += 0.039*(fault - 0.47) + 0.014*(fbm(p*vec2(92.0, 42.0)) - 0.52);
    s.y += 0.044*(fbm(p*49.0) - 0.5) + 0.033*(fault - 0.45);
    vec3 hit = horn(s, -0.534, 0.32, 0.04, 0.122, 0.09);
    hit = front(hit, horn(s, -0.488, 0.44, -0.08, 0.069, 0.18));
    hit = front(hit, horn(s, -0.39, 0.529, -0.15, 0.076, 0.17));
    hit = front(hit, horn(s, -0.312, 0.409, 0.085, 0.081, 0.239));
    hit = front(hit, horn(s, -0.224, 0.297, -0.13, 0.069, 0.21));
    hit = front(hit, horn(s, -0.16, 0.126, -0.18, 0.057, 0.29));
    hit = front(hit, horn(s, -0.81, 0.448, -0.05, 0.185, 0.268));
    hit = front(hit, horn(s, 0.424, 0.158, -0.079, 0.065, 0.26));
    hit = front(hit, horn(s, 0.523, 0.255, 0.18, 0.064, 0.176));
    hit = front(hit, horn(s, 0.63, 0.358, 0.21, 0.11, 0.209));
    hit = front(hit, horn(s, 0.827, 0.462, 0.17, 0.183, 0.188));
    if (hit.x > aa) return incoming;
    float veins = fbm(vec2(u.x*112.0 + 1.5*fault, u.y*28.0));
    float chips = fbm(vec2(p.x*296.0 + p.y*25.0, p.y*89.0) + veins);
    float gouge = fbm(p*145.0 + fault);
    float light = dir*hit.z + (veins - 0.5)*1.61 + 0.66*(chips - 0.55) + 0.35*(fault - 0.55);
    float facet = smoothstep(0.486, 0.677, light);
    float frost = smoothstep(0.35, 0.455, p.y + 0.45*(gouge - 0.52) + 0.35*(chips - 0.61) + 0.14*facet);
    float crest = exp(-125.0*abs(hit.x));
    float caustic = 0.5 + 0.5*cos(7.0*p.x + 0.75*t);
    vec3 rim = mix(vec3(0.21, 0.184, 0.43), vec3(0.031, 0.49, 0.54), caustic);
    vec3 rock = vec3(0.014, 0.02, 0.054) + rim*(0.088*veins + 0.086*chips + 0.038*fault);
    rock += rim*(0.124 + 0.44*frost)*facet*(0.52 + gouge);
    rock += vec3(0.288, 0.364, 0.45)*frost*(0.296 + 0.591*facet);
    rock += vec3(0.241, 0.338, 0.431)*crest*(0.124 + 0.66*facet);
    rock += vec3(0.086, 0.19, 0.28)*exp(-p.y*15.0)*max(0.0, 1.35 - 2.15*hit.y);
    return mix(rock, incoming, smoothstep(-aa, aa, hit.x));
}

float coast(float x) {
    return 0.58*noise1d(x) + 0.28*noise1d(x*2.77) + 0.14*noise1d(x*8.29);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 s = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float t = iTime + 0.25, dt = cameraTime() - 3.25;
    float aa = 0.82/iResolution.y;
    float grain = rnd(ivec2(fragCoord));
    vec2 p = s*(1.0 - 0.0102*dt) + vec2(0.006*dt, 0.170 + 0.001*dt);
    bool water = p.y < 0.0;
    vec2 q = vec2(p.x, abs(p.y));
    float depth = abs(p.y);
    float flicker = 0.0, slope = 0.0;
    if (water) {
        vec2 u = vec2(p.x/(0.16 + depth)*7.0, log(0.058 + depth)*77.0);
        float a = noise2(u*0.31 + vec2(-0.65*t, 1.2*t));
        float b = noise2(u*1.17 + vec2(0.91*t, 1.83*t) + a*1.64);
        float d = noise2(u*2.07 + vec2(-0.51*t, 2.35*t) + b*1.43);
        slope = 0.51*a + 0.31*b + 0.18*d - 0.5;
        flicker = 0.63*b + 0.37*d;
        q.y += slope*(0.019 + 0.58*depth);
        q.x += (flicker - 0.5)*(0.011 + depth*0.315);
    }
    vec2 sky = q + vec2(0.001*dt, 0.0);
    vec3 c = cosmos(sky, t, water);
    c = eclipse(sky, c, t, aa, water);
    c += aurora(sky, t, grain);
    c += vec3(0.045, 0.37, 0.496)*exp(-q.y*10.0);
    float x = q.x + 0.003*dt;
    float h = 0.033 + 0.188*abs(x - 0.062) + 0.084*(coast(x*11.0) - 0.26) + 0.029*coast(x*44.0 + 0.17);
    c = mix(vec3(0.162, 0.362, 0.502), c, smoothstep(0.02, 0.158, q.y));
    c = mix(vec3(0.051, 0.102, 0.181) + vec3(0.055, 0.141, 0.145)*exp(-q.y*14.0), c,
        smoothstep(-aa, aa, q.y - h));
    c += vec3(0.112, 0.226, 0.267)*exp(-q.y*28.0);
    h = 0.018 + 0.109*abs(x - 0.172) + 0.045*(coast(x*9.9 + 22.0) - 0.45);
    c = mix(vec3(0.027, 0.069, 0.117) + vec3(0.016, 0.071, 0.098)*exp(-q.y*19.0), c,
        smoothstep(-aa, aa, q.y - h));
    c = cliffs(c, q + vec2(0.008*dt, 0.0), aa, t);
    float fog = fbm(vec2(q.x*6.7 - 0.214*t, q.y*45.0) + 13.0);
    float pool = fbm(vec2(q.x*3.0 + 0.11*t, q.y*33.0));
    c += vec3(0.061, 0.288, 0.333)*smoothstep(0.18, 0.74, fog)*exp(-abs(q.y - 0.087*pool)*22.0);
    x = q.x + 0.023*dt;
    h = max(-0.51*(x + 0.411), 0.522*(x - 0.531)) + 0.074*(coast(x*14.0 + 12.0) - 0.48);
    vec3 near = vec3(0.007, 0.012, 0.031) + vec3(0.018, 0.102, 0.168)*pool*fog;
    c = mix(near, c, smoothstep(-aa, aa, q.y - h));
    c += vec3(0.037, 0.16, 0.18)*exp(-abs(q.y)*87.0)*smoothstep(-0.2, 0.04, x)*(1.0
        - smoothstep(0.22, 0.48, x));
    if (water) {
        float beam = exp(-abs(sky.x - 0.127)/(0.038 + 0.31*depth));
        c *= vec3(0.56, 0.713, 0.83)*(0.94 - 0.51*depth);
        c += vec3(0.091, 0.213, 0.26)*(slope + 0.22);
        c += vec3(0.13, 0.24, 0.37)*(0.28 + 2.72*smoothstep(0.57, 0.85, flicker))*beam;
        vec3 night = mix(vec3(0.418, 0.038, 0.84), vec3(0.016, 0.885, 0.698), 0.5
            + 0.5*cos(10.0*q.x + 1.2*t + q.y*6.7));
        c += night*(0.061 + 1.84*smoothstep(0.626, 0.92, flicker))*pow(depth*2.36, 1.64);
    }
    if (p.y < 0.24) {
        float fwd = 1.0 - dt*0.058;
        vec2 b = vec2((p.x + dt*0.033)*fwd, p.y*fwd + 0.083);
        float local = b.y;
        b.y = abs(local);
        if (local < 0.0) {
            b.x += 0.126*(flicker - 0.5);
            b.y += 0.094*slope;
        }
        float ridge = fbm(b*vec2(44.0, 19.0));
        float crumble = fbm(b*vec2(126.0, 87.0));
        b.x += 0.037*(ridge - 0.5);
        b.y += 0.023*(crumble - 0.6);
        vec3 rock = horn(b, -0.677, 0.184, -0.29, 0.056, 0.09);
        rock = front(rock, horn(b, -0.562, 0.082, -0.64, 0.037, 0.06));
        rock = front(rock, horn(b, -0.406, 0.024, -0.51, 0.028, 0.04));
        rock = front(rock, horn(b, 0.711, 0.102, 0.83, 0.087, 0.07));
        rock = front(rock, horn(b, 0.613, 0.048, 0.13, 0.042, 0.05));
        float glint = smoothstep(0.56, 1.24, rock.z*sign(0.15 - b.x) + ridge - 0.44
            + 0.94*(crumble - 0.45));
        vec3 basalt = vec3(0.004, 0.006, 0.021) + vec3(0.016, 0.044, 0.068)*ridge*crumble;
        basalt += vec3(0.068, 0.207, 0.26)*glint*crumble;
        basalt += vec3(0.021, 0.29, 0.43)*exp(-abs(local)*266.0)*flicker;
        c = mix(basalt, c, smoothstep(-aa, aa, rock.x));
    }
    c = 1.21*c/(0.87 + 0.31*c);
    c *= 1.0 - 0.26*dot(s, s);
    fragColor = vec4(clamp(c + 0.009*(grain - 0.5), 0.0, 1.0), 1.0);
}
