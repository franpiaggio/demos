const vec3 opal = vec3(-0.94,-0.17,1.05);
const vec3 indigo = vec3(1.62,0.56,-3.67);
const float outerRadius = 1.48;

float sq(float x) {
    return x*x;
}

float unit(float x) {
    return clamp(x,0.0,1.0);
}

float hash(ivec2 p) {
    uint k = uint(p.x)*3284926211u + uint(p.y)*1673163877u;
    k = (k ^ (k >> 16u))*2146121005u;
    k = (k ^ (k >> 15u))*2221713035u;
    return float(k ^ (k >> 16u))*2.32830644e-10;
}

float dust(vec2 p) {
    ivec2 n = ivec2(floor(p));
    vec2 h = fract(p);
    vec2 u = h*h*(vec2(3.0)-2.0*h);
    float a = mix(hash(n),hash(n+ivec2(1,0)),u.x);
    float b = mix(hash(n+ivec2(0,1)),hash(n+ivec2(1,1)),u.x);
    return mix(a,b,u.y)-0.5;
}

float fBm(vec2 point) {
    vec2 p = point;
    float w = 1.0;
    float v = 0.0;
    for (int i=0; i<5; i++) {
        v += w*dust(p);
        p = vec2(1.45*p.x-1.43*p.y,1.43*p.x+1.45*p.y)+vec2(7.23,1.217);
        w *= 0.54;
    }
    return v;
}

vec2 twist(vec2 v, float a) {
    return vec2(v.x*cos(a)-v.y*sin(a),v.y*cos(a)+v.x*sin(a));
}

vec3 stars(vec2 p, float cutoff, float blur) {
    ivec2 id = ivec2(floor(p));
    float glow = hash(id);
    if (glow<cutoff) {
        return vec3(0.0);
    }
    vec2 jitter = vec2(hash(id+ivec2(27,8)),hash(id-ivec2(7,64)));
    vec2 q = (fract(p)-vec2(0.18)-0.64*jitter)/blur;
    float h = dot(q,q);
    float power = sq((glow-cutoff)/(1.0-cutoff));
    vec3 tone = mix(vec3(1.0,0.62,0.41),vec3(0.43,0.71,1.0),jitter.y);
    return tone*(exp(-h)+0.05*exp(-0.087*h))*power;
}

vec3 deepField(vec3 dir) {
    vec2 p = dir.xy/(1.0-dir.z)*2.0;
    float n = fBm(p*vec2(8.0,12.0));
    float m = fBm(p*41.0);
    float b = abs(p.y+0.29*p.x-0.032+0.122*n);
    float milky = exp(-13.4*b+3.56*n+1.84*m);
    vec3 mist = mix(vec3(0.59,0.31,0.28),vec3(0.16,0.28,0.64),smoothstep(-0.23,0.37,p.x+n));
    vec3 c = vec3(0.00056,0.00091,0.0024)+0.022*mist*milky;
    c += stars(p*128.0,0.85,0.066)*(0.071+0.29*unit(milky));
    c += stars(p*63.0,0.93,0.046)*0.42;
    c += stars(p*19.0,0.913,0.018)*1.76;
    return c;
}

float lane(float r, float width, float a, float b) {
    return smoothstep(a-width,a+width,r)-smoothstep(b-width,b+width,r);
}

float ridge(float x, float w, float scale) {
    float a = x*scale;
    int k = int(floor(a));
    float v = mix(hash(ivec2(117,k)),hash(ivec2(117,k+1)),smoothstep(0.0,1.0,fract(a)))-0.5;
    return v*(1.0-smoothstep(0.32,1.6,w*scale));
}

float radial(float r, float w, float body) {
    float v = 0.0;
    if (body<0.5) {
        v = 0.055*lane(r,w+0.068,1.132,1.35);
        v += 0.073*lane(r,w,1.328,1.385);
        v += 0.327*lane(r,w,1.427,1.574);
        v += 0.611*lane(r,w,1.580,1.781);
        v += 0.074*lane(r,w,1.801,1.822);
        v += 0.323*lane(r,w,1.885,2.02);
        v += 0.053*lane(r,w+0.045,2.032,2.146);
        v += 0.261*lane(r,w,2.162,2.173);
        v *= 1.0-0.88*lane(r,w,1.667,1.688);
        v *= 1.0-0.92*lane(r,w,1.984,1.993);
    } else {
        v = 0.151*lane(r,w,1.176,1.185);
        v += 0.056*lane(r,w+0.1,1.24,1.616);
        v += 0.112*lane(r,w,1.356,1.414);
        v += 0.22*lane(r,w,1.538,1.628);
        v += 0.62*lane(r,w,1.664,1.788);
        v += 0.227*lane(r,w,1.839,1.964);
        v += 0.16*lane(r,w,2.118,2.133);
        v += 0.041*lane(r,w+0.022,2.14,2.202);
        v *= 1.0-0.78*lane(r,w,1.729,1.735);
        v *= 1.0-0.87*lane(r,w,1.914,1.925);
    }
    float strata = 1.17*ridge(r,w,34.0)+1.72*ridge(r,w,91.0)+1.48*ridge(r,w,217.0);
    strata += 1.43*ridge(r,w,629.0)+1.15*ridge(r,w,1755.0);
    return max(0.0,v*exp2(strata));
}

float ringPlane(vec3 origin, vec3 dir, vec3 axis) {
    float k = dot(dir,axis);
    if (abs(k)<0.0001) {
        return -1.0;
    }
    return -dot(origin,axis)/k;
}

vec4 belts(vec3 x, vec3 dir, vec3 axis, vec3 sun, float body, float px) {
    float r = length(x);
    if (r<1.035 || r>2.24) {
        return vec4(0.0);
    }
    float d = max(1e-5,abs(dot(dir,axis)));
    float w = clamp(0.64*px*sqrt(1.0+sq(dot(x,dir)/(r*d))),0.00043,0.051);
    float depth = radial(r,w,body);
    float transmission = exp(-depth/max(0.026,d));
    float shadow = length(x-sun*min(dot(x,sun),0.0));
    float lit = smoothstep(0.974,1.026,shadow);
    float hue = unit(0.52+0.96*ridge(r,w,10.0)+0.58*ridge(r,w,79.0));
    vec3 silicate = mix(vec3(0.82,0.454,0.332),vec3(1.0,0.912,0.856),hue);
    vec3 crystals = mix(vec3(0.273,0.397,0.86),vec3(0.765,0.942,1.0),hue);
    vec3 material = mix(silicate,crystals,body);
    float grain = dust(x.xz*568.0);
    float diffuse = 0.17+0.68*sqrt(depth);
    float scatter = 0.104/(0.092+dot(dir-sun,dir-sun));
    vec3 c = material*diffuse*lit*(0.94+scatter+0.21*grain);
    c += mix(vec3(0.088,0.048,0.069),vec3(0.027,0.043,0.099),body)*(0.45+0.64*depth);
    float face = smoothstep(0.42*px,2.5*px,d);
    return vec4(c,(1.0-transmission)*face);
}

vec2 eddy(vec2 p, vec2 center, vec2 radius, float strength) {
    vec2 u = (p-center)/radius;
    return center+twist(u,strength*exp(-dot(u,u)))*radius;
}

vec3 nacre(vec2 p, float t) {
    vec2 q = p+vec2(0.31*sin(t*0.22)+0.036*sin(p.y*31.0),0.0);
    q = eddy(q,vec2(0.48,0.445),vec2(0.31,0.158),-4.8+0.61*sin(0.31*t));
    q = eddy(q,vec2(-0.35,0.13),vec2(0.25,0.083),4.62);
    q = eddy(q,vec2(0.96,-0.135),vec2(0.22,0.116),4.47);
    q = eddy(q,vec2(0.04,-0.322),vec2(0.48,0.148),-5.32);
    float storm = fBm(q*vec2(7.9,14.2));
    float front = fBm(q*vec2(19.0,51.0)+vec2(storm*1.76));
    float veil = fBm(q*vec2(56.0,138.0)+vec2(2.6*front+1.21*storm));
    float y = q.y+0.062*storm+0.028*front+0.012*veil;
    float tide = 0.48+0.174*sin(17.0*y-1.35)+0.085*cos(38.0*y+0.4);
    tide += dust(vec2(4.1,21.0*y))*0.39+dust(vec2(8.5,132.0*y))*0.29;
    tide += 0.16*front+0.188*veil+0.24*storm;
    vec3 c = mix(vec3(0.182,0.032,0.07),vec3(1.0,0.351,0.287),smoothstep(0.05,0.49,tide));
    c = mix(c,vec3(1.0,0.896,0.768),smoothstep(0.47,0.735,tide));
    c = mix(c,vec3(0.36,0.63,0.82),smoothstep(0.52,0.95,abs(y)+0.135*front)*0.85);
    return c*exp2(0.172*front+0.243*veil+0.302*storm);
}

vec3 tempest(vec2 p, float t) {
    vec2 q = p+vec2(0.41*cos(0.21*t),0.0);
    q = eddy(q,vec2(0.4,0.15),vec2(0.23,0.16),-5.32);
    float flow = fBm(q*vec2(9.0,31.0));
    float storm = fBm(q*vec2(20.0,48.0)+vec2(1.81*flow));
    float lat = q.y+0.034*flow+0.011*storm;
    float v = 0.48+0.21*flow+0.16*storm+0.15*sin(35.7*lat)+0.106*cos(78.0*lat);
    vec3 a = mix(vec3(0.029,0.017,0.111),vec3(0.161,0.08,0.592),smoothstep(0.168,0.77,v));
    vec3 b = mix(vec3(0.033,0.089,0.648),vec3(0.282,0.552,0.996),smoothstep(0.18,0.85,v));
    return mix(a,b,smoothstep(0.0,0.7,abs(lat)));
}

vec3 sphere(vec3 n, vec3 axis, vec3 rd, vec3 sun, float body, float t) {
    vec3 right = normalize(cross(axis,vec3(0.0,0.0,1.0)));
    vec3 pole = cross(right,axis);
    float lat = dot(n,axis);
    float lon = atan(dot(n,right),dot(n,pole)+1e-7);
    vec2 p = vec2(lon,lat);
    vec3 albedo = vec3(0.0);
    if (body<0.5) {
        albedo = nacre(p,t);
    } else {
        albedo = tempest(p,t);
    }
    float mu = dot(n,sun);
    float view = unit(-dot(n,rd));
    if (abs(lat)>0.79) {
        vec2 cap = twist(vec2(dot(n,right),dot(n,pole)),0.21*t);
        float vortex = fBm(cap*16.0);
        float layers = fBm(cap*39.0+vec2(vortex));
        vec3 frost = mix(vec3(0.67,0.76,0.836),vec3(0.177,0.21,0.557),body);
        float jet = exp2(0.57*vortex+0.265*layers);
        albedo = mix(albedo,frost*jet,smoothstep(0.79,0.995,abs(lat)));
    }
    float shadow = 1.0;
    float dr = ringPlane(n,sun,axis);
    if (dr>0.0 && dr<3.0) {
        float r = length(n+dr*sun);
        shadow = exp(-radial(r,0.013,body)*3.62);
    }
    vec3 bounce = mix(vec3(0.051,0.056,0.119),vec3(0.054,0.081,0.137),body);
    bounce *= 0.35+1.35*exp(-4.2*abs(lat));
    float lambert = 1.42*pow(max(0.0,mu+0.026),0.76)+0.11*exp(-10.0*abs(mu));
    vec3 c = albedo*(vec3(lambert*shadow)+bounce)*(0.49+0.51*pow(view,0.31));
    vec3 rim = mix(vec3(0.68,0.32,0.418),vec3(0.185,0.292,0.995),body);
    c += rim*(0.027+1.013*unit(mu+0.24)*shadow)*pow(1.0-view,3.1);
    if (body>0.5) {
        float flame = fBm(vec2(lon*15.0+0.78*t,lat*4.0));
        float arc = abs(0.785-lat+0.031*flame+0.037*sin(lon*5.0+0.41*t));
        float fold = 0.15+0.8*exp(-31.0*arc)+1.25*exp(-121.0*arc);
        c += vec3(0.08,0.307,0.83)*fold*exp(-10.0*arc)*exp2(1.9*flame);
    }
    return c;
}

vec3 globe(vec3 sky, vec3 origin, vec3 dir, vec3 axis, vec3 sun, float body, float pixel) {
    float m = -dot(dir,origin);
    if (m<0.0) {
        return sky;
    }
    vec3 foot = origin+dir*m;
    float b = length(foot);
    float aa = m*pixel;
    vec3 c = sky;
    if (b<1.0+aa) {
        vec3 n = normalize(foot-dir*sqrt(max(0.0,1.0-b*b)));
        vec3 land = sphere(n,axis,dir,sun,body,iTime);
        c = mix(land,sky,smoothstep(1.0-aa,1.0+aa,b));
    }
    float edge = abs(b-1.0);
    float day = unit(dot(foot/max(0.0001,b),sun)+0.19);
    vec3 glow = mix(vec3(1.0,0.637,0.723),vec3(0.346,0.564,1.0),body);
    c += glow*(0.024+2.41*day)*exp(-176.0*edge);
    c += glow*sq(day)*0.115*exp(-18.0*edge);
    return c;
}

float surfaceDepth(vec3 origin, vec3 dir, float radius) {
    float m = -dot(dir,origin);
    vec3 p = origin+dir*m;
    float h = radius*radius-dot(p,p);
    if (h<0.0 || m<0.0) {
        return 100.0;
    }
    return m-sqrt(h);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float s = sin(0.238*(iCameraTime-3.5));
    float az = 0.084+0.189*s+iCamera.x;
    float tilt = 0.071+0.061*s+iCamera.y;
    vec3 eye = vec3(sin(az)*cos(tilt),sin(tilt),cos(az)*cos(tilt));
    vec3 right = vec3(cos(az),0.0,-sin(az));
    vec3 up = cross(eye,right);
    vec3 ro = eye*(6.04-0.36*s)+opal*unit(iCamera.z*1.72);
    float aspect = iResolution.x/iResolution.y;
    float portrait = 1.0-smoothstep(0.56,1.31,aspect);
    float focal = (1.615-0.713*portrait)*exp(iCamera.z);
    float roll = 0.057-0.132*s+1.047*portrait;
    vec2 uv = (fragCoord-0.5*iResolution.xy)/iResolution.y;
    vec2 q = twist(uv,-roll);
    vec3 dir = normalize(q.x*right+q.y*up-focal*eye);
    vec3 sun = normalize(vec3(0.94,0.43,-0.421));
    vec3 axisA = normalize(vec3(-0.604,0.692,0.385));
    vec3 axisB = normalize(vec3(0.39,0.91,0.272));
    float pixel = 1.0/(focal*iResolution.y);
    vec3 a = ro-opal;
    vec3 b = ro-indigo;
    float depthA = surfaceDepth(a,dir,1.0);
    float depthB = surfaceDepth(b,dir,outerRadius);
    float nearest = min(depthA,depthB);
    vec3 c = vec3(0.0);
    if (nearest>90.0) {
        c = deepField(dir);
    }
    c = globe(c,b/outerRadius,dir,axisB,sun,1.0,pixel);
    c = globe(c,a,dir,axisA,sun,0.0,pixel);
    float planeA = ringPlane(a,dir,axisA);
    float planeB = ringPlane(b,dir,axisB);
    vec4 sheetA = vec4(0.0);
    vec4 sheetB = vec4(0.0);
    if (planeA>0.0 && planeA<nearest) {
        sheetA = belts(a+dir*planeA,dir,axisA,sun,0.0,pixel*planeA);
    }
    if (planeB>0.0 && planeB<nearest) {
        sheetB = belts((b+dir*planeB)/outerRadius,dir,axisB,sun,1.0,pixel*planeB/outerRadius);
    }
    if (planeB<planeA) {
        c = mix(c,sheetA.rgb,sheetA.a);
        c = mix(c,sheetB.rgb,sheetB.a);
    } else {
        c = mix(c,sheetB.rgb,sheetB.a);
        c = mix(c,sheetA.rgb,sheetA.a);
    }
    c *= max(0.35,1.0-0.31*dot(uv,uv));
    c = pow(vec3(1.0)-exp(-1.53*max(c,vec3(0.0))),vec3(0.463));
    fragColor = vec4(c,1.0);
}
