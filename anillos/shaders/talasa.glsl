const vec3 sun = vec3(-0.8777100349, 0.4618474216, 0.1277577932);
const vec3 sunlight = vec3(1.04, 0.975, 0.87);
const vec3 skyBlue = vec3(0.072, 0.415, 1.0);

mat2 turn(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

uvec4 permute(uvec4 i) {
    i ^= i >> 16u;
    i *= 0x7feb352du;
    i ^= i >> 15u;
    i *= 0x846ca68bu;
    return i ^ (i >> 16u);
}

float field(vec3 p) {
    vec3 u = fract(p);
    u = u*u*(3.0 - 2.0*u);
    uvec3 c = uvec3(ivec3(floor(p)));
    uint row = c.x + c.y*1499u + c.z*11717u;
    uvec4 k = row + uvec4(0, 1, 1499, 1500);
    vec4 v = mix(vec4(permute(k)), vec4(permute(k + 11717u)), u.z);
    vec2 f = mix(v.xz, v.yw, u.x);
    return mix(f.x,f.y,u.y)*2.32830644e-10 - 0.5;
}

float fractal(vec3 p, int count, float gain) {
    float a = 1.0, f = 0.0;
    for (int i=0; i<count; i++) {
        f += a*field(p);
        p = mat3(0.0, 0.8, 0.6, -0.8, 0.36, -0.48, -0.6, -0.48, 0.64)*p*2.07 + 18.219;
        a *= gain;
    }
    return f;
}

vec3 stars(vec2 p, float radius, float amount) {
    uvec2 cell = uvec2(ivec2(floor(p)));
    vec4 h = vec4(permute(cell.x + 11131u*cell.y + uvec4(0,38419,98232,19849)))*2.32830644e-10;
    if(h.w > amount) return vec3(0);
    vec2 d = (fract(p) - 0.11 - 0.78*h.xy)/radius;
    float r = dot(d,d);
    vec3 tint = mix(vec3(1.0,0.7,0.48), vec3(0.51,0.79,1.0),h.z);
    return tint*(exp(-r) + 0.054*exp(-r*0.11))*pow(1.0-h.w/amount,3.0);
}

vec3 sky(vec3 d) {
    vec2 p = vec2(atan(d.x,-d.z), asin(clamp(d.y,-1.0,1.0)));
    float fog = fractal(d*12.0,5,0.57);
    float b = abs(d.y + 0.35 + 0.43*d.x + 0.094*fog);
    float mist = exp(3.9*fog - b*11.0);
    vec3 c = vec3(0.00018,0.00049,0.0013);
    c += mist*mix(vec3(0.0023,0.0025,0.003),vec3(0.00086,0.0021,0.0042),sat(b*15.0));
    c += 0.21*stars(p*137.0,0.089,0.23) + 0.8*stars(p*60.0,0.051,0.089);
    c += 3.2*stars(p*21.0,0.024,0.05);
    return c;
}

float annulus(float r, float a, float b, float w) {
    return smoothstep(a-w,a+w,r) - smoothstep(b-w,b+w,r);
}

// Suppress unresolved ringlets at grazing angles.
float rib(float r, float freq, float w) {
    float x = freq*r;
    uvec4 k = uint(x) + uvec4(0,1,3,5);
    vec2 h = vec2(permute(k).xy)*2.32830644e-10 - 0.5;
    return mix(h.x,h.y,smoothstep(0.0,1.0,fract(x)))*(1.0-smoothstep(0.28,1.35,freq*w));
}

float ice(float r, float w) {
    float depth = 0.065*annulus(r,1.21,1.63,w+0.12);
    depth += 0.33*annulus(r,1.352,1.364,w);
    depth += 0.08*annulus(r,1.41,1.58,w+0.04);
    depth += 0.92*annulus(r,1.58,1.79,w);
    depth += 0.45*annulus(r,1.805,1.896,w);
    depth += 0.097*annulus(r,1.91,2.047,w+0.01);
    depth += 0.73*annulus(r,2.003,2.137,w);
    depth += 0.28*annulus(r,2.201,2.22,w);
    depth += 0.04*annulus(r,2.25,2.56,w+0.106);
    depth += 0.24*annulus(r,2.37,2.376,w);
    depth *= 1.0 - 0.88*annulus(r,1.712,1.724,w);
    depth *= 1.0 - 0.96*annulus(r,2.067,2.074,w);
    float detail = 0.8*rib(r,16.0,w) + rib(r,56.0,w) + 0.75*rib(r,223.0,w);
    detail += 0.68*rib(r,577.0,w) + 0.51*rib(r,1387.0,w);
    return depth*exp2(detail*1.87);
}

float cyclone(inout vec3 p, vec3 axis, float size, float turns) {
    float r = length(p-axis)/size;
    float a = turns*exp(-1.2*r);
    vec3 along = axis*dot(axis,p);
    p = along + (p-along)*cos(a) + cross(axis,p)*sin(a);
    return r;
}

float weather(vec3 p, float wind) {
    p.xz = turn(0.035*wind)*p.xz;
    float small = fractal(p*48.0,4,0.65);
    p += vec3(0.008,-0.011,0.007)*small;
    float r = cyclone(p, normalize(vec3(-0.23,0.44,0.9)),0.22,6.7+0.37*sin(wind*0.4));
    float s = cyclone(p, normalize(vec3(0.61,0.08,0.77)),0.16,-4.8);
    float v = min(r,s);
    float air = fractal(p*7.0+2.9,4,0.48);
    vec3 q = p*vec3(13.0,24.0,16.0) + 1.87*air;
    float clumps = fractal(q,5,0.61);
    float sheet = 0.25*air + clumps*0.41 + 0.28*field(q*0.45-29.0) + 0.153*small;
    sheet += 0.51*exp(-v*2.1);
    return smoothstep(0.017,0.39,sheet)*smoothstep(0.053,0.096,v);
}

vec3 oceanWorld(vec3 n, vec3 ray, float time) {
    vec3 p = n;
    p.xz = turn(0.026*time)*p.xz;
    vec3 q = p*4.85 + vec3(1.42, 8.6, 4.19);
    float plate = fractal(q,6,0.58);
    float rock = fractal(q*12.0+2.4,3,0.64);
    float h = plate + 0.12*rock;
    float coastal = smoothstep(0.043,0.223,h);
    float land = smoothstep(0.201,0.238,h);
    vec3 water = mix(vec3(0.003,0.026,0.092),vec3(0.0,0.091,0.214),sat(1.25*h+0.25));
    water = mix(water,vec3(0.035,0.30,0.292),coastal*coastal);
    vec3 forest = mix(vec3(0.014,0.065,0.021),vec3(0.098,0.205,0.07),sat(0.41+1.32*rock));
    forest = mix(forest,vec3(0.21,0.157,0.077),smoothstep(0.28,0.64,h));
    vec3 albedo = mix(water,forest,land);
    albedo = mix(albedo, vec3(0.65,0.77,0.87),smoothstep(0.85,0.99,abs(n.y)+0.094*rock));

    float mu = dot(n,sun);
    float face = sat(-dot(n,ray));
    float ringShadow = n.y < 0.0 ? exp(-2.8*ice(length(n-sun*n.y/sun.y),0.009)) : 1.0;
    vec3 cirrus = normalize(n - ray*0.006/(face+0.12));
    float cloud = weather(cirrus,time);
    float shade = weather(normalize(n+sun*0.007/(max(0.0,mu)+0.19)),time);
    float f = sat(dot(n,normalize(sun-ray)));
    float glint = pow(f,184.0)*(0.96+field(p*358.0)*0.62) + 0.17*pow(f,38.0);
    albedo += (1.0-land)*glint*vec3(1.2,1.0,0.66);
    vec3 c = mix(albedo*(1.0-0.78*shade),vec3(0.76,0.82,0.87)*(1.19-0.33*shade),cloud);
    c *= sunlight*(1.58*pow(sat(mu+0.02),0.88)*ringShadow) + vec3(0.0026,0.0067,0.014);
    float rim = pow(1.0-face,2.2);
    c += skyBlue*(0.0117+rim*0.73 + 0.083*(1.0-face))*sat(mu+0.15)*(0.35+0.65*ringShadow);
    c += vec3(0.1,0.34,0.63)*(0.013*rim + 0.025*exp(-mu*mu*68.0));
    // Light on the night coast slips through gaps in the cloud cover.
    float night = (1.0-smoothstep(-0.18,0.0,mu))*(1.0-cloud);
    if (night > 0.0 && land > 0.0) {
        float port = fractal(23.0*p,3,0.53) + 0.22*rock;
        float roads = abs(field(126.0*p));
        float lamps = field(379.0*p);
        float city = smoothstep(0.12,0.4,port);
        float lit = smoothstep(0.05,0.45,lamps) + exp(-48.0*roads)*0.25;
        float towns = city*city*(0.047+lit*lit)*land*(1.0-smoothstep(0.24,0.44,h));
        c += night*vec3(1.0,0.43,0.089)*towns*1.1;
    }
    return c;
}

vec4 satellite(vec3 ro, vec3 rd, float t, out float depth) {
    float a = 0.34 - 0.084*t;
    vec3 pos = vec3(0.82*cos(a),3.157*sin(a),-3.05*cos(a));
    vec3 m = ro-pos;
    depth = -dot(m,rd);
    vec3 foot = m + depth*rd;
    float r = 0.246;
    float d = length(foot);
    float w = 0.5*depth/iResolution.y;
    if (d > r+w || depth < r) return vec4(0);
    vec3 n = normalize(foot - rd*sqrt(max(0.0,r*r-d*d)));
    float craters = fractal(n*6.0,5,0.61);
    float broken = fractal(n*23.0,3,0.51);
    float relief = craters+0.62*broken;
    vec3 albedo = vec3(0.43,0.39,0.32)*exp2(1.64*relief);
    vec3 bump = normalize(n+0.24*vec3(broken,craters,field(n*67.0)));
    float occult = length(pos+r*n-sun*min(0.0,dot(pos+r*n,sun)));
    float direct = sat(dot(bump,sun))*smoothstep(0.95,1.05,occult);
    float blue = sat(-dot(bump,normalize(pos)));
    vec3 lit = albedo*(direct*sunlight + 0.23*blue*skyBlue + 0.002);
    return vec4(lit,1.0-smoothstep(r-w,r+w,d));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    
    float a = 0.64*sin(0.207*iCameraTime-0.78)+iCamera.x;
    float b = max(0.055,0.46+0.16*cos(0.38*iCameraTime)+iCamera.y);
    float dist = 4.23 + 0.72*cos(0.33*iCameraTime+0.48);
    vec3 eye = vec3(sin(a)*cos(b),sin(b),cos(a)*cos(b));
    vec3 right = vec3(cos(a),0,-sin(a)), up = cross(eye,right);
    vec2 uv = (fragCoord-0.5*iResolution.xy)/iResolution.y;
    vec2 center = vec2(0.11*sin(0.31*iCameraTime-1.25),0.036*cos(0.37*iCameraTime-1.95));
    vec2 p = turn(-0.65+0.33*sin(iCameraTime*0.32-0.88))*(uv-center);
    float focal = 1.5*exp(iCamera.z);
    vec3 ro = dist*eye;
    vec3 rd = normalize(right*p.x + up*p.y - focal*eye);
    float along = -dot(ro,rd);
    vec3 tangent = ro+rd*along;
    float miss = length(tangent);
    float nearHit = along-sqrt(max(0.0,1.0-miss*miss));
    float px = 0.71*along/(focal*iResolution.y);
    float ringHit = -ro.y/min(rd.y,-0.001);
    vec3 x = ro+rd*ringHit;
    float r = length(x);
    float w = max(0.00005,0.53*fwidth(r));
    vec3 c = vec3(0.0);
    float moonDist;
    vec4 moon = satellite(ro,rd,iTime,moonDist);
    if (miss > 1.0-px) {
        c = sky(rd);
        if (moonDist > along) c = mix(c,moon.rgb,moon.a);
    }
    if (miss < 1.0+px) {
        vec3 n = normalize(ro+rd*nearHit);
        c = mix(oceanWorld(n,rd,iTime), c, smoothstep(1.0-px,1.0+px,miss));
    }
    float mu = sat(dot(tangent,sun)/max(miss,0.001)+0.08);
    float limb = abs(miss-1.0);
    c += mix(skyBlue,vec3(0.83,0.96,1.0),mu*mu*0.58)*(0.022+mu*1.73)*exp(-limb*91.0);
    c += skyBlue*exp(-limb*16.0)*(mu*mu*0.144+0.002);
    if ((miss > 1.0 || ringHit < nearHit) && r > 1.05 && r < 2.68) {
        float occ = length(x-sun*min(0.0,dot(x,sun)));
        float eclipse = smoothstep(0.986,1.014,occ);
        float iceDepth = ice(r,w);
        float alpha = 1.0-exp(-1.21*iceDepth/max(0.04,-rd.y));
        float fleck = field(x*457.0);
        vec3 material = mix(vec3(0.3,0.43,0.58),vec3(0.91,0.95,1.0),sat(0.53+rib(r,23.0,w)+rib(r,99.0,w)*0.4));
        vec3 direct = sunlight*eclipse*(0.17+0.67*sqrt(iceDepth));
        vec3 dusk = skyBlue*(0.092*exp(-2.1*(r-1.0))+0.008);
        c = mix(c, material*(direct+dusk)*(1.0+fleck*0.21),alpha);
    }
    if (moonDist < along) c = mix(c,moon.rgb,moon.a);
    c *= max(0.45,1.06-0.33*dot(uv,uv));
    fragColor = vec4(pow(1.0-exp(-1.54*c),vec3(0.46)),1.0);
}
