const vec3 solar = vec3(1.0, 0.845, 0.656);
const vec3 frost = vec3(0.38, 0.73, 1.0);

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

float sq(float x) {
    return x*x;
}

mat2 rot(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

uvec2 hashCell(ivec2 cell) {
    uvec2 i = uvec2(cell)*uvec2(2246822519u, 3266489917u);
    i = (i ^ i.yx >> uvec2(13u))*uvec2(2246822519u, 668265263u);
    return (i ^ i.yx >> uvec2(15u))*2246822519u;
}

float hash(ivec2 c) {
    return float(hashCell(c).x)*2.32830644e-10;
}

float valueNoise(vec2 p) {
    ivec2 v = ivec2(floor(p));
    vec2 u = fract(p);
    u = u*u*(vec2(3.0) - 2.0*u);
    return mix(mix(hash(v), hash(v + ivec2(1, 0)), u.x), mix(hash(v + ivec2(0, 1)), hash(v + ivec2(1)), u.x),
        u.y) - 0.5;
}

float fbm(vec2 p) {
    float a = 0.0;
    float w = 1.0;
    for (int i = 0; i < 5; i++) {
        a += w*valueNoise(p);
        p = mat2(1.61, 1.23, -1.23, 1.61)*p + vec2(13.051);
        w *= 0.53;
    }
    return a;
}

// Drop bands narrower than a pixel.
float radial(float r, float freq, float width) {
    float a = freq*r;
    int i = int(floor(a));
    return (mix(hash(ivec2(i, 955)), hash(ivec2(i + 1, 955)), smoothstep(0.0, 1.0, fract(a)))
        - 0.5)*(1.0 - smoothstep(0.35, 1.8, width*freq));
}

float stripe(float r, float edge, float w, float x) {
    return 1.0 - smoothstep(x - w, x + w, abs(r - edge));
}

vec3 starLayer(vec2 p, float th, float rad) {
    ivec2 i = ivec2(floor(p));
    float fade = hash(i);
    if (fade < th) {
        return vec3(0.0);
    }
    float k = (fade - th)/(1.0 - th);
    vec2 v = fract(p) - vec2(0.14) - 0.72*vec2(hashCell(i + ivec2(15)))*2.32830644e-10;
    float q = dot(v, v)/sq(rad);
    return mix(vec3(1.0, 0.61, 0.3), vec3(0.36, 0.63, 1.0), hash(i - ivec2(50)))*(exp(-q)
        + 0.068*exp(-q*0.099))*k*k*k;
}

vec3 sky(vec3 dir) {
    vec2 p = vec2(atan(dir.x, -dir.z), asin(dir.y));
    float n = fbm(p*vec2(13.0, 16.0));
    float y = abs(dir.y + 0.23*dir.x - 0.18 + 0.091*n);
    float a = exp(-7.2*y + 3.15*n + 1.2*fbm(p*44.0));
    vec3 space = vec3(0.00028, 0.00071, 0.0019)
        + a*mix(0.004*vec3(1.0, 0.78, 0.52), 0.014*frost, smoothstep(0.013, 0.23, y));
    space += starLayer(p*202.0, 0.889, 0.089)*(0.16 + 0.31*min(a, 1.0));
    space += starLayer(p*89.0, 0.934, 0.061)*0.72 + starLayer(p*29.0, 0.976, 0.024)*3.1;
    return space;
}

vec2 whirl(vec2 p, vec2 center, vec2 radius, float turn) {
    vec2 q = (p - center)/radius;
    return center + radius*(rot(turn*exp(-0.78*dot(q, q)))*q);
}

float opticalDepth(float r, float w) {
    float a = 0.13*stripe(r, 1.33, w + 0.07, 0.17);
    a += 0.30*stripe(r, 1.49, w, 0.051);
    a += 0.93*stripe(r, 1.716, w, 0.17);
    a += 0.33*stripe(r, 1.943, w, 0.028);
    a += 0.072*stripe(r, 2.021, w + 0.016, 0.071);
    a += 0.5*stripe(r, 2.202, w, 0.128);
    a += 0.23*stripe(r, 2.432, w, 0.009);
    a += 0.044*stripe(r, 2.471, w+0.036, 0.082);
    a += 0.13*stripe(r, 2.576, w, 0.004);
    a *= 1.0 - 0.96*stripe(r, 1.61, w, 0.008);
    a *= 1.0 - 0.76*stripe(r, 1.852, w, 0.014);
    a *= 1.0 - 0.93*stripe(r, 2.114, w, 0.006);
    a *= 1.0 - 0.9*stripe(r, 2.28, w, 0.013);
    float dust = 0.67*radial(r, 47.0, w) + 0.69*radial(r, 113.0, w)
        + 0.59*radial(r, 267.0, w) + 0.56*radial(r, 624.0, w) + 0.62*radial(r, 1571.0, w);
    return max(0.0, a*exp2(1.94*dust));
}

vec3 marble(vec3 n, float t) {
    vec2 p = vec2(atan(n.x,n.z + 0.00001) - 0.23*sin(0.155*t),n.y);
    float wind = sin(17.0*p.y+0.8) + 0.63*sin(41.0*p.y);
    p = p + vec2(0.022*wind,0.0);
    p = whirl(p,vec2(-0.494,0.09),vec2(0.206,0.073),4.38);
    p = whirl(p,vec2(-0.233,0.275),vec2(0.156,0.076),-4.51+0.47*sin(0.25*t));
    p = whirl(p,vec2(0.298,0.26),vec2(0.27,0.129),5.14);
    p = whirl(p,vec2(0.62,0.167),vec2(0.114,0.061),-3.85);
    p = p + vec2(0.012*wind,0.0);
    float drift = fbm(p*vec2(16.0,37.0));
    float rift = fbm(p*vec2(29.0,103.0)+vec2(1.75*drift));
    if(abs(n.y)>0.774) {
        float polar = smoothstep(0.774,0.914,abs(n.y));
        vec2 spin = rot(0.047*t+3.75*dot(n.xz,n.xz))*n.xz;
        float ice = fbm(spin*21.6);
        drift = mix(drift,ice,polar);
        rift = mix(rift,fbm(spin*63.1+vec2(ice)),polar);
    }
    float y = p.y + 0.021*drift + 0.009*rift;
    float v = 0.485+0.111*sin(14.0*y+0.7)+0.092*cos(35.0*y);
    v += 0.46*valueNoise(vec2(y*16.0,8.0))+0.23*valueNoise(vec2(y*49.0,18.0));
    v += 0.16*valueNoise(vec2(y*159.0,3.0))+0.09*valueNoise(vec2(y*373.0,4.0));
    v += 0.17*drift + 0.087*rift;
    vec3 jade = mix(vec3(0.019,0.081,0.077),vec3(0.131,0.437,0.305),smoothstep(0.21,0.51,v));
    vec3 snow = mix(vec3(0.49,0.797,0.608),vec3(1.0,0.843,0.523),smoothstep(0.58,0.8,v));
    vec3 tint = mix(jade,snow,smoothstep(0.405,0.724,v));
    return tint*exp2(0.24*drift+0.33*rift);
}

vec3 saturn(vec3 skyColor, vec3 eye, vec3 ray, float time, float px) {
    vec3 light = normalize(vec3(-0.97,0.42,-0.49));
    float z = -dot(ray,eye);
    vec3 side = eye+z*ray;
    float miss = length(side);
    float depth = z-sqrt(max(0.0,1.0-miss*miss));
    float aa = z*px;
    float plane = -eye.y/min(ray.y,-0.00001);
    vec3 x = eye+ray*plane;
    float r = length(x);
    float w = max(0.0004,fwidth(r)*0.52);
    float cover = 1.0-smoothstep(1.0-aa,1.0+aa,miss);
    vec3 c = skyColor;
    if(cover > 0.0) {
        vec3 n = normalize(eye+depth*ray);
        float mu = dot(n,light);
        float rim = sat(1.0+dot(n,ray));
        float shadow = 1.0;
        if(n.y<0.0) {
            float rr = length(n-light*n.y/light.y);
            shadow = exp(-opticalDepth(rr,0.0058)*3.32);
        }
        vec3 lit = solar*shadow*(2.01*pow(sat(mu+0.036),0.78)+0.076*exp(-9.8*abs(mu)));
        vec3 dark = vec3(0.019,0.044,0.063)+frost*0.082*exp(-4.0*abs(n.y));
        vec3 color = marble(n,time)*(lit+dark)*(1.0-0.34*rim*rim);
        color += vec3(0.58,1.0,0.81)*(0.028+0.85*shadow*sat(mu+0.23))*pow(rim,3.36);
        c = mix(c,color,cover);
    }
    float day = sat(dot(side,light)/max(0.001,miss)+0.11);
    float h = abs(miss-1.0);
    c += mix(frost,solar,day)*(0.031+1.61*day)*exp(-137.0*h);
    c += vec3(0.41,0.71,0.64)*(0.007+0.133*day)*exp(-18.0*h);
    if(r>1.076 && r<2.65) {
        float lit = smoothstep(0.98,1.02,length(x-light*min(0.0,dot(x,light))));
        float dust = opticalDepth(r,w);
        float alpha = 1.0-exp(-dust*1.18/max(0.047,abs(ray.y)));
        if(plane>depth) {
            alpha *= 1.0-cover;
        }
        vec3 hue = mix(vec3(0.59,0.34,0.19),vec3(0.87,0.94,0.84),sat(0.55+radial(r,12.0,w)+radial(r,133.0,w)*0.68));
        vec3 band = hue*(solar*(0.134+0.68*sqrt(dust))*lit+frost*0.033);
        c = mix(c,band,alpha);
    }
    return c;
}

// Slopes, occlusion and ejecta for a single generation of impacts.
vec4 basin(vec2 p, vec2 sun, float slope, float width) {
    ivec2 cell = ivec2(floor(p));
    vec2 shift = vec2(hashCell(cell))*2.32830644e-10 - vec2(0.5);
    float radius = 0.042 + 0.209*hash(cell+ivec2(73,81));
    vec2 delta = fract(p)-vec2(0.5)-(0.92-2.46*radius)*shift;
    vec2 q = delta/radius;
    float r = max(0.0001,length(q));
    float aa = width/radius;
    float keep = 1.0-smoothstep(0.12,0.76,aa);
    if(r>1.46 || keep<=0.0) {
        return vec4(0.0);
    }
    float lip = exp(-sq((r-1.0)*9.0));
    float wall = smoothstep(0.22,0.88,r)*(1.0-smoothstep(0.91,1.04,r));
    float peak = exp(-sq(10.0*r));
    float tilt = 0.321*wall + 0.202*lip*(1.0-r)*13.0 - 0.23*peak;
    float proj = dot(q,sun);
    float rimDistance = sqrt(max(0.0,proj*proj+1.0-r*r))-proj;
    float depth = 0.131*sat(1.0-r*r) + 0.024*(1.0-lip);
    float shade = smoothstep(-0.026-aa*0.16,0.026+aa*0.16,depth-rimDistance*slope);
    shade *= 1.0-smoothstep(0.93,1.01,r);
    float rays = 0.22*exp(-sq(3.1*(r-1.0))) + 0.086*lip - 0.23*wall;
    return vec4(q*(tilt/r),shade,rays)*keep;
}

vec3 regolith(vec3 n, vec3 sun, float width) {
    vec2 uv = n.xz;
    vec2 p = uv*76.0;
    float lowRock = fbm(p);
    float mid = fbm(p*vec2(9.8,10.5)+vec2(1.81*lowRock));
    float dust = fbm(p*53.8);
    vec2 light = normalize(sun.xz);
    float slope = max(0.054,dot(n,sun)+0.052);
    vec2 q = (uv+vec2(0.027,0.0154))*48.0;
    q += vec2(0.014*mid,0.008*dust);
    float freq = 48.0;
    vec4 hits = basin(q*0.491 + vec2(0.141,0.42),light,slope,23.57*width);
    mat2 basis = rot(0.0);
    for(int k=0; k<7; k++) {
        vec4 impact = basin(q,basis*light,slope,freq*width);
        vec2 grad = transpose(basis)*impact.xy;
        hits += vec4(grad,impact.zw);
        basis = rot(1.1253)*basis;
        q = rot(1.1253)*q*1.986+vec2(17.372,24.396);
        freq *= 1.986;
    }
    float fine = 1.0-smoothstep(0.00022,0.00087,width);
    vec2 rubble = vec2(dust,fbm(p*81.52))*fine;
    vec2 grains = vec2(valueNoise(p*313.0),valueNoise(p*432.6));
    vec2 bumps = vec2(lowRock,mid)*0.135+rubble*0.156+0.054*grains*fine;
    vec2 normalXZ = n.xz-hits.xy+bumps;
    vec3 normal = normalize(vec3(normalXZ.x,n.y,normalXZ.y));
    float night = 1.0-sat(hits.z);
    float sunlit = sat(dot(normal,sun))*night;
    float albedo = exp2(0.727*lowRock+0.51*mid+0.36*dust*fine+hits.w);
    vec3 gray = vec3(0.67,0.706,0.796)*albedo;
    vec3 fill = frost*(0.009+0.015*sat(0.45+mid))*mix(0.15,1.0,night);
    return gray*(1.06*solar*sunlit + fill);
}

vec3 glare(vec2 p) {
    float r = length(p);
    float star = 0.00044/(r*r+0.000021);
    float ray = exp(-abs(p.y)*530.0-2.9*abs(p.x));
    float angle = atan(p.y,p.x+0.00001);
    float spikes = pow(abs(sin(angle*3.0+0.78)),137.0);
    float pattern = valueNoise(p*65.0/max(r,0.0001));
    float corona = exp(-14.0*r)*(1.19+0.61*spikes+0.39*pattern);
    return solar*(star+0.137*ray+0.632*corona+0.094*exp(-4.54*r));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = iTime;
    float k = sin((iCameraTime-3.5)*0.238);
    float yaw = 0.044+0.14*k+iCamera.x*0.84;
    float tilt = 0.304-0.066*k+iCamera.y*0.51;
    vec3 eye = vec3(sin(yaw)*cos(tilt),sin(tilt),cos(yaw)*cos(tilt));
    vec3 east = vec3(cos(yaw),0.0,-sin(yaw));
    vec3 north = cross(eye,east);
    vec2 uv = (fragCoord-0.5*iResolution.xy)/iResolution.y;
    float f = 1.43*exp(0.85*iCamera.z);
    vec2 center = vec2(0.091-0.087*k,0.108+0.014*k);
    vec2 p = rot(-0.327+0.07*k)*(uv-center);
    vec3 rd = normalize(p.x*east+p.y*north-eye*f);
    vec3 color = saturn(sky(rd),eye*(4.42-0.42*k),rd,t,1.0/(f*iResolution.y));
    vec2 sunUV = vec2(-0.712+0.109*k-0.39*iCamera.x,0.114-0.043*k+0.163*iCamera.y);
    vec3 sun = normalize(vec3(sunUV,-1.43));
    vec2 moonUV = rot(0.073-0.041*k)*uv;
    vec3 ray = normalize(vec3(moonUV,-f));
    float angle = -0.065*sin((iCameraTime-3.5)*0.216)+iCamera.y*0.041;
    float altitude = 1.011-0.003*k-0.005*iCamera.z;
    vec3 ro = vec3(0.0,altitude,0.0);
    float d = -dot(ro,ray);
    vec3 side = ro+d*ray;
    float b = length(side);
    float aa = d/(f*iResolution.y);
    if(d>0.0 && b<1.0+aa) {
        float hit = d-sqrt(max(0.0,1.0-b*b));
        vec3 n = normalize(ro+ray*hit);
        vec2 shift = rot(angle)*n.yz;
        vec2 arc = rot(iCamera.x*0.043-0.006*k)*vec2(n.x,shift.x);
        vec3 local = vec3(arc,shift.y);
        float width = hit/(f*iResolution.y)*inversesqrt(max(0.0001,-dot(n,ray)));
        vec3 rock = regolith(local,sun,width);
        color = mix(color,rock,1.0-smoothstep(1.0-aa,1.0+aa,b));
    }
    color += glare(uv-sunUV*f/1.43);
    color *= max(0.31,1.094-0.34*dot(uv,uv));
    color = pow(vec3(1.0)-exp(-max(color,vec3(0.0))*1.51),vec3(0.47));
    fragColor = vec4(color,1.0);
}
