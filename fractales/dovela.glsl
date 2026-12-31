// Dovela / Vertigo
// @render time=0.0
#define DEBUG_MODE 0 // 1 depth | 2 normals | 3 layer | 4 steps | 5 occlusion | 6 key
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

// ---- GLSL library: post ----
// Triangular-PDF dither of +-1 LSB for 8-bit output. Add AFTER linearToSrgb, right before writing fragColor.
vec3 ditherTPDF(vec2 fragCoord, int frame) {
    vec2 r = hash22(vec2(floor(fragCoord) + 7919.0 * float(frame % 1024)));
    return vec3((r.x + r.y - 1.0) / 255.0);
}

// ---- shader ----
const float TAU = 6.28318530718;
const float stepLog = 1.17;
const float twist = .91;
const float off = .47;

// Work in units of the eye radius. The frame rotates with the helix,
// including the four offsets used to estimate the surface normal.
float eyeLevel=0.;

// Julia set with box folds, sphere inversion and a slight turn per iteration.
float shell(vec3 q, vec4 seed) {
    vec3 p = q;
    float s = 1.;
    for(int i=0;i<10;i++) {
        p = clamp(p,-1.,1.)*2.-p;
        float m = dot(p,p);
        float k = seed.w*clamp(1.60/max(.005,m),1.,3.64);
        p=p*k+seed.xyz;
        p.xz=rot2(.072)*p.xz;
        p.xy=rot2(-.137)*p.xy;
        s/=k;
        if(dot(p,p)>73.) break;
    }
    return (length(p)-3.65)*s;
}

// Concentric layers in log radius. Each has a different orientation,
// aperture and seed. Skip empty space before entering the local chart.
float field(vec3 p) {
    float r = max(length(p),.00006);
    float h = eyeLevel + log(r)/stepLog;
    float id = floor(h+.5);
    float z=(h-id)*stepLog;
    float gate=abs(z)-.32;
    if (gate>.075) return .69*gate*r;
    float layer=mod(id,4.);
    vec3 v=p/r;
    v.xy=rot2(twist*(id-eyeLevel))*v.xy;
    vec4 seed;
    float warp;
    v=abs(v);
    v.xy=vec2(max(v.x,v.y),min(v.x,v.y));
    if (layer<.5) {
        seed=vec4(.11,.27,-.11,2.966);
        warp=.5;
    } else if (layer<1.5) {
        seed=vec4(.49,.03,-.13,2.90);
        warp=-.85;
        vec2 edge=vec2(.5,-.8660254);
        v.xy-=2.*min(dot(v.xy,edge),0.)*edge;
    } else if (layer<2.5) {
        seed=vec4(.19,.16,.02,2.984);
        warp=.87;
    } else {
        seed=vec4(-.21,.51,.03,2.83);
        warp=-.7;
    }
    // Project the folded sphere onto a disk, then twist the ribs with depth.
    v.xz=rot2(off)*v.xz;
    vec2 uv=v.xy*2./max(1.+v.z,.15);
    uv=rot2(.4*layer+warp*z)*uv;
    vec2 q=abs(uv*8.83);
    if(layer<.5) {
        vec2 edge=vec2(.5,-.8660254);
        q-=2.*min(dot(q,edge),0.)*edge;
        q.y=abs(q.y);
    } else {
        q=vec2(max(q.x,q.y),min(q.x,q.y));
        if(layer>1.5 && layer<2.5){
            vec2 edge=vec2(.3826834,-.9238795);
            q-=2.*min(dot(q,edge),0.)*edge;
        }
    }
    q.x-=3.96;
    if (layer>2.5) q=uv*4.535;
    float d=shell(vec3(q,z*12.68),seed);
    d=max(d,1.44-length(uv)*8.83);
    return min(max(gate,d/12.68),.41)*r*.76;
}

vec3 norm(vec3 p,float e) {
    vec2 b=vec2(e,-e);
    vec3 n=b.xyy*field(p+b.xyy)+b.yyx*field(p+b.yyx)+b.yxy*field(p+b.yxy)+b.xxx*field(p+b.xxx);
    return n*inversesqrt(max(1.e-32,dot(n,n)));
}
float accessAt(vec3 p, vec3 n, float d) {
    return clamp(field(p+n*d)/d,0.,1.);
}

// Thin equatorial dust bands, clipped at the first surface.
vec3 rings(vec3 eye, vec3 ray, float depth, float px) {
    float start = floor(eyeLevel)+1.;
    vec3 light = vec3(0.);
    for(int i=0;i<4;i++) {
        float id=start-float(i);
        vec3 n = normalize(vec3(.17, .86, .58));
        n.xy = rot2(-twist*(id-eyeLevel) + .25*TAU*mod(id,4.))*n.xy;
        float v=dot(ray,n);
        if(abs(v)<.0001) continue;
        float u=-dot(eye,n)/v;
        if(u<0. || u>depth) continue;
        float r=exp(stepLog*(id-eyeLevel));
        float d=length(eye+u*ray)/r;
        float w=clamp(px*u/(r*abs(v)),.001,.044);
        float mainRing=abs(d-1.587);
        float line=min(1.,.008/w)*(1.-smoothstep(.0,w+.008,mainRing));
        float thin=min(1.,.003/w)*(1.-smoothstep(.0,w+.003,abs(d-1.675)));
        float fine=min(1.,.004/w)*(1.-smoothstep(.0,w+.004,abs(d-1.552)));
        float dust=exp(-mainRing*17.);
        light+=vec3(1.,.365,.115)*(.78*line+.28*thin+.35*fine+.026*dust)*smoothstep(.0,.1,u/r)
              *(1.-smoothstep(1.18,1.88,u))*smoothstep(0.,.06,abs(v));
    }
    return light;
}

vec3 scene(vec3 ro,vec3 rd,float px){
    float t=0.;
    float cost=0.;
    for(int i=0;i<108;i++){
        vec3 p=ro+rd*t;
        float hit=field(p);
        if(hit<max(.00003,t*px*.46)||t>3.0)break;
        t+=hit*.96;
        cost++;
    }
    vec3 p=ro+t*rd;
    float e=max(.00003,px*t);
    float r=max(length(p),.00006);
    vec3 n=norm(p,e*.85);
    vec3 axis=p/r;
    float ao=accessAt(p,n,e*4.)*.46+accessAt(p,n,.025*r)*.31+accessAt(p,n,.12*r)*.23;
    ao=clamp(ao*1.78,0.,1.);
    vec3 L=normalize(vec3(.39,.82,.29));
    L.xy=rot2(.44*cos(eyeLevel*TAU*.25))*L.xy;
    float diff=clamp(dot(n,L),0.,1.);
    float rim=1.-clamp(dot(n,-rd),0.,1.);
    float inner=clamp(dot(n,-axis),0.,1.);
    float spec=pow(max(0.,dot(reflect(rd,n),L)),28.);
    float layer=mod(floor(eyeLevel+log(r)/stepLog+.5),4.);
#if DEBUG_MODE == 1
    return vec3(t);
#elif DEBUG_MODE == 2
    return n*.5+.5;
#elif DEBUG_MODE == 3
    return vec3((layer+1.)*.25);
#elif DEBUG_MODE == 4
    return vec3(cost/108.);
#elif DEBUG_MODE == 5
    return vec3(ao);
#endif
    vec3 aqua=vec3(.009,.51,.58);
    if (layer<.5) aqua=vec3(.006,.22,.52);
    else if (layer<1.5) aqua=vec3(.027,.54,.35);
    else if (layer>2.5) aqua=vec3(.03,.254,.28);
    vec3 flame=vec3(1.,.136,.012);
    float shade=accessAt(p,L,.22*r);
    float key=smoothstep(.025,.48,shade);
#if DEBUG_MODE == 6
    return vec3(key);
#endif
    float face=clamp(dot(axis,L)*.54+.46,.0,1.);
    float relief=ao*ao;
    vec3 col=vec3(.00008,.00022,.00044);
    col+=aqua*relief*(.039+1.23*diff*key+.14*rim*rim)*(.13+1.37*face);
    col+=vec3(.64,1.,.90)*spec*ao*key*3.;
    col+=flame*(inner+.21*rim*rim)*relief*pow(clamp(.67/r,0.,1.44),4.)*1.10;
    col+=flame*.165*relief*smoothstep(.05,.98,dot(n,-L))*(1.-face);
    col*=1.-.62*smoothstep(72.,108.,cost);
    float central=length(cross(rd,ro));
    vec3 haze=vec3(.00036,.0018,.0043);
    col=mix(col,haze,smoothstep(.55,1.47,t));
    float b=.0016/(.0034+central*central);
    col+=vec3(1.,.175,.015)*b*smoothstep(.45,1.19,t);
    col+=vec3(.032,.46,.58)*.044*pow(max(0.,dot(rd,L)),4.)*smoothstep(.09,.8,t);
    col+=rings(ro,rd,t,px);
    return 1.-exp(-col);
}

// One scale step shrinks the camera radius by exp(stepLog). After four
// steps the local geometry, light, view basis and bank angle match again.
vec3 path(float h){
    float a=-twist*h;
    return exp(h*stepLog)*vec3(sin(off)*cos(a),sin(off)*sin(a),cos(off));
}

void mainImage(out vec4 fragColor,in vec2 fragCoord){
    vec2 size=iResolution.xy;
    float phase=fract(fract(iTime/12.)+9.83/12.);
    float a=phase*TAU;
    float h=2.486-4.*phase+.093*sin(4.*a)+.065*sin(a);
    eyeLevel=h;
    vec3 ro=path(0.);
    vec3 fw=normalize(path(-.574-.154*cos(TAU*h)-.085*cos(a-.5))-ro);
    vec3 right=normalize(cross(fw,vec3(0.,1.,0.)));
    vec3 up=cross(right,fw);
    vec2 orbit=iMouse.z>0.?clamp(iMouse.xy*2./size-1.,-1.,1.):vec2(0.);
    mat2 roll=rot2(-.48+a-.74*sin(a)+.305*cos(TAU*h));
    float focal=mix(1.36,1.85,smoothstep(.57,1.77,size.x/size.y));
    focal*=1.-.18*cos(TAU*h)+.105*sin(2.*a+.55);
    float px=2./(size.y*focal*float(AA));
    vec3 sum=vec3(0.);
    for(int j=0;j<AA;j++) for(int i=0;i<AA;i++) {
        vec2 jitter=(vec2(i,j)+.5)/float(AA)-.5;
        vec2 uv=(2.*(fragCoord+jitter)-size)/size.y;
        uv=roll*(uv+orbit*vec2(.53,.43));
        vec3 rd=normalize(focal*fw+uv.x*right+uv.y*up);
        sum+=scene(ro,rd,px);
    }
    vec3 color=sum/float(AA*AA);
#if DEBUG_MODE == 0
    vec2 frame=fragCoord/size-.5;
    color*=1.-.52*dot(frame,frame);
    color=pow(color,vec3(.47))+ditherTPDF(fragCoord,0);
#endif
    fragColor=vec4(color,1.);
}
