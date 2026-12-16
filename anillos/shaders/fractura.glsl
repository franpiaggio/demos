const vec3 keyLight = vec3(0.524, 0.742, -0.418);
const vec3 glacier = vec3(0.126, 0.534, 1.0);
const vec3 phosphor = vec3(0.008, 0.903, 1.22);
const vec3 pearl = vec3(1.0, 0.921, 0.834);

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float sq(float x) {
    return x*x;
}

mat2 turn(float angle) {
    return mat2(cos(angle), sin(angle), -sin(angle), cos(angle));
}

vec3 spin(vec3 p, float phase) {
    vec2 q = turn(phase)*p.xz;
    return vec3(q.x, p.y, q.y);
}

uint key3(ivec3 p) {
    return uint(p.x)*23579u + uint(p.y)*125783u + uint(p.z)*2974589u;
}

float jitter(uint n) {
    uint k = (n ^ (n >> 14u))*2654435769u;
    k = (k ^ (k >> 13u))*2246822519u;
    return float(k ^ (k >> 15u))*2.32830644e-10;
}

float field(vec3 p) {
    vec3 q = fract(p);
    vec3 u = q*q*(3.0-2.0*q);
    uint h = key3(ivec3(floor(p)));
    vec4 a = vec4(jitter(h),jitter(h+23579u),jitter(h+125783u),jitter(h+149362u));
    h += 2974589u;
    vec4 b = vec4(jitter(h),jitter(h+23579u),jitter(h+125783u),jitter(h+149362u));
    vec4 m = mix(a,b,u.z);
    vec2 v = mix(m.xz,m.yw,u.x);
    return mix(v.x,v.y,u.y) - 0.5;
}

float frost(vec3 p) {
    vec3 q = p;
    float amp = 1.0;
    float total = 0.0;
    for (int i=0; i<5; i++) {
        total += amp*field(q);
        amp *= 0.537;
        q = q.yzx*2.13 + vec3(15.1,1.1,-7.8);
    }
    return total;
}

vec3 stars(vec2 p, float threshold, float size) {
    uint h = key3(ivec3(ivec2(floor(p)),1));
    float lum = jitter(h);
    if (lum < threshold) {
        return vec3(0.0);
    }
    vec2 delta = fract(p) - 0.18 - 0.64*vec2(jitter(h+2u),jitter(h+55u));
    float d = dot(delta,delta)/sq(size);
    float w = sq((lum-threshold)/(1.0-threshold));
    return mix(vec3(0.43,0.58,1.0),vec3(1.0,0.53,0.24),jitter(h+1u))*w*(exp(-d)+0.053*exp(-d*0.111));
}

vec3 night(vec3 ray) {
    vec2 p = ray.xy/max(0.01,1.0-ray.z);
    float dust = frost(ray*8.1);
    float glow = exp(3.1*dust - 6.2*abs(ray.x*0.46 + ray.y + 0.38 + 0.15*dust));
    vec3 c = vec3(0.00042,0.00079,0.00208) + glow*vec3(0.0082,0.0037,0.0099);
    c += stars(p*301.0,0.864,0.073)*0.19;
    c += stars(p*115.0,0.913,0.057)*1.1;
    c += stars(p*51.0,0.976,0.023)*3.1;
    return c;
}

float strip(float r, float center, float width, float px) {
    float edge = smoothstep(width-px,width+px,abs(r-center));
    return (1.0-edge)*min(1.0,width/px);
}

float radial(float r, float frequency, float px) {
    float t = frequency*r;
    uint k = uint(floor(t));
    float v = mix(jitter(k),jitter(k+1u),smoothstep(0.0,1.0,fract(t)));
    return (v-0.5)*(1.0-smoothstep(0.35,1.43,px*frequency));
}

float lanes(float r, float px) {
    float d = 0.043*strip(r,1.41,0.198,px+0.095);
    d += 0.087*strip(r,1.43,0.025,px+0.008);
    d += 0.29*strip(r,1.524,0.013,px);
    d += 0.64*strip(r,1.64,0.045,px);
    d += 0.24*strip(r,1.702,0.011,px);
    d += 0.78*strip(r,1.76,0.007,px);
    d += 0.046*strip(r,1.852,0.066,px+0.018);
    d += 0.16*strip(r,1.964,0.016,px);
    d += 0.45*strip(r,2.023,0.006,px);
    d += 0.10*strip(r,2.182,0.096,px+0.06);
    d += 0.59*strip(r,2.145,0.029,px);
    d += 0.43*strip(r,2.244,0.007,px);
    d += 0.22*strip(r,2.424,0.008,px);
    d *= 1.0-0.90*strip(r,1.661,0.006,px);
    return d;
}

vec3 rings(vec3 behind, vec3 p, vec3 ray, float r, float px) {
    float x = radial(r,37.0,px) + radial(r,102.0,px) + 0.8*radial(r,345.0,px);
    float d = lanes(r,px)*exp2(2.05*x);
    float illum = smoothstep(0.976,1.03,length(p-keyLight*min(0.0,dot(p,keyLight))));
    float opacity = 1.0-exp(-2.3*d/max(0.011,abs(ray.y)));
    vec3 tint = mix(vec3(0.19,0.41,0.72),vec3(0.95,0.99,1.0),sat(0.62 + 0.41*x + radial(r,11.0,px)));
    vec3 glint = pearl*illum + glacier*0.12;
    vec3 grains = spin(p,iTime*0.057);
    float dust = field(grains*210.0)*(1.0-smoothstep(0.002,0.013,px));
    vec3 c = tint*glint*(0.09 + 0.58*sqrt(d))*exp2(0.64*dust);
    return mix(behind,c,opacity);
}

// Distances to the boundaries between twelve ice sheets.
float seam(vec3 p) {
    vec3 q = abs(p);
    vec3 a = q.xyz + 1.61803*q.yzx;
    vec3 b = abs(q.xyz - 1.61803*q.yzx);
    float high = max(max(a.x,a.y),a.z);
    float mid = max(min(a.x,a.y),min(a.z,max(a.x,a.y)));
    float alt = max(max(b.x,b.y),b.z);
    return high - max(mid,alt);
}

vec3 shell(vec3 n, vec3 ray, float px) {
    float phase = 0.27 - iTime*0.022;
    vec3 p = spin(n,phase);
    float facing = sat(-dot(n,ray));
    float mu = dot(n,keyLight);
    vec3 relief = vec3(frost(4.1*p),frost(6.7*p+7.0),frost(12.3*p+11.0));
    vec3 q = p + vec3(0.084,0.069,0.041)*relief;
    float rift = seam(q);
    vec3 skew = spin(q.zxy,1.26);
    float branch = seam(skew + vec3(0.025,0.019,-0.042)*relief);
    float tilt = dot(skew,vec3(0.19,0.75,-0.63));
    float ridge = abs(tilt + 0.011*relief.x + 0.291);
    rift = min(rift,min(1.49*branch,2.81*ridge));
    float shear = field(5.2*q) + 0.28*field(16.5*q) + 0.13*field(39.0*q);
    float trace = abs(shear);
    float layer = frost(p*47.0);
    float rough = field(p*151.0+17.0);
    float value = layer*0.72 + rough*0.48 + relief.y;
    float width = min(0.042,1.15*px/max(facing,0.18));
    float d = max(0.0,rift + 0.014*layer + 0.010*rough);
    float cracks = max(0.0,trace+0.024*layer);
    float gap = min(d,cracks*3.3);
    float shoulder = exp(-sq(25.0*(gap-0.048)));
    float strata = 0.31*exp(-sq(70.0*(gap-0.056))) + 0.14*exp(-sq(65.0*(gap-0.086)));
    vec3 slopes = vec3(field(39.0*q),layer,field(194.0*p));
    vec3 grain = spin(relief*0.48 + slopes*(0.22+shoulder*0.85),-phase);
    vec3 normal = normalize(n + grain - n*dot(grain,n));
    float direct = sat(dot(normal,keyLight));
    float shade = 1.0;
    if (n.y < 0.0) {
        shade = exp(-3.4*lanes(length(n-keyLight*n.y/keyLight.y),0.009));
    }
    vec3 albedo = mix(vec3(0.093,0.30,0.50),vec3(0.93,0.985,1.0),smoothstep(-0.52,0.48,value+0.09));
    albedo *= 0.081+0.85*smoothstep(0.01,0.066,gap)+0.148*shoulder+strata;
    float spec = pow(sat(dot(normal,normalize(keyLight-ray))),48.0);
    vec3 c = albedo*glacier*(0.021+0.046*sat(n.y*0.7+0.5));
    c += (albedo*direct*1.19 + spec*0.61)*pearl*shade*smoothstep(-0.095,0.23,mu);
    float pulse = 0.88 + 0.16*sin(iTime*0.77+3.1*p.x+2.6*p.z);
    float strength = sat(0.43+relief.x*1.50+0.19*layer+0.12*sin(p.z*8.3));
    float slit = (1.0-smoothstep(0.003-width,0.012+width,d))*min(1.0,0.019/width);
    float line = exp(-d*18.0) + 0.43*exp(-cracks*35.0);
    float lum = (1.91*slit+0.36*line + 0.032*exp(-d*3.5))*strength;
    c += phosphor*lum*pulse*smoothstep(0.01,0.4,facing);
    c += glacier*(0.08+0.38*sat(mu))*pow(1.0-facing,4.0);
    return c;
}

// Closest approach to the axis of each vapor jet.
vec3 plume(vec3 ro, vec3 rd, vec3 vent, float nearest, float size) {
    float x = dot(rd,vent);
    float m = max(0.001,1.0-x*x);
    float y = dot(ro,vent);
    float along = (y-x*dot(ro,rd))/m;
    float t = x*along-dot(ro,rd);
    float h = (along-1.0)/size;
    float lateral = dot(ro,cross(rd,vent))/sqrt(m);
    float width = size*(0.049+0.29*max(0.0,h));
    if (h < -0.08 || h > 1.44 || abs(lateral)>width*2.2 || t>nearest) {
        return vec3(0.0);
    }
    float u = lateral/width;
    float shear = h - 0.41*iTime;
    float mist = frost(vec3(u*0.98,shear*3.12,iTime*0.109));
    float core = exp(-sq(u*1.6+mist*0.89));
    float rays = field(vec3(u*9.1,shear,iTime*0.17));
    float amount = exp2(2.1*mist+1.17*rays-4.32*max(0.0,h));
    float fade = smoothstep(-0.08,0.0,h)*(1.0-smoothstep(1.15,1.44,h));
    return mix(glacier,vec3(0.48,0.953,1.0),core)*amount*fade*(1.08*core+0.15*exp(-sq(u*1.03)));
}

vec3 moon(vec3 behind, vec3 ro, vec3 rd, float nearest, float px) {
    float aspectMix = smoothstep(0.72,1.64,iResolution.x/iResolution.y);
    vec3 initial = mix(vec3(-1.557,0.733,-0.199),vec3(-0.91,1.46,-0.48),aspectMix);
    vec3 pos = spin(initial,-iTime*0.060);
    vec3 v = ro-pos;
    float t = -dot(v,rd);
    vec3 foot = v+t*rd;
    float d = length(foot);
    float r = 0.161;
    if (d > r+px || t > nearest) {
        return behind;
    }
    vec3 n = normalize(foot-rd*sqrt(max(0.0,r*r-d*d)));
    float rock = frost(n*5.6) + 0.54*frost(n*17.3);
    vec3 normal = normalize(n + 0.16*vec3(field(n*53.0),rock,field(n*19.3)));
    float diffuse = sat(dot(normal,keyLight))*smoothstep(-0.06,0.18,dot(n,keyLight));
    float bounce = sat(dot(n,-normalize(pos)));
    vec3 c = (vec3(0.79,0.66,0.53)*diffuse + 0.079*glacier*bounce + 0.004)*exp2(1.51*rock);
    return mix(c,behind,smoothstep(r-px,r+px,d));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord-0.5*iResolution.xy)/min(iResolution.x,iResolution.y);
    float u = sin(0.277*(iCameraTime-3.5));
    float yaw = -0.13 + 0.35*u + iCamera.x;
    float pitch = max(0.065,0.344 - 0.119*u + iCamera.y);
    vec3 back = vec3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch));
    vec3 right = vec3(cos(yaw),0.0,-sin(yaw));
    vec3 up = cross(back,right);
    float distanceToIce = 4.25-0.674*u;
    float focal = 1.408*exp(iCamera.z);
    vec3 ro = back*distanceToIce;
    float wide = smoothstep(0.82,1.7,iResolution.x/iResolution.y);
    vec2 offset = vec2((-0.052+0.096*u)*wide,-0.026-0.029*u);
    vec2 p = turn(-1.325-0.114*u)*(uv-offset);
    vec3 rd = normalize(p.x*right+p.y*up-focal*back);
    float t = -dot(ro,rd);
    vec3 foot = ro+t*rd;
    float b = length(foot);
    float px = 0.74*t/(focal*min(iResolution.x,iResolution.y));
    float hit = t-sqrt(max(0.0,1.0-b*b));
    float nearest = 100.0;
    if (b<1.0) {
        nearest = hit;
    }
    float plane = -ro.y/min(-0.00001,rd.y);
    vec3 x = ro+rd*plane;
    float r = length(x);
    float ringPixel = max(0.0002,0.57*fwidth(r));
    vec3 c = vec3(0.0);
    if (b>1.0-px) {
        c = night(rd);
    }
    if (b<1.0+px) {
        vec3 n = normalize(ro+rd*hit);
        c = mix(shell(n,rd,px),c,smoothstep(1.0-px,1.0+px,b));
    }
    float rim = sat(dot(foot/max(b,0.00001),keyLight)+0.17);
    float h = abs(b-1.0);
    c += mix(glacier,pearl,0.41)*(rim*1.26+0.028)*exp(-169.0*h);
    c += glacier*(0.129*rim+0.023)*exp(-23.0*h);
    c += plume(ro,rd,vec3(0.0,1.0,0.0),nearest,0.483);
    c += plume(ro,rd,normalize(vec3(0.149,1.0,0.079)),nearest,0.237);
    c += plume(ro,rd,normalize(vec3(-0.199,1.0,-0.008)),nearest,0.296);
    c += plume(ro,rd,normalize(vec3(-0.43,-1.0,0.31)),nearest,0.235);
    if (plane<nearest && r>1.07 && r<2.54) {
        c = rings(c,x,rd,r,ringPixel);
    }
    c = moon(c,ro,rd,nearest,px);
    c *= max(0.27,1.13-0.52*dot(uv,uv));
    fragColor = vec4(pow(1.0-exp(-1.58*max(c,0.0)),vec3(0.464)),1.0);
}
