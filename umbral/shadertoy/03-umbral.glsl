float cameraTime() {
    float u = 6.5 - abs(mod(iTime + 0.25, 13.0) - 6.5);
    float easeIn = max(0.0, 0.25 - u);
    float easeOut = max(0.0, u - 6.25);
    return u + easeIn*easeIn - easeOut*easeOut;
}

const float TAU = 6.283185307;
const vec3 hot = vec3(1.0, 0.013, 0.003), frost = vec3(0.52, 0.77, 1.0);

float hash(vec2 p) {
    uvec2 k = uvec2(ivec2(p));
    uint n = k.x*0x4df362d3u + k.y*0x827baa75u;
    n = (n ^ (n >> 16))*0x7feb352du;
    n = (n ^ (n >> 15))*0x846ca68bu;
    return float(n ^ (n >> 16))*2.32830644e-10;
}

float sat(float a) {
    return clamp(a, 0.0, 1.0);
}

float gauss(float a) {
    return exp2(-a*a);
}

mat2 rot(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float valueNoise(vec2 p) {
    vec2 a = floor(p), f = fract(p);
    f = f*f*(3.0 - 2.0*f);
    return mix(mix(hash(a), hash(a + vec2(1, 0)), f.x), mix(hash(a + vec2(0, 1)), hash(a + 1.0), f.x),
        f.y);
}

float nebula(vec2 p) {
    float a = 0.0, w = 0.54;
    for (int i = 0; i < 6; i++) {
        a += valueNoise(p)*w;
        p = mat2(1.8, -1.1, 1.1, 1.8)*p + 4.0;
        w *= 0.5;
    }
    return a;
}

vec3 ray = vec3(0.0), shine = vec3(0.0);
float hit = 105.0;
vec4 surface, detail;

vec2 center(float z) {
    return vec2(0.93*sin(0.098*z + 0.65), 0.72*cos(z*0.156 + 0.88));
}

void band(vec2 o, float z, float r0, float r1, float depth, float spin, float N, float kind, float seed,
    float gap) {
    if (z > hit || z + depth < 0.0) return;
    vec2 p = o + ray.xy*z;
    float r = length(p);
    float tt = z;
    bool bore = false;
    if (z < 0.0 || r < r0) {
        vec2 d = ray.xy;
        float a = dot(d, d), b = dot(o, d), c = dot(o, o) - r0*r0;
        if (c >= 0.0 || a < 1.e-8) return;
        tt = (-b + sqrt(b*b - a*c))/a;
        if (tt < z || tt > z + depth || tt > hit) return;
        p = o + tt*d;
        r = r0;
        bore = true;
    }
    if (!bore && r > r1) return;
    float ang = atan(p.y, p.x);
    float cell = (ang/TAU + spin)*N;
    float x = fract(cell);
    float idx = mod(floor(cell), N);
    if (abs(x - 0.5) > 0.5 - gap) return;
    float section = hash(vec2(idx + kind*31.0, seed + 3.0));
    if (kind == 4.0 && section < 0.39) return;
    float y = bore ? (tt - z)/depth : (r - r0)/(r1 - r0);
    hit = tt;
    surface = vec4(x, y, kind, section);
    detail = vec4(p/r, bore ? 1.0 : 0.0, gap);
}

float line(float d, float w, float px) {
    return 1.0 - smoothstep(w, w + px, abs(d));
}

vec3 plates() {
    float x = surface.x, y = surface.y, type = surface.z, seed = surface.w;
    vec2 radial = detail.xy;
    float bore = detail.z;
    float aa = clamp(hit/iResolution.y*0.95, 0.001, 0.12);
    float ex = min(x, 1.0 - x) - detail.w, ey = min(y, 1.0 - y);
    float e = min(ex, ey);
    float rim = line(e - 0.017, 0.006, aa*0.5);
    float joint = line(e - 0.066, 0.009, aa*0.5);
    float mask = smoothstep(0.035, 0.053, ex);
    float q = abs(x - 0.5);
    vec2 P = vec2(x, y)*vec2(9.0, 6.0) + floor(seed*64.0);
    vec2 id = floor(P);
    float k = hash(id);
    vec2 p = fract(P);
    vec2 u = abs(p - 0.5);
    float edge = 0.5 - max(u.x, u.y);
    float ao = 0.43 + 0.57*smoothstep(0.01, 0.16, ey);
    float panel = 0.28 + 0.62*k + 0.16*hash(floor(4.0*P));
    float seam = line(edge, 0.028, aa*4.0);
    float notch = step(0.71, k)*line(p.x - 0.5, 0.28, 0.05)*line(p.y - 0.6, 0.22, 0.05);
    panel *= 1.0 - 0.62*seam - 0.36*notch;
    float grill = line(fract(x*53.0) - 0.5, 0.21, aa*14.0)*line(y - 0.65, 0.109, aa)*mask;
    float siding = (0.28 + 0.72*smoothstep(0.1, 0.23, ey))*line(fract(x*6.0) - 0.5, 0.08, aa*2.0);
    float lamp = mask*line(y - 0.229, 0.029, aa);
    float dots = line(fract(x*9.0) - 0.5, 0.26, aa*5.0)*mask;
    vec3 normal = mix(vec3(0, 0, -1), vec3(-radial, 0), bore);
    vec3 tangent = vec3(-radial.y, radial.x, 0);
    vec3 vertical = mix(vec3(radial, 0), vec3(0, 0, 1), bore);
    normal = normalize(normal + tangent*sign(x - 0.5)*line(ex, 0.037, aa)*0.67
        + vertical*sign(y - 0.5)*line(ey, 0.058, aa)*0.74 + 0.047*(k - 0.5)*tangent
        + 0.067*(seed - 0.5)*vertical);
    vec3 R = reflect(normalize(ray), normal);
    float key = sat(dot(normal, normalize(vec3(-0.72, 0.74, -0.23))));
    float glint = pow(sat(dot(R, normalize(vec3(-0.49, 0.62, -0.79)))), 18.0);
    float slit = pow(sat(1.0 - abs(R.y - 0.36)), 22.0);
    vec3 base = vec3(0.21, 0.24, 0.31);
    if (type == 1.0 || (type == 3.0 && seed > 0.64)) base = vec3(0.75, 0.023, 0.012);
    if (type == 4.0) base *= 0.61;
    if (type == 2.0) base *= 0.44;
    base *= panel*(0.24 + 0.76*seed)*(0.5 + 0.5*ao)*(1.0 - 0.69*joint - 0.67*grill);
    vec3 c = base*(0.029 + 0.35*key + 0.08*siding);
    c += frost*(0.076*rim + 0.003*seam + (0.68*glint + 0.26*slit)*(0.31 + panel))*(0.11 + 0.89*key);
    c += hot*(0.001 + 0.014*bore)*ao;
    c += hot*(0.06*gauss((y - 0.24)*8.0) + 1.3*lamp)*mask*(0.006 + 0.994*step(0.62, seed));
    float led = step(0.86, k)*line(p.y - 0.37, 0.069, 0.09)*line(p.x - 0.45, 0.23, 0.07);
    c += frost*led*mask*(0.085 + 0.49*step(0.93, k))*(1.0 - smoothstep(0.014, 0.072, aa));
    if (type == 1.0) c += hot*(1.38 + 5.0*lamp + 0.59*dots)*mask;
    if (type == 2.0) c += frost*line(q - 0.19, 0.031, aa)*line(y - 0.51, 0.275, aa)*4.0;
    if (type == 3.0) c += hot*line(y - 0.911, 0.008, aa)*dots*3.0;
    if (type == 4.0) c += frost*line(q - 0.042, 0.009, aa)*line(y - 0.49, 0.35, aa)*1.3;
    if (type == 5.0) c += frost*line(ey - 0.32, 0.063, aa)*mask*0.02;
    return c;
}

vec3 atmosphere(vec2 v) {
    vec2 p = v - vec2(0.042, 0.023);
    float r = length(p);
    float A = nebula(v*13.0 + 11.0);
    float B = nebula(v*27.0 - 3.0*A + 7.0);
    vec3 c = mix(vec3(0.001, 0.002, 0.005), vec3(0.011, 0.025, 0.054), B*B);
    c += vec3(0.045, 0.108, 0.26)*pow(sat(1.0 - abs(v.y - 0.26*v.x + 0.22*(A - 0.6))*6.0), 3.0)*B;
    float radius = 0.145 + 0.17*smoothstep(5.0, 6.41, cameraTime());
    float z = r - radius;
    c += vec3(0.079, 0.24, 0.55)*exp(-abs(z)*34.0);
    for (int i = 0; i < 3; i++) {
        vec2 xy = v*(40.0 + float(i)*72.0);
        float h = hash(floor(xy));
        vec2 f = fract(xy) - 0.5;
        c += frost*pow(h, 23.0)*gauss(length(f)*9.0)*0.38;
    }
    vec2 shell = p/radius;
    vec3 l = normalize(vec3(-0.62, 0.71, -0.43));
    vec3 n = vec3(shell, sqrt(max(0.0, 1.0 - dot(shell, shell))));
    vec2 q = vec2(shell.x + 0.32*n.z - 0.09*(iTime + 0.25), shell.y*0.83 - 0.2*shell.x);
    float belt = nebula(q*vec2(3.0, 14.0) + vec2(3.0, 0.17*valueNoise(4.0*q)));
    float cloud = nebula(q*vec2(7.0, 23.0) + vec2(belt, belt*0.67));
    float sunlit = sat(dot(n, l));
    vec3 orb = vec3(0.001, 0.003, 0.009) + vec3(0.001, 0.009, 0.034)*A;
    orb += mix(vec3(0.04, 0.22, 0.46), vec3(0.76, 0.89, 1.0),
        smoothstep(0.46, 0.69, 0.57*cloud + 0.43*belt))*(sunlit + 0.03*sunlit + 0.013);
    orb += vec3(0.3, 0.62, 1.0)*0.78*exp(-abs(z)*45.0)*sat(0.54 + dot(n, l));
    orb += exp(-abs(z)*100.0)*vec3(0.19, 0.39, 0.89);
    c = mix(orb, c, smoothstep(-0.001, 0.001, z));
    c += frost*gauss(z*911.0)*(0.38 + 0.8*B);
    vec2 sun = p - radius*vec2(-0.635, 0.773);
    c += vec3(0.69, 0.87, 1.0)*(0.0012/(0.0001 + dot(sun, sun))
        + 0.33*gauss(sun.y*381.0)*gauss(sun.x*4.0));
    return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = cameraTime();
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float z = 6.2*t + 0.613*t*t;
    vec2 off = vec2(0.91*cos(t*1.71 + 0.45), 0.71*sin(t*1.59 + 0.36));
    vec2 o = center(z) + off;
    float roll = 0.47*sin(t*1.88 - 0.63) + t*0.27;
    vec2 shift = (center(z + 8.0) - o)*0.115;
    ray = vec3(rot(roll)*uv*1.33 + shift, 1.0);
    hit = 105.0;
    shine = vec3(0.0);
    for (int i = 0; i < 7; i++) {
        float j = float(i);
        float Z = 6.2 + 6.9*j + 0.22*j*j;
        float dz = Z - z;
        if (dz < -2.9 || dz > hit + 1.7) continue;
        vec2 a = o - center(Z);
        float s = mod(j, 2.0) < 1.0 ? 1.0 : -1.0;
        float h = hash(vec2(j, 2));
        float spin = (0.063 + 0.065*h)*(iTime + 0.25)*s + j*0.35;
        float R = 1.57 + 0.8*h;
        float N = 14.0 + 2.0*floor(h*5.0);
        band(a, dz - 0.42, R + 0.71, R + 1.61, 1.52, spin*0.41, N, 3.0, j, 0.031);
        band(a, dz - 0.17, R + 0.41, R + 0.72, 1.13, -spin*0.6, N*1.5, 2.0, j, 0.024);
        band(a, dz, R + 0.015, R + 0.42, 0.68, spin, N, 0.0, j, 0.047);
        band(a, dz + 0.18, R - 0.056, R + 0.015, 0.13, spin, N, 1.0, j, 0.05);
        band(a, dz + 0.953, R - 0.115, R + 0.74, 0.64, -spin*0.82, N, 3.0, j + 31.0, 0.08);
        band(a, dz + 1.13, R - 0.163, R - 0.11, 0.21, -spin*0.82, N, 1.0, j, 0.08);
        band(a, dz + 0.12, R + 1.55, R + 2.67 + 0.63*h, 1.0, spin*0.41, N, 4.0, j, 0.274);
        band(a, dz - 0.61, R + 1.19, R + 1.345, 0.18, -spin*0.22, N, 2.0, j, 0.096);
        band(a, dz + 0.67, R + 1.95, R + 2.13, 0.33, spin*0.41, N*2.0, 5.0, j, 0.015);
        band(a, dz + 0.89, R + 2.26, R + 2.292, 0.21, spin*0.41, N, 1.0, j, 0.06);
        if (dz > 0.0) {
            vec2 v = a + ray.xy*(dz + 0.17);
            float d = abs(length(v) - R);
            float mask = 0.48 + 0.52*smoothstep(0.06, 0.13,
                abs(fract((atan(v.y, v.x)/TAU + spin)*N + 0.5) - 0.5));
            shine += hot*mask*(0.21*exp(-d*12.0) + 0.03*exp(-d*3.0))*exp(-0.058*dz)*smoothstep(0.16, 0.9,
                dz);
        }
    }
    vec3 c;
    if (hit > 100.0) c = atmosphere(ray.xy);
    else {
        c = plates();
        float fog = 1.0 - exp(-hit*0.032);
        c = mix(c*exp(-hit*0.063), vec3(0.018, 0.039, 0.075), fog*0.68);
    }
    c += shine;
    vec2 v = ray.xy;
    float A = atan(v.y, v.x)/TAU + roll*0.086;
    float r = length(v);
    for (int j = 0; j < 4; j++) {
        float J = float(j);
        float u = (A + J*0.137)*(81.0 + J*27.0);
        float k = hash(vec2(floor(u), J));
        float f = fract(z*0.115 + 11.0*k);
        float d = abs(fract(u) - 0.5);
        float speed = 0.039 + 0.078*f;
        float tail = gauss((r - 0.043 - f*f*1.44)/speed);
        float mist = gauss(d/0.035) + 0.11*gauss(d/0.19);
        float b = tail*mist*f*(1.0 - f)*2.3*smoothstep(0.72, 0.96, k)*(1.0
            - smoothstep(5.27, 6.05, t))*smoothstep(0.064, 0.22, r);
        c += mix(frost, hot, step(0.71, fract(k*14.0)))*b*1.42;
    }
    c += frost*0.037*exp(-length(ray.xy)*3.0);
    c *= 1.0 - 0.43*dot(uv, uv);
    c = clamp(c*(2.51*c + 0.03)/(c*(2.43*c + 0.59) + 0.14), 0.0, 1.0);
    fragColor = vec4(pow(c, vec3(0.46)), 1.0);
}
