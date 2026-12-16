const vec3 sun = vec3(0.882, 0.46, -0.102);
const vec3 frost = vec3(0.48, 0.7, 1.0);
const vec3 fire = vec3(1.0, 0.12, 0.012);

mat2 rotate(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float sat(float a) {
    return clamp(a, 0.0, 1.0);
}

float square(float a) {
    return a*a;
}

uint mixBits(uint a) {
    a = (a ^ (a >> 16u))*0x7feb352du;
    a = (a ^ (a >> 15u))*0x846ca68bu;
    return a ^ (a >> 16u);
}

float seed(uint a) {
    return float(mixBits(a)) * (1.0/4294967296.0);
}

uint cell(ivec2 p) {
    return uint(p.x)*10530823u + uint(p.y)*30391739u;
}

// Value and derivatives in the local rock frame.
vec4 rockNoise(vec3 p) {
    ivec3 q = ivec3(floor(p));
    uint k = cell(q.xy) + 928543u*uint(q.z);
    vec3 f = fract(p), u = f*f*(3.0 - 2.0*f);
    vec4 a = vec4(seed(k), seed(k + 10530823u), seed(k + 30391739u), seed(k + 40922562u));
    k += 928543u;
    vec4 b = vec4(seed(k), seed(k + 10530823u), seed(k + 30391739u), seed(k + 40922562u));
    vec4 z = mix(a, b, u.z);
    vec2 x = mix(z.xz, z.yw, u.x);
    vec4 dz = b - a;
    vec3 g = vec3(mix(z.y-z.x, z.w-z.z, u.y), x.y-x.x,
                  mix(mix(dz.x, dz.y, u.x), mix(dz.z, dz.w, u.x), u.y));
    return vec4(mix(x.x, x.y, u.y) - 0.5, g*f*(1.0-f)*6.0);
}

float basalt(vec3 p) {
    float sum = 0.0;
    float a = 1.0;
    for(int i=0; i<5; ++i) {
        sum += rockNoise(p).x*a;
        p = p.zxy*2.09 + vec3(5.1, 19.6, 9.8);
        a *= 0.52;
    }
    return sum;
}

float faults(vec3 p) {
    ivec3 id = ivec3(floor(p));
    vec3 f = fract(p);
    vec2 nearest = vec2(9.0);
    for(int k=-1; k<=1; ++k)
    for(int j=-1; j<=1; ++j)
    for(int i=-1; i<=1; ++i) {
        ivec3 c = ivec3(i, j, k);
        ivec3 v = id + c;
        uint h = mixBits(cell(v.xy) + uint(v.z)*928543u);
        vec3 center = 0.07 + 0.86*vec3(uvec3(h, h>>10u, h>>20u) & 1023u)/1023.0;
        vec3 d = vec3(c)+center-f;
        float r = dot(d,d);
        nearest.y = min(nearest.y, max(nearest.x, r));
        nearest.x = min(nearest.x, r);
    }
    return sqrt(nearest.y)-sqrt(nearest.x);
}

float band(float r, float c, float h, float px) {
    return (1.0 - smoothstep(h-px, h+px, abs(r-c)))*min(1.0, h/px);
}

float radialNoise(float r, float f, float px) {
    float t = r*f;
    uint k = uint(floor(t));
    float n = mix(seed(k), seed(k+1u), smoothstep(0.0, 1.0, fract(t)));
    return (n-0.5)*(1.0-smoothstep(0.25,1.45,f*px));
}

float lanes(float r, float px) {
    float d = 0.042*band(r,1.35,0.19,0.15+px)
            + 0.41*band(r,1.511,0.078,px+0.009)
            + 0.078*band(r,1.665,0.082,px+0.005)
            + 0.67*band(r,1.861,0.108,px)
            + 0.17*band(r,2.012,0.048,px+0.012)
            + 0.30*band(r,2.146,0.007,px)
            + 0.34*band(r,2.29,0.087,px+0.03)
            + 0.07*band(r,2.53,0.112,px+0.13)
            + 0.15*band(r,2.451,0.005,px);
    d *= 1.0 - 0.9*band(r,1.927,0.016,px);
    d *= 1.0 - 0.86*band(r,1.834,0.005,px);
    d *= 1.0 - 0.76*band(r,2.286,0.009,px);
    return d;
}

float ringLight(vec3 p) {
    vec3 offset = p-sun*min(0.0,dot(p,sun));
    return smoothstep(0.965,1.041,length(offset));
}

vec3 stars(vec2 p, float density, float width) {
    uint h = cell(ivec2(floor(p)));
    float a = seed(h);
    if (a>density) return vec3(0);
    vec2 d = fract(p)-0.13-0.74*vec2(seed(h+9u),seed(h+2u));
    float r = dot(d,d)/square(width);
    return square(a/density)*(exp(-r)+0.036*exp(-r*0.08))*mix(frost,vec3(1.0,0.65,0.34),seed(h+4u));
}

vec3 space(vec3 ray) {
    vec2 uv = vec2(atan(ray.x,-ray.z),asin(clamp(ray.y,-1.0,1.0)));
    float dust = basalt(ray*8.9);
    float l = exp2(3.6*dust - 7.0*abs(ray.y+0.77*ray.x+0.12+0.29*dust));
    vec3 sky = vec3(0.00054,0.0008,0.0022) + 0.015*l*frost;
    sky += stars(uv*138.0,0.151,0.092)*0.28 + stars(uv*39.0,0.059,0.043)*1.1;
    return sky;
}

vec3 lithosphere(vec3 n, vec3 ray, float t, float px) {
    vec3 p = n;
    mat2 spin = rotate(0.08-t*0.046);
    p.xz = spin*p.xz;
    float mu = dot(n,sun);
    float face = sat(-dot(ray,n));
    // Distort the cell boundaries before splitting the crust.
    vec3 warp = vec3(basalt(3.5*p),basalt(4.9*p+9.0),basalt(8.7*p-5.0));
    vec3 q = p + warp*vec3(0.168,0.112,0.095);
    float fissure = faults(q*3.36+8.75);
    vec4 a = rockNoise(q*37.0), b = rockNoise(p*82.0), c = rockNoise(p*204.0);
    float fine = 1.0 - smoothstep(0.4,1.8,px*204.0/max(0.1,face));
    float grain = a.x+0.71*b.x+0.48*c.x*fine;
    vec3 g = (-a.yzw + b.yzw*0.75 + c.yzw*fine*0.58);
    g.xz = transpose(spin)*g.xz;
    vec3 normal = normalize(n + (g-dot(g,n)*n)*0.39);
    float slope = sat(dot(normal,sun));
    float shine = pow(sat(dot(normal, normalize(sun-ray))),14.0)*0.15;
    float shade = 1.0;
    if(n.y<0.0) shade = exp(-4.2*lanes(length(n - sun*n.y/sun.y),0.011));
    vec3 rock = mix(vec3(0.085,0.071,0.072),vec3(0.28,0.298,0.335),sat(0.5+warp.y+0.3*grain));
    rock *= exp2(1.6*grain+0.9*warp.z);
    vec3 color = rock*vec3(0.029,0.046,0.096);
    color += (rock*slope*1.04+shine)*vec3(0.72,0.86,1.0)*smoothstep(-0.05,0.31,mu)*shade;
    float vent = basalt(p*2.55+5.91);
    float pressure = 0.47 + 0.91*vent + 0.63*warp.y;
    float d = max(0.0,fissure+0.061*grain-0.021*pressure);
    float heat = smoothstep(0.14,0.91,pressure+0.31*grain);
    float hot = 0.85+0.34*sin(1.07*t+warp.z*11.1+q.y*17.0);
    float pulse = 0.94+0.27*rockNoise(p*49.0+t*0.4).x;
    float channel = exp(-d*(52.0-25.0*heat));
    float pool = smoothstep(0.88,1.38,pressure+0.26*grain-1.1*d);
    float fault = min(1.0,channel+pool);
    float vein = exp(-40.0*abs(rockNoise(q*8.77).x+grain*0.076));
    vein *= sat(0.56+grain*1.7);
    float energy = (fault*4.27 + 1.3*vein)*heat*hot*pulse;
    vec3 melt = fire*energy + vec3(1.1,0.31,0.041)*energy*energy*0.21;
    melt += vec3(1.0,0.068,0.009)*heat*(0.78*exp(-d*8.5)+0.046);
    color += melt*smoothstep(0.015,0.32,face);
    return color + frost*(0.014+0.65*sat(mu)*shade)*pow(1.0-face,3.5);
}

vec3 belt(vec3 behind, vec3 x, vec3 ray, float px) {
    float r = length(x);
    float base = lanes(r,px);
    float lit = ringLight(x);
    float grains = radialNoise(r,32.0,px) + radialNoise(r,76.0,px)
                 + 0.86*radialNoise(r,231.0,px) + 0.72*radialNoise(r,683.0,px);
    float d = base*exp2(1.77*grains);
    float weight = 1.0-exp(-3.75*d/max(0.025,abs(ray.y)));
    vec3 mineral = mix(vec3(0.47,0.21,0.08),vec3(0.98,0.77,0.51),
                       sat(0.48+radialNoise(r,18.0,px)+0.62*grains));
    vec3 drift = x;
    drift.xz = rotate(-0.05*iTime)*x.xz;
    float rock = rockNoise(drift*227.0).x*(1.0-smoothstep(0.86,4.0,227.0*px));
    vec3 light = vec3(0.011,0.02,0.038) + lit*vec3(0.87,0.95,1.0);
    vec3 bandColor = mineral*light*(0.08+0.59*sqrt(d))*exp2(0.98*rock);
    bandColor += fire*0.032/max(0.1,r*r-1.0);
    return mix(behind,bandColor,weight);
}

// Debris above the dust sheet. Each cell moves on a circular orbit.
vec3 rubble(vec3 color, vec3 ro, vec3 rd, float limit, float height, float size, float motion) {
    if(rd.y>=-0.004) return color;
    float t = (height-ro.y)/rd.y;
    vec3 x = ro+rd*t;
    float r = length(x);
    if(t>limit || r<1.24 || r>2.88) return color;
    mat2 turn = rotate(motion*iTime);
    vec2 q = turn*x.xz/size;
    uint id = cell(ivec2(floor(q)));
    float f = seed(id);
    if(f<0.32) return color;
    vec2 d = fract(q)-0.5-0.40*(vec2(seed(id+15u),seed(id+22u))-0.5);
    float radius = 0.012+0.052*f*f*f;
    float aa = t/(1.45*size*iResolution.y);
    vec2 u = transpose(turn)*d;
    vec3 offset = vec3(u.x,0.0,u.y);
    vec3 foot = offset-rd*dot(offset,rd);
    float b = length(foot);
    if(b>radius*1.2+aa) return color;
    float density = smoothstep(1.33,1.69,r)*(1.0-smoothstep(2.47,2.78,r));
    float lit = ringLight(x);
    float projected = smoothstep(0.08,0.3,abs(rd.y));
    projected *= 1.0-smoothstep(0.226,0.3,max(abs(d.x),abs(d.y)));
    float grain = rockNoise(foot*1.5/radius+vec3(f*300.0)).x;
    radius *= 1.0+0.38*grain;
    float coverage = density*min(1.0,radius/aa)*(1.0-smoothstep(radius-aa,radius+aa,b))*projected;
    float n = sqrt(max(0.0,radius*radius-b*b));
    vec3 normal = normalize(foot-rd*n);
    vec3 tint = mix(vec3(0.26,0.16,0.1),vec3(0.86,0.68,0.52),seed(id+28u));
    normal = normalize(normal+0.18*rockNoise(5.1*normal).yzw);
    vec3 dust = tint*(lit*sat(dot(normal,sun))*1.69+fire*(0.09/r)+0.023);
    return mix(color,dust,coverage);
}

vec3 satellite(vec3 col, vec3 ro, vec3 rd, float limit, float t, float px) {
    vec3 pos = vec3(1.23,1.26,0.39);
    pos.xz = rotate(-0.034*t)*pos.xz;
    vec3 v = ro-pos;
    float tm = -dot(v,rd);
    vec3 hit = v+rd*tm;
    float dist = length(hit), R=0.157;
    if(dist>R+px || tm>limit) return col;
    vec3 n = normalize(hit-rd*sqrt(max(0.0,R*R-dist*dist)));
    float grain = basalt(n*7.3) + 0.42*basalt(n*23.7);
    vec3 normal = normalize(n + 0.24*rockNoise(n*17.4).yzw);
    float light = sat(dot(normal,sun))*smoothstep(-0.08,0.32,dot(n,sun));
    vec3 bounce = fire*0.065*sat(dot(n,-normalize(pos)));
    vec3 moon = (0.007*frost + bounce + vec3(0.76,0.65,0.5)*light)*exp2(2.11*grain);
    return mix(moon,col,smoothstep(R-px,R+px,dist));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord-0.5*iResolution.xy)/iResolution.y;
    float t = iTime;
    float u = sin(0.249*(iCameraTime-3.5));
    float yaw = 0.303*u+iCamera.x, elev = max(0.038,0.233-0.12*u+iCamera.y);
    float distanceToPlanet = 4.18-0.68*u;
    vec3 eye = vec3(sin(yaw)*cos(elev),sin(elev),cos(yaw)*cos(elev));
    vec3 right = vec3(cos(yaw),0,-sin(yaw));
    vec3 up = cross(eye,right);
    vec3 ro = eye*distanceToPlanet;
    float focal = 1.36*exp(iCamera.z);
    vec2 screen = rotate(0.52 - 0.17*u)*(uv-vec2(-0.047+0.078*u,0.014+0.046*u));
    vec3 rd = normalize(right*screen.x + up*screen.y - eye*focal);
    float center = -dot(ro,rd);
    vec3 foot = ro+rd*center;
    float impact = length(foot), px = center/(iResolution.y*focal);
    float nearHit = center - sqrt(max(0.0,1.0-impact*impact));
    float limit = impact<1.0 ? nearHit : 1e4;
    float plane = -ro.y/min(-0.0001,rd.y);
    vec3 x = ro + rd*plane;
    float r = length(x);
    // Blur bands narrower than their projected footprint.
    float ringPx = max(0.00018,0.59*fwidth(r));
    vec3 color = vec3(0);
    if(impact>1.0-px) color = space(rd);
    if(impact<1.0+px) {
        vec3 n = normalize(ro + rd*nearHit);
        vec3 crust = lithosphere(n,rd,t,px);
        color = mix(crust,color,smoothstep(1.0-px,1.0+px,impact));
    }
    float rim = sat(dot(foot/max(0.0001,impact),sun)+0.09);
    float h = abs(impact-1.0);
    color += (frost*rim*1.59 + fire*0.19)*exp(-h*133.0);
    color += (frost*rim*rim*0.117+fire*0.064)*exp(-h*17.0);
    if (plane<limit && r>1.0 && r<2.81) color = belt(color,x,rd,ringPx);
    color = rubble(color,ro,rd,limit,0.033,0.098,-0.052);
    color = rubble(color,ro,rd,limit,0.083,0.186,-0.041);
    color = satellite(color,ro,rd,limit,t,px);
    color *= max(0.19,1.18-0.51*dot(uv,uv));
    color = pow(1.0-exp(-color*1.37),vec3(0.462));
    fragColor = vec4(color,1.0);
}
