float cameraTime() {
    float u = 6.5 - abs(mod(iTime + 0.25, 13.0) - 6.5);
    float easeIn = max(0.0, 0.25 - u);
    float easeOut = max(0.0, u - 6.25);
    return u + easeIn*easeIn - easeOut*easeOut;
}

const vec3 ice = vec3(0.04, 0.71, 1.0);
const vec3 ember = vec3(1.0, 0.305, 0.05);
const vec3 ruby = vec3(1.0, 0.022, 0.006);

vec3 rng(vec2 cell) {
    uvec2 n = uvec2(ivec2(cell));
    uint h = n.x*1597334677u + n.y*3812015801u;
    h = (h ^ (h >> 16u))*0x7feb352du;
    h = (h ^ (h >> 15u))*0x846ca68bu;
    h ^= h >> 16u;
    return vec3(uvec3(h, h >> 10u, h >> 20u) & 1023u)/1024.0;
}

float noise2(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f*f*(3.0 - 2.0*f);
    return mix(mix(rng(i).x, rng(i + vec2(1, 0)).x, f.x),
        mix(rng(i + vec2(0, 1)).x, rng(i + 1.0).x, f.x), f.y);
}

float sq(float x) {
    return x*x;
}

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float light(float x, float w) {
    return 1.0/(1.0 + sq(x/w));
}

float band(float x, float w, float aa) {
    return 1.0 - smoothstep(w - aa, w + aa, abs(x));
}

mat2 rot(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

vec3 ro, rd, invDir;
float hit, kind;
vec3 extent, origin, face, key;
vec3 gleam;

void box(vec3 b, vec3 s, vec3 tag, float k) {
    vec3 q = (b - ro)*invDir;
    vec3 h = s*abs(invDir);
    vec3 t = q - h, v = q + h;
    float a = max(max(t.x, t.y), t.z), z = min(min(v.x, v.y), v.z);
    if (a < z && a > 0.0 && a < hit) {
        hit = a;
        extent = s;
        origin = b;
        key = tag;
        kind = k;
        face = -sign(invDir)*step(vec3(a), t);
    }
}

void track(vec3 at, vec3 tint, float radius, float power) {
    vec3 rel = at - ro;
    float t = dot(rd, rel);
    vec3 miss = rel - t*rd;
    if (t > 0.0 && t < hit + 0.07) {
        float d = dot(miss, miss)/(radius*radius + 0.0000025*t*t);
        gleam += tint*power*exp(-0.17*t)*(2.5/(1.0 + d) + 0.055/(1.0 + 0.011*d)
            + 0.29/(1.0 + sq(miss.y/radius) + d*0.022));
    }
}

// Walk the grid in ray order.
void towers() {
    vec2 cell = floor(ro.xz);
    vec2 march = sign(rd.xz);
    vec2 next = (cell + 0.5 + 0.5*march - ro.xz)*invDir.xz;
    vec2 delta = abs(invDir.xz);
    for (int j = 0; j < 23; j++) {
        vec3 s = rng(cell + vec2(812, 91));
        vec3 m = rng(cell + vec2(419, 27));
        vec2 c = cell + 0.5;
        vec2 h = 0.245 + 0.177*m.xy;
        bool avenue = abs(c.x) < 0.8;
        if (avenue) h.x = 0.205 + 0.083*s.y;
        vec2 center = c + (s.yz - 0.5)*(0.86 - 2.0*h);
        if (avenue) center.x = c.x + sign(c.x)*(0.055 + 0.032*m.x);
        float top = 0.45 + 4.45*s.x*s.x + 1.73*m.z;
        if (avenue) top = 0.88 + 3.8*s.x + 1.01*m.z;
        float base = top*(0.54 + 0.4*m.x);
        vec3 ext = vec3(h.x, base*0.5, h.y);
        box(vec3(center.x, ext.y, center.y), ext, s, 0.0);
        vec2 shoulders = h*(0.59 + 0.31*s.zy);
        vec3 cap = vec3(center.x, top*0.5, center.y);
        box(cap, vec3(shoulders.x, cap.y, shoulders.y), s, 1.0);
        if (avenue || m.y > 0.62) {
            float side = -sign(c.x);
            float shaft = min(0.47 - abs(center.x - c.x), h.x + 0.054);
            vec3 lift = vec3(center.x + side*(shaft - 0.038), 0.44*top, center.y + 0.31*h.y);
            if (s.y > 0.24) box(lift, vec3(0.038, 0.44*top, 0.033 + 0.062*s.z), m, 8.0);
            float level = base*(0.56 + 0.36*s.x);
            float wing = min(0.465 - abs(center.x - c.x), h.x + 0.09);
            if (m.z > 0.38)
                box(vec3(center.x + side*(wing - 0.056), level, center.y - 0.36*h.y),
                    vec3(0.056, 0.071 + 0.103*m.z, 0.34*h.y), m, 9.0);
            float edge = min(0.48 - abs(center.y - c.y), h.y + 0.047);
            box(vec3(center.x - h.x*0.34, 0.41*top, center.y - edge + 0.043),
                vec3(0.052, 0.41*top, 0.043), m, 8.0);
        }
        if (m.y > 0.22) {
            vec3 tip = vec3(center.x + 0.075*(m.x - 0.45), top, center.y);
            box(tip, vec3(0.095, 0.132, 0.082), s, 2.0);
            box(tip, vec3(0.007, 0.42, 0.007), s, 3.0);
            track(tip + vec3(0, 0.42, 0), ruby, 0.008, 0.75 + 0.64*sin(4.8*(iTime + 0.25) + s.y*12.0));
        }
        if (hit < min(next.x, next.y)) break;
        vec2 advance = step(next, next.yx);
        cell += advance*march;
        next += advance*delta;
    }
}

void spine() {
    vec3 seed = vec3(0.77, 0.72, 0.18);
    box(vec3(0, 2.5, 13.6), vec3(0.73, 2.5, 0.68), seed, 4.0);
    box(vec3(0, 5.3, 13.6), vec3(0.391, 1.12, 0.424), seed, 4.0);
    box(vec3(0, 6.63, 13.6), vec3(0.136, 0.67, 0.171), seed, 4.0);
    box(vec3(0, 7.09, 13.6), vec3(0.024, 0.99, 0.028), seed, 3.0);
    for (int i = 0; i < 3; i++) {
        float j = float(i);
        box(vec3(0, 5.78 + 0.21*j, 13.6), vec3(0.62 - 0.054*j, 0.049, 0.6 - 0.04*j), seed, 5.0);
    }
}

void link(float z, float y, float mode) {
    vec3 tag = vec3(0.3, mode, 0.88);
    box(vec3(0, y, z), vec3(1.33, 0.063, 0.115), tag, 6.0);
    box(vec3(0, y - 0.072, z), vec3(1.075, 0.038, 0.083), tag, 7.0);
    box(vec3(0.24, y - 0.106, z), vec3(0.024, 0.1, 0.026), tag, 7.0);
    box(vec3(-0.24, y - 0.106, z), vec3(0.024, 0.1, 0.026), tag, 7.0);
}

vec3 lights(vec2 uv, float aa, float density, vec3 tint) {
    vec2 g = uv*vec2(44.0, 32.0)*density;
    vec2 a = floor(g);
    vec3 rand = rng(a + floor(key.xy*255.0));
    vec3 sector = rng(floor(g*vec2(0.16, 0.33)) + floor(key.yz*115.0));
    vec2 q = abs(fract(g) - 0.5);
    float bw = aa*30.0*density;
    float row = band(q.y, 0.23, min(0.34, bw));
    float pane = row*band(q.x, 0.31, min(0.3, bw));
    float lightOn = smoothstep(0.37 + 0.49*sector.x, 0.94, rand.x);
    float occupancy = mix(pane*lightOn, 0.055 + 0.132*(1.0 - sector.x), smoothstep(0.27, 1.18, bw));
    vec3 lamp = mix(tint, vec3(1.0, 0.66, 0.34), smoothstep(0.48, 0.69, sector.y));
    return lamp*occupancy*(0.08 + 0.71*sector.z*sector.z);
}

vec3 surface(vec3 p) {
    vec3 loc = p - origin;
    vec2 uv = vec2(dot(loc.xz, abs(face.zx)), extent.y - loc.y);
    float w = dot(extent.xz, abs(face.zx));
    float f = w - abs(uv.x);
    float aa = hit/(iResolution.y*1.42*max(0.23, -dot(rd, face)));
    vec3 tint = key.y < 0.4 ? ember : (key.y < 0.81 ? ice : vec3(0.15, 1.0, 0.64));
    vec3 mat = vec3(0.023, 0.045, 0.065);
    float orient = 0.35 + 0.5*abs(face.x) + 0.15*max(face.x, 0.0);
    vec3 c = mat*orient;
    if (abs(face.y) > 0.5) {
        vec2 u = p.xz;
        vec2 t = abs(fract(u*vec2(14.0, 10.0)) - 0.5);
        vec3 seed = rng(floor(u*vec2(14.0, 10.0)));
        float grate = band(t.x, 0.35, min(0.21, aa*13.0))*band(t.y, 0.36, min(0.21, aa*10.0));
        float slats = 0.66 + 0.34*cos(980.0*u.x)*exp(-aa*140.0);
        c *= 0.64 + 0.92*grate*slats + seed.y;
        c += vec3(0.24, 0.103, 0.059)*max(face.y, 0.0)*(0.35 + 0.65*key.x);
        c *= 0.34 + 0.66*smoothstep(0.19, 0.49, length(loc.xz/extent.xz));
        float border = min(extent.x - abs(loc.x), extent.z - abs(loc.z));
        c += tint*(band(border - 0.024, 0.003, aa)*0.57 + light(border - 0.024, 0.012)*0.18);
        c += ember*step(0.94, seed.x)*grate*2.0;
        return c;
    }
    if (kind == 3.0) return c + ember*band(uv.y - 0.11, 0.018, aa);
    vec2 v = uv*vec2(10.0, 6.5);
    vec2 q = abs(fract(v) - 0.5);
    vec3 panel = rng(floor(v) + floor(200.0*key.xy));
    float seams = band(q.x, 0.46, 0.04)*band(q.y, 0.474, 0.03);
    float reflection = pow(max(0.0, dot(reflect(rd, face), normalize(vec3(0.21, 0.13, 1.0)))), 34.0);
    c += vec3(0.135, 0.055, 0.017)*reflection;
    c *= (0.39 + 0.81*seams)*(0.62 + 0.65*panel.y);
    float ribs = band(q.x - 0.45, 0.035, aa*8.0);
    float rails = band(q.y - 0.44, 0.038, aa*6.0);
    c += mat*(ribs*0.92 + rails*0.83)*orient;
    if (kind == 6.0 || kind == 7.0) {
        float truss = abs(fract(uv.x*4.0) - 0.5) - abs(loc.y)*7.0;
        float brace = band(truss, 0.056, 0.01 + aa*6.0);
        c += lights(uv, aa, 1.7, ice)*2.0*(1.0 - brace);
        c += ember*brace*0.175;
        float rail = abs(loc.y) - 0.049;
        c += (key.y > 0.5 ? ember : ice)*(band(rail, 0.004, aa)*1.8 + 0.22*light(rail, 0.017));
        return c;
    }
    if (kind == 8.0 || (kind == 9.0 && abs(face.z) > 0.5)) {
        float slit = abs(uv.x) - 0.62*w;
        float rung = abs(fract(uv.y*42.0) - 0.5);
        float rail = light(slit, 0.005);
        c *= 0.23 + 0.62*rail;
        c += mat*(0.6 + 1.4*rail)*band(rung, 0.082, 0.024 + aa*21.0);
        float elevator = abs(fract(0.36*uv.y - (iTime + 0.25)*0.18 + key.x) - 0.5);
        c += tint*(0.29*rail + 1.3*band(elevator, 0.026, aa*0.4)*band(uv.x, 0.32*w, aa));
        c += ruby*band(rung, 0.093, 0.052)*band(uv.x, 0.006, aa)*step(0.82, fract(uv.y*1.7));
        return c;
    }
    if (kind == 9.0 && abs(face.x) > 0.5) {
        vec2 a = vec2(uv.x/w, loc.y/extent.y);
        float edge = max(abs(a.x), abs(a.y));
        float ring = light(length(a) - 0.61, 0.046);
        float r = length(a);
        float fan = cos(9.0*atan(a.y, a.x) + (iTime + 0.25)*2.0 + r*3.0);
        c = mat*(0.49 + 0.46*fan)*(0.62 + 0.38*cos(64.0*r));
        c += mix(ruby, ice, step(0.5, key.y))*(ring*1.46 + 0.33*light(edge - 0.94, 0.05)
            + 0.29*light(r, 0.22));
        c += 0.12*tint*band(r - 0.76, 0.055, aa*5.0);
        return c;
    }
    float divider = abs(fract(uv.y*(1.5 + floor(key.y*3.0))) - 0.5);
    float ledge = 1.0 - smoothstep(0.025, 0.057, divider);
    float facade = 1.0 - smoothstep(0.36, 0.49, q.x);
    if (key.z > 0.66) facade = 1.0 - smoothstep(0.38, 0.5, q.y);
    c += lights(uv, aa, 0.69 + key.x, tint)*(1.0 - ledge)*(0.3 + 0.7*facade);
    float slots = abs(fract(uv.y*113.0) - 0.5);
    float fins = abs(fract(uv.x*57.0) - 0.5);
    if (panel.x > 0.73) {
        c *= 0.36 + 0.46*band(slots, 0.22, 0.048 + aa*76.0);
        c += mat*light(q.x - 0.29, 0.042);
        c += ember*0.54*band(q.x - 0.32, 0.028, 0.01 + aa*10.0)*band(q.y - 0.29, 0.038, 0.013 + aa*6.0);
    } else {
        c *= 0.66 + 0.34*band(fins, 0.35, 0.042 + aa*52.0);
        c += mat*light(q.y - 0.39, 0.025);
    }
    c += tint*step(0.94, panel.z)*band(q.y - 0.32, 0.017, 0.02 + aa*6.0)*band(q.x, 0.29, 0.03
        + aa*10.0)*1.07;
    c += mat*ledge;
    float pipe = abs(f - 0.041);
    float drain = band(pipe, 0.024, aa);
    c = mix(c, mat*(0.09 + 0.95*light(pipe, 0.008)), drain);
    float bar = abs(f - 0.032);
    float neon = band(bar, 0.0035, aa) + 0.14*light(bar, 0.018);
    float section = step(0.38, rng(vec2(floor(uv.y*2.5), key.x*511.0)).x);
    float lightStrip = section*(0.51 + 0.49*step(0.31, fract(uv.y*13.0)));
    c += tint*neon*lightStrip*1.72;
    float line = abs(uv.y - 0.028);
    if (key.x > 0.39 || kind == 5.0)
        c += tint*(1.2*band(line, 0.006, aa) + 0.26*light(line, 0.033));
    if (key.z > 0.52) c += ember*(band(divider, 0.005, aa)*0.72 + light(divider, 0.016)*0.11);
    float led = band(uv.x, 0.01, aa)*band(abs(fract(uv.y*3.0) - 0.5), 0.31, aa*3.0);
    if (kind == 4.0) {
        float v = abs(uv.x)/w;
        c += ember*led*3.0;
        c += ice*(0.7*light(v - 0.84, 0.008) + 0.22*light(v - 0.82, 0.029))*step(0.18, fract(uv.y*2.5));
        c += ember*light(uv.y - 0.12, 0.008)*1.9;
        c += ember*0.8*light(abs(fract(uv.x*5.0) - 0.5), 0.041)*band(uv.y - 0.32, 0.093, aa);
    }
    if (kind == 5.0) c += ice*1.35;
    return c;
}

vec3 traffic(vec3 background) {
    vec3 c = background;
    for (int i = 0; i < 6; i++) {
        float j = float(i);
        float alt = 1.44 + 1.32*sin(2.32*j + 0.26);
        float z = 1.45 + j*1.72;
        float t = (z - ro.z)/rd.z;
        if (t > 0.0 && t < hit) {
            float signX = i % 2 == 0 ? 1.0 : -1.0;
            vec2 p = (ro.xy + rd.xy*t) - vec2((iTime + 0.25)*0.68*signX, alt);
            p.x *= signX;
            float w = 0.68 + 0.22*fract(j*0.73);
            vec3 rnd = rng(vec2(j + 33.0, floor(p.x/w)));
            p.x = (fract(p.x/w) - 0.5)*w;
            p.y += 0.085*(rnd.y - 0.5);
            float aa = t/iResolution.y;
            vec2 a = p;
            float nose = smoothstep(0.028, 0.059, a.x);
            float hull = band(a.x, 0.056, aa)*band(a.y + 0.002, 0.008 - 0.006*nose, aa);
            float canopy = band(a.x - 0.009, 0.026, aa)*band(a.y
                - 0.006, 0.006*(1.0 - smoothstep(0.008, 0.037, a.x)), aa);
            float pod = band(abs(a.x) - 0.032, 0.014, aa)*band(a.y + 0.01, 0.006
                - 0.003*smoothstep(0.031, 0.045, abs(a.x)), aa);
            float cabin = band(a.x - 0.009, 0.019, aa)*band(a.y - 0.006, 0.003, aa);
            float alpha = exp(-0.135*t);
            vec3 hue = i % 2 == 0 ? ice : ember;
            vec3 paint = vec3(0.023, 0.054, 0.079) + 0.11*hue*band(a.y - 0.003, 0.0013, aa);
            paint += ice*cabin*0.76*step(0.19, fract(a.x*124.0));
            paint += vec3(0.115, 0.097, 0.082)*band(a.y, 0.003, aa);
            paint += ember*pod*light(a.y + 0.015, 0.0017)*0.96;
            paint += vec3(0.44, 0.54, 0.76)*light(a.y - 0.005, 0.001)*band(a.x, 0.033, aa);
            c = mix(c, paint, alpha*max(max(hull, pod), canopy));
            c += alpha*hue*(light(a.y + 0.002, 0.002 + aa)*light(a.x + 0.103, 0.067)*1.92
                + light(a.y + 0.001, 0.0022 + aa)*light(a.x - 0.051, 0.009)*2.4);
            c += alpha*ruby*light(a.y + 0.001, 0.006 + aa)*light(a.x + 0.051, 0.009)*2.8;
        }
    }
    for (int i = 0; i < 4; i++) {
        float j = float(i), sg = i % 2 == 0 ? 1.0 : -1.0;
        float y = 0.091 + 0.161*j;
        float t = (y - ro.y)/rd.y;
        if (t > 0.0 && t < hit) {
            vec2 p = (ro.xz + rd.xz*t) - vec2((0.081 + 0.026*j)*sg, sg*(iTime + 0.25)*0.78);
            float seed = rng(vec2(floor(p.y*3.8), 74.0 + j)).x;
            p.y = (fract(p.y*3.8) - 0.5)*0.263;
            vec3 hue = sg < 0.0 ? ice : ruby;
            c += hue*exp(-0.127*t)*(2.7*light(abs(p.x) - 0.007, 0.0027 + t*0.00053)*light(p.y, 0.022)
                + light(p.x, 0.021)*light(p.y, 0.083)*0.32)*(0.28 + seed);
        }
    }
    return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = cameraTime();
    float arch = cos(0.93*t + 0.33);
    ro = vec3(0.108*sin(1.53*t + 0.36), 2.68 + 1.27*arch, 1.4*t + 0.02);
    vec2 p = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    p = rot(0.104*sin(1.46*t - 0.38))*p;
    rd = normalize(vec3(p, 0.655));
    rd.yz = rot(0.288*sin(0.93*t + 0.33) + 0.014 - 0.202*smoothstep(5.51, 6.65, t))*rd.yz;
    rd.xz = rot(-0.059*cos(t*1.53 + 0.36))*rd.xz;
    rd += vec3(1.e-7);
    invDir = 1.0/rd;
    hit = 65.0;
    kind = -1.0;
    gleam = vec3(0.0);
    if (rd.y < -0.001) hit = min(hit, -ro.y/rd.y);
    link(3.47, 2.77, 0.84);
    link(7.13, 2.11, 0.19);
    spine();
    towers();
    track(vec3(0.24, 2.56, 3.47), ruby, 0.005, 1.6);
    track(vec3(-0.24, 2.56, 3.47), ruby, 0.005, 1.6);
    track(vec3(0.24, 1.90, 7.13), ruby, 0.005, 1.6);
    track(vec3(-0.24, 1.90, 7.13), ruby, 0.005, 1.6);
    track(vec3(0, 8.08, 13.6), ruby, 0.025, 6.0);
    vec3 pos = ro + rd*hit;
    vec3 sun = normalize(vec3(0.183, 0.269, 1.0));
    float d = length(sun - rd);
    vec3 sky = mix(vec3(1.78, 0.435, 0.141), vec3(0.026, 0.061, 0.143), smoothstep(0.0, 0.65, rd.y));
    float cloud = 0.66*noise2(rd.xy*vec2(5.0, 11.0) + 4.0)
        + 0.34*noise2(rd.xy*vec2(15.0, 42.0) + 0.031*t);
    sky *= 0.63 + cloud*0.71;
    sky += vec3(1.0, 0.58, 0.21)*(0.39*light(d, 0.27) + 0.41*light(d, 0.14));
    vec3 haze = mix(vec3(0.019, 0.189, 0.27), sky, smoothstep(-0.14, 0.24, rd.y));
    float fog = 1.0 - exp(-hit*(0.105 + 0.091*exp(-0.71*max(pos.y, 0.0))));
    vec3 c = vec3(0.01, 0.023, 0.033);
    if (kind >= 0.0) c = surface(pos);
    else if (hit > 60.0) c = sky;
    else {
        c += vec3(0.005, 0.024, 0.036)*noise2(pos.xz*33.0);
        c += ember*light(abs(pos.x) - 0.237, 0.005)*0.76;
    }
    c = mix(c, haze, fog);
    if (kind < 0.0 && hit > 60.0) c += vec3(1.0, 0.64, 0.27)*4.0*band(d, 0.082, 0.002);
    c = traffic(c) + gleam;
    c += vec3(0.17, 0.05, 0.006)*light(d, 0.27);
    c *= 1.28 - 0.55*dot(p, p);
    c = pow(1.0 - exp(-max(c - 0.015, 0.0)*1.06), vec3(0.78));
    fragColor = vec4(c, 1.0);
}
