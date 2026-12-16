float cameraTime() {
    float u = 6.5 - abs(mod(iTime + 0.25, 13.0) - 6.5);
    float easeIn = max(0.0, 0.25 - u);
    float easeOut = max(0.0, u - 6.25);
    return u + easeIn*easeIn - easeOut*easeOut;
}

const float PI = 3.14159265;

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float bell(float x) {
    return exp2(-x*x);
}

float sq(float x) {
    return x*x;
}

mat2 rot(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float hash(vec2 p) {
    uvec2 v = uvec2(ivec2(p));
    uint k = v.x*179427103u + v.y*374761393u;
    k = (k ^ (k >> 16))*2246822519u;
    k = (k ^ (k >> 13))*3266489917u;
    return float(k ^ (k >> 16))*2.32830644e-10;
}

float valueNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f*f*(3.0 - 2.0*f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + 1.0), f.x),
        f.y);
}

vec3 lightDir;
vec3 violet = vec3(0.37, 0.087, 0.83), ice = vec3(0.094, 0.69, 1.0), apricot = vec3(1.0, 0.43, 0.18);

vec3 sky(vec3 d) {
    float s = dot(d, lightDir);
    float a = d.x + 0.28*d.z;
    float y = d.y + 0.24;
    vec3 c = vec3(0.00075, 0.0012, 0.0043);
    c += ice*0.051*bell((y - 0.13)/0.31)*bell((a + 0.61)/0.57);
    c += violet*0.041*bell(y/0.29);
    c += vec3(0.033, 0.103, 0.27)*pow(sat(d.y), 3.0);
    c += apricot*0.42*pow(sat(s), 15.0) + vec3(1.0, 0.85, 0.74)*4.0*pow(sat(s), 342.0);
    c += vec3(2.4, 2.5, 2.9)*bell((d.y - 0.56)/0.055)*smoothstep(-0.2, 0.85, a);
    c += vec3(1.52, 0.62, 0.22)*bell((a - 0.24)/0.032)*sat(0.5 - y);
    c += vec3(0.067, 0.56, 1.15)*bell((a + 0.75)/0.096);
    c += vec3(0.093, 0.26, 0.68)*bell(d.y/0.041);
    return c;
}

// Keep both faces for the exit refraction.
struct Slab {
    float lo;
    float hi;
    vec3 n;
    vec3 farN;
};

void plane(inout Slab h, vec3 o, vec3 d, vec3 n, float b) {
    float s = dot(d, n);
    float t = (b - dot(n, o))/s;
    if (s < 0.0) {
        if (t > h.lo) {
            h.lo = t;
            h.n = n;
        }
    } else if (t < h.hi) {
        h.hi = t;
        h.farN = n;
    }
}

Slab facets(vec3 p, vec3 d, float height) {
    Slab h = Slab(-1e4, 1e4, vec3(0), vec3(0));
    vec2 a = vec2(1.0, 0.0);
    for (int k = 0; k < 6; k++) {
        vec3 N = vec3(a.x, 0.0, a.y);
        plane(h, p, d, N, 1.0);
        vec3 e = vec3(a.x*0.80, 0.6, a.y*0.80);
        plane(h, p, d, e, 0.6*height + 0.44);
        plane(h, p, d, vec3(a.x*0.611, -0.792, a.y*0.611), height*0.587 + 0.4);
        a = mat2(0.5, 0.8660254, -0.8660254, 0.5)*a;
    }
    return h;
}

mat3 frame(float theta, float tilt, float twist) {
    vec3 u = vec3(cos(theta), 0.0, sin(theta));
    vec3 v = vec3(0, 1, 0), w = cross(u, v);
    vec3 a = u*cos(tilt) - v*sin(tilt);
    vec3 b = u*sin(tilt) + v*cos(tilt);
    return mat3(a*cos(twist) - w*sin(twist), b, w*cos(twist) + a*sin(twist));
}

vec3 prism(vec3 o, vec3 d, vec3 n, mat3 F, float len, float seed) {
    vec3 V = reflect(d, n);
    float facing = sat(dot(n, -d));
    float fres = 0.052 + 0.94*pow(1.0 - facing, 5.0);
    float caustic = dot(F*V, lightDir);
    vec3 reflective = sky(F*V) + vec3(5.0, 4.0, 3.0)*pow(sat(caustic), 138.0);
    vec3 dye = mix(vec3(0.39, 0.136, 0.023), vec3(0.095, 0.24, 0.25), seed);
    vec3 power = vec3(1.0);
    vec3 light = vec3(0.0);
    vec3 ray = refract(d, n, 0.679);
    vec3 pt = o + 0.00021*ray;
    for (int i = 0; i < 5; i++) {
        Slab h = facets(pt, ray, len);
        if (h.hi <= 0.000001 || h.hi > 20.0) break;
        float path = h.hi;
        pt += ray*path;
        vec3 k = normalize(h.farN);
        power *= exp(-dye*path);
        float costheta = dot(ray, k);
        vec3 tr = refract(ray, -k, 1.473);
        vec3 refl = reflect(ray, k);
        vec3 radiance = sky(F*refl);
        vec3 transmitted = sky(F*tr);
        float ref = sat(1.0 - costheta);
        float T = step(0.5, length(tr))*(0.96 - 0.76*pow(ref, 3.0));
        float rough = valueNoise(pt.xz*14.0 + pt.y);
        float strata = bell(sin(pt.y*47.0 + rough*0.8)/0.24)*0.11 + 0.092;
        float crack = abs(valueNoise(pt.xy*2.17 + 37.0*seed + pt.z) - 0.51);
        float inclusions = bell(crack/0.024)*rough;
        vec3 sheen = 0.5 + 0.5*cos(vec3(1.0, 3.1, 4.8) + 6.0*costheta + seed*13.0 + pt.y*0.5);
        light += power*(T*transmitted + (0.19 + strata)*radiance)*(0.69 + 0.67*sheen);
        light += power*(0.005*ice + vec3(0.021, 0.048, 0.092)*inclusions + 0.002*rough);
        power *= 0.87*(1.0 - T);
        ray = refl;
        pt += 0.00018*ray;
        if (T > 0.72) break;
    }
    vec2 a = vec2(1.0, 0.0);
    float rim = 0.0;
    for (int j = 0; j < 6; j++) {
        float b = dot(a, o.xz);
        rim += bell((1.0 - b)/0.021) + bell((0.6*(len - o.y) + 0.44 - 0.8*b)/0.025)
            + bell((len*0.587 + 0.4 + 0.792*o.y - 0.611*b)/0.026);
        a = mat2(0.5, 0.8660254, -0.8660254, 0.5)*a;
    }
    float stria = 0.973 + 0.027*sin(o.y*221.0 + valueNoise(o.xz*91.0)*1.39);
    float etch = valueNoise(o.xz*9.0 + o.y*2.1) + 0.54*valueNoise(o.xz*18.0 + 0.3*o.y)
        + 0.32*valueNoise(o.xz*48.0 + o.y*5.1) + 0.14*valueNoise(o.xz*91.0 + o.y);
    float frac = o.y + 0.38*etch + 0.19*o.x + 0.31*o.z;
    float veins = bell((abs(fract(frac*0.88) - 0.5))/0.021);
    float grain = pow(abs(sin(frac*21.0 + 0.1*o.z)), 19.0);
    float frost = smoothstep(1.0, 1.84, etch);
    vec3 radiance = mix(light*stria*(0.53 + 0.25*etch), reflective, fres);
    radiance += vec3(0.45, 0.72, 1.0)*(frost*0.051 + grain*0.037);
    radiance += vec3(1.34, 0.65, 0.18)*veins*frost*(0.56 + 0.99*sat(caustic));
    radiance += vec3(0.48, 0.87, 1.0)*0.083*bell((o.y - len*0.63)/0.34);
    radiance += vec3(0.71, 0.91, 1.16)*max(0.0, rim - 1.0)*(0.059 + 0.72*sat(caustic));
    return radiance;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = iTime + 0.25;
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float a = 0.61*t - 0.49;
    float radius = 5.05 + 0.37*sin(1.24*t) - 2.3*smoothstep(4.45, 6.66, cameraTime());
    vec3 eye = vec3(radius*sin(a), 1.16 + 1.37*cos(0.83*t), radius*cos(a));
    vec3 front = normalize(vec3(0.0, 0.38 + 0.23*sin(t*0.92), 0.0) - eye);
    vec3 right = normalize(cross(front, vec3(0.0, 1.0, 0.0)));
    vec3 up = cross(right, front);
    vec2 s = rot(0.15*sin(0.81*t + 0.43))*uv;
    vec3 rd = normalize(right*s.x + up*s.y + front*1.13);
    lightDir = normalize(vec3(-0.54, 0.33, -1.0));
    float nearD = 44.0;
    vec3 bestP = vec3(0.0), bestN = vec3(0.0);
    mat3 basis = mat3(1.0);
    float H = 0.0, color = 0.0;
    for (int i = 0; i < 56; i++) {
        float j = float(i);
        float h = hash(vec2(j, 17.0));
        float s1 = hash(vec2(j, 8.0));
        float b = 2.39996*j;
        float f = pow(j/56.0, 0.64);
        float r = 0.055 + f*2.68;
        vec3 centre = vec3(cos(b)*r, 0.18 - 0.87*f + 0.35*h + 0.11*sin(t*1.43 + j), sin(b)*r);
        float W = (0.131 + 0.367*h)*(1.09 - 0.68*f);
        float L = 3.1 + 1.95*s1;
        float open = smoothstep(0.5, 4.02, t - 0.47*f);
        float tilt = (0.06 + 1.17*f)*(0.54 + 0.86*open) + 0.19*sin(b + 0.81*t);
        centre.y -= 0.74 - 0.92*open;
        centre.xz *= 0.55 + 0.56*open;
        if (i > 34) {
            centre.y += 0.47*sin(t*0.96 + b)*open;
            W *= 0.63;
            tilt += 0.55*t*h;
        }
        if (i == 0) {
            W = 0.488;
            L = 4.27;
            centre.y = 0.14;
        }
        vec3 offset = eye - centre;
        float dotR = dot(rd, offset);
        if (dot(offset, offset) - dotR*dotR > sq(W*(L + 0.81))) continue;
        mat3 F = frame(b, tilt, 0.37*t + b);
        vec3 p = offset*F/W, d = rd*F;
        Slab hit = facets(p, d, L);
        if (hit.lo > 0.0 && hit.lo < hit.hi && hit.lo*W < nearD) {
            nearD = hit.lo*W;
            basis = F;
            bestP = p + d*hit.lo;
            bestN = hit.n;
            H = L;
            color = h;
        }
    }
    vec3 C = sky(rd)*0.19;
    vec2 back = uv*rot(a*0.29);
    float noiseFog = valueNoise(back*4.1 + t*0.17) + 0.62*valueNoise(back*8.21 - 0.27*t)
        + 0.32*valueNoise(back*18.0 + 11.0);
    C += mix(violet, ice, 0.57 + 0.39*cos(4.0*rd.y + 2.0*rd.x))*0.021*pow(noiseFog,
        3.0)*bell((rd.y + 0.07)/0.51);
    if (nearD < 40.0) {
        C = prism(bestP, rd*basis, normalize(bestN), basis, H, color);
        C = mix(C, sky(rd)*0.29, smoothstep(4.0, 11.0, nearD)*0.48);
    }
    for (int j = 0; j < 6; j++) {
        float k = float(j);
        vec2 q = (back + vec2(0.111*t, -0.064*t)*(1.0 - k*0.11))*(7.0 + k*8.0) + 64.0*k;
        vec2 id = floor(q);
        vec2 m = fract(q) - 0.22 - 0.56*vec2(hash(id), hash(id + 29.0));
        float size = 0.013 + 0.069*bell(k*0.89);
        float mag = 0.32*pow(hash(id + 9.0), 11.0)*(0.56 + 0.45*sin(hash(id)*77.0 + 2.0*t));
        C += mix(ice, apricot, 0.56 + 0.44*sin(k))*mag*(0.14*bell(length(m)/0.16)
            + bell(length(m)/size)*0.039/size);
    }
    C *= 0.92 - 0.64*dot(uv, uv);
    C = clamp(C*(2.51*C + 0.03)/(C*(2.43*C + 0.59) + 0.14), 0.0, 1.0);
    fragColor = vec4(pow(C, vec3(0.465)), 1.0);
}
