float sq(float x) {
    return x*x;
}

float bump(float x) {
    return exp2(-x*x);
}

float sat(float x) {
    return clamp(x, 0.0, 1.0);
}

mat2 rot(float a) {
    return mat2(cos(a), sin(a), -sin(a), cos(a));
}

float hash(vec2 p) {
    uvec2 k = uvec2(ivec2(p));
    uint z = k.x*2234233731u + k.y*1145919139u;
    z = (z ^ (z >> 16))*2246822519u;
    z = (z ^ (z >> 13))*3266489917u;
    return float(z ^ (z >> 16))*2.32830644e-10;
}

vec2 weave(float x, float z, float t, float k) {
    float v = x*3.18 + t*0.84 + 1.13*z + 0.26*sin(x*4.2 - 1.3*t);
    float twist = sin(1.8*x - 1.13*t + 2.4*z + 2.08*k);
    float f = sin(v + 0.97*twist + 0.94*k);
    float g = cos(1.39*v + 2.41*z*k - 1.58*t + k);
    float curl = sin(5.1*x - 4.2*z + 2.54*t + 2.0*f + 3.2*k);
    float r = 0.27 + 0.08*sin(t + 3.0*x);
    float y = r*f + 0.094*g + 0.036*curl + 0.022*sin(8.0*z + 4.3*v - 2.27*t);
    y += 0.095*twist;
    y += 0.012*cos(12.0*v + 5.0*z + 3.0*curl + 5.6*t);
    float light = 0.25 + 0.69*sin(v + g*0.6)*cos(curl + z*4.0 + t) + 0.35*twist;
    return vec2(y, light);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    float t = 0.66*(iTime + 0.25) + 0.43;
    vec2 p = uv*rot(-0.18 + 0.44*cos(t*0.87));
    p *= 1.11 + 0.17*sin(0.94*t);
    vec3 c = vec3(0.00057, 0.0014, 0.0032);
    vec3 fire = vec3(1.0, 0.253, 0.017), ice = vec3(0.012, 0.36, 0.68), rose = vec3(0.94, 0.016, 0.035);
    vec2 last = vec2(0.0);
    float px = 1.1/iResolution.y;
    for (int layer = 0; layer < 2; layer++) {
        float k = float(layer);
        vec2 XY = vec2(p.x + 0.09*k, p.y*(1.0 - 2.0*k)) + 0.027;
        float oldY = 0.0;
        for (int j = 0; j <= 40; j++) {
            float i = float(j);
            float u = i/40.0;
            float Z = 2.0 - u + 0.16*k;
            float x = XY.x*Z*0.84 + t*0.076;
            float z = 2.0*u - 1.0;
            vec2 path = weave(x, z, t, k);
            float Y = path.x/Z*1.26;
            if (j > 0 && abs(XY.y - 0.5*(Y + oldY)) < 0.5*abs(Y - oldY) + 0.056) {
                float f = XY.y - Y;
                float ford = Y - oldY;
                float along = f/(abs(ford) + 0.00001)*sign(ford) + 1.0;
                float cover = sat(1.8*(1.0 - abs(along*2.0 - 1.0)) + 0.51);
                float soft = 0.0016 + 0.0031*sq(z - 0.39*sin(t*0.88));
                float focus = bump((z - 0.51*sin(t*0.71))/0.7);
                float shade = smoothstep(-0.18, 0.81, path.y);
                float caustic = bump(ford/0.017);
                float xx = x*14.2 + 1.6*sin(5.26*z - 3.22*t) + t*7.6;
                float ridge = 0.5 + 0.5*cos(1.37*i + sin(x*8.0 + z*4.0 + t));
                float band = 0.50 + 0.50*cos((u*4.0 + k + x*0.77)*5.34 - t*1.7);
                vec3 hue = mix(rose, fire, 0.37 + 0.63*band);
                hue = mix(hue, mix(ice, vec3(0.052, 0.97, 0.68), 0.34*band),
                    smoothstep(0.04, 0.89, k - 0.29*z - 0.25*sin(x*2.0 + t)));
                float gloss = sq(shade)*(0.36 + 0.64*band);
                float density = 0.42 + 0.58*sin(3.141593*u);
                float fil = bump(f/soft) + 0.28*bump(f/(soft*3.1));
                float scint = pow(0.5 + 0.5*cos(xx*3.17 + i*8.0), 26.0);
                float thread = abs(fract(4.0*along + 0.19*sin(x*8.0 + 4.0*u) - t*0.46) - 0.5);
                float striation = mix(0.33, bump(thread/0.13), smoothstep(0.012, 0.068, abs(ford))*focus);
                float reflection = sq(cos(11.21*u - 4.0*t + 6.0*x));
                vec3 pearl = mix(hue, vec3(0.99, 0.895, 0.63), gloss*0.29 + scint*0.49);
                float diffuse = (0.07 + 0.22*gloss + 0.084*striation)*cover;
                vec3 light = pearl*diffuse;
                light += pearl*(0.15 + 1.48*gloss + scint*0.79)*fil*(0.22 + caustic*1.08)*(0.19
                    + 0.81*ridge);
                light += hue*bump(f/0.023)*(0.021 + 0.053*gloss);
                c *= 1.0 - cover*(0.19 + 0.37*sat(-path.y))*(1.0 - caustic*0.94);
                c += light*density*(0.17 + 0.6*focus)*(0.32 + 0.88*reflection);
                c += vec3(1.0, 0.63, 0.27)*scint*fil*(0.07 + gloss*0.42)*focus;
            }
            oldY = Y;
        }
    }
    for (int j = 0; j < 6; j++) {
        float k = float(j);
        vec2 q = p*(22.0 + k*11.0) + vec2(t*1.31, -t*0.84) + k*49.0;
        vec2 id = floor(q);
        vec2 r = fract(q) - 0.16 - 0.68*vec2(hash(id), hash(id + 1.0));
        float s = hash(id - 35.0);
        float peak = 0.52*pow(s, 15.0)*(0.17 + 0.15*sin(t*2.4 + 27.0*s + k));
        float b = 0.022 + 0.062*sq(k*0.2);
        c += mix(fire, ice, hash(id - 1.0))*peak*(bump(length(r)/b) + 0.1*bump(length(r)/0.28));
    }
    c *= 1.31 - 0.91*dot(uv, uv);
    c = c/(c + 0.73);
    fragColor = vec4(pow(c, vec3(0.49)), 1.0);
}
