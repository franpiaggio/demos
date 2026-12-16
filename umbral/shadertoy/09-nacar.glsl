float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float sq(float x) {
    return x*x;
}

float bell(float x) {
    return exp(-x*x);
}

mat2 turn(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float minimum(float a, float b, float k) {
    float h = max(k - abs(a - b), 0.0);
    return min(a, b) - 0.25*h*h/k;
}

mat2 R1, R2, R3, R4;
float phase, spread, scale;
const vec3 plane = vec3(-0.5, -0.809016994, 0.309016994);

vec3 seedDist(vec3 p) {
    p.xz *= R1;
    p.zy *= R2;
    for (int i = 0; i < 3; i++) {
        p.xy = abs(p.xy);
        p -= 2.0*min(0.0, dot(p, plane))*plane;
    }
    p.xy = abs(p.xy);
    return p;
}

vec3 shape(vec3 v) {
    vec3 p = seedDist(v);
    vec3 q = p - vec3(0.19*spread, 0.107*spread, 0.755);
    q.xz *= R3;
    q.x = abs(q.x) - 0.087*spread;
    q.yz *= R4;
    float A = length(q*vec3(1.0, 1.27, 0.62)) - 0.175;
    vec3 u = p - vec3(0.0, 0.23*spread, 0.95 + 0.088*phase);
    float B = length(u) - 0.108;
    vec3 w = p - vec3(0.33*spread, 0.0, 0.997 + 0.15*phase);
    float C = length(w) - 0.072;
    float D = length(p - vec3(0.0, 0.0, 1.06 + 0.24*spread)) - 0.063;
    float d = minimum(minimum(A, B, 0.094), 0.88*(length(p) - 0.591), 0.17);
    return vec3(minimum(minimum(d, C, 0.133), D, 0.079), min(C, D) - d, A - B);
}

vec3 environment(vec3 d, float soften) {
    float y = d.y + 0.095*sin(7.0*d.x + 2.3*d.z);
    float e = bell((y - 0.75)/0.13) + 0.034*bell((y + 0.06)/0.28);
    vec3 c = vec3(0.05, 0.09, 0.12)*(0.6 + 0.6*y);
    vec3 cold = vec3(0.48, 0.87, 1.0);
    vec3 warm = vec3(1.0, 0.69, 0.32);
    c += cold*(0.42*e + 2.4*bell((y - 0.83)/0.17));
    float a = d.z + 0.18*d.x;
    c += warm*3.65*bell((a + 0.2)/(0.061 + soften))*smoothstep(0.13, 0.67, d.x);
    c += vec3(0.97, 1.0, 1.0)*4.0*bell((a - 0.36)/(0.058 + soften))*smoothstep(-0.2, 0.4, y);
    c += vec3(0.8, 0.16, 0.036)*0.9*bell((y + 0.63)/0.28);
    c += vec3(0.19, 0.41, 0.7)*1.99*bell((a + 0.61)/0.09)*smoothstep(0.03, 0.42, -d.x);
    c += vec3(1.0, 0.8, 0.65)*2.2*bell((y + 0.69)/(0.025 + soften));
    return c;
}

vec3 normalAt(vec3 p) {
    const vec2 k = vec2(0.0017, -0.0017);
    return normalize(k.xyy*shape(p + k.xyy).x + k.yyx*shape(p + k.yyx).x + k.yxy*shape(p + k.yxy).x
        + k.xxx*shape(p + k.xxx).x);
}

vec3 shade(vec3 p, vec3 rd, vec3 info) {
    vec3 n = normalAt(p);
    vec3 k = seedDist(p);
    float v = sat(dot(n, -rd));
    float f = pow(1.0 - v, 4.0);
    float ao = sat(0.28 + 0.36*shape(p + n*0.12).x/0.12 + 0.43*shape(p + n*0.29).x/0.29);
    ao *= smoothstep(0.46, 0.98, length(p))*0.79 + 0.21;
    vec3 r = reflect(rd, n);
    float thickness = 4.6*k.z + 3.7*k.x + 0.81*sin(17.0*k.y + 6.1*k.z + (iTime + 0.25)) + 0.8*info.z;
    float lines = sin(97.0*thickness + cos(8.0*k.y));
    float fine = smoothstep(-0.73, 0.61, cos(thickness*32.44 + 4.1*v));
    float rib = smoothstep(0.53, 0.91, cos(k.z*208.0 + 3.0*sin(k.x*45.0)));
    r = normalize(r + n*(fine*0.026 + 0.054*rib));
    vec3 film = 0.52 + 0.48*cos(vec3(0.0, 2.09, 4.19) + thickness*3.3 + 4.9*v + (iTime + 0.25)*0.58);
    vec3 tint = mix(vec3(0.014, 0.275, 0.287), vec3(0.16, 0.102, 0.167), 0.45 + 0.44*sin(4.5*thickness));
    float gold = 1.0 - smoothstep(-0.052, -0.016, info.y);
    float seam = bell((info.z - 0.01)/0.012) + 0.63*bell((info.z + 0.077)/0.0045);
    float features = smoothstep(0.23, 0.26, k.y)*0.7;
    gold = max(gold, max(seam, features));
    vec3 metal = mix(tint*(0.22 + film*0.83) + film*vec3(0.069, 0.129, 0.129), vec3(0.68, 0.367, 0.132),
        gold);
    metal *= 0.77 + 0.08*lines + 0.16*fine + 0.04*rib;
    vec3 refl = environment(r, 0.019);
    float occ = shape(p + r*0.18).x;
    float occ2 = shape(p + r*0.52).x;
    float vis = smoothstep(-0.01, 0.086, min(occ, occ2));
    vec3 reflected = mix(0.17*environment(reflect(r, normalize(p)), 0.12)*film, refl, 0.21 + 0.79*vis);
    vec3 c = mix(metal, vec3(1.0), f*0.85)*reflected*ao;
    c += metal*0.24*(0.45 + 0.45*n.y)*ao;
    c += vec3(0.95, 0.57, 0.22)*seam*(0.045 + 0.22*f);
    c += vec3(0.014, 0.05, 0.06)*f;
    return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = iTime + 0.25;
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    R1 = turn(0.57*t - 0.3);
    R2 = turn(0.37*t + 0.27);
    R3 = turn(0.71*t + 1.27);
    R4 = turn(1.08*t);
    phase = cos(2.15*t);
    spread = 0.64 + 0.45*sin(t*1.51 - 0.74);
    vec3 ro = vec3(0.08, 0.0, 3.37 - 0.72*cos(0.957*t + 0.1));
    vec3 rd = normalize(vec3(uv + vec2(0.09*sin(t*0.79), -0.07*cos(t)), -1.36));
    vec3 c = vec3(0.002, 0.004, 0.007);
    c += vec3(0.01, 0.074, 0.093)*bell((uv.x + 0.26)*2.8)*bell(uv.y*2.0);
    c += vec3(0.063, 0.029, 0.009)*bell((uv.x - 0.51)*2.4)*bell((uv.y + 0.13)*3.0);
    float d = dot(ro, rd), r2 = dot(ro, ro) - d*d;
    if (r2 < 1.47*1.47) {
        float l = -d - sqrt(1.47*1.47 - r2);
        float limit = -2.0*d - l;
        for (int j = 0; j < 72; j++) {
            vec3 p = ro + l*rd;
            vec3 a = shape(p);
            if (a.x < 0.00056*l) {
                c = shade(p, rd, a);
                break;
            }
            l += a.x*0.77;
            if (l > limit) break;
        }
    }
    for (int j = 0; j < 6; j++) {
        float J = float(j);
        vec2 v = uv*(8.0 + J*5.0) + vec2(13.0*J - t*0.14, J*5.7 + t*0.26);
        vec2 id = floor(v);
        uvec2 K = uvec2(ivec2(id));
        uint H = K.x*2246822519u + K.y*3266489917u;
        H = (H ^ (H >> 14))*1597334677u;
        vec2 h = vec2(H & 65535u, H >> 16)/65536.0;
        vec2 z = fract(v) - 0.18 - 0.64*h;
        float blur = 0.015 + 0.029*sq((J - 3.0)*0.57);
        float rad = length(z);
        float val = pow(h.y, 4.0)*pow(h.x, 2.0)*(0.72 + 0.26*sin(t*1.41 + J));
        c += mix(vec3(0.1, 0.62, 0.64), vec3(0.93, 0.55, 0.156),
            step(0.86, h.x))*val*(0.022/(blur + 0.012)*bell(rad/blur) + 0.073*bell(rad/0.152))*(0.16
            + 0.84*smoothstep(0.25, 0.61, length(uv)));
    }
    c *= 0.71 - 0.42*dot(uv, uv);
    c = (c*(2.51*c + 0.03))/(c*(2.43*c + 0.59) + 0.14);
    fragColor = vec4(pow(clamp(c, 0.0, 1.0), vec3(0.455)), 1.0);
}
