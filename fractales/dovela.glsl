// Dovela / Mandelbulb
// @render time=0.0
#define DEBUG_MODE 0 // 1 depth, 2 normals, 3 orbit, 4 steps, 5 occlusion, 6 light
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
const float TAU = 6.28318530718;

// Spherical power 8 without repeated atan, acos, sin and cos.
vec2 twice(vec2 v) { return vec2(v.x*v.x-v.y*v.y,2.*v.x*v.y); }
vec2 eight(vec2 v) { return twice(twice(twice(v))); }

// White-Nylander iteration z <- z^8 + c. Return the distance estimate,
// minimum squared radius and a local correction for the marching step.
vec3 map(vec3 c) {
    vec3 z=c;
    float dr=1., trap=3., boost=1.;
    float r2=dot(z,z);
    for(int i=0; i<13; i++) {
        if (r2>12.) break;
        trap=min(trap,r2);
        float r=sqrt(max(r2,1e-20));
        float xy=length(z.xy);
        vec2 az=eight(z.xy/max(xy,1e-15));
        vec2 polar=eight(vec2(z.z,xy)/r);
        // Near a pole the azimuth stretches faster than the radial derivative.
        float strain=abs(polar.y)*r/max(1.e-10,xy);
        boost=max(boost,strain);
        float r4=r2*r2;
        dr=8.*r4*r2*r*dr+1.;
        z=r4*r4*vec3(polar.y*az,polar.x)+c;
        r2=dot(z,z);
    }
    return vec3(.25*log(max(r2,.001))*sqrt(r2)/dr,trap,clamp(boost*.68,1.,4.25));
}

vec3 normalAt(vec3 p,float e) {
    vec2 a=vec2(e,-e);
    vec3 n=a.xyy*map(p+a.xyy).x+a.yyx*map(p+a.yyx).x+
           a.yxy*map(p+a.yxy).x+a.xxx*map(p+a.xxx).x;
    return n*inversesqrt(max(1.e-30,dot(n,n)));
}
float gap(vec3 p,vec3 n,float t) {
    return clamp(map(p+n*t).x/t,0.,1.);
}

// Finite key and broad skylight. Sample cavity widths at several scales.
float visibility(vec3 p, vec3 n, vec3 sun, float e) {
    float d=max(e*4.,.0011);
    float vis=1.;
    vec3 start=p+n*e*1.8;
    for(int i=0;i<8;i++) {
        float s=map(start+d*sun).x;
        vis=min(vis,3.9*s/d);
        if(vis<.01 || d>.29)break;
        d+=max(.86*d,s*.95);
    }
    return smoothstep(.015,.84,vis);
}
vec3 scene(vec3 ro, vec3 rd, float px) {
    vec3 sun=normalize(vec3(-.365,.83,.31));
    float rimGlow=pow(max(0.,dot(sun,rd)*.66+.34),4.);
    vec3 sky=vec3(.00016,.00056,.0017)+vec3(.009,.041,.071)*rimGlow;
#if DEBUG_MODE != 0
    sky=vec3(0.);
#endif
    // Bound the bulb before evaluating the orbit.
    float b=dot(ro,rd);
    float disc=b*b+1.22*1.22-dot(ro,ro);
    if (disc<=0.) return sky;
    float t=max(0.,-b-sqrt(disc));
    float farT=-b+sqrt(disc);
    vec3 hit=vec3(0.);
    float cost=0.;
    for (int i=0; i<136; i++) {
        hit=map(ro+t*rd);
        if(hit.x<max(.0000006,.50*px*t*sqrt(hit.z))) break;
        t+=.89*hit.x/hit.z;
        if(t>farT) return sky;
        cost++;
    }
    vec3 p=ro+t*rd;
    float e=max(.0000017,t*px);
    vec3 n=normalAt(p,e*.83);
    float light=max(0.,dot(sun,n));
    float fres=1.-clamp(-dot(n,rd),0.,1.);
    float direct=light>.0?visibility(p,n,sun,e):0.;
    float ao=clamp(1.41*(.4*gap(p,n,e*4.)+.35*gap(p,n,e*18.)+.25*gap(p,n,.13)),0.,1.);
#if DEBUG_MODE == 1
    return vec3(t/(t+.35));
#elif DEBUG_MODE == 2
    return .5*n+.5;
#elif DEBUG_MODE == 3
    return vec3(hit.y);
#elif DEBUG_MODE == 4
    return vec3(cost/136.);
#elif DEBUG_MODE == 5
    return vec3(ao);
#elif DEBUG_MODE == 6
    return vec3(light*direct);
#endif
    float matte=ao*ao;
    float spec=pow(max(dot(n,normalize(sun-rd)),0.),28.);
    vec3 jade=vec3(.007,.364,.442);
    vec3 amber=vec3(1.,.178,.035);
    vec3 pearl=vec3(1.,.838,.596);
    float veins=smoothstep(.57,1.15,hit.y);
    vec3 mineral=mix(amber,pearl,veins);
    vec3 col=vec3(.00006,.00015,.00034);
    float fill=max(0.,dot(n,normalize(vec3(.62,-.70,.37))));
    col+=matte*jade*(.048+.243*fres*fres+.495*fill);
    col+=mineral*direct*ao*(.10+1.57*light+1.60*spec)*smoothstep(0.,.12,light);
    col+=matte*amber*.26*pow(fres,3.)+amber*ao*.053*light;
    col*=1.-.79*smoothstep(88.,136.,cost);
    float mist=1.-exp(-.027*pow(t/max(.026,length(ro)-.90),1.55));
    col=mix(col,sky+.028*jade,clamp(mist,0.,.38));
    return 1.-exp(-col);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 size=iResolution.xy;
    float unit=min(size.x,size.y);
    vec2 orbit=iMouse.z>0.?clamp(2.*iMouse.xy/size-1.,-1.,1.):vec2(0.);
    float a=TAU*fract(iTime/16.);
    // Follow a single rosette on the shoulder of the bulb. Ease the
    // logarithmic change in camera distance at both ends of the flight.
    float dive=.5-.5*cos(a);
    float distanceToTarget=3.51*exp(-5.63*pow(max(0.,dive),1.63));
    float focus=1.-smoothstep(.275,3.12,distanceToTarget);
    vec3 target=vec3(-.796655,.044745,.5940)*focus;
    target.x+=.127*smoothstep(.16,.88,distanceToTarget)*(1.-smoothstep(.88,2.22,distanceToTarget))*(.5-.5*sin(a));
    // Different paths in and out preserve parallax at the turnaround.
    float dx=.69*cos(a)-.289*sin(a)-.20+.73*dive*dive*dive*dive;
    float dy=.625*sin(a+.18)-.19*cos(a)+.145*cos(2.*a)+.066+.128*dive*dive*dive;
    vec3 v=normalize(vec3(dx,dy,1.));
    vec3 right=normalize(cross(v,vec3(1.,0.,0.)));
    vec3 up=cross(v,right);
    mat2 roll=rot2(.52+a-.26*sin(a)-.16*sin(2.*a));
    // Drag in screen space. Transport the basis along the orbit.
    vec2 shift=roll*orbit*(.232+1.078*smoothstep(1.65,3.15,distanceToTarget));
    vec3 view=normalize(v-right*shift.x-up*shift.y);
    right-=(v+view)*(dot(right,view)/(1.+dot(v,view)));
    up=cross(view,right);
    vec3 ro=target+distanceToTarget*view;
    float f=mix(2.73,1.63,smoothstep(.08,.8,dive));
    vec3 sum=vec3(0.);
    for(int y=0;y<AA;y++) for(int x=0;x<AA;x++) {
        vec2 jitter=(vec2(x,y)+.5)/float(AA)-.5;
        vec2 uv=roll*((2.*(fragCoord+jitter)-size)/unit);
        vec3 rd=normalize(-view*f+right*uv.x+up*uv.y);
        sum+=scene(ro,rd,2./(unit*f*float(AA)));
    }
    vec3 color=sum/float(AA*AA);
#if DEBUG_MODE == 0
    color=linearToSrgb(color)+ditherTPDF(fragCoord,0);
#endif
    fragColor=vec4(color,1.);
}
