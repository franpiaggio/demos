float cameraTime() {
    float u = 6.5 - abs(mod(iTime + 0.25, 13.0) - 6.5);
    float easeIn = max(0.0, 0.25 - u);
    float easeOut = max(0.0, u - 6.25);
    return u + easeIn*easeIn - easeOut*easeOut;
}

const float PI = 3.141592654, TAU = 6.283185307, K = 0.57735026919;

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

mat2 rot(float a) {
    float s = sin(a), c = cos(a);
    return mat2(c, s, -s, c);
}

// u = 1/r. Integrate u'' = u*(u/sqrt(3) - 1) in the orbital plane.
vec2 orbit(vec2 state, float angle) {
    float h = angle*0.1, x = state.x, v = state.y;
    for (int i = 0; i < 10; ++i) {
        float a = x*(K*x - 1.0), d = 2.0*K*x - 1.0;
        float j = d*v, k = d*a + 2.0*K*v*v, l = d*j + 6.0*K*a*v, m = d*k + K*(6.0*a*a + 8.0*v*j);
        x = clamp(x + h*(v + h*(a*0.5 + h*(j/6.0 + h*(k/24.0 + h*(l/120.0 + h*m/720.0))))), -4.0, 3.0);
        v = clamp(v + h*(a + h*(j*0.5 + h*(k/6.0 + h*(l/24.0 + h*m/120.0)))), -30.0, 30.0);
    }
    return vec2(x, v);
}

float diskHash(ivec2 p, int period) {
    uint k = uint(p.x & (period - 1))*0x9E3779B1u + uint(p.y)*0x85EBCA77u;
    k = (k ^ (k >> 16u))*0x7FEB352Du;
    k = (k ^ (k >> 15u))*0x846CA68Bu;
    return float(k ^ (k >> 16u))*2.328306437e-10;
}

float nebula(vec2 p, int period) {
    ivec2 i = ivec2(floor(p));
    vec2 f = fract(p);
    f = f*f*(3.0 - 2.0*f);
    return mix(mix(diskHash(i, period), diskHash(i + ivec2(1, 0), period), f.x),
        mix(diskHash(i + ivec2(0, 1), period), diskHash(i + ivec2(1), period), f.x), f.y) - 0.5;
}

float dust(vec2 p, int k) {
    return nebula(p, k) + 0.48*nebula(p*2.0 + 3.7, k*2) + 0.23*nebula(p*4.0 - 8.1, k*4)
        + 0.13*nebula(p*8.0 + 17.6, k*8);
}

vec3 sparks(vec2 p, int period, float scale, float threshold) {
    ivec2 i = ivec2(floor(p));
    float s = diskHash(i, period);
    if (s < threshold) return vec3(0);
    s = (s - threshold)/(1.0 - threshold);
    vec2 uv = fract(p) - 0.14 - 0.72*vec2(diskHash(i + 359, period), diskHash(i - 211, period));
    float a = diskHash(i + 41, period);
    vec3 tint = mix(vec3(1.0, 0.566, 0.29), vec3(0.36, 0.666, 1.0), a);
    float l = dot(uv, uv)/max(0.00001, scale*scale);
    return tint*(exp(-l) + 0.055*exp(-0.085*l))*(0.14 + 3.3*s*s*s*s);
}

vec3 stars(vec3 ray, float b) {
    vec2 q = vec2(atan(ray.x, ray.z), asin(clamp(ray.y, -1.0, 1.0)))/TAU;
    float d = dot(ray, normalize(vec3(0.49, 0.83, -0.21)));
    float a = dust(q*32.0, 32), gas = abs(d + 0.16*a);
    float lane = exp(-6.0*gas);
    float wisps = exp(3.6*a + nebula(q*256.0, 256));
    vec3 col = mix(vec3(0.024, 0.009, 0.007), vec3(0.003, 0.014, 0.049), smoothstep(-0.4, 0.2, d));
    col *= lane*wisps*(0.14 + smoothstep(0.0, 0.15, gas));
    float mask = smoothstep(1.05, 1.8, b);
    col += mask*(0.055 + 0.24*lane)*sparks(q*1024.0, 1024, 0.110, 0.70);
    col += mask*0.09*sparks(q*512.0, 512, 0.059, 0.84);
    col += mask*0.4*sparks(q*256.0, 256, 0.035, 0.925);
    return col;
}

vec4 plasma(float radius, float angle, float doppler, float time, float footprint) {
    float r = clamp(radius, 1.03, 7.5);
    float kepler = 1.0/(r*sqrt(r));
    float phase = angle/TAU + 0.14*time*kepler + 0.009*sin(4.0*r + time*0.5);
    vec2 p = vec2(16.0*phase + 1.9*log(r), r*4.0 - 0.22*time);
    float tide = dust(p, 16);
    float flow = nebula(2.0*p + vec2(tide, -0.6*tide), 32);
    float rr = r + 0.094*tide + 0.029*flow;
    float heat = smoothstep(1.073, 1.33, rr)*exp(-0.82*max(0.0, rr - 1.33));
    heat *= 1.0 - smoothstep(3.8, 5.35, rr + 0.36*tide);
    vec2 q = vec2(64.0*phase + 0.8*tide, rr*18.0 + flow*0.6);
    float braid = dust(q, 64);
    float tracer = nebula(vec2(q.x*2.0, q.y*2.0) + 1.36*braid, 128);
    float thin = nebula(vec2(32.0*phase, rr*103.0 + tide*2.0), 32);
    float wave = exp(-7.0*abs(braid + 0.39*flow));
    float detail = 1.0 - smoothstep(0.002, 0.04, footprint);
    float floc = exp2(1.25*tide + 0.82*flow + detail*(1.87*braid + 0.83*tracer + 0.93*thin));
    floc *= 0.58 + 1.12*wave*detail;
    float density = heat*(0.13 + floc);
    float shift = clamp(doppler*sqrt(1.35/r), -1.0, 1.0);
    float temp = sat(0.031 + 0.56*heat + 0.33*shift + 0.35*tide + 0.22*braid);
    vec3 tint = mix(vec3(0.69, 0.036, 0.006), vec3(1.0, 0.322, 0.054), smoothstep(0.0, 0.52, temp));
    tint = mix(tint, vec3(1.0, 0.75, 0.43), smoothstep(0.36, 0.81, temp));
    tint = mix(tint, vec3(0.33, 0.64, 1.0), smoothstep(0.73, 1.0, temp));
    float amp = exp2(1.23*shift)*heat*(0.112 + 1.15*density*density);
    return vec4(tint*amp, 1.0 - exp(-3.9*density));
}

vec4 corona(vec2 state, float angle, float doppler, float time, float footprint, float sinTilt,
    float azRate, float h) {
    float dt = -h/sinTilt;
    float inverse = state.x + dt*(state.y + 0.5*dt*state.x*(K*state.x - 1.0));
    if (inverse < 0.18 || inverse > 0.985) return vec4(0.0);
    float r = 1.0/inverse, az = angle + dt*azRate;
    float omega = 1.0/(r*sqrt(r));
    float ph = az/TAU + 0.135*time*omega + 0.008*sin(4.0*r + 0.52*time);
    vec2 p = vec2(ph*32.0 + 2.7*log(r) + 7.0*h, r*9.0 - 0.36*time + 21.0*h);
    float curl = dust(p, 32);
    vec2 q = vec2(p.x*2.0 + curl, p.y*2.9 + 1.7*curl);
    float filament = nebula(q, 64) + 0.48*nebula(2.0*q + 0.5, 128);
    float v = exp(-abs(4.9*filament))*exp2(3.4*curl);
    float wind = exp(-0.84*max(0.0, r - 1.47))*smoothstep(1.04, 1.44, r + 0.076*curl)*(1.0
        - smoothstep(4.0, 5.22, r));
    float heat = sat(0.06 + 0.47*wind + 0.3*doppler + 0.47*curl);
    vec3 tint = mix(vec3(0.75, 0.054, 0.013), vec3(1.0, 0.48, 0.116), smoothstep(0.11, 0.57, heat));
    tint = mix(tint, vec3(0.37, 0.73, 1.0), smoothstep(0.57, 1.0, heat));
    float alpha = wind*mix(0.38, v, 1.0 - smoothstep(0.008, 0.069, footprint));
    return vec4(tint*alpha*(0.08 + 0.88*wind*wind)*exp2(doppler), 1.0 - exp(-0.51*alpha));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = iTime + 0.25, u = cameraTime()/6.5;
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float roll = mix(-0.392, 0.255, u);
    vec2 p = rot(roll)*(uv + vec2(mix(0.10, -0.12, u), 0.024 - 0.056*u));
    float radial = max(0.00001, length(p)), focal = 1.33;
    float R = mix(6.66, 4.58, u), inc = 0.147 + 0.132*u;
    float yaw = -0.32 + 0.36*u;
    vec3 observer = vec3(sin(yaw)*cos(inc), sin(inc), cos(yaw)*cos(inc));
    vec3 right = vec3(cos(yaw), 0.0, -sin(yaw)), up = cross(observer, right);
    vec3 axis = (p.x*right + p.y*up)/radial;
    float f = sqrt(1.0 - 2.0*K/(3.0*R));
    float b = R*radial/(f*sqrt(focal*focal + radial*radial));
    float theta = atan(observer.y, -axis.y);
    vec3 point = cos(theta)*observer + sin(theta)*axis;
    vec2 state = orbit(vec2(1.0/R, min(30.0, f*focal/(radial*R))), theta);
    float r = 1.0/max(0.112, state.x);
    float footprint = fwidth(r);
    float invWidth = length(vec2(dFdx(state.x), dFdy(state.x)))*iResolution.y;
    float spin = atan(point.z, point.x);
    float D = -dot(cross(point, vec3(0, 1, 0)), observer);
    float px = R/(focal*iResolution.y);
    vec3 color = vec3(0.0);
    if (b > 1.0001) {
        float x = 1.0 - 1.0/b;
        float bend = -log(x) + (-0.4 + 0.17*x)/b;
        float a = PI + bend - atan(radial, focal);
        vec3 ray = observer*cos(a) + axis*sin(a);
        color = stars(ray, b);
    }
    if (b > 0.998 && b < 2.35) {
        vec2 next = orbit(state, PI);
        float r2 = 1.0/max(0.112, next.x);
        if (r2 > 1.05 && r2 < 5.7) {
            vec4 disk = plasma(r2, spin + PI, D, t - 1.3, 0.045);
            color = color*(1.0 - disk.w) + disk.xyz*0.88;
        }
    }
    float ring = abs(b - 1.0);
    float side = sat(0.5 - 0.5*p.x/radial);
    vec3 halo = mix(vec3(1.0, 0.201, 0.036), vec3(1.0, 0.62, 0.35), side);
    color += halo*(0.2 + 1.4*side)*(3.3*exp(-ring/max(0.002, px*0.58)) + 0.23*exp(-ring*42.0)
        + 0.025*exp(-ring*7.0));
    float sinTilt = length(vec2(observer.y, axis.y));
    float azRate = dot(cross(axis, observer), vec3(0.0, 1.0, 0.0));
    if (state.x > -0.16 && state.x < 1.82) {
        vec4 haze = corona(state, spin, D, t, footprint, sinTilt, azRate, -0.021);
        color = color*(1.0 - haze.w) + haze.xyz*0.68;
    }
    if (r > 1.025 && r < 5.7) {
        vec4 disk = plasma(r, spin, D, t, footprint);
        color = color*(1.0 - disk.w) + disk.xyz;
    }
    if (state.x > -0.16 && state.x < 1.82) {
        vec4 haze = corona(state, spin, D, t, footprint, sinTilt, azRate, 0.022);
        color = color*(1.0 - haze.w) + haze.xyz*0.95;
        vec4 wisp = corona(state, spin, D, t, footprint, sinTilt, azRate, 0.043);
        color = color*(1.0 - 0.32*wisp.w) + wisp.xyz*0.31;
    }
    float center = abs(state.x - 0.69)/clamp(invWidth, 1.05, 7.5);
    color += halo*(0.014 + 0.16*side)*exp(-23.0*center)*smoothstep(-0.42, 0.49, state.x)*(1.0
        - smoothstep(0.69, 1.17, state.x))*smoothstep(0.2, 0.5, b);
    vec2 flare = rot(-roll)*(p + vec2(1.47*focal/R, 0.014));
    float glint = exp(-171.0*abs(flare.y) - 5.7*abs(flare.x));
    color += vec3(0.19, 0.091, 0.043)*glint + vec3(0.127, 0.062, 0.022)*exp(-13.0*length(flare));
    color *= max(0.35, 1.0 - 0.57*dot(uv, uv));
    color = pow(1.0 - exp(-color), vec3(0.465));
    fragColor = vec4(color, 1.0);
}
