float cameraTime() {
    float u = 6.5 - abs(mod(iTime + 0.25, 13.0) - 6.5);
    float easeIn = max(0.0, 0.25 - u);
    float easeOut = max(0.0, u - 6.25);
    return u + easeIn*easeIn - easeOut*easeOut;
}

const float pi = 3.14159265;

float hash(vec2 p) {
    uvec2 h = uvec2(ivec2(p));
    uint k = h.x*147163217u + h.y*1315423911u;
    k = (k ^ (k >> 16))*2246822519u;
    k = (k ^ (k >> 13))*3266489917u;
    return float(k ^ (k >> 16))*2.32830644e-10;
}

float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f*f*(3.0 - 2.0*f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + 1.0), f.x),
        f.y);
}

float bell(float x) {
    return exp(-x*x);
}

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

mat2 rot(float x) {
    return mat2(cos(x), sin(x), -sin(x), cos(x));
}

const vec3 blue = vec3(0.032, 0.447, 0.94);
const vec3 green = vec3(0.03, 0.96, 0.79);
const vec3 coral = vec3(1.0, 0.145, 0.036);

vec3 body(vec2 p, float t, float size, float tilt, float blur, vec3 color) {
    float pulse = sin(t*3.64 + 0.28*cos(3.64*t));
    float radius = 1.0 - 0.17*pulse;
    float top = 0.761 + 0.088*pulse;
    vec3 c = vec3(0.0);
    float y = -p.y;
    float alpha = 0.09 + tilt;
    if (y > -0.32 && y < 5.0 && abs(p.x) < 2.3) {
        float wave = 0.146*sin(2.5*y - 2.8*t) + 0.077*sin(4.0*y + 1.44*t);
        float x = p.x + wave*y*0.33;
        float w = 1.0 - smoothstep(0.15, 4.31, y);
        float id = 0.0;
        for (int j = 0; j < 32; j++) {
            id = float(j);
            float a = id*2.39996 + t*0.42;
            float z = sin(a);
            float u = y + 0.204*z*radius;
            float u2 = max(u, 0.0);
            float lane = cos(a)*radius;
            float twist = 1.07*cos(a + 0.88*sin(t) + 1.65*u);
            float fil = lane*(0.79 + 0.082*cos(3.0*u - 3.65*t))*exp(-u2*0.52);
            fil += 0.29*sin(2.3*u + 1.1*t + id)*smoothstep(0.0, 2.0, u);
            fil += 0.052*sin(7.0*u - 1.02*t + a)*sin(0.92*u) + 0.02*sin(u*21.0 + a*8.0 + t);
            float d = x - fil;
            float fade = smoothstep(-0.095, 0.081, u)*(1.0
                - smoothstep(0.51, 1.0 + 3.9*fract(id*0.3819 + 0.135), u));
            float glow = (0.48 + 0.43*sin(u*4.0 - 3.0*t + id))*(0.63 + 0.4*z)*fade;
            if (j < 7) {
                float dx = x - 0.265*twist - 0.023*sin(u*24.0 + 1.9*t);
                float lace = sin(u*53.0 + id + t*3.8 + 0.79*sin(u*26.0 - id + t));
                float l = 0.067 + 0.047*lace + 0.032*sin(u*13.0 + id + t);
                float ribbon = bell((abs(dx) - l)/(0.017 + blur)) + 0.43*bell(dx/(0.11 + blur));
                c += mix(color, coral, 0.47 + 0.43*lace)*ribbon*glow*0.27;
            }
            float b = 0.0048 + 0.0045*(1.0 - z) + blur;
            float photons = bell(d/b)*(0.008/b) + 0.096*bell(d/(0.037 + blur));
            float flash = bell(sin(41.0*u + 6.0*id - 2.9*t)/0.44);
            c += mix(color, coral, 0.27 + 0.26*sin(a))*glow*(0.38 + 0.57*flash)*photons;
        }
    }
    float x = p.x/radius;
    float py = (p.y + 0.103*pulse)/top;
    float deform = 0.042*sin(6.0*x + 0.73*t) + 0.023*sin(13.0*x - 2.0*t);
    py += deform;
    float r = length(vec2(x, py));
    c += color*0.048*bell(r*0.92);
    if (r < 1.28 && py > -0.57) {
        float z = sqrt(max(0.0, 1.0 - r*r));
        float wave = sin(1.72*t);
        for (int i = 0; i < 2; i++) {
            float side = float(i)*2.0 - 1.0;
            vec3 n = vec3(x, py, z*side);
            n.yz *= rot(tilt);
            float a = atan(n.x, n.z) + t*0.34;
            float latitude = asin(clamp(n.y, -0.999, 0.999));
            float u = latitude + 0.096*cos(12.0*a)*exp(-4.0*max(0.0, n.y)) + 0.035*sin(32.0*a + t);
            float rim = u + 0.062;
            float mask = smoothstep(-0.045, 0.05, rim)*(1.0 - smoothstep(1.0 - blur, 1.01 + blur, r));
            float angle = a + 0.044*sin(u*7.0 + 3.0*t) + 0.013*sin(u*17.0 - t);
            float rib = bell(sin(6.0*angle)/(0.082 + blur));
            float network = bell(sin(angle*32.0 + 1.2*sin(12.0*u + t*1.3))/0.35);
            float dotfield = pow(0.5 + 0.5*sin(43.0*a - 2.63*t), 5.0)*pow(0.5 + 0.5*sin(57.0*u), 6.0);
            float freckles = noise(n.xz*61.0 + n.y*15.0);
            float spec = bell(length(n - vec3(-0.38, 0.78, 0.49))/0.182);
            float fuzz = bell((r - 0.976)/(0.025 + blur));
            float lace = bell(rim/(0.028 + blur)) + bell((rim - 0.12)/(0.023 + blur))*0.36;
            float networkLight = (0.35 + 0.45*wave)*0.24 + 1.36*bell((u - 0.86 - 0.37*sin(3.64*t))/0.18);
            vec3 term = color*((0.061 + 0.097*freckles)
                + (0.18*fuzz + 0.066*network + 0.26*rib)*networkLight);
            term += mix(coral, color, 0.48 + 0.48*sin(5.0*u + 3.0*t))*(lace*1.1 + dotfield*freckles*1.45
                + rib*0.33);
            term += green*pow(abs(n.y), 5.0)*0.09;
            term += vec3(0.48, 0.89, 1.0)*spec*(0.69 + 0.44*freckles);
            term *= 0.88 + 0.14*cos(35.0*angle);
            term += coral*(0.11 + 0.22*freckles)*bell((r - 0.82)/0.11)*mask;
            term += vec3(0.67, 0.96, 1.0)*0.93*bell((r - 0.988)/0.011);
            c += term*mask*(0.72 + 0.28*side);
        }
        float pole = length(vec2(x, py*1.34 - 0.3));
        float ph = atan(py - 0.24, x);
        float petal = 0.325 + 0.109*sin(ph*5.0 + t);
        c += coral*bell((pole - petal)/0.061)*(0.44 + 0.3*sin(ph*15.0 + t));
        c += vec3(1.0, 0.32, 0.086)*0.41*bell(pole/0.39)*(0.83 + 0.23*pulse);
    }
    return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 p = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float t = iTime + 0.25;
    p *= rot(0.065*sin(t*0.71));
    float h = 0.55 + p.y;
    float a = (p.x + 0.32)/(1.4 - p.y);
    float rays = noise(vec2(18.0*a - 0.38*t, 0.24*t)) + 0.47*noise(vec2(66.0*a + 0.28*t, 0.22*t))
        + 0.19*noise(vec2(177.0*a, 0.2*t));
    vec3 c = vec3(0.0002, 0.001, 0.004) + vec3(0.001, 0.053, 0.104)*h*h;
    c += vec3(0.005, 0.123, 0.183)*pow(max(0.0, h), 2.23)*rays*rays*bell((p.x + 0.47)*1.77);
    for (int i = 0; i < 7; i++) {
        float j = float(i);
        vec2 q = p*(11.0 + j*10.0) + vec2(0.084*t, -(0.24 + 0.12*j)*t) + 77.0*j;
        vec2 k = floor(q);
        vec2 z = fract(q) - 0.16 - 0.68*vec2(hash(k), hash(k - 18.0));
        float b = 0.019 + 0.067*bell(j/0.8);
        float l = length(z);
        c += mix(blue, vec3(0.44, 0.95, 1.0), hash(k + 1.0))*pow(hash(k + 2.0), 7.0)*(0.06
            + 0.044*cos(j + t*2.47))*(bell(l/b) + 0.11*bell(l/0.14));
    }
    for (int i = 0; i < 7; i++) {
        float j = float(i);
        float size = 0.053 + 0.046*fract(j*0.618);
        float x = mix(-0.89, 0.92, fract(0.178 + 0.344*j + 0.083*j*j));
        float y = -0.83 + mod(0.9*fract(0.64*j + 0.97) + (0.094 + 0.026*sin(j))*t, 1.83);
        vec2 q = p - vec2(x + 0.166*sin(0.56*t + j*75.0) + 0.13, y + 0.042*sin(t*2.0 + j));
        q *= rot(-0.3 + 0.38*sin(0.52*t + j*17.0));
        if (abs(q.x) < size*2.1 && q.y < size*1.3 && q.y > -size*4.0)
            c += body(q/size, t*0.81 + 17.0*j, size, 0.23, 0.03, mix(blue, green, 0.3))*(0.19
                + 0.14*sin(j));
    }
    float drift = cameraTime();
    float s = 0.196 + 0.092*smoothstep(0.0, 6.2, drift);
    vec2 center = vec2(0.29 - 0.094*drift, -0.139 + 0.059*drift + 0.036*sin(t*3.64));
    vec2 uv = (p - center)/s;
    uv *= rot(-0.31 + 0.18*sin(0.9*t));
    c += body(uv, t, s, 0.22 + 0.14*sin(t*0.97), 0.0027, mix(blue, green, 0.55));
    vec2 b = p - vec2(0.946 - 0.035*drift, -0.66 + 0.14*drift);
    b *= rot(0.25);
    c += body(b/0.36, t + 1.0, 0.36, 0.16, 0.025, blue)*0.43;
    c *= 1.31 - 0.76*dot(p, p);
    fragColor = vec4(pow(1.0 - exp(-1.57*max(c, 0.0)), vec3(0.49)), 1.0);
}
