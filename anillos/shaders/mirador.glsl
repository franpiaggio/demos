const vec3 solar = vec3(1.0, 0.80, 0.61), frost = vec3(0.38, 0.49, 1.0);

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
    i = (i ^ i.yx >> 13u)*uvec2(2246822519u, 668265263u);
    return (i ^ i.yx >> 15u)*2246822519u;
}

float hash(ivec2 c) {
    return float(hashCell(c).x)*2.32830644e-10;
}

float valueNoise(vec2 p) {
    ivec2 v = ivec2(floor(p));
    vec2 u = fract(p);
    u = u*u*(3.0 - 2.0*u);
    return mix(mix(hash(v), hash(v + ivec2(1, 0)), u.x), mix(hash(v + ivec2(0, 1)), hash(v + 1), u.x),
        u.y) - 0.5;
}

float fbm(vec2 p) {
    float a = 0.0, w = 1.0;
    for (int i = 0; i < 5; i++) {
        a += w*valueNoise(p);
        p = mat2(1.61, 1.23, -1.23, 1.61)*p + 13.051;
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

float section(float r, float edge, float w, float x) {
    return 1.0 - smoothstep(x - w, x + w, abs(r - edge));
}

float ring(float r, float w) {
    float band = 0.09*section(r, 1.294, w + 0.071, 0.16);
    band += 0.265*section(r, 1.517, w + 0.011, 0.13);
    band += 0.85*section(r, 1.785, w, 0.155);
    band += 0.32*section(r, 1.962, w + 0.007, 0.024);
    band += 0.055*section(r, 2.033, w, 0.028);
    band += 0.54*section(r, 2.176, w, 0.11);
    band += 0.25*section(r, 2.327, w + 0.001, 0.0038);
    band += 0.09*section(r, 2.345, w + 0.003, 0.002);
    band += 0.047*section(r, 2.51, w + 0.09, 0.15);
    band *= 1.0 - 0.85*section(r, 1.817, w, 0.009);
    band *= 1.0 - 0.91*section(r, 2.243, w, 0.008);
    band *= 1.0 - 0.77*section(r, 1.587, w, 0.018);
    float detail = 0.75*radial(r, 31.0, w) + 0.84*radial(r, 81.0, w) + 0.59*radial(r, 221.0, w)
        + 0.5*radial(r, 593.0, w) + 0.49*radial(r, 1817.0, w);
    return max(0.0, band*exp2(detail*1.63));
}

vec2 whirl(vec2 p, vec2 center, vec2 radius, float turn) {
    vec2 q = (p - center)/radius;
    return center + radius*(rot(turn*exp(-0.78*dot(q, q)))*q);
}

vec3 atmosphere(vec3 normal, float t) {
    vec2 p = vec2(atan(normal.x, normal.z) + 0.043*t, normal.y);
    float speed = 0.046*sin(17.0*p.y + 1.2) + 0.033*sin(33.0*p.y - 3.0);
    p.x += speed*t*0.097;
    p = whirl(p, vec2(-0.08, 0.337), vec2(0.19, 0.093), -4.4 + 0.19*t);
    p = whirl(p, vec2(0.58, 0.064), vec2(0.101, 0.061), 3.55);
    p = whirl(p, vec2(0.32, -0.267), vec2(0.19, 0.083), 5.0 - 0.23*t);
    p = whirl(p, vec2(-0.42, 0.195), vec2(0.08, 0.05), 3.3);
    p.x += speed*t*0.39;
    float turbulence = fbm(p*vec2(17.0, 27.0));
    p.y += 0.032*turbulence + 0.016*valueNoise(p*vec2(38.0, 76.0) + 5.0*turbulence);
    float whorls = fbm(p*vec2(37.0, 111.0) + 1.8*turbulence);
    float lat = p.y + 0.009*whorls;
    float l = 0.47 + 0.125*sin(20.0*lat + 0.4) + 0.114*sin(49.0*lat - 1.4);
    l += 0.34*valueNoise(vec2(15.0, lat*27.0)) + 0.19*valueNoise(vec2(17.0, lat*79.0))
        + 0.156*valueNoise(vec2(1.0, lat*150.0));
    l += 0.095*valueNoise(vec2(21.0, lat*394.0)) + 0.14*turbulence + 0.13*whorls;
    vec3 albedo = mix(vec3(0.161, 0.027, 0.045), vec3(0.68, 0.248, 0.205), smoothstep(0.138, 0.55, l));
    albedo = mix(albedo, vec3(0.94, 0.848, 0.704), smoothstep(0.39, 0.83, l));
    albedo = mix(albedo, vec3(0.212, 0.202, 0.385), smoothstep(0.51, 0.98, abs(lat) + 0.06*whorls));
    albedo += vec3(0.023, 0.052, 0.076)*smoothstep(0.4, 0.71, -lat);
    return albedo*(1.0 + 0.22*whorls + 0.24*l);
}

vec3 starLayer(vec2 p, float th, float rad) {
    ivec2 i = ivec2(floor(p));
    float fade = hash(i);
    if (fade < th) return vec3(0.0);
    float k = (fade - th)/(1.0 - th);
    vec2 v = fract(p) - 0.14 - 0.72*vec2(hashCell(i + 15))*2.32830644e-10;
    float q = dot(v, v)/sq(rad);
    return mix(vec3(1.0, 0.61, 0.3), vec3(0.36, 0.63, 1.0), hash(i - 50))*(exp(-q)
        + 0.068*exp(-q*0.099))*k*k*k;
}

vec3 sky(vec2 p, bool reflected) {
    vec2 z = rot(-0.72)*(p-vec2(-0.31,0.31));
    float cloud = fbm(z*vec2(4.0,9.5));
    float dust = fbm(z*vec2(15.0,37.0)+cloud*1.59);
    float ribbon = z.y + 0.116*cloud+0.034*dust;
    float veil = exp2(-7.4*abs(ribbon)+1.86*cloud+1.34*dust);
    float lane = exp(-28.0*abs(ribbon+0.055*cloud));
    vec3 c = vec3(0.0019,0.004,0.016) +vec3(0.006,0.024,0.104)*exp(-3.5*p.y);
    c += mix(vec3(0.006,0.016,0.053),vec3(0.111,0.071,0.082),
        smoothstep(0.22,1.15,veil))*veil*(1.0-0.9*lane);
    if (!reflected) {
        c += starLayer(p*37.0,0.939,0.029)*2.44;
        c += starLayer(p*125.0,0.86,0.067)*1.0;
        c += starLayer(p*281.0,0.892,0.103)*(0.22+0.83*veil);
    }
    return c;
}

// Orthographic projection for the distant planet.
vec3 giant(vec3 c, vec2 p, float t, float aa) {
    vec2 u = rot(-0.367)*(p - vec2(0.074,0.376))/0.251;
    float radius = length(u);
    vec3 eye = normalize(vec3(-0.045,0.245,1.0));
    vec3 right = normalize(cross(vec3(0.0,1.0,0.0),eye));
    vec3 up = cross(eye,right);
    vec3 sun = normalize(vec3(-1.08,0.09,-0.25));
    vec3 foot = u.x*right+u.y*up;
    float depth = sqrt(max(0.0, 1.0-radius*radius));
    float tr = -foot.y/eye.y;
    vec3 x = foot + tr*eye;
    float r = length(x);
    float w = max(0.0014, aa*2.5*mix(1.0,4.0,abs(x.z)/max(0.001,r)));
    float diff = radius-1.0;
    float cover = 1.0-smoothstep(-aa*4.0, aa*4.0,diff);
    if (cover>0.0) {
        vec3 n = normalize(foot+depth*eye);
        float mu = dot(n,sun);
        float rim = 1.0-depth;
        float shade = 1.0;
        if (n.y<0.0) shade = exp(-ring(length(n-n.y*sun/sun.y),0.008)*4.0);
        vec3 albedo = atmosphere(n,t);
        vec3 lit = 1.6*solar*pow(sat(mu+0.035),0.72)*shade;
        vec3 deep = vec3(0.024,0.024,0.079)+0.008*frost;
        vec3 surface = albedo*(lit+deep) + vec3(0.005,0.008,0.029);
        surface += mix(frost,solar,sat(mu+0.27))*(0.034+0.53*sat(mu+0.13))*pow(rim,2.82);
        c = mix(c,surface,cover);
    }
    float phase = sat(dot(foot,sun)/max(radius,0.0001)+0.095);
    c += mix(frost,solar,phase)*(0.02+1.24*phase)*exp(-137.0*abs(diff));
    c += vec3(0.16,0.086,0.067)*phase*phase*exp(-10.8*abs(diff));
    if(r>1.03 && r<2.83) {
        float penumbra = length(x - sun*min(dot(x,sun),0.0));
        float light = smoothstep(0.976,1.024,penumbra);
        float dust = ring(r,w);
        vec3 hue = mix(vec3(1.0,0.49,0.31),vec3(0.86,0.74,0.69),
            sat(0.58+0.8*radial(r,17.0,w)+0.75*radial(r,51.0,w)));
        vec3 band = hue*((0.12+0.48*sqrt(dust))*light+0.068*frost);
        float alpha = (1.0-exp(-dust*4.15))*(tr>depth ? 1.0 : 1.0-cover);
        c = mix(c,band,alpha);
    }
    return c;
}

float ridge(vec2 p) {
    float h = 0.0, w = 0.54;
    for (int i=0;i<7;i++) {
        float f = 1.0-abs(1.97*valueNoise(p));
        h += w*f*f;
        p = mat2(1.91,0.78,-0.78,1.91)*p + vec2(26.56,-5.57);
        w *= 0.49;
    }
    return h;
}

float jagged(float x, float z) {
    float n = 0.0, amp = 0.6;
    for(int i=0;i<7;i++) {
        n += amp*valueNoise(vec2(x,z));
        amp *= 0.52;
        x = x*2.174+28.57;
    }
    return n;
}

vec3 peaks(vec3 color, vec2 p, float aa) {
    float x = p.x, y = p.y;
    float left = 0.409 - abs(x+0.484)*1.09;
    left = max(left,0.321-1.24*abs(x+0.361));
    left = max(left,0.355-0.68*abs(x+0.72));
    float right = 0.33 - abs(x-0.626)*0.89;
    right = max(right,0.222-1.42*abs(x-0.482));
    right = max(right,0.298-0.9*abs(x-0.91));
    float base = max(0.022,max(left,right));
    float amp = 0.052+0.31*base;
    float signX = x<0.0 ? 1.0 : -1.0;
    float peak = base + amp*(jagged(x*18.0,6.5)+0.28*jagged(x*48.0,3.0));
    float height = peak-y;
    if (height < -aa) return color;
    vec2 q = p*vec2(13.9,5.6);
    q.x += signX*(1.65*y+0.21*fbm(p*16.0));
    q.y += 0.37*fbm(1.28*q);
    q += 0.061*fbm(p*63.0);
    float cliff = ridge(q);
    float gully = ridge(q*3.86 + 0.66*cliff);
    float chips = fbm(q*12.0+vec2(0.12,gully));
    float relief = 0.46*cliff+0.54*gully+0.21*chips;
    float lit = smoothstep(0.5,0.84,relief+0.248*(1.0-smoothstep(0.0,0.085,height)));
    float ice = smoothstep(0.32,0.39,y+0.42*(relief-0.43)+0.35*chips+0.036*lit);
    vec3 albedo = vec3(0.002,0.004,0.012)+vec3(0.016,0.022,0.061)*relief;
    albedo += vec3(0.06,0.091,0.21)*ice*relief;
    float sunset = exp(-9.0*height)*lit;
    albedo += vec3(0.83,0.286,0.18)*(0.195+0.75*ice)*(0.45+relief)*sunset*sat(0.55+signX*0.35);
    albedo += vec3(0.026,0.048,0.108)*exp(-13.0*y);
    return mix(color,albedo,smoothstep(-aa,aa,height));
}

vec2 waves(vec2 p, float t) {
    vec2 water = vec2(p.x/(0.24+p.y)*8.0, log(0.064+p.y)*89.0);
    float a = valueNoise(water*0.31+vec2(-t*0.61,t*1.06));
    float b = valueNoise(water*0.88+vec2(t*0.54,1.49*t) + a*1.54);
    float c = valueNoise(water*1.95+vec2(-0.34*t,t*2.1)+b*1.27);
    return vec2(b*0.61+c*0.39,0.57*a+0.27*b+0.16*c);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord-0.5*iResolution.xy)/iResolution.y;
    float t = iTime;
    float pan = sin((iCameraTime-3.5)*0.317);
    float scale = (1.0-0.086*pan)*exp(-0.86*iCamera.z);
    float aa = 0.83*scale/iResolution.y;
    vec2 v = uv*scale+vec2(0.044*pan+0.47*iCamera.x,0.193+0.034*pan+0.54*iCamera.y);
    bool water = v.y<0.0;
    vec2 p = vec2(v.x,abs(v.y));
    float depth = p.y;
    vec2 ripple=vec2(0.0);
    if (water) {
        ripple = waves(p,t);
        p += ripple*vec2(0.01+0.138*depth,0.01+0.59*depth);
        p.y = abs(p.y);
    }
    vec3 c = sky(p,water);
    c = giant(c,p,4.6*sin(0.158*t-0.53),aa);
    vec2 sun = vec2(-0.164,0.092);
    vec2 d = p-sun;
    float dist = length(d);
    vec3 gold = vec3(1.0,0.398,0.176);
    float dusk = exp(-6.2*abs(d.x));
    c = c*mix(vec3(1.0), vec3(0.91,0.36,0.225),exp(-p.y*7.0));
    c += vec3(0.145,0.04,0.092)*exp(-6.29*p.y);
    c += vec3(0.45,0.15,0.054)*exp(-sq(p.y*8.0));
    c += gold*(0.19*exp(-4.6*dist)+0.017/(dist+0.0038)+2.46*exp(-112.0*dist));
    c += gold*vec3(1.1,1.6,2.9)*(1.0-smoothstep(0.012-aa,0.012+aa,dist))*3.3;
    float h = 0.04 + 0.147*abs(p.x) + 0.086*jagged(10.0*p.x,8.5);
    c = mix(vec3(0.069,0.056,0.127)+gold*0.36*dusk, c, smoothstep(h-aa,h+aa,p.y));
    float h2 = 0.026+0.131*abs(p.x-0.07)+0.042*jagged(21.0*p.x+1.5,1.0);
    c = mix(vec3(0.026,0.036,0.089)+gold*0.13*dusk, c, smoothstep(h2-aa,h2+aa,p.y));
    c += gold*(0.058+0.39*dusk)*exp(-26.0*p.y);
    c = peaks(c,p+vec2(0.021*pan+0.055*iCamera.x,0.0),aa);
    float fog = fbm(vec2(p.x*4.5-0.075*t,p.y*46.0));
    c += vec3(0.22,0.19,0.36)*exp(-30.0*abs(p.y-0.044))*sat(fog+0.24);
    c += gold*(0.132*exp(-10.0*dist)+0.114*exp(-abs(d.y)*172.0-abs(d.x)*6.8));
    vec2 b = p+vec2(0.102*pan+0.24*iCamera.x,0.0);
    float rim = max(-0.445*(b.x+0.348),0.36*(b.x-0.421));
    float edge = smoothstep(-0.04,0.27,rim);
    rim += (0.023+0.095*edge)*jagged(15.0*b.x,13.0)+0.009*jagged(63.0*b.x,31.0);
    rim = max(rim, 0.016-0.36*abs(b.x-0.31)+0.022*jagged(58.0*b.x,2.32));
    rim = max(rim, 0.028-0.73*abs(b.x+0.289)+0.016*jagged(65.0*b.x,4.34));
    vec3 basalt = vec3(0.0006,0.0013,0.0045);
    if(p.y<rim+aa){
        float crag = ridge(b*vec2(24.0,12.0)+0.45*fbm(b*vec2(39.0,18.0)));
        float chips = jagged(b.x*169.0,b.y*90.0);
        float haze = exp(-13.0*abs(rim-p.y));
        basalt += vec3(0.005,0.009,0.024)*(crag+chips*0.18)*haze;
        basalt += vec3(0.126,0.091,0.138)*smoothstep(0.68,0.92,crag+0.35*chips)*haze;
    }
    c = mix(basalt,c,smoothstep(rim-aa,rim+aa,p.y));
    if(water) {
        float glint = smoothstep(0.074,0.33,ripple.x);
        float path = exp(-abs(d.x)/(0.019+0.31*depth));
        c *= vec3(0.54,0.611,0.748)*(1.0-0.62*depth);
        c += vec3(0.008,0.015,0.038)*(0.36+ripple.y);
        c += gold*(0.035+1.14*glint)*path;
    }
    c *= max(0.38,1.05-0.46*dot(uv,uv));
    c = pow(1.0-exp(-1.61*max(c,0.0)),vec3(0.48));
    c += (hash(ivec2(fragCoord))-0.5)/255.0;
    fragColor = vec4(c,1.0);
}
