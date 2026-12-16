float motionTime() {
    float ramp = min(6.0, iTime);
    return 4.75 + 0.44*iTime + 0.038*ramp*(2.0*iTime - ramp);
}

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float pulse(float x) {
    return exp(-x*x);
}

mat2 roll(float a) {
    return mat2(cos(a), -sin(a), sin(a), cos(a));
}

float hash(vec2 p) {
    uvec2 q = uvec2(ivec2(p));
    uint k = (q.x*1327217885u + q.y*2246822519u);
    k = (k ^ (k >> 16))*2246822519u;
    k = (k ^ (k >> 13))*3266489917u;
    return float(k ^ (k >> 16))*2.3283064365e-10;
}

float noise(vec2 p) {
    vec2 id = floor(p), f = fract(p);
    f *= f*(3.0 - 2.0*f);
    return mix(mix(hash(id), hash(id + vec2(1, 0)), f.x),
        mix(hash(id + vec2(0, 1)), hash(id + vec2(1)), f.x), f.y);
}

vec2 path(float z) {
    return vec2(0.82*sin(0.47*z), 0.49*cos(0.57*z));
}

// 24 polyps per turn. Odd rows are offset by half a cell.
const float ring = 3.81971863421;

vec4 polyp(vec3 p, out vec4 uv) {
    vec2 q = p.xy - path(p.z);
    float r = length(q);
    float theta = atan(q.y, q.x);
    float sway = min(2.0, 3.1 - r);
    float fluid = sway*0.274;
    float a = theta + 0.106*p.z
        + fluid*(0.67*sin(0.86*p.z + 2.0*theta - 1.3*motionTime()) + 0.27*cos(3.5*r + motionTime()));
    float b = p.z + fluid*(1.04*sin(3.0*theta - 0.77*p.z - 1.52*motionTime())
        + 0.46*cos(4.17*r - 0.68*motionTime()));
    vec2 space = vec2(a*ring, b*2.13);
    space.x += 0.5*floor(space.y);
    vec2 id = floor(space);
    float phi = (id.x + 0.5 - 0.5*id.y)/ring;
    float seed = hash(vec2(mod(id.x, 24.0), id.y));
    float h = 0.54 + 0.31*sin(2.0*phi + 0.27*id.y) + 0.15*cos(5.0*phi + id.y*0.42);
    float tip = 1.86 - 0.78*h + 0.62*(0.5 - seed);
    vec2 d = fract(space) - 0.5;
    vec2 edge = (0.5 - abs(d))*vec2(r/ring, 0.469);
    d += vec2(0.081, 0.117)*sin(seed*vec2(132.0, 428.0));
    d *= vec2(r/ring, 0.469);
    float x = length(d);
    float u = r - tip;
    float radius = min(0.088 + 0.023*sin(15.0*seed) + 0.019*smoothstep(0.68, 1.87, u), 0.093*r);
    float waist = 0.32 + 0.58*smoothstep(0.084, 1.83, u);
    float capDist = length(vec2(x, u*0.68)) - radius*(1.0 + 0.11*sin(3.0*motionTime() + seed*31.0));
    float stem = max(-u, x - waist*radius);
    float k = max(0.0, 0.077 - abs(stem - capDist));
    float field = min(stem, capDist) - 3.24*k*k;
    uv = vec4(d, u, phi);
    return vec4(min(field, 3.23 - r), seed, min(edge.x, edge.y) + 0.034, capDist);
}

float reefDist(vec3 p) {
    vec4 uv;
    return polyp(p, uv).x;
}

vec3 normal(vec3 p, float e) {
    vec2 k = vec2(e, -e);
    return normalize(k.xyy*reefDist(p + k.xyy) + k.yyx*reefDist(p + k.yyx) + k.yxy*reefDist(p + k.yxy)
        + k.xxx*reefDist(p + k.xxx));
}

vec3 material(vec3 p, vec3 rd, float d) {
    vec4 u;
    vec4 f = polyp(p, u);
    vec3 n = normal(p, 0.00081*d + 0.00031);
    float a = atan(u.y, u.x);
    float v = u.z;
    float phase = sin(p.z*1.44 - motionTime()*3.7 + u.w*2.0 + v*1.85);
    float bloom = 0.056 + 3.38*pow(0.5 + 0.5*phase, 3.0);
    float cilia = pulse(4.0*sin(4.0*a + v*2.4 + 0.44*sin(12.0*v)));
    float ribs = 0.5 + 0.5*sin(v*83.0 + 4.0*a + 3.5*motionTime());
    float m = noise(vec2(a*5.1, v*49.0));
    float hot = smoothstep(-0.44, 0.74, sin(u.w*3.0 + p.z*1.14) + 0.51*(f.y - 0.5));
    vec3 ice = vec3(0.004, 0.76, 1.0), blood = vec3(1.0, 0.069, 0.019);
    vec3 side = mix(vec3(0.006, 0.44, 0.85), vec3(0.91, 0.024, 0.085), hot);
    vec3 tip = mix(ice, blood, hot);
    float facing = sat(-dot(n, rd));
    float rim = pow(1.0 - facing, 2.1);
    float occlusion = exp(-1.73*max(0.0, v));
    float head = 1.0 - smoothstep(0.04, 0.22, v);
    float plasma = pulse((v + 0.04)*14.0);
    float rings = pulse((v + 0.06)*120.0) + 0.7*pulse((v - 0.017)*87.0);
    float membrane = (0.05 + 0.46*rim + 0.26*cilia + 0.11*ribs)*(0.24 + 0.76*m);
    float freckles = pow(noise(vec2(a*9.8, v*153.0)), 6.0);
    vec3 back = normalize(vec3(0.31, 1.0, 0.68));
    float sun = sat(dot(n, back));
    vec3 lobe = reflect(rd, n);
    float light = pow(sat(dot(lobe, back)), 19.0) + 0.023*pulse((lobe.y - 0.1)*8.0);
    vec3 tissue = mix(vec3(0.019, 0.052, 0.151), vec3(0.155, 0.009, 0.069), hot);
    vec3 col = tissue*(0.083 + 0.097*ribs + sun*0.76)*(0.3 + 0.7*occlusion);
    col += side*(0.051 + 0.37*rim + 0.22*cilia + 0.59*freckles)*(0.046 + 0.29*bloom)*occlusion;
    col += tip*(0.12 + 1.25*bloom)*(membrane + 0.17 + freckles + 0.56*rings)*head;
    col += mix(vec3(0.42, 1.0, 0.89), vec3(1.0, 0.51, 0.052), hot)*(1.17*plasma*facing*facing
        + 0.34*head*rim)*bloom;
    col += vec3(0.29, 0.74, 1.0)*light*(0.045 + 1.31*occlusion);
    col += tip*0.53*pulse((v - 0.14)*83.0)*bloom;
    return col*mix(0.138, 1.0, smoothstep(0.0, 0.23, 3.23 - length(p.xy - path(p.z))));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = motionTime();
    vec2 p = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    p += (vec2(-0.05128, 0.00072) - 0.0049*p)*(1.0 - smoothstep(0.0, 4.8, iTime));
    float z = 2.1 + 1.58*t + 0.44*sin(t*0.92);
    vec3 eye = vec3(path(z) + 0.32*vec2(sin(0.86*t), cos(1.42*t)), z);
    vec3 look = vec3(path(z + 3.3), z + 3.3);
    vec3 front = normalize(look - eye);
    vec3 right = normalize(cross(vec3(0, 1, 0), front)), up = cross(front, right);
    vec2 q = roll(0.39*sin(t*0.85) - 0.47*t)*p;
    vec3 rd = normalize(right*q.x + up*q.y + front*0.81);
    float d = 0.02;
    vec3 glow = vec3(0.0);
    bool hit = false;
    for (int j = 0; j < 158; j++) {
        vec3 pos = eye + rd*d;
        float nearD = 0.766 - length(pos.xy - path(pos.z));
        if (nearD > 0.045) {
            d += 0.874*nearD;
            continue;
        }
        vec4 info;
        vec4 h = polyp(pos, info);
        if (h.x < 0.00076*d + 0.00048) {
            hit = true;
            break;
        }
        float stepSize = 0.538*min(h.x, h.z);
        float hot = smoothstep(-0.44, 0.74, sin(info.w*3.0 + pos.z*1.14) + 0.51*(h.y - 0.5));
        float wave = 0.5 + 0.5*sin(pos.z*1.44 - motionTime()*3.7 + info.w*2.0 + info.z*1.85);
        glow += mix(vec3(0.002, 0.67, 1.0), vec3(1.0, 0.054, 0.006), hot)*exp(-15.0*h.w
            - 0.41*d)*stepSize*(0.17 + 0.81*wave*wave*wave*wave);
        d += stepSize;
        if (d > 12.0) break;
    }
    vec3 color = hit ? material(eye + rd*d, rd, d) : vec3(0.0);
    float f = length(q);
    float ray = atan(q.y, q.x) + 0.1*sin(6.0*f - t);
    vec2 angle = vec2(cos(ray), sin(ray));
    float shaft = 0.071 + 0.76*noise(7.2*angle + t*0.41) + 0.32*noise(31.0*angle - t*0.3);
    vec3 water = mix(vec3(0.00061, 0.0025, 0.014), vec3(0.015, 0.278, 0.559),
        pulse(f*4.3)*(0.22 + 2.41*pulse(f*13.0) + 0.95*shaft*shaft*smoothstep(0.014, 0.12, f)));
    color = mix(water, color, hit ? exp(-0.116*d - 0.015*d*d) : 0.0);
    color += glow*1.95;
    for (int i = 0; i < 6; i++) {
        float k = float(i), f = fract(0.28*t + k*0.166667);
        vec2 s = (q + 0.046*sin(t + k))*(31.0 - 23.0*f) + 35.0*k;
        vec2 id = floor(s), v = fract(s) - 0.17 - 0.66*vec2(hash(id), hash(id + 76.0));
        float b = 0.021 + 0.046*pulse((f - 0.92)*12.0);
        color += vec3(0.36, 0.83, 1.0)*pow(hash(id - 83.0), 5.0)*sin(f*3.14159)*(0.61*pulse(length(v)/b)
            + 0.042*pulse(length(v)/0.14));
    }
    color *= 1.24 - 0.75*dot(p, p);
    color = pow(1.0 - exp(-max(color, 0.0)), vec3(0.48));
    fragColor = vec4(color, 1.0);
}
