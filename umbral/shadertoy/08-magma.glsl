float magmaTime() {
    float ramp = min(6.0, iTime);
    return 2.966 + 0.445*iTime + 0.019*ramp*(2.0*iTime - ramp);
}

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float gauss(float x) {
    return exp(-x*x);
}

mat2 rot(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float hash(vec2 p) {
    uvec2 v = uvec2(ivec2(p));
    uint k = v.x*211117777u + v.y*3199432021u;
    k = (k ^ (k >> 14))*2246822519u;
    k = (k ^ (k >> 13))*3266489917u;
    return float(k ^ (k >> 16))*2.32830644e-10;
}

float gyroid(vec3 p) {
    return dot(sin(p), cos(p.zxy));
}

vec2 center(float z) {
    return vec2(1.34*sin(z*0.39), 0.81*sin(0.66*z + 0.9));
}

vec2 wall(vec3 p) {
    vec3 q = p*1.732;
    q.xy += center(-p.z*0.76);
    q.z += 0.39*magmaTime();
    float membrane = abs(gyroid(q)) - 0.29;

    // Carve a clear path for the camera.
    float core = 1.06 - length(p.xy - center(p.z));
    float h = max(0.0, 0.31 - abs(membrane - core));
    float d = max(membrane, core) + h*h*0.80645;
    return vec2(0.237*d, membrane - core);
}

vec3 normalAt(vec3 p, float e) {
    vec2 k = vec2(e, -e);
    return normalize(k.xyy*wall(p + k.xyy).x + k.yyx*wall(p + k.yyx).x + k.yxy*wall(p + k.yxy).x
        + k.xxx*wall(p + k.xxx).x);
}

vec3 lava(float e) {
    return vec3(1.0, 0.035, 0.002)*e + vec3(0.49, 0.21, 0.012)*e*e + vec3(0.02, 0.022, 0.018)*e*e*e;
}

vec3 material(vec3 p, vec3 rd, vec3 n, float t, float dist) {
    float g1 = gyroid(p*3.3 + t*0.58);
    float g2 = gyroid(p*7.27 + g1*0.93);
    float g3 = gyroid(p*18.36 + g2*0.93);
    float g4 = gyroid(p.zyx*43.17 + g3*0.74);
    float g5 = gyroid(p*92.0 + g4*0.65);
    float field = g1 + 0.35*g2 + 0.165*g3 + 0.103*g4 + 0.05*g5;
    float vein = abs(field);
    float seam = wall(p).y;
    float edge = gauss((seam + 0.071)*6.7);
    float ridge = pow(0.5 + 0.5*cos(seam*51.0 + g2*0.27), 5.0);
    float cracks = gauss(vein*4.0) + 0.42*gauss(g2*11.0)*gauss(g1*1.25);
    float occl = sat(wall(p + n*0.27).x*2.3 + 0.31)*sat(wall(p + n*0.66).x*1.6 + 0.31);
    n = normalize(n + 0.068*vec3(g3, g4, g5)*(0.48 + abs(g1)));
    vec3 r = reflect(rd, n);
    float rim = pow(1.0 - sat(-dot(n, rd)), 3.0);
    vec3 cold = vec3(0.085, 0.195, 0.325);
    vec3 light = normalize(vec3(0.01, 0.64, -1.0));
    vec3 dark = cold*(0.012 + 0.113*sat(dot(light, n)) + 0.048*ridge);
    vec3 blueSpec = cold*(pow(sat(dot(light, r)), 22.0)*3.0 + 0.33*gauss((r.y + 0.57)*6.0) + 0.012);
    vec3 light2 = normalize(vec3(0.74, -0.31, -0.68));
    float reflection = pow(sat(dot(light2, r)), 16.0) + 1.7*gauss((r.y - 0.57)*9.0)*sat(-r.x);
    float surge = gauss((dist - 2.4 - 1.4*sin(t*2.0))*1.24);
    float pulse = 1.12 + 0.54*cos(p.z*2.2 - t*7.13);
    float plate = smoothstep(0.0, 0.62, -g1)*0.23;
    float heat = (0.0027 + cracks*1.07 + plate*0.31)*(0.54 + 0.33*surge)*pulse;
    heat += (0.91 + 0.17*g3)*edge + 0.44*gauss((seam - 0.21)*38.0) + 0.007*ridge;
    vec3 hot = lava(heat);
    vec3 glint = vec3(1.0, 0.194, 0.019)*reflection*0.35;
    vec3 col = (dark + blueSpec + glint + rim*cold*0.63)*occl;
    col += hot*(0.27 + 0.76*occl);
    col += vec3(0.76, 0.083, 0.008)*rim*(0.23 + 0.34*abs(g2));
    return col;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = magmaTime();
    vec2 p = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float qz = min(6.4, t);
    float z = t*1.75 + 0.24*qz*(2.0*t - qz)*0.43 + 0.4*sin(0.95*t) + 3.0;
    vec3 ro = vec3(center(z), z);
    float lead = z + 1.55;
    vec3 front = normalize(vec3(center(lead), lead) - ro);
    vec3 right = normalize(cross(vec3(0, 1, 0), front));
    vec3 up = cross(front, right);
    p *= rot(0.43*t + 0.23*sin(t*1.35));
    vec3 rd = normalize(right*p.x + up*p.y + front*0.89);
    float d = 0.02;
    float scattering = 0.0;
    bool arrived = false;
    for (int j = 0; j < 115; j++) {
        vec3 pos = ro + d*rd;
        vec2 h = wall(pos);
        if (h.x < 0.00074*d + 0.00075) {
            arrived = true;
            break;
        }
        scattering += 0.0014*exp(-abs(h.y)*1.72)*exp(-h.x*8.0)*exp(-0.27*d);
        d += h.x*1.055;
        if (d > 21.0) break;
    }
    vec3 C = vec3(0.003, 0.009, 0.029);
    if (arrived) {
        vec3 q = ro + rd*d;
        C = material(q, rd, normalAt(q, 0.0014*d + 0.001), t, d);
    }
    float depth = 1.0 - exp(-0.00039*d*d*d);
    C = mix(C, vec3(0.29, 0.03, 0.004)*(0.49 + 0.29*sin(t*2.3)), depth);
    C += vec3(1.0, 0.157, 0.019)*scattering;
    for (int j = 0; j < 6; j++) {
        float k = float(j);
        float f = fract(0.54*t + 0.1666667*k);
        vec2 xy = (p + 0.026*vec2(sin(k + t), cos(0.47*t)))*(17.0 - 13.0*f) + k*31.0;
        vec2 id = floor(xy);
        vec2 v = fract(xy) - 0.21 - 0.58*vec2(hash(id + 0.5), hash(id + 9.0));
        vec2 axis = normalize(p + vec2(0.001));
        float ds = dot(v, axis);
        float sx = dot(v, vec2(axis.y, -axis.x));
        float glow = gauss(ds/(0.032 + length(p)*0.24))*gauss(sx/0.009);
        float dust = pow(hash(id + 83.0), 6.0)*sin(f*3.14159);
        C += vec3(1.0, 0.34, 0.064)*dust*(2.6*glow + 0.076*gauss(length(v)*9.0));
    }
    C *= 0.78 - 0.29*dot(p, p);
    C = clamp((C*(2.51*C + 0.03))/(C*(2.43*C + 0.59) + 0.14), 0.0, 1.0);
    fragColor = vec4(pow(C, vec3(0.469)), 1.0);
}
