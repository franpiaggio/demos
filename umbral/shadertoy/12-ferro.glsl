float sat(float a) {
    return clamp(a, 0.0, 1.0);
}

float sq(float a) {
    return a*a;
}

float gauss(float a) {
    return exp2(-a*a);
}

mat2 rot(float a) {
    float s = sin(a), c = cos(a);
    return mat2(c, s, -s, c);
}

float hash(vec2 p) {
    uvec2 v = uvec2(ivec2(p));
    uint k = v.x*3913017623u + v.y*101357819u;
    k = (k ^ (k >> 15))*2246822519u;
    k = (k ^ (k >> 13))*3266489917u;
    return float(k ^ (k >> 16))*2.32830644e-10;
}

vec2 pole;
float pulse, tilt;

vec2 surface(vec3 p) {
    vec2 s = p.xz - pole;
    float r2 = dot(s, s);
    float wave = s.x*2.06 + s.y*0.84 - 2.73*(iTime + 0.25);
    float r = sqrt(0.29 + r2);
    float imp = cos(4.1*r - 2.07*(iTime + 0.25));
    vec2 xy = p.xz - 0.12*p.y*vec2(tilt, 1.0) + 0.9*s*(1.0/(r + 1.8))
        + 0.084*sin(p.zx*2.87 + (iTime + 0.25)*0.69);
    vec3 k = vec3(xy.y, xy.x*0.8660254 + xy.y*0.5, xy.x*0.8660254 - xy.y*0.5)*7.2552;
    float crest = dot(cos(k), vec3(0.33333333));
    float broad = exp2(-0.48*r2);
    float f = 0.11*imp + 0.17*cos(wave) + 0.084*sin(4.0*s.y + (iTime + 0.25));
    float h = (0.30 + 0.75*broad + f)*pulse;
    float y0 = 0.24*broad + 0.038*imp + 0.034*sin(wave);
    float x = sqrt(1.016 - crest)*0.258;
    float v = max(0.0, 1.0 - 1.54*x);
    float z = sq(sq(v));
    float height = y0 + h*z;
    float gap = p.y - height;
    float d = max(0.097*gap, min(0.075, gap*(0.72 - 0.63*smoothstep(0.08, 0.85, crest))));
    return vec2(gap, d);
}

vec3 normalAt(vec3 p, float e) {
    vec3 x = vec3(e, 0.0, 0.0), z = x.zyx;
    return normalize(vec3(surface(p + x).x - surface(p - x).x, surface(p + x.yxz).x
        - surface(p - x.yxz).x, surface(p + z).x - surface(p - z).x));
}

vec3 white = vec3(0.88, 0.96, 1.0), copper = vec3(1.0, 0.29, 0.053), cyan = vec3(0.1, 0.64, 1.0);

vec3 shade(vec3 p, vec3 rd, vec3 n, float d, float f) {
    float ao = sat(0.47 + surface(p + 0.31*n).x*1.7)*sat(0.58 + surface(p + 0.68*n).x*0.78);
    float rim = pow(1.0 - sat(-dot(n, rd)), 3.0);
    vec3 R = reflect(rd, n);
    float h1 = sin(3.0*p.x + p.z + (iTime + 0.25)*1.8) + 0.8*cos(p.z*4.3 - p.y*6.0 - (iTime + 0.25)*2.0);
    float h2 = sin(7.0*p.x - 5.0*p.z + h1*1.21) + 0.6*cos(p.x*5.0 + p.y*13.0 - p.z*5.0 + 3.17*h1);
    float h3 = sin(p.x*16.0 + p.z*14.0 + h2*2.1);
    float film = 3.7*h1 + 1.78*h2 + 0.58*h3 + 10.0*p.y - 7.0*dot(n, rd) + (iTime + 0.25)*2.0;
    vec3 iridescence = 0.51 + 0.49*cos(film + vec3(0.0, 1.85, 4.27));
    float w = 0.007 + 0.024*sat(abs(f)*0.63);
    float strip = R.y + 0.24*R.x - 0.38;
    float bent = R.y - 0.55*R.z + 0.18*R.x;
    float band = R.z + 0.11*R.y - 0.28;
    vec3 l = vec3(0.003, 0.008, 0.016);
    l += white*gauss((R.x + 0.34)/(0.086 + w))*gauss((R.y - 0.76)*5.0)*2.8;
    l += white*gauss((strip - 0.074)/(0.011 + w))*sat(-R.z)*0.8;
    l += white*(gauss(strip/(0.043 + w))*0.42 + gauss(strip/(0.009 + w))*2.0 + gauss(strip/0.27)*0.19);
    l += vec3(0.88, 0.83, 0.77)*gauss((strip - 0.16)/(0.019 + w))*0.43;
    l += vec3(0.74, 0.72, 0.72)*gauss((R.x + 0.57)/(0.03 + w))*sat(R.y + 0.39)*3.0;
    l += cyan*gauss((bent + 0.11)/(0.041 + w))*sat(R.x + 0.1)*1.54;
    l += copper*gauss(band/(0.076 + w))*sat(-R.x + 0.3)*2.37;
    l += vec3(0.68, 0.89, 1.0)*gauss((R.y - 0.52)/0.24)*sat(R.z)*0.65;
    l += vec3(1.0, 0.7, 0.4)*gauss(length(R - normalize(vec3(-0.28, 0.54, 0.7)))/(0.059 + w))*4.0;
    l *= 0.33 + 0.67*smoothstep(-0.12, 0.21, R.y + 0.16*sin(7.0*R.z + 3.1*p.x));
    vec3 c = l*mix(vec3(1.0), iridescence, 0.61);
    c += 0.024*iridescence*iridescence*(0.47 + 0.53*sin(film*3.0));
    c += rim*mix(cyan, copper, 0.5 - 0.5*n.x)*0.32;
    c *= ao*(0.20 + 0.89*sat(p.y + 0.09));
    return c;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float t = iTime + 0.25;
    pole = vec2(0.26*sin(1.81*t), -0.42*t);
    pulse = 0.92 + 0.19*cos(t*2.46);
    tilt = 1.34*sin(t*1.23);
    float angle = 0.49*sin(0.79*t - 0.91);
    float dist = 3.27 + 0.83*cos(t*0.81);
    vec3 target = vec3(pole.x, 0.44, pole.y);
    vec3 ro = target + vec3(sin(angle)*dist, 1.51 + 0.44*cos(t*0.94), cos(angle)*dist);
    vec3 forward = normalize(target - ro), right = normalize(cross(forward, vec3(0, 1, 0))),
        up = cross(right, forward);
    vec2 st = rot(-0.18 + 0.32*cos(0.74*t + 0.6))*uv;
    vec3 rd = normalize(right*st.x + up*st.y + forward*1.43);
    float q = 0.01, prev = 0.0;
    bool hit = false;
    for (int j = 0; j < 178; j++) {
        vec3 p = ro + q*rd;
        vec2 df = surface(p);
        if (df.x < 0.00031*q) {
            hit = true;
            break;
        }
        prev = q;
        q += min(0.18, max(df.x*0.119, df.y));
        if (q > 8.7) break;
    }
    float beadDist = 100.0;
    vec3 normal = vec3(0.0);
    for (int k = 0; k < 44; k++) {
        float i = float(k);
        float r = hash(vec2(i, 2)), a = hash(vec2(i, 5)), b = hash(vec2(i, 7));
        float phi = a*6.28 + t*0.42;
        float lift = sin(3.14159*fract(t*(0.18 + 0.18*b) + b));
        float radius = 0.007 + 0.061*r*r*r;
        float h = 0.44 + lift*(0.38 + 0.74*a);
        float dist = (0.49 + 2.06*b)*(0.77 + 0.23*lift);
        vec3 pos = vec3(pole.x + cos(phi)*dist, h, pole.y + sin(phi)*dist);
        vec3 offset = ro - pos;
        float z = -dot(offset, rd);
        vec3 delta = offset + rd*z;
        float l = radius*radius - dot(delta, delta);
        if (z > 0.0 && z < beadDist && l > 0.0) {
            beadDist = z - sqrt(l);
            normal = (offset + beadDist*rd)/radius;
        }
    }
    vec3 sky = mix(vec3(0.003, 0.004, 0.012), vec3(0.023, 0.035, 0.073), smoothstep(-0.15, 0.22, rd.y));
    sky += vec3(0.048, 0.015, 0.006)*gauss((rd.x + 0.52)*3.7);
    vec3 c = sky;
    float focus = length(ro - target) - 0.14;
    if (hit) {
        if (surface(ro + q*rd).x < 0.0) {
            for (int j = 0; j < 6; j++) {
                float d = 0.5*(q + prev);
                if (surface(ro + d*rd).x > 0.0) prev = d;
                else q = d;
            }
        }
        vec3 p = ro + q*rd;
        float defocus = q - focus;
        vec3 n = normalAt(p, 0.0017 + 0.009*sat(abs(defocus)));
        c = shade(p, rd, n, q, defocus);
        c = mix(c, sky, smoothstep(4.1, 8.5, q));
    }
    if (beadDist < q) {
        vec3 p = ro + beadDist*rd;
        c = shade(p, rd, normal, beadDist, beadDist - focus);
        c += 0.56*white*pow(sat(dot(normal, normalize(vec3(-0.5, 0.63, 0.38)))), 19.0);
        c += 0.64*mix(cyan, copper, 0.5 + 0.5*normal.x)*pow(1.0 - sat(-dot(rd, normal)), 2.0);
        c = mix(c, sky, smoothstep(4.1, 8.5, beadDist));
    }
    for (int j = 0; j < 3; j++) {
        float a = float(j);
        vec2 xy = st*(10.0 - a*3.0) + vec2(0.37*t, -0.41*t) + a*57.0;
        vec2 id = floor(xy);
        float b = hash(id), r = hash(id + 2.0);
        vec2 d = fract(xy) - 0.13 - 0.74*vec2(hash(id - 0.5), r);
        float x = length(d)/(0.013 + a*0.024);
        c += mix(cyan, copper, b)*(0.033 + 0.07*gauss((x - 1.0)*5.0))*pow(r, 4.0)*gauss(x*0.86);
    }
    c *= 0.96 - 0.54*dot(uv, uv);
    c = clamp(c*(2.51*c + 0.03)/(c*(2.43*c + 0.59) + 0.14), 0.0, 1.0);
    fragColor = vec4(pow(c, vec3(0.48)), 1.0);
}
