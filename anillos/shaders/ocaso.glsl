const vec3 amber = vec3(1.0, 0.54, 0.235);
const vec3 ice = vec3(0.198, 0.414, 0.87);

float sat(float x) { return clamp(x, 0.0, 1.0); }
float sq(float x) { return x*x; }

mat2 turn(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float seed(ivec2 c) {
    uint n = uint(c.x)*3259249681u + uint(c.y)*1121748277u;
    n = (n ^ (n >> 16))*2246822519u;
    n = (n ^ (n >> 13))*3266489917u;
    return float(n ^ (n >> 16))*2.32830644e-10;
}

float noise2D(vec2 p) {
    ivec2 c = ivec2(floor(p));
    vec2 u = smoothstep(vec2(0.0), vec2(1.0), fract(p));
    return mix(mix(seed(c), seed(c+ivec2(1,0)), u.x),
               mix(seed(c+ivec2(0,1)), seed(c+1), u.x), u.y) - 0.5;
}

float cloud(vec2 p) {
    float v = 0.0, a = 1.0;
    for (int i = 0; i < 5; i++) {
        v += a*noise2D(p);
        p = mat2(1.47, 1.41, -1.41, 1.47)*p + 7.83;
        a *= 0.55;
    }
    return v;
}

vec3 field(vec2 p, float size, float cut) {
    ivec2 c = ivec2(floor(p));
    float a = seed(c);
    if (a < cut) return vec3(0.0);
    vec2 v = fract(p) - 0.15 - 0.7*vec2(seed(c+97), seed(c-127));
    float q = dot(v,v)/sq(size);
    float mag = sq((a-cut)/(1.0-cut));
    vec3 hue = mix(vec3(1.0,0.58,0.32), vec3(0.47,0.68,1.0), seed(c+11));
    return hue * (exp(-q) + 0.062*exp(-0.062*q)) * mag;
}

vec3 night(vec3 rd) {
    vec2 p = rd.xy;
    float clouds = cloud(p*13.0);
    float lat = abs(p.y + 0.55*p.x + 0.36 + 0.07*clouds);
    float stars = exp(-10.0*lat + 3.45*clouds + 1.5*cloud(p*49.0));
    vec3 color = vec3(0.00035,0.00081,0.0023);
    color += stars*0.009*mix(vec3(0.91,0.59,0.52), ice, smoothstep(0.02,0.13,lat));
    color += field(p*204.0, 0.079, 0.914)*(0.05 + 0.15*sat(stars));
    color += field(p*62.0, 0.042, 0.843)*0.33;
    color += field(p*17.0, 0.017, 0.918)*1.2;
    return color;
}

float grain(float x, float f, float w) {
    float a = x*f;
    int k = int(floor(a));
    float v = mix(seed(ivec2(k,37)),seed(ivec2(k+1,37)),smoothstep(0.0,1.0,fract(a)));
    return (v-0.5)*(1.0-smoothstep(0.22,1.55,f*w));
}

float strip(float r, float c, float h, float w) {
    return smoothstep(c-h-w,c-h+w,r)-smoothstep(c+h-w,c+h+w,r);
}

float dust(float r, float w) {
    float d = 0.045*strip(r,1.274,0.151,w+0.093)
            + 0.124*strip(r,1.414,0.053,w+0.002)
            + 0.51*strip(r,1.657,0.162,w)
            + 0.046*strip(r,1.868,0.057,w)
            + 0.32*strip(r,2.037,0.116,w+0.006)
            + 0.19*strip(r,2.205,0.035,w)
            + 0.038*strip(r,2.39,0.106,w+0.091)
            + 0.48*strip(r,2.296,0.0046,w)
            + 0.075*strip(r,2.626,0.0065,w);
    d *= 1.0 - 0.94*strip(r,1.733,0.012,w);
    d *= 1.0 - 0.83*strip(r,1.617,0.004,w);
    d *= 1.0 - 0.96*strip(r,2.093,0.011,w);
    return d*exp2(grain(r,23.0,w)+1.64*grain(r,67.0,w)
                +1.76*grain(r,174.0,w)+1.6*grain(r,484.0,w)+1.25*grain(r,1398.0,w));
}

vec4 rings(vec3 p, vec3 rd, vec3 sun, float r, float w) {
    float d = dust(r,w);
    float nearSide = max(0.0,-dot(sun,p));
    float b = length(p+sun*nearSide);
    float s = smoothstep(0.97,1.04,b);
    float fleck = 1.0+0.34*noise2D(p.xz*700.0);
    vec3 hue = mix(vec3(0.73,0.243,0.108), vec3(1.0,0.844,0.62),
                   sat(0.39+grain(r,16.0,w)+0.57*grain(r,99.0,w)));
    float phase = 0.37 + 0.121/(0.047+dot(rd-sun,rd-sun));
    vec3 lit = hue * phase * (0.23+0.71*sqrt(d));
    vec3 dark = vec3(0.044,0.061,0.101)*(0.42+sqrt(d));
    vec3 c = mix(dark,lit,s) + hue*0.056*exp(-abs(b-1.0)*10.0);
    float a = 1.0-exp(-1.33*d/max(0.04,abs(rd.y)));
    return vec4(c*fleck,a);
}

vec2 spiral(vec2 p, vec2 center, vec2 extent, float angle) {
    vec2 u = (p-center)/extent;
    return center + extent*(turn(angle*exp(-dot(u,u)))*u);
}

vec3 weather(vec2 p, float t) {
    p = spiral(p, vec2(-0.54,0.43), vec2(0.32,0.133), 4.91+0.78*sin(t*0.49));
    p = spiral(p, vec2(0.18,0.17), vec2(0.21,0.099), -4.52);
    p = spiral(p, vec2(-0.65,-0.23), vec2(0.13,0.068), 3.57);
    float turbulence = cloud(p*vec2(12.0,22.0));
    float wisps = cloud(p*vec2(29.0,84.0)+turbulence*2.1);
    float y = p.y + 0.042*turbulence + 0.013*wisps;
    float f = 0.52 + 0.15*sin(27.0*y)+0.14*cos(40.0*y);
    f += 0.55*noise2D(vec2(17.2,y*35.0))+0.29*noise2D(vec2(52.1,y*163.0));
    f += 0.21*turbulence+0.22*wisps;
    return mix(vec3(0.14,0.09,0.14),vec3(0.97,0.79,0.68),sat(f))*(0.78+0.55*f);
}

vec3 giant(vec3 n, vec3 sun, vec3 rd, float t) {
    float mu = dot(sun,n);
    float face = sat(-dot(n,rd));
    float u = atan(-n.x,n.z+1e-8)+0.043*t+0.029*sin(22.0*n.y+0.31*t);
    u = mod(u+3.14159265,6.2831853)-3.14159265;
    vec2 p = vec2(u,n.y);
    vec3 albedo = weather(p,t);
    if (abs(u)>2.8) {
        vec3 back = weather(vec2(u-sign(u)*6.2831853,n.y),t);
        albedo = mix(albedo,back,0.5*smoothstep(2.8,3.14159265,abs(u)));
    }
    float shade = 1.0;
    if (n.y>0.0 && mu>-0.12) {
        float r = length(n-sun*(n.y/sun.y));
        shade = exp(-dust(r,0.021)*4.6);
    }
    vec3 twilight = vec3(0.009,0.018,0.044)*(0.28+3.15*exp(-4.5*abs(n.y)));
    twilight += 0.098*ice*sat(1.0-face)*(0.22+0.78*sat(n.x));
    vec3 sunlit = amber*(3.7*max(0.0,mu)+0.21*exp(-7.0*abs(mu))+0.62*exp(-23.0*abs(mu)))*shade;
    vec3 c = (sunlit+twilight)*albedo*(0.66+0.34*sqrt(face));
    c += ice*(0.065*sq(1.0-face)+0.03*exp(-4.5*abs(mu)));
    vec2 spot = p - vec2(0.255,0.138);
    float halo = exp(-length(spot*vec2(0.8,1.23))*13.0);
    float pulse = pow(max(0.0,cos(t*1.58-1.97)),16.0)*(0.45+0.54*sq(sin(22.0*t)));
    c += vec3(0.2,0.52,1.0)*pulse*halo*(0.8*albedo+vec3(0.055));
    return c;
}

vec3 rock(vec3 n, vec3 sun, vec3 rd, vec3 pos) {
    vec2 p = vec2(atan(n.x,n.z), n.y)*7.0;
    float craters = cloud(p)+0.54*cloud(p*3.7);
    float m = dot(n,sun)+0.064*craters;
    float limb = sat(1.0+dot(n,rd));
    vec3 ambient = 0.003+0.047*ice*sat(dot(n,-normalize(pos)));
    vec3 reflected = amber*(pow(max(0.0,m),0.69)*1.78 + 0.56*pow(limb,4.0)*sat(m+0.3));
    return (ambient+reflected)*exp2(1.65*craters);
}

vec3 glint(vec2 p, float visible) {
    float r = length(p);
    float star = 0.00079/(sq(r)+0.000076);
    float a = atan(p.y,p.x+1e-8);
    float ray = pow(abs(cos(3.0*a+0.68)),65.0)*exp(-r*14.0);
    float streak = exp(-abs(p.y)*650.0-r*2.9);
    float beam = noise2D(92.0*p/max(r,0.0001));
    vec3 c = vec3(1.0,0.865,0.67)*(star+0.32*ray+0.085*streak);
    c += amber*(0.34*exp(-r*9.2)+1.23*exp(-r*22.0)*(1.0+0.63*beam));
    return visible*c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float t = iTime;
    float s = 0.5+0.612*sin((iCameraTime-3.5)*0.27);
    float azimuth = 0.098+0.138*s+0.63*iCamera.x;
    float elevation = max(0.06,0.226+0.038*s+0.61*iCamera.y);
    float roll = 0.51-0.407*s;
    vec3 sun = normalize(vec3(0.0,-0.1,-1.0));
    vec3 eye = vec3(sin(azimuth)*cos(elevation),sin(elevation),cos(azimuth)*cos(elevation));
    vec3 right = vec3(cos(azimuth),0.0,-sin(azimuth)), up = cross(eye,right);
    vec3 ro = eye*(5.62-1.41*s);
    float focal = 1.65*exp(iCamera.z);
    vec2 uv = (fragCoord-0.5*iResolution.xy)/iResolution.y;
    vec2 center = vec2(-0.165+0.273*s,-0.044+0.075*s);
    vec2 q = turn(-roll)*(uv-center);
    vec3 rd = normalize(right*q.x+up*q.y-eye*focal);
    vec2 solar = turn(roll)*vec2(dot(sun,right),dot(sun,up))*focal/dot(-eye,sun)+center;
    float light = length(ro-sun*dot(ro,sun));
    float visible = smoothstep(0.995,1.059,light);
    float pixel = 1.0/(iResolution.y*focal);
    float m = -dot(ro,rd);
    vec3 tangent = ro+rd*m;
    float b = length(tangent);
    float aa = pixel*m;
    float depth = m-sqrt(max(0.0,1.0-b*b));
    float plane = -ro.y/min(-0.0001,rd.y);
    vec3 rp = ro+rd*plane;
    float r = length(rp);
    float w = max(0.0004,0.59*fwidth(r));
    float hit = 1.0-smoothstep(1.0-aa,1.0+aa,b);
    vec3 c = vec3(0.0);
    if (hit<1.0) c = night(rd);
    if (hit>0.0) {
        vec3 n = normalize(ro+depth*rd);
        c = mix(c,giant(n,sun,rd,t),hit);
    }
    float day = sat(dot(tangent/max(b,0.0001),sun)*2.6+0.34);
    float limb = abs(1.0-b);
    vec3 haze = mix(ice*0.21,amber*1.3,day);
    float corona = exp(-length(uv-solar)*6.2);
    c += haze*(1.73*exp(-limb*188.0)+0.14*exp(-limb*29.0))*(0.15+day+5.2*corona);
    c += amber*(1.0-hit)*corona*(0.62*exp(-limb*6.8)+0.135);
    if (r>1.013 && r<2.71) {
        vec4 dustSheet = rings(rp,rd,sun,r,w);
        float coverage = plane<depth ? 1.0 : 1.0-hit;
        c = mix(c,dustSheet.rgb,coverage*dustSheet.a);
    }
    vec3 moon = vec3(-1.06-0.11*sin(0.31*t),0.892+0.051*cos(0.31*t),0.39+0.35*cos(0.31*t));
    vec3 rel = ro-moon;
    float nearMoon = -dot(rd,rel);
    vec3 foot = rel+rd*nearMoon;
    float d = length(foot), radius = 0.156;
    aa = pixel*nearMoon;
    if (d<radius+aa) {
        vec3 n = normalize(foot-rd*sqrt(max(0.0,radius*radius-d*d)));
        c = mix(rock(n,sun,rd,moon),c,smoothstep(radius-aa,radius+aa,d));
    }
    c += glint(uv-solar,visible);
    c *= max(0.31,1.0-0.42*dot(uv,uv));
    c = pow(1.0-exp(-1.37*max(c,vec3(0.0))),vec3(0.468));
    fragColor = vec4(c,1.0);
}
