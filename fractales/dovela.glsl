// Dovela
// @render time=0.0
#define DEBUG_MODE 0 // 0 final | 1 depth | 2 normals | 3 fold | 4 steps | 5 occlusion | 6 key
#define AA 1

/*
MIT License

Copyright (c) 2026 gokayfem

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/
// ---- GLSL library: common ----
// 2D rotation matrix. `rot2(a) * v` rotates v counter-clockwise by a radians. (cos, sin) is renormalized because GLSL ES leaves trig precision undefined: on SwiftShader and some mobile GPUs a raw cos/sin pair is far enough from unit length that rotations stop preserving distances.
mat2 rot2(float a) {
    vec2 cs = normalize(vec2(cos(a), sin(a)));
    return mat2(cs.x, cs.y, -cs.y, cs.x);
}

// ---- GLSL library: hash ----
// 3D integer hash, three decorrelated outputs.
uvec3 pcg3d(uvec3 v) {
    v = v * 1664525u + 1013904223u;
    v.x += v.y * v.z;
    v.y += v.z * v.x;
    v.z += v.x * v.y;
    v ^= v >> 16u;
    v.x += v.y * v.z;
    v.y += v.z * v.x;
    v.z += v.x * v.y;
    return v;
}
// Map a uint to [0,1) using the top 24 bits, so the result can never round up to 1.0.
float uintToUnit(uint h) { return float(h >> 8u) * (1.0 / 16777216.0); }
vec2 uintToUnit(uvec2 h) { return vec2(h >> 8u) * (1.0 / 16777216.0); }
vec3 uintToUnit(uvec3 h) { return vec3(h >> 8u) * (1.0 / 16777216.0); }
vec4 uintToUnit(uvec4 h) { return vec4(h >> 8u) * (1.0 / 16777216.0); }
// Random vec2 in [0,1)^2 for an integer-valued 2D input.
vec2 hash22(vec2 p) {
    ivec2 q = ivec2(floor(p));
    return uintToUnit(pcg3d(uvec3(q.x, q.y, 0x2545u))).xy;
}

// ---- GLSL library: domain ----
// Fold space across the plane through the origin with unit normal n. Points behind the plane are reflected.
vec3 domFold(vec3 p, vec3 n) { return p - 2.0 * min(dot(p, n), 0.0) * n; }

// ---- GLSL library: color ----
// Exact sRGB encode (OETF): linear -> display [0,1]. Apply exactly once, after tonemapping. pow(c, 1/2.2) is visibly wrong near black (0.001 encodes to 0.013 here vs 0.043 with 2.2).
vec3 linearToSrgb(vec3 c) {
    c = max(c, 0.0);
    return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c));
}

// ---- GLSL library: post ----
// Triangular-PDF dither of +-1 LSB for 8-bit output. Add AFTER linearToSrgb, right before writing fragColor.
vec3 ditherTPDF(vec2 fragCoord, int frame) {
    vec2 r = hash22(vec2(floor(fragCoord) + 7919.0 * float(frame % 1024)));
    return vec3((r.x + r.y - 1.0) / 255.0);
}

// ---- shader ----
// Cada par de iteraciones recupera la orientación y multiplica la escala por K².
const float K = 2.53;
const vec3 plane = normalize(vec3(-.85, -.314, -.48));
const vec3 sun = normalize(vec3(-.6, .84, .181));
const float period = 8.0;

// Estimador de distancia de un conjunto de Julia de tipo Mandelbox.
// El punto fijo está en el origen. El tercer eje queda abierto hacia la cámara.
float rock(vec3 position, float px) {
    vec3 p = domFold(position, plane);
    const vec3 base = vec3(.68, .74, .41);
    float r = 1.;
    for (int i = 0; i < 17; i++) {
        vec2 b = clamp(p.xy + vec2(.32,.26), -2., 0.);
        p.xy = 2. * b - p.xy;
        p.z -= 2. * min(0., p.z + 1.41);
        vec3 q = p + base;
        float inv = clamp(1.079 / max(dot(q, q), .27), 1., 4.);
        p = (p * inv + base * (inv - 1.)) * K;
        r /= K * inv;
        if (dot(p, p) > 64. || r < .23 * px) break;
    }
    return (length(p) - 2.75) * r;
}

vec3 normalAt(vec3 p, float e) {
    vec2 s = vec2(e,-e);
    vec3 n = s.xyy*rock(p+s.xyy,e) + s.yyx*rock(p+s.yyx,e)
           + s.yxy*rock(p+s.yxy,e) + s.xxx*rock(p+s.xxx,e);
    return n*inversesqrt(max(dot(n,n),1e-32));
}

float gap(vec3 p, vec3 dir, float r) {
    return clamp(rock(p + dir*r, .032*r) / r, 0., 1.);
}

vec3 stone(float px, float scale, vec3 view, vec3 rd) {
    // El pliegue deja libre el espacio por encima de ambas caras.
    vec3 rear = vec3(0.,0.,1.) - 2.*plane.z*plane;
    float frontT = view.z / max(-rd.z,1.e-4);
    float rearT = dot(view,rear) / max(-dot(rd,rear),1.e-4);
    float t = min(frontT, rearT) * .998;
    float steps = 0.;
    for (int i = 0; i < 108; i++) {
        float d = rock((view + rd*t)*scale, px*t*scale) / scale;
        if (d < .46 * px * t || t > 3.4) break;
        t += d * .88;
        steps++;
    }
    vec3 haze = mix(vec3(.016,.009,.042),vec3(.054,.033,.112),smoothstep(.49,1.02,rd.x + .27*rd.y));
    if (t > 3.4) return haze;
    vec3 p = (view + t*rd) * scale;
    float farWall = smoothstep(-.006,.056,-dot(p,plane)/scale);
    float e = t * px * scale;
    vec3 n = normalAt(p, e * .83);
    float a = gap(p,n,max(.004*scale,4.*e));
    float b = gap(p,n,.024*scale);
    float c = gap(p,n,.11*scale);
    float ao = clamp(.44*a + .32*b + .24*c,0.,1.);
    float relief = ao * ao;
    float incidence = max(0., dot(n,sun));
    float rim = 1. - clamp(-dot(rd,n),0.,1.);
    float direct = gap(p,sun,.33*scale);
    float detail = gap(p,sun,.038*scale);
    float light = smoothstep(.038,.255,direct)*smoothstep(.0,.21,detail);
    float key = (1.-farWall) * light;
    vec3 fill = mix(vec3(.048,.021,.108),vec3(.072,.047,.156),farWall);
    vec3 col = vec3(.0016,.00084,.0042);
    col += fill * relief * (.24 + .62*incidence + .23*rim);
    col += vec3(.13,.076,.183) * relief * light * farWall * .20;
    vec3 mineral = mix(vec3(1.,.49,.23),vec3(1.,.929,.82), smoothstep(.12,.62,ao));
    col += mineral * key * (incidence*.85+.15) * ao * (2.65 + 12.*relief);
    col += vec3(.75,.39,.154) * direct * relief * (1.-farWall) * rim;
    vec3 bounce = normalize(vec3(-.58, -.45, .11));
    float indirect = gap(p,bounce,.15*scale);
    float lip = smoothstep(.32,.75,indirect)*max(dot(n,bounce),0.);
    float border = 1. - smoothstep(.002,.25,abs(dot(p,plane)/scale));
    vec3 amber = vec3(1.,.752,.535);
    col += amber * relief * lip * (.81 * border + .009);
    float fog = 1.-exp(-(.043 + .066 * farWall)*t*t);
    col = mix(col,haze,max(fog,smoothstep(2.4,3.4,t)));
#if DEBUG_MODE == 1
    return vec3(.5*t);
#elif DEBUG_MODE == 2
    return n*.5+.5;
#elif DEBUG_MODE == 3
    return vec3(farWall);
#elif DEBUG_MODE == 4
    return vec3(steps/108.);
#elif DEBUG_MODE == 5
    return vec3(ao);
#elif DEBUG_MODE == 6
    return vec3(key);
#endif
    return 1. - exp(-col);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 size = iResolution.xy;
    float phase = fract(iTime/period);
    // Volver de K⁻² a 1 equivale a saltar dos pliegues. La luz, la cámara y
    // el radio de las muestras de oclusión se miden en la misma escala.
    float scale = .027 * pow(K, -2.*phase);
    // Ángulo rasante. El arrastre orbita alrededor de la arista.
    vec2 orbit = vec2(0.);
    if (iMouse.z > 0.) orbit = clamp(2. * iMouse.xy / size - 1., -1., 1.);
    float angle = phase * 6.283185307;
    float yaw = .204 + .045*sin(angle) + .41*orbit.x;
    float height = .185 + .016*cos(angle) + .107*orbit.y;
    vec3 view = normalize(vec3(-cos(yaw), -sin(yaw), height));
    vec3 right = normalize(cross(view,vec3(0.,0.,1.)));
    vec3 up = cross(right,view);
    float focal = mix(2.21,2.78,smoothstep(.6,1.7,size.x/size.y));
    float px = 2./(size.y*focal);
    vec3 sum = vec3(0.);
    for (int y=0;y<AA;y++) for (int x=0;x<AA;x++) {
        vec2 jitter = (vec2(x,y)+.5)/float(AA) - .5;
        vec2 uv = (2.*(fragCoord+jitter)-size)/size.y;
        uv.x += .054 + .118*smoothstep(.6,1.75,size.x/size.y);
        uv = rot2(-1.17 + .027*sin(angle)) * uv;
        vec3 rd = normalize(uv.x*right + uv.y*up - view*focal);
        sum += stone(px/float(AA),scale,view,rd);
    }
    vec3 rgb = sum / float(AA*AA);
    vec2 frame = fragCoord / size - .5;
    rgb *= 1. - .49 * dot(frame,frame);
    fragColor = vec4(linearToSrgb(rgb) + ditherTPDF(fragCoord, 0), 1.);
}
