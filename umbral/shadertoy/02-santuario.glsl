float cameraTime() {
    float u = 6.5 - abs(mod(iTime + 0.25, 13.0) - 6.5);
    float easeIn = max(0.0, 0.25 - u);
    float easeOut = max(0.0, u - 6.25);
    return u + easeIn*easeIn - easeOut*easeOut;
}

mat2 turn(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float sq(float x) {
    return x*x;
}

float bell(float x) {
    return exp(-x*x);
}

mat3 axis;

vec2 fold8(vec2 p) {
    p = abs(p);
    vec2 q = abs(vec2(p.x - p.y, p.x + p.y)*0.70710678);
    return vec2(max(p.x, max(p.y, q.y)), min(q.x, min(p.x, p.y)));
}

vec3 stone(vec3 pos) {
    vec3 p = vec3(abs(mod(pos.x, 6.0) - 3.0), abs(pos.y), abs(mod(pos.z + 2.0, 4.0) - 2.0));
    vec2 xy = fold8(p.xz);
    float taper = max(0.0, p.y - 1.87);
    float rib = max(0.0, p.y - 3.20);
    float w = 0.57 + taper*0.225 + rib*0.47;
    float d = xy.x - w;
    float dd = xy.y;
    float ring = abs(fract(p.y*0.52 + 0.5) - 0.5)/0.52;
    float base = max(d - 0.21, ring - 0.147);
    float cornice = max(d - 0.315, ring - 0.063);
    float strut = max(d - 0.18, dd - 0.046);
    float g = max(abs(d - 0.19), dd - 0.011);
    float g2 = max(abs(ring - 0.195), d - 0.152);
    float body = min(d, min(base, min(cornice, strut)));
    float panel = max(d - 0.096, abs(dd - 0.125) - 0.047);
    body = min(body, panel);
    vec3 q = vec3(d, dd, p.y*0.49);
    float scale = 1.0;
    for (int k = 0; k < 2; k++) {
        q.yz = abs(fract(q.yz + 0.5) - 0.5);
        float a = max(q.z - 0.29, q.y - 0.075);
        float b = max(q.z - 0.19, q.y - 0.162);
        float c = max(q.z - 0.131, q.y - 0.265);
        float m = min(a, min(b, c));
        float off = max(q.x - 0.105, abs(m) - 0.028);
        body = min(body, off/scale);
        body = max(body, -max(m + 0.057, -q.x - 0.069)/scale);
        q *= 2.5;
        scale *= 2.5;
    }
    float gold = min(g, g2);
    body = min(body, gold - 0.008);
    float ground = 4.85 - p.y;
    float rect = abs(fract(pos.x*0.5 + 0.5) - 0.5)*2.0;
    float slab = min(rect, abs(fract(pos.z*0.5 + 0.5) - 0.5)*2.0);
    ground += max(0.0, 0.018 - slab);
    float aisle = max(abs(abs(pos.x) - 1.18) - 0.017, ground - 0.019);
    float fin = max(rect - 0.14, ground - 0.14);
    ground = min(ground, min(aisle, fin));
    if (ground < body) return vec3(ground*0.87, 0.0, sat(1.0 - abs(aisle)*55.0));
    return vec3(body*0.77, 1.0, sat(1.0 - max(0.0, gold - 0.008)*78.0));
}

vec3 solar(vec3 pos) {
    vec3 p = axis*pos;
    const vec3 v = vec3(-0.5, -0.809016994, 0.309016994);
    p = abs(p);
    for (int i = 0; i < 3; ++i) {
        p -= 2.0*min(0.0, dot(p, v))*v;
        p.xy = abs(p.xy);
    }
    float r = length(pos);
    float facet = dot(p, vec3(0.0, 0.35682209, 0.93417235));
    float tip = dot(p, vec3(0.52573111, 0.0, 0.85065081));
    float open = smoothstep(3.85, 6.4, cameraTime());
    float skin = max(facet - 1.34, tip - 1.47);
    skin -= 0.125*open;
    float arc = min(p.x, min(p.y, dot(p, v)));
    float band = abs(arc - 0.132) - 0.019;
    float body = max(abs(skin) - 0.091, 0.047 + 0.038*open - arc);
    body = min(body, max(abs(skin - 0.142 - 0.078*open) - 0.049, band));
    float scale = max(abs(skin - 0.106) - 0.018, abs(arc - 0.197) - 0.012);
    body = min(body, scale);
    float spine = max(abs(skin + 0.078 + open*0.16) - 0.033, arc - 0.012);
    float interior = r - 1.095;
    body = min(body, max(abs(r - 1.212) - 0.048, abs(arc - 0.049) - 0.027));
    float d = min(body, min(spine, interior));
    float rings = 10.0;
    vec3 u = pos;
    u.xy = turn((iTime + 0.25)*0.38)*u.xy;
    u.yz = turn(0.77*sin((iTime + 0.25)*0.84))*u.yz;
    rings = min(rings, length(vec2(length(u.xy) - 2.066, u.z)) - 0.018);
    u.xz = turn(-0.92)*u.xz;
    rings = min(rings, length(vec2(length(u.xy) - 1.954, u.z)) - 0.032);
    if (rings < d) {
        float cog = cos(36.0*atan(u.y, u.x + 0.00001) + (iTime + 0.25)*2.56);
        return vec3(rings, 2.0, 0.021 + 0.295*smoothstep(0.45, 0.68, cog));
    }
    float lit = max(1.0 - smoothstep(0.0, 0.018, spine), 1.0 - smoothstep(0.0, 0.025, interior));
    return vec3(d, 2.0, lit);
}

vec3 scene(vec3 pos) {
    vec3 s = stone(pos);
    if (dot(pos, pos) < 14.0) {
        vec3 a = solar(pos);
        if (a.x < s.x) s = a;
    } else s.x = min(s.x, length(pos) - 2.15);
    return s;
}

vec3 normalAt(vec3 p, float h) {
    vec2 e = vec2(h, 0.0);
    return normalize(vec3(scene(p + e.xyy).x - scene(p - e.xyy).x, scene(p + e.yxy).x
        - scene(p - e.yxy).x, scene(p + e.yyx).x - scene(p - e.yyx).x) + 1e-8);
}

float occlusion(vec3 p, vec3 n) {
    float a = 0.055;
    float oc = 0.0;
    for (int k = 0; k < 4; ++k) {
        oc += sat(1.0 - scene(p + n*a).x/a);
        a *= 2.55;
    }
    return exp(-0.61*oc);
}

vec3 shafts(vec3 eye, vec3 ray, float dist) {
    float tmax = min(18.0, dist);
    float s = 0.0;
    for (int i = 0; i < 27; i++) {
        vec3 pt = eye + ray*(float(i) + 0.5)*(tmax/27.0);
        vec2 p = pt.xz + vec2(0.75, 0.25)*pt.y;
        float y = 1.0 + pt.y*0.13;
        float f = abs(fract(p.y*0.25 + 0.5) - 0.5)*4.0;
        float g = abs(fract((p.x - 0.4)/6.0 + 0.5) - 0.5)*6.0;
        float w = bell((f - 0.77)*3.0);
        float a = bell(g*1.17);
        s += a*(0.2 + 0.8*w)*y;
    }
    return vec3(0.038, 0.062, 0.078)*s*(tmax/27.0);
}

vec3 environment(vec3 r) {
    float h = sat(0.65 + r.y*0.4);
    vec3 c = vec3(0.23, 0.36, 0.56)*(h*h);
    c += vec3(1.0, 0.75, 0.42)*1.6*pow(sat(r.z), 8.0);
    c += vec3(0.8, 0.96, 1.0)*2.8*bell(r.y - 0.88)*pow(abs(r.y), 19.0);
    return c;
}

vec3 lateSky(vec3 ro, vec3 rd) {
    vec3 q = ro + rd*((4.0 - ro.z)/max(0.01, rd.z));
    float r = length(q.xy);
    float a = atan(q.y, q.x + 1e-6);
    vec3 c = vec3(0.009, 0.026, 0.039);
    float grating = pow(abs(sin(23.0*a + 0.8*(iTime + 0.25) + r*0.42)), 4.0);
    c += vec3(0.19, 0.19, 0.17)*(0.23 + 0.77*grating)*exp(-0.29*r);
    c += vec3(0.94, 0.45, 0.11)*0.71*exp(-0.115*r*r);
    float ring = abs(r - 2.8);
    c += vec3(1.0, 0.68, 0.35)*(5.0*bell(ring*27.0) + 0.68*exp(-ring*4.0));
    return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (2.0*fragCoord - iResolution.xy)/iResolution.y;
    float t = cameraTime()/6.5;
    float ease = 1.0 - (1.0 - t)*(1.0 - t);
    float a = 0.58*(iTime + 0.25), b = 0.35*(iTime + 0.25);
    axis = mat3(cos(a), 0, sin(a), 0, 1, 0, -sin(a), 0, cos(a))*mat3(1, 0, 0, 0, cos(b), sin(b), 0,
        -sin(b), cos(b));
    vec3 ro = vec3(-1.56*cos(4.76*t), -3.88 + 4.10*sin(t*2.07), -15.0 + 10.7*ease);
    vec3 forward = normalize(vec3(0.25*cos(t*1.3), 0.1, -0.1) - ro);
    vec3 right = normalize(cross(vec3(0, 1, 0), forward));
    vec3 up = cross(forward, right);
    vec2 screen = turn(-0.29*cos(5.0*t) + 0.045)*uv;
    vec3 rd = normalize(right*screen.x + up*screen.y + forward*1.56);
    float dist = 0.05;
    float hit = 0.0;
    vec3 material;
    for (int k = 0; k < 128; k++) {
        vec3 pos = ro + rd*dist;
        material = scene(pos);
        if (material.x < dist*0.00062 || (k > 100 && material.x < 0.024)) {
            hit = 1.0;
            break;
        }
        dist += material.x;
        if (dist > 32.0 || pos.z > 6.0) break;
    }
    vec3 p = ro + rd*dist;
    vec3 gold = vec3(1.0, 0.458, 0.104);
    vec3 col = lateSky(ro, rd);
    if (hit > 0.5) {
        vec3 n = normalAt(p, max(0.001, dist*0.00113));
        vec3 r = reflect(rd, n);
        float ao = occlusion(p, n);
        float shine = pow(1.0 - sat(-dot(n, rd)), 4.0);
        vec3 l = vec3(0.0, 0.2, 0.0) - p;
        float lum = sat(dot(n, normalize(l)));
        vec3 key = normalize(vec3(-0.55, 0.9, 0.45));
        vec3 albedo = mix(vec3(0.10, 0.176, 0.22), vec3(0.32, 0.18, 0.054), step(1.5, material.y));
        vec3 light = vec3(0.11, 0.20, 0.29)*(0.5 + 0.5*n.y)
            + gold*(lum*16.0/(1.0 + dot(l, l)) + 0.41*sat(dot(key, n)));
        col = albedo*light*ao;
        float hero = step(1.5, material.y);
        vec3 metal = mix(vec3(1.0), vec3(1.0, 0.67, 0.33), hero);
        col += environment(r)*(0.059 + 0.28*shine + 0.56*hero)*ao*metal;
        if (material.y < 0.5) {
            float reflected = pow(sat(dot(normalize(-p), r)), 12.0);
            col += gold*reflected*0.87;
        }
        col += gold*pow(sat(dot(r, key)), 25.0)*0.88*ao;
        float spark = 0.065 + 0.83*pow(0.5 + 0.5*cos(1.71*p.y - 0.61*p.z - 1.8*(iTime + 0.25)), 5.0);
        col += gold*material.z*mix(spark, 6.5, hero);
        col += gold*pow(sat(dot(r, normalize(l))), 9.0)*5.0/(1.0 + dot(l, l));
        col = mix(col, vec3(0.025, 0.069, 0.135), 1.0 - exp(-dist*0.022));
    }
    col += shafts(ro, rd, dist);
    float az = dot(rd, normalize(-ro));
    vec3 radial = ro + rd*(dot(-ro, rd)/max(0.001, dot(rd, rd)));
    float angle = atan(radial.y, radial.x + 0.0001);
    float b1 = sin(9.0*angle - 0.94*(iTime + 0.25)) + 0.35*sin(33.0*angle + 0.71*(iTime + 0.25));
    float rays = pow(sat(0.5 + 0.33*b1), 3.0);
    col += vec3(1.0, 0.42, 0.123)*rays*exp(-abs(length(radial) - 1.82)*1.47)*0.46*smoothstep(0.4, 0.96,
        dist/length(ro));
    col += gold*(0.062*pow(max(az, 0.0), 27.0) + 0.014*pow(max(az, 0.0), 8.0));
    for (int i = 0; i < 4; i++) {
        float z = -12.0 + 3.65*float(i);
        float ds = (z - ro.z)/max(0.01, rd.z);
        vec2 q = (ro + ds*rd).xy*2.4 + vec2(float(i)*7.0 + 0.094*(iTime + 0.25), 0.21*(iTime + 0.25));
        vec2 cell = floor(q);
        uvec2 u = uvec2(ivec2(cell));
        uint value = u.x*0x27d4eb2du + u.y*0x632be5abu;
        value ^= value >> 15;
        value *= 2246822519u;
        value ^= value >> 13;
        float n = float(value & 65535u)/65535.0;
        float m = float(value >> 16)/65535.0;
        vec2 delta = fract(q) - vec2(0.13 + 0.74*m, 0.13 + 0.74*n);
        float size = 0.011 + 0.003*max(0.0, ds);
        float light = (bell(length(delta)/size) + 0.058*bell(length(delta)/(size*4.0)));
        float a = smoothstep(0.5, 1.8, ds)*(1.0 - smoothstep(10.0, 15.0, ds))*(1.0
            - smoothstep(dist - 0.5, dist, ds));
        col += gold*light*a*(0.24 + 0.18*sin(n*12.0 + (iTime + 0.25)*1.91))*step(0.42, n);
    }
    col *= exp(-0.37*dot(uv, uv));
    col = (col*(2.51*col + 0.03))/(col*(2.43*col + 0.59) + 0.14);
    fragColor = vec4(pow(clamp(col, 0.0, 1.0), vec3(0.48)), 1.0);
}
