float cameraTime() {
    float u = 6.5 - abs(mod(iTime + 0.25, 13.0) - 6.5);
    float easeIn = max(0.0, 0.25 - u);
    float easeOut = max(0.0, u - 6.25);
    return u + easeIn*easeIn - easeOut*easeOut;
}

mat2 turn(float a) {
    float s = sin(a), c = cos(a);
    return mat2(c, s, -s, c);
}

uvec4 hash4(uvec4 n) {
    n ^= n >> 16u;
    n *= 0x7feb352du;
    n ^= n >> 15u;
    n *= 0x846ca68bu;
    return n ^ (n >> 16u);
}

float noise3d(vec3 p) {
    vec3 z = floor(p), f = p - z;
    f = f*f*(3.0 - 2.0*f);
    uvec3 k = uvec3(ivec3(z))*uvec3(0x1f123bb5u, 0x5f356495u, 0xa55167adu);
    uvec4 b = k.x + k.y + k.z + uvec4(0u, 0x1f123bb5u, 0x5f356495u, 0x7e47a04au);
    vec4 n = mix(vec4(hash4(b)), vec4(hash4(b + 0xa55167adu)), f.z)*(2.0/4294967296.0) - 1.0;
    return dot(mix(n.xy, n.zw, f.y), vec2(1.0 - f.x, f.x));
}

const mat3 twist = mat3(0.0, 0.8, 0.6, -0.8, 0.36, -0.48, -0.6, -0.48, 0.64);
const mat3 octave = twist*2.074;

vec3 stars(vec2 p, float s, float px) {
    vec2 q = p*s;
    uvec2 cell = uvec2(ivec2(floor(q)));
    vec4 rnd = vec4(hash4(cell.x*0x1f123bb5u + cell.y*0x5f356495u
        + uvec4(17u, 17293u, 472u, 4901u)))/4294967296.0;
    vec2 u = fract(q) - 0.5 - (rnd.xy - 0.5)*0.76;
    float w = 0.012 + 0.022*rnd.z;
    float aa = px*s*0.57;
    float d = dot(u, u)/(w*w + aa*aa);
    vec3 tint = mix(vec3(0.27, 0.52, 1.4), vec3(1.0, 0.49, 0.25), rnd.w*rnd.w);
    return tint*(exp2(-d) + 0.028*exp2(-0.053*d))*(w*w/(w*w + aa*aa))*pow(rnd.z, 8.0)*1.9;
}

float skyDust(vec3 p) {
    float n = 0.0, k = 0.54;
    for (int i = 0; i < 6; i++) {
        n += noise3d(p)*k;
        k *= 0.61;
        p = octave*p;
    }
    return n;
}

vec3 streamers(vec2 u, float age, float px) {
    float a = atan(u.y, u.x + 1.e-7)*0.159154943 + 0.5;
    float r = length(u);
    vec3 sum = vec3(0.0);
    for (int j = 0; j < 4; j++) {
        float N = 374.0 + float(j)*133.0;
        float id = floor(a*N);
        vec4 k = vec4(hash4(uint(id) + uint(j)*2973u + uvec4(34u, 902u, 1590u, 2149u)))/4294967296.0;
        float v = (fract(a*N) - 0.5 - 0.65*(k.x - 0.5))*6.2831853*r/N;
        float head = 0.065 + 1.67*k.y + 0.064*age*(k.z - 0.5);
        float d = (head - r)/(0.095 + 0.49*k.w);
        float w = 0.00048 + k.z*0.00074;
        float light = exp2(-max(0.0, d)*4.0 - max(0.0, -d)*125.0);
        light *= exp2(-v*v/(w*w + px*px*0.65))*w/(w + 0.45*px);
        sum += light*(0.22 + 1.86*pow(k.z, 6.0))*mix(vec3(1.0, 0.32, 0.09), vec3(0.2, 0.71, 1.4), k.w);
    }
    return sum;
}

// Integrate back to front so dust only dims the gas behind it.
vec3 remnant(vec2 u, float age, vec3 sky, float detail) {
    vec3 col = sky;
    float a = age*0.2;
    mat2 spin = turn(-0.47 + 0.107*age);
    mat2 orbit = turn(0.39 - 0.183*age);
    vec2 h = spin*u;
    h.y *= 1.25;
    h.x *= 0.91;
    const int steps = 22;
    for (int i = 0; i < steps; i++) {
        float z = (float(i) - 10.5)*0.135;
        vec3 p = vec3(h*(1.0 - 0.135*z), z);
        p.yz = orbit*p.yz;
        float r = length(p);
        if (r > 1.56) continue;
        vec3 x = p*2.4 + vec3(0.0, 0.0, a*0.65);
        vec3 wind = vec3(noise3d(x), noise3d(x.zxy + 3.74), noise3d(x.yzx - 2.0));
        vec3 q = (p + 0.188*wind)*3.28 + vec3(1.0, -a, 0.53*a);
        float broad = noise3d(q);
        q = octave*q;
        float mid = noise3d(q);
        q = octave*q + 0.96*broad;
        float fine = noise3d(q);
        q = octave*q + 1.12*mid;
        float fine2 = noise3d(q);
        float grit = noise3d(octave*q + 1.12*fine);
        float grain = noise3d(octave*octave*q - 1.47*fine2)*detail;
        grit *= 0.51 + 0.49*detail;
        float f = broad + 0.67*mid + 0.44*fine + 0.26*fine2 + 0.172*grit + 0.089*grain;
        float wave = length(p + 0.185*wind) - 0.914 - 0.16*f - 0.047*wind.x;
        float d = abs(wave);
        float shell = exp2(-d*20.0) + mix(1.14, 2.31, detail)*exp2(-d*mix(45.0, 93.0, detail));
        float interior = exp2(-abs(wave + 0.22)*11.0);
        float mixIon = 0.451 + 0.42*(wind.z + wind.y) + 0.22*f - 0.29*p.y + 0.41*wave;
        vec3 fire = mix(vec3(1.69, 0.031, 0.008), vec3(2.25, 0.93, 0.088), smoothstep(-0.33, 0.73, f));
        vec3 gas = mix(vec3(0.077, 0.08, 1.24), vec3(0.064, 1.48, 2.4), smoothstep(-0.77, 0.62, f));
        vec3 tint = mix(fire, gas, smoothstep(0.29, 0.67, mixIon)*smoothstep(-0.1, 0.5, age));
        float wisps = exp2(2.01*f + 1.42*wind.z + 0.95*fine2 + 0.72*grit + 0.57*grain);
        float filaments = exp2(-abs(f + 0.55*wind.x)*16.0);
        float fade = 1.0 - smoothstep(1.28, 1.56, r);
        float density = (shell*(0.135 + filaments*1.38) + interior*0.042)*wisps*fade;
        float dust = interior*max(0.0, 0.57 - f - 0.41*wind.x)*fade;
        col *= exp2(-vec3(0.83, 0.99, 1.08)*dust);
        col += tint*density*0.297 + vec3(0.012, 0.027, 0.086)*interior*0.18*fade;
    }
    return col;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float t = mod((iTime + 0.25) + 1.0, 10.0) - 1.0;
    float orbitTime = cameraTime();
    float age = t - 1.0;
    float dt = max(age, 0.0);
    float px = 1.0/iResolution.y;
    float shock = exp(-6.74*abs(age));
    float scale = 0.238 - 0.187*smoothstep(-1.0, 0.0, age) + 0.208*(1.0 - exp(-1.79*dt)) + 0.068*dt;
    vec2 center = vec2(-0.038 + 0.061*sin(0.85*t), 0.031*cos(0.83*t));
    vec2 p = turn(0.052*t)*(uv - center);
    float r = length(p);
    vec2 u = p/scale;
    vec2 skyUV = turn(0.026*orbitTime)*uv*(1.0 - 0.015*orbitTime);
    float neb = skyDust(vec3(skyUV*3.48, 3.2));
    vec3 sky = vec3(0.00082, 0.0012, 0.0047) + vec3(0.014, 0.022, 0.075)*pow(max(0.0, neb + 0.68), 3.0);
    sky += stars(skyUV, 64.0, px) + stars(skyUV + 0.75, 153.0, px);
    float echoRange = length(p*vec2(0.82, 1.12))*(1.0 + 0.36*neb);
    float echo = echoRange - (0.15 + 0.72*dt);
    float edge = exp2(-abs(echo)*43.0) + 0.37*exp2(-abs(echo)*8.0);
    float ion = pow(max(0.0, neb + 0.97), 2.0);
    sky += mix(vec3(0.78, 0.145, 0.068), vec3(0.067, 0.37, 1.12),
        smoothstep(-0.46, 0.28, neb))*ion*edge*smoothstep(0.0, 0.13, age)*exp(-1.34*dt)*0.56;
    vec3 c = sky;
    if (length(u) < 1.92) c = remnant(u, age, sky, smoothstep(56.0, 286.0, scale/px));
    float outrun = 1.0 + 0.133*(1.0 - exp(-8.4*dt))*exp(-0.59*dt)/scale;
    c += streamers(u/outrun, age, px/(scale*outrun))*(0.027 + shock
        + smoothstep(-0.04, 0.23, age)*(0.19 + 0.58*exp(-1.24*dt)));
    float star = exp(-max(age, 0.0)*0.65);
    float d = r/(0.084 + 0.60*shock + 0.009*dt);
    c += mix(vec3(1.5, 0.15, 0.031), vec3(0.34, 0.71, 1.64), smoothstep(-0.25, 0.03, age))*(star*0.47
        + 1.81*shock + 0.043)*exp2(-3.66*d)/(d*d + 0.018);
    float line = abs(uv.y - center.y + 0.032*(uv.x - center.x));
    c += vec3(0.34, 0.59, 1.0)*(star*0.24 + shock*17.0 + 0.017)*exp2(-r*4.4)*(exp2(-line*713.0)
        + 0.17*exp2(-line*75.0));
    vec2 crosshair = turn(0.41)*p;
    float ray = min(abs(crosshair.x), abs(crosshair.y));
    c += vec3(0.23, 0.47, 1.3)*(0.081 + 1.5*shock)*exp2(-ray*310.0 - r*11.4);
    c = mix(sky, c, smoothstep(-1.0, 0.0, t)*(1.0 - smoothstep(6.26, 8.98, t)));
    c += stars(turn(0.051*orbitTime)*uv*(1.0 - 0.058*orbitTime), 26.0, px)*0.68;
    c *= max(0.15, 1.0 - 0.49*dot(uv, uv));
    c = pow(c/(1.0 + c), vec3(0.51));
    fragColor = vec4(c, 1.0);
}
