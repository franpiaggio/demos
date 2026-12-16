// La cámara puede moverse aunque iTime esté en pausa.
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    float a = 0.2*sin(iCameraTime*0.35) + iCamera.x;
    float tilt = 0.33 + iCamera.y;
    vec3 ro = 4.33*vec3(sin(a)*cos(tilt), sin(tilt), cos(a)*cos(tilt));
    vec3 forward = normalize(-ro);
    vec3 right = normalize(cross(forward, vec3(0.0, 1.0, 0.0)));
    vec3 up = cross(right, forward);
    vec2 uv = (fragCoord - 0.5*iResolution.xy)/iResolution.y;
    vec3 rd = normalize(forward*1.6*exp(iCamera.z) + uv.x*right + uv.y*up);

    // Intersección con la esfera de radio 1.
    float b = dot(ro, rd);
    float d = b*b - dot(ro, ro) + 1.0;
    float sphere = 1e20;
    if (d >= 0.0) {
        float nearHit = -b - sqrt(d);
        if (nearHit > 0.0) sphere = nearHit;
    }

    // Plano y corona anular. Se compara su distancia con la esfera.
    float ring = 1e20;
    float denom = rd.y;
    if (abs(denom) > 1e-4) {
        float t = -ro.y/denom;
        vec3 p = ro + rd*t;
        float radius = length(p.xz);
        if (t > 0.0 && radius > 1.24 && radius < 2.1) ring = t;
    }

    vec3 color = vec3(0.008, 0.014, 0.032);
    if (ring < sphere) {
        float radius = length((ro + ring*rd).xz);
        float stripes = 0.5 + 0.5*sin(radius*92.0);
        color = mix(vec3(0.20, 0.16, 0.14),
                    vec3(0.85, 0.67, 0.44), stripes);
    } else if (sphere < 1e19) {
        vec3 n = normalize(ro + sphere*rd);
        float light = max(dot(n, normalize(vec3(0.7, 0.8, 0.4))), 0.0);
        float bands = 0.5 + 0.5*sin(n.y*24.0 + 1.4*sin(n.x*5.0 + iTime*0.4));
        color = mix(vec3(0.16, 0.31, 0.48),
                    vec3(0.82, 0.57, 0.34), bands)*(0.18 + 0.82*light);
    }
    fragColor = vec4(pow(1.0-exp(-color*1.5), vec3(1.0/2.2)), 1.0);
}
