struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const solar: vec3<f32> = vec3<f32>(1f, 0.8f, 0.61f);
const frost: vec3<f32> = vec3<f32>(0.38f, 0.49f, 1f);

@group(0) @binding(0) 
var<uniform> frame: Frame;
var<private> finalColor: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn sat(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e10 = x_1;
    return clamp(_e10, 0f, 1f);
}

fn sq(x_2: f32) -> f32 {
    var x_3: f32;

    x_3 = x_2;
    let _e10 = x_3;
    let _e11 = x_3;
    return (_e10 * _e11);
}

fn rot(a: f32) -> mat2x2<f32> {
    var a_1: f32;

    a_1 = a;
    let _e10 = a_1;
    let _e12 = a_1;
    let _e14 = a_1;
    let _e17 = a_1;
    return mat2x2<f32>(vec2<f32>(cos(_e10), sin(_e12)), vec2<f32>(-(sin(_e14)), cos(_e17)));
}

fn hashCell(cell: vec2<i32>) -> vec2<u32> {
    var cell_1: vec2<i32>;
    var i: vec2<u32>;

    cell_1 = cell;
    let _e10 = cell_1;
    i = (vec2<u32>(_e10) * vec2<u32>(2246822519u, 3266489917u));
    let _e17 = i;
    let _e18 = i;
    i = ((_e17 ^ (_e18.yx >> vec2(13u))) * vec2<u32>(2246822519u, 668265263u));
    let _e28 = i;
    let _e29 = i;
    return ((_e28 ^ (_e29.yx >> vec2(15u))) * 2246822519u);
}

fn hash(c: vec2<i32>) -> f32 {
    var c_1: vec2<i32>;

    c_1 = c;
    let _e10 = c_1;
    let _e11 = hashCell(_e10);
    return (f32(_e11.x) * 0.00000000023283064f);
}

fn valueNoise(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var v: vec2<i32>;
    var u: vec2<f32>;

    p_1 = p;
    let _e10 = p_1;
    v = vec2<i32>(floor(_e10));
    let _e14 = p_1;
    u = fract(_e14);
    let _e17 = u;
    let _e18 = u;
    let _e22 = u;
    u = ((_e17 * _e18) * (vec2(3f) - (2f * _e22)));
    let _e27 = v;
    let _e28 = hash(_e27);
    let _e29 = v;
    let _e34 = hash((_e29 + vec2<i32>(1i, 0i)));
    let _e35 = u;
    let _e38 = v;
    let _e43 = hash((_e38 + vec2<i32>(0i, 1i)));
    let _e44 = v;
    let _e48 = hash((_e44 + vec2(1i)));
    let _e49 = u;
    let _e52 = u;
    return (mix(mix(_e28, _e34, _e35.x), mix(_e43, _e48, _e49.x), _e52.y) - 0.5f);
}

fn fbm(p_2: vec2<f32>) -> f32 {
    var p_3: vec2<f32>;
    var a_2: f32 = 0f;
    var w: f32 = 1f;
    var i_1: i32 = 0i;

    p_3 = p_2;
    loop {
        let _e16 = i_1;
        if !((_e16 < 5i)) {
            break;
        }
        {
            let _e23 = a_2;
            let _e24 = w;
            let _e25 = p_3;
            let _e26 = valueNoise(_e25);
            a_2 = (_e23 + (_e24 * _e26));
            let _e37 = p_3;
            p_3 = ((mat2x2<f32>(vec2<f32>(1.61f, 1.23f), vec2<f32>(-1.23f, 1.61f)) * _e37) + vec2(13.051f));
            let _e42 = w;
            w = (_e42 * 0.53f);
        }
        continuing {
            let _e20 = i_1;
            i_1 = (_e20 + 1i);
        }
    }
    let _e45 = a_2;
    return _e45;
}

fn radial(r: f32, freq: f32, width: f32) -> f32 {
    var r_1: f32;
    var freq_1: f32;
    var width_1: f32;
    var a_3: f32;
    var i_2: i32;

    r_1 = r;
    freq_1 = freq;
    width_1 = width;
    let _e14 = freq_1;
    let _e15 = r_1;
    a_3 = (_e14 * _e15);
    let _e18 = a_3;
    i_2 = i32(floor(_e18));
    let _e22 = i_2;
    let _e25 = hash(vec2<i32>(_e22, 955i));
    let _e26 = i_2;
    let _e31 = hash(vec2<i32>((_e26 + 1i), 955i));
    let _e34 = a_3;
    let _e43 = width_1;
    let _e44 = freq_1;
    return ((mix(_e25, _e31, smoothstep(0f, 1f, fract(_e34))) - 0.5f) * (1f - smoothstep(0.35f, 1.8f, (_e43 * _e44))));
}

fn section(r_2: f32, edge: f32, w_1: f32, x_4: f32) -> f32 {
    var r_3: f32;
    var edge_1: f32;
    var w_2: f32;
    var x_5: f32;

    r_3 = r_2;
    edge_1 = edge;
    w_2 = w_1;
    x_5 = x_4;
    let _e17 = x_5;
    let _e18 = w_2;
    let _e20 = x_5;
    let _e21 = w_2;
    let _e23 = r_3;
    let _e24 = edge_1;
    return (1f - smoothstep((_e17 - _e18), (_e20 + _e21), abs((_e23 - _e24))));
}

fn ring(r_4: f32, w_3: f32) -> f32 {
    var r_5: f32;
    var w_4: f32;
    var band: f32;
    var detail: f32;

    r_5 = r_4;
    w_4 = w_3;
    let _e13 = r_5;
    let _e15 = w_4;
    let _e19 = section(_e13, 1.294f, (_e15 + 0.071f), 0.16f);
    band = (0.09f * _e19);
    let _e22 = band;
    let _e24 = r_5;
    let _e26 = w_4;
    let _e30 = section(_e24, 1.517f, (_e26 + 0.011f), 0.13f);
    band = (_e22 + (0.265f * _e30));
    let _e33 = band;
    let _e35 = r_5;
    let _e37 = w_4;
    let _e39 = section(_e35, 1.785f, _e37, 0.155f);
    band = (_e33 + (0.85f * _e39));
    let _e42 = band;
    let _e44 = r_5;
    let _e46 = w_4;
    let _e50 = section(_e44, 1.962f, (_e46 + 0.007f), 0.024f);
    band = (_e42 + (0.32f * _e50));
    let _e53 = band;
    let _e55 = r_5;
    let _e57 = w_4;
    let _e59 = section(_e55, 2.033f, _e57, 0.028f);
    band = (_e53 + (0.055f * _e59));
    let _e62 = band;
    let _e64 = r_5;
    let _e66 = w_4;
    let _e68 = section(_e64, 2.176f, _e66, 0.11f);
    band = (_e62 + (0.54f * _e68));
    let _e71 = band;
    let _e73 = r_5;
    let _e75 = w_4;
    let _e79 = section(_e73, 2.327f, (_e75 + 0.001f), 0.0038f);
    band = (_e71 + (0.25f * _e79));
    let _e82 = band;
    let _e84 = r_5;
    let _e86 = w_4;
    let _e90 = section(_e84, 2.345f, (_e86 + 0.003f), 0.002f);
    band = (_e82 + (0.09f * _e90));
    let _e93 = band;
    let _e95 = r_5;
    let _e97 = w_4;
    let _e101 = section(_e95, 2.51f, (_e97 + 0.09f), 0.15f);
    band = (_e93 + (0.047f * _e101));
    let _e104 = band;
    let _e107 = r_5;
    let _e109 = w_4;
    let _e111 = section(_e107, 1.817f, _e109, 0.009f);
    band = (_e104 * (1f - (0.85f * _e111)));
    let _e115 = band;
    let _e118 = r_5;
    let _e120 = w_4;
    let _e122 = section(_e118, 2.243f, _e120, 0.008f);
    band = (_e115 * (1f - (0.91f * _e122)));
    let _e126 = band;
    let _e129 = r_5;
    let _e131 = w_4;
    let _e133 = section(_e129, 1.587f, _e131, 0.018f);
    band = (_e126 * (1f - (0.77f * _e133)));
    let _e138 = r_5;
    let _e140 = w_4;
    let _e141 = radial(_e138, 31f, _e140);
    let _e144 = r_5;
    let _e146 = w_4;
    let _e147 = radial(_e144, 81f, _e146);
    let _e151 = r_5;
    let _e153 = w_4;
    let _e154 = radial(_e151, 221f, _e153);
    let _e158 = r_5;
    let _e160 = w_4;
    let _e161 = radial(_e158, 593f, _e160);
    let _e165 = r_5;
    let _e167 = w_4;
    let _e168 = radial(_e165, 1817f, _e167);
    detail = (((((0.75f * _e141) + (0.84f * _e147)) + (0.59f * _e154)) + (0.5f * _e161)) + (0.49f * _e168));
    let _e173 = band;
    let _e174 = detail;
    return max(0f, (_e173 * exp2((_e174 * 1.63f))));
}

fn whirl(p_4: vec2<f32>, center: vec2<f32>, radius: vec2<f32>, turn: f32) -> vec2<f32> {
    var p_5: vec2<f32>;
    var center_1: vec2<f32>;
    var radius_1: vec2<f32>;
    var turn_1: f32;
    var q: vec2<f32>;

    p_5 = p_4;
    center_1 = center;
    radius_1 = radius;
    turn_1 = turn;
    let _e16 = p_5;
    let _e17 = center_1;
    let _e19 = radius_1;
    q = ((_e16 - _e17) / _e19);
    let _e22 = center_1;
    let _e23 = radius_1;
    let _e24 = turn_1;
    let _e27 = q;
    let _e28 = q;
    let _e33 = rot((_e24 * exp((-0.78f * dot(_e27, _e28)))));
    let _e34 = q;
    return (_e22 + (_e23 * (_e33 * _e34)));
}

fn atmosphere(normal: vec3<f32>, t: f32) -> vec3<f32> {
    var normal_1: vec3<f32>;
    var t_1: f32;
    var p_6: vec2<f32>;
    var speed: f32;
    var turbulence: f32;
    var whorls: f32;
    var lat: f32;
    var l: f32;
    var albedo: vec3<f32>;

    normal_1 = normal;
    t_1 = t;
    let _e12 = normal_1;
    let _e14 = normal_1;
    let _e18 = t_1;
    let _e21 = normal_1;
    p_6 = vec2<f32>((atan2(_e12.x, _e14.z) + (0.043f * _e18)), _e21.y);
    let _e27 = p_6;
    let _e36 = p_6;
    speed = ((0.046f * sin(((17f * _e27.y) + 1.2f))) + (0.033f * sin(((33f * _e36.y) - 3f))));
    let _e46 = p_6;
    let _e48 = speed;
    let _e49 = t_1;
    p_6.x = (_e46.x + ((_e48 * _e49) * 0.097f));
    let _e54 = p_6;
    let _e65 = t_1;
    let _e68 = whirl(_e54, vec2<f32>(-0.08f, 0.337f), vec2<f32>(0.19f, 0.093f), (-4.4f + (0.19f * _e65)));
    p_6 = _e68;
    let _e69 = p_6;
    let _e77 = whirl(_e69, vec2<f32>(0.58f, 0.064f), vec2<f32>(0.101f, 0.061f), 3.55f);
    p_6 = _e77;
    let _e78 = p_6;
    let _e88 = t_1;
    let _e91 = whirl(_e78, vec2<f32>(0.32f, -0.267f), vec2<f32>(0.19f, 0.083f), (5f - (0.23f * _e88)));
    p_6 = _e91;
    let _e92 = p_6;
    let _e101 = whirl(_e92, vec2<f32>(-0.42f, 0.195f), vec2<f32>(0.08f, 0.05f), 3.3f);
    p_6 = _e101;
    let _e103 = p_6;
    let _e105 = speed;
    let _e106 = t_1;
    p_6.x = (_e103.x + ((_e105 * _e106) * 0.39f));
    let _e111 = p_6;
    let _e116 = fbm((_e111 * vec2<f32>(17f, 27f)));
    turbulence = _e116;
    let _e119 = p_6;
    let _e122 = turbulence;
    let _e125 = p_6;
    let _e131 = turbulence;
    let _e135 = valueNoise(((_e125 * vec2<f32>(38f, 76f)) + vec2((5f * _e131))));
    p_6.y = (_e119.y + ((0.032f * _e122) + (0.016f * _e135)));
    let _e139 = p_6;
    let _e145 = turbulence;
    let _e149 = fbm(((_e139 * vec2<f32>(37f, 111f)) + vec2((1.8f * _e145))));
    whorls = _e149;
    let _e151 = p_6;
    let _e154 = whorls;
    lat = (_e151.y + (0.009f * _e154));
    let _e161 = lat;
    let _e170 = lat;
    l = ((0.47f + (0.125f * sin(((20f * _e161) + 0.4f)))) + (0.114f * sin(((49f * _e170) - 1.4f))));
    let _e178 = l;
    let _e181 = lat;
    let _e185 = valueNoise(vec2<f32>(15f, (_e181 * 27f)));
    let _e189 = lat;
    let _e193 = valueNoise(vec2<f32>(17f, (_e189 * 79f)));
    let _e198 = lat;
    let _e202 = valueNoise(vec2<f32>(1f, (_e198 * 150f)));
    l = (_e178 + (((0.34f * _e185) + (0.19f * _e193)) + (0.156f * _e202)));
    let _e206 = l;
    let _e209 = lat;
    let _e213 = valueNoise(vec2<f32>(21f, (_e209 * 394f)));
    let _e216 = turbulence;
    let _e220 = whorls;
    l = (_e206 + (((0.095f * _e213) + (0.14f * _e216)) + (0.13f * _e220)));
    let _e234 = l;
    albedo = mix(vec3<f32>(0.161f, 0.027f, 0.045f), vec3<f32>(0.68f, 0.248f, 0.205f), vec3(smoothstep(0.138f, 0.55f, _e234)));
    let _e239 = albedo;
    let _e246 = l;
    albedo = mix(_e239, vec3<f32>(0.94f, 0.848f, 0.704f), vec3(smoothstep(0.39f, 0.83f, _e246)));
    let _e250 = albedo;
    let _e257 = lat;
    let _e260 = whorls;
    albedo = mix(_e250, vec3<f32>(0.212f, 0.202f, 0.385f), vec3(smoothstep(0.51f, 0.98f, (abs(_e257) + (0.06f * _e260)))));
    let _e266 = albedo;
    let _e273 = lat;
    albedo = (_e266 + (vec3<f32>(0.023f, 0.052f, 0.076f) * smoothstep(0.4f, 0.71f, -(_e273))));
    let _e278 = albedo;
    let _e281 = whorls;
    let _e285 = l;
    return (_e278 * ((1f + (0.22f * _e281)) + (0.24f * _e285)));
}

fn starLayer(p_7: vec2<f32>, th: f32, rad: f32) -> vec3<f32> {
    var p_8: vec2<f32>;
    var th_1: f32;
    var rad_1: f32;
    var i_3: vec2<i32>;
    var fade: f32;
    var k: f32;
    var v_1: vec2<f32>;
    var q_1: f32;

    p_8 = p_7;
    th_1 = th;
    rad_1 = rad;
    let _e14 = p_8;
    i_3 = vec2<i32>(floor(_e14));
    let _e18 = i_3;
    let _e19 = hash(_e18);
    fade = _e19;
    let _e21 = fade;
    let _e22 = th_1;
    if (_e21 < _e22) {
        return vec3(0f);
    }
    let _e26 = fade;
    let _e27 = th_1;
    let _e30 = th_1;
    k = ((_e26 - _e27) / (1f - _e30));
    let _e34 = p_8;
    let _e40 = i_3;
    let _e44 = hashCell((_e40 + vec2(15i)));
    v_1 = ((fract(_e34) - vec2(0.14f)) - ((0.72f * vec2<f32>(_e44)) * 0.00000000023283064f));
    let _e51 = v_1;
    let _e52 = v_1;
    let _e54 = rad_1;
    let _e55 = sq(_e54);
    q_1 = (dot(_e51, _e52) / _e55);
    let _e66 = i_3;
    let _e70 = hash((_e66 - vec2(50i)));
    let _e73 = q_1;
    let _e77 = q_1;
    let _e85 = k;
    let _e87 = k;
    let _e89 = k;
    return ((((mix(vec3<f32>(1f, 0.61f, 0.3f), vec3<f32>(0.36f, 0.63f, 1f), vec3(_e70)) * (exp(-(_e73)) + (0.068f * exp((-(_e77) * 0.099f))))) * _e85) * _e87) * _e89);
}

fn sky(p_9: vec2<f32>, reflected: bool) -> vec3<f32> {
    var p_10: vec2<f32>;
    var reflected_1: bool;
    var z: vec2<f32>;
    var cloud: f32;
    var dust: f32;
    var ribbon: f32;
    var veil: f32;
    var lane: f32;
    var c_2: vec3<f32>;

    p_10 = p_9;
    reflected_1 = reflected;
    let _e14 = rot(-0.72f);
    let _e15 = p_10;
    z = (_e14 * (_e15 - vec2<f32>(-0.31f, 0.31f)));
    let _e23 = z;
    let _e28 = fbm((_e23 * vec2<f32>(4f, 9.5f)));
    cloud = _e28;
    let _e30 = z;
    let _e35 = cloud;
    let _e40 = fbm(((_e30 * vec2<f32>(15f, 37f)) + vec2((_e35 * 1.59f))));
    dust = _e40;
    let _e42 = z;
    let _e45 = cloud;
    let _e49 = dust;
    ribbon = ((_e42.y + (0.116f * _e45)) + (0.034f * _e49));
    let _e55 = ribbon;
    let _e59 = cloud;
    let _e63 = dust;
    veil = exp2((((-7.4f * abs(_e55)) + (1.86f * _e59)) + (1.34f * _e63)));
    let _e70 = ribbon;
    let _e72 = cloud;
    lane = exp((-28f * abs((_e70 + (0.055f * _e72)))));
    let _e89 = p_10;
    c_2 = (vec3<f32>(0.0019f, 0.004f, 0.016f) + (vec3<f32>(0.006f, 0.024f, 0.104f) * exp((-3.5f * _e89.y))));
    let _e96 = c_2;
    let _e107 = veil;
    let _e111 = veil;
    let _e115 = lane;
    c_2 = (_e96 + ((mix(vec3<f32>(0.006f, 0.016f, 0.053f), vec3<f32>(0.111f, 0.071f, 0.082f), vec3(smoothstep(0.22f, 1.15f, _e107))) * _e111) * (1f - (0.9f * _e115))));
    let _e120 = reflected_1;
    if !(_e120) {
        {
            let _e122 = c_2;
            let _e123 = p_10;
            let _e128 = starLayer((_e123 * 37f), 0.939f, 0.029f);
            c_2 = (_e122 + (_e128 * 2.44f));
            let _e132 = c_2;
            let _e133 = p_10;
            let _e138 = starLayer((_e133 * 125f), 0.86f, 0.067f);
            c_2 = (_e132 + (_e138 * 1f));
            let _e142 = c_2;
            let _e143 = p_10;
            let _e148 = starLayer((_e143 * 281f), 0.892f, 0.103f);
            let _e151 = veil;
            c_2 = (_e142 + (_e148 * (0.22f + (0.83f * _e151))));
        }
    }
    let _e156 = c_2;
    return _e156;
}

fn giant(c_3: vec3<f32>, p_11: vec2<f32>, t_2: f32, aa: f32) -> vec3<f32> {
    var c_4: vec3<f32>;
    var p_12: vec2<f32>;
    var t_3: f32;
    var aa_1: f32;
    var u_1: vec2<f32>;
    var radius_2: f32;
    var eye: vec3<f32>;
    var right: vec3<f32>;
    var up: vec3<f32>;
    var sun: vec3<f32>;
    var foot: vec3<f32>;
    var depth: f32;
    var tr: f32;
    var x_6: vec3<f32>;
    var r_6: f32;
    var w_5: f32;
    var diff: f32;
    var cover: f32;
    var n: vec3<f32>;
    var mu: f32;
    var rim: f32;
    var shade: f32 = 1f;
    var albedo_1: vec3<f32>;
    var lit: vec3<f32>;
    var deep: vec3<f32> = vec3<f32>(0.027040001f, 0.02792f, 0.087000005f);
    var surface: vec3<f32>;
    var phase: f32;
    var penumbra: f32;
    var light: f32;
    var dust_1: f32;
    var hue: vec3<f32>;
    var band_1: vec3<f32>;
    var local: f32;
    var alpha: f32;

    c_4 = c_3;
    p_12 = p_11;
    t_3 = t_2;
    aa_1 = aa;
    let _e18 = rot(-0.367f);
    let _e19 = p_12;
    u_1 = ((_e18 * (_e19 - vec2<f32>(0.074f, 0.376f))) / vec2(0.251f));
    let _e29 = u_1;
    radius_2 = length(_e29);
    eye = normalize(vec3<f32>(-0.045f, 0.245f, 1f));
    let _e43 = eye;
    right = normalize(cross(vec3<f32>(0f, 1f, 0f), _e43));
    let _e47 = eye;
    let _e48 = right;
    up = cross(_e47, _e48);
    sun = normalize(vec3<f32>(-1.08f, 0.09f, -0.25f));
    let _e59 = u_1;
    let _e61 = right;
    let _e63 = u_1;
    let _e65 = up;
    foot = ((_e59.x * _e61) + (_e63.y * _e65));
    let _e71 = radius_2;
    let _e72 = radius_2;
    depth = sqrt(max(0f, (1f - (_e71 * _e72))));
    let _e78 = foot;
    let _e81 = eye;
    tr = (-(_e78.y) / _e81.y);
    let _e85 = foot;
    let _e86 = tr;
    let _e87 = eye;
    x_6 = (_e85 + (_e86 * _e87));
    let _e91 = x_6;
    r_6 = length(_e91);
    let _e95 = aa_1;
    let _e100 = x_6;
    let _e104 = r_6;
    w_5 = max(0.0014f, ((_e95 * 2.5f) * mix(1f, 4f, (abs(_e100.z) / max(0.001f, _e104)))));
    let _e111 = radius_2;
    diff = (_e111 - 1f);
    let _e116 = aa_1;
    let _e120 = aa_1;
    let _e123 = diff;
    cover = (1f - smoothstep((-(_e116) * 4f), (_e120 * 4f), _e123));
    let _e127 = cover;
    if (_e127 > 0f) {
        {
            let _e130 = foot;
            let _e131 = depth;
            let _e132 = eye;
            n = normalize((_e130 + (_e131 * _e132)));
            let _e137 = n;
            let _e138 = sun;
            mu = dot(_e137, _e138);
            let _e142 = depth;
            rim = (1f - _e142);
            let _e147 = n;
            if (_e147.y < 0f) {
                let _e151 = n;
                let _e152 = n;
                let _e154 = sun;
                let _e156 = sun;
                let _e163 = ring(length((_e151 - ((_e152.y * _e154) / vec3(_e156.y)))), 0.008f);
                shade = exp((-(_e163) * 4f));
            }
            let _e168 = n;
            let _e169 = t_3;
            let _e170 = atmosphere(_e168, _e169);
            albedo_1 = _e170;
            let _e181 = mu;
            let _e184 = sat((_e181 + 0.035f));
            let _e188 = shade;
            lit = ((vec3<f32>(1.6f, 1.2800001f, 0.976f) * pow(_e184, 0.72f)) * _e188);
            let _e209 = albedo_1;
            let _e210 = lit;
            let _e211 = deep;
            surface = ((_e209 * (_e210 + _e211)) + vec3<f32>(0.005f, 0.008f, 0.029f));
            let _e220 = surface;
            let _e221 = mu;
            let _e224 = sat((_e221 + 0.27f));
            let _e229 = mu;
            let _e232 = sat((_e229 + 0.13f));
            let _e236 = rim;
            surface = (_e220 + ((mix(frost, solar, vec3(_e224)) * (0.034f + (0.53f * _e232))) * pow(_e236, 2.82f)));
            let _e241 = c_4;
            let _e242 = surface;
            let _e243 = cover;
            c_4 = mix(_e241, _e242, vec3(_e243));
        }
    }
    let _e246 = foot;
    let _e247 = sun;
    let _e249 = radius_2;
    let _e255 = sat(((dot(_e246, _e247) / max(_e249, 0.0001f)) + 0.095f));
    phase = _e255;
    let _e257 = c_4;
    let _e258 = phase;
    let _e263 = phase;
    let _e269 = diff;
    c_4 = (_e257 + ((mix(frost, solar, vec3(_e258)) * (0.02f + (1.24f * _e263))) * exp((-137f * abs(_e269)))));
    let _e275 = c_4;
    let _e280 = phase;
    let _e282 = phase;
    let _e286 = diff;
    c_4 = (_e275 + (((vec3<f32>(0.16f, 0.086f, 0.067f) * _e280) * _e282) * exp((-10.8f * abs(_e286)))));
    let _e292 = r_6;
    let _e295 = r_6;
    if ((_e292 > 1.03f) && (_e295 < 2.83f)) {
        {
            let _e299 = x_6;
            let _e300 = sun;
            let _e301 = x_6;
            let _e302 = sun;
            penumbra = length((_e299 - (_e300 * min(dot(_e301, _e302), 0f))));
            let _e312 = penumbra;
            light = smoothstep(0.976f, 1.024f, _e312);
            let _e315 = r_6;
            let _e316 = w_5;
            let _e317 = ring(_e315, _e316);
            dust_1 = _e317;
            let _e329 = r_6;
            let _e331 = w_5;
            let _e332 = radial(_e329, 17f, _e331);
            let _e336 = r_6;
            let _e338 = w_5;
            let _e339 = radial(_e336, 51f, _e338);
            let _e342 = sat(((0.58f + (0.8f * _e332)) + (0.75f * _e339)));
            hue = mix(vec3<f32>(1f, 0.49f, 0.31f), vec3<f32>(0.86f, 0.74f, 0.69f), vec3(_e342));
            let _e346 = hue;
            let _e349 = dust_1;
            let _e353 = light;
            band_1 = (_e346 * (vec3(((0.12f + (0.48f * sqrt(_e349))) * _e353)) + vec3<f32>(0.025840001f, 0.033320002f, 0.068f)));
            let _e369 = dust_1;
            let _e375 = tr;
            let _e376 = depth;
            if (_e375 > _e376) {
                local = 1f;
            } else {
                let _e380 = cover;
                local = (1f - _e380);
            }
            let _e383 = local;
            alpha = ((1f - exp((-(_e369) * 4.15f))) * _e383);
            let _e386 = c_4;
            let _e387 = band_1;
            let _e388 = alpha;
            c_4 = mix(_e386, _e387, vec3(_e388));
        }
    }
    let _e391 = c_4;
    return _e391;
}

fn ridge(p_13: vec2<f32>) -> f32 {
    var p_14: vec2<f32>;
    var h: f32 = 0f;
    var w_6: f32 = 0.54f;
    var i_4: i32 = 0i;
    var f: f32;

    p_14 = p_13;
    loop {
        let _e16 = i_4;
        if !((_e16 < 7i)) {
            break;
        }
        {
            let _e25 = p_14;
            let _e26 = valueNoise(_e25);
            f = (1f - abs((1.97f * _e26)));
            let _e31 = h;
            let _e32 = w_6;
            let _e33 = f;
            let _e35 = f;
            h = (_e31 + ((_e32 * _e33) * _e35));
            let _e46 = p_14;
            p_14 = ((mat2x2<f32>(vec2<f32>(1.91f, 0.78f), vec2<f32>(-0.78f, 1.91f)) * _e46) + vec2<f32>(26.56f, -5.57f));
            let _e53 = w_6;
            w_6 = (_e53 * 0.49f);
        }
        continuing {
            let _e20 = i_4;
            i_4 = (_e20 + 1i);
        }
    }
    let _e56 = h;
    return _e56;
}

fn jagged(x_7: f32, z_1: f32) -> f32 {
    var x_8: f32;
    var z_2: f32;
    var n_1: f32 = 0f;
    var amp: f32 = 0.6f;
    var i_5: i32 = 0i;

    x_8 = x_7;
    z_2 = z_1;
    loop {
        let _e18 = i_5;
        if !((_e18 < 7i)) {
            break;
        }
        {
            let _e25 = n_1;
            let _e26 = amp;
            let _e27 = x_8;
            let _e28 = z_2;
            let _e30 = valueNoise(vec2<f32>(_e27, _e28));
            n_1 = (_e25 + (_e26 * _e30));
            let _e33 = amp;
            amp = (_e33 * 0.52f);
            let _e36 = x_8;
            x_8 = ((_e36 * 2.174f) + 28.57f);
        }
        continuing {
            let _e22 = i_5;
            i_5 = (_e22 + 1i);
        }
    }
    let _e41 = n_1;
    return _e41;
}

fn peaks(color: vec3<f32>, p_15: vec2<f32>, aa_2: f32) -> vec3<f32> {
    var color_1: vec3<f32>;
    var p_16: vec2<f32>;
    var aa_3: f32;
    var x_9: f32;
    var y: f32;
    var left: f32;
    var right_1: f32;
    var base: f32;
    var amp_1: f32;
    var local_1: f32;
    var signX: f32;
    var peak: f32;
    var height: f32;
    var q_2: vec2<f32>;
    var cliff: f32;
    var gully: f32;
    var chips: f32;
    var relief: f32;
    var lit_1: f32;
    var ice: f32;
    var albedo_2: vec3<f32>;
    var sunset: f32;

    color_1 = color;
    p_16 = p_15;
    aa_3 = aa_2;
    let _e14 = p_16;
    x_9 = _e14.x;
    let _e17 = p_16;
    y = _e17.y;
    let _e21 = x_9;
    left = (0.409f - (abs((_e21 + 0.484f)) * 1.09f));
    let _e29 = left;
    let _e32 = x_9;
    left = max(_e29, (0.321f - (1.24f * abs((_e32 + 0.361f)))));
    let _e39 = left;
    let _e42 = x_9;
    left = max(_e39, (0.355f - (0.68f * abs((_e42 + 0.72f)))));
    let _e50 = x_9;
    right_1 = (0.33f - (abs((_e50 - 0.626f)) * 0.89f));
    let _e58 = right_1;
    let _e61 = x_9;
    right_1 = max(_e58, (0.222f - (1.42f * abs((_e61 - 0.482f)))));
    let _e68 = right_1;
    let _e71 = x_9;
    right_1 = max(_e68, (0.298f - (0.9f * abs((_e71 - 0.91f)))));
    let _e79 = left;
    let _e80 = right_1;
    base = max(0.022f, max(_e79, _e80));
    let _e86 = base;
    amp_1 = (0.052f + (0.31f * _e86));
    let _e90 = x_9;
    if (_e90 < 0f) {
        local_1 = 1f;
    } else {
        local_1 = -1f;
    }
    let _e97 = local_1;
    signX = _e97;
    let _e99 = base;
    let _e100 = amp_1;
    let _e101 = x_9;
    let _e105 = jagged((_e101 * 18f), 6.5f);
    let _e107 = x_9;
    let _e111 = jagged((_e107 * 48f), 3f);
    peak = (_e99 + (_e100 * (_e105 + (0.28f * _e111))));
    let _e117 = peak;
    let _e118 = y;
    height = (_e117 - _e118);
    let _e121 = height;
    let _e122 = aa_3;
    if (_e121 < -(_e122)) {
        let _e125 = color_1;
        return _e125;
    }
    let _e126 = p_16;
    q_2 = (_e126 * vec2<f32>(13.9f, 5.6f));
    let _e133 = q_2;
    let _e135 = signX;
    let _e137 = y;
    let _e140 = p_16;
    let _e143 = fbm((_e140 * 16f));
    q_2.x = (_e133.x + (_e135 * ((1.65f * _e137) + (0.21f * _e143))));
    let _e149 = q_2;
    let _e153 = q_2;
    let _e155 = fbm((1.28f * _e153));
    q_2.y = (_e149.y + (0.37f * _e155));
    let _e158 = q_2;
    let _e160 = p_16;
    let _e163 = fbm((_e160 * 63f));
    q_2 = (_e158 + vec2((0.061f * _e163)));
    let _e167 = q_2;
    let _e168 = ridge(_e167);
    cliff = _e168;
    let _e170 = q_2;
    let _e174 = cliff;
    let _e178 = ridge(((_e170 * 3.86f) + vec2((0.66f * _e174))));
    gully = _e178;
    let _e180 = q_2;
    let _e184 = gully;
    let _e187 = fbm(((_e180 * 12f) + vec2<f32>(0.12f, _e184)));
    chips = _e187;
    let _e190 = cliff;
    let _e193 = gully;
    let _e197 = chips;
    relief = (((0.46f * _e190) + (0.54f * _e193)) + (0.21f * _e197));
    let _e203 = relief;
    let _e208 = height;
    lit_1 = smoothstep(0.5f, 0.84f, (_e203 + (0.248f * (1f - smoothstep(0f, 0.085f, _e208)))));
    let _e217 = y;
    let _e219 = relief;
    let _e225 = chips;
    let _e229 = lit_1;
    ice = smoothstep(0.32f, 0.39f, (((_e217 + (0.42f * (_e219 - 0.43f))) + (0.35f * _e225)) + (0.036f * _e229)));
    let _e242 = relief;
    albedo_2 = (vec3<f32>(0.002f, 0.004f, 0.012f) + (vec3<f32>(0.016f, 0.022f, 0.061f) * _e242));
    let _e246 = albedo_2;
    let _e251 = ice;
    let _e253 = relief;
    albedo_2 = (_e246 + ((vec3<f32>(0.06f, 0.091f, 0.21f) * _e251) * _e253));
    let _e258 = height;
    let _e261 = lit_1;
    sunset = (exp((-9f * _e258)) * _e261);
    let _e264 = albedo_2;
    let _e271 = ice;
    let _e276 = relief;
    let _e279 = sunset;
    let _e282 = signX;
    let _e286 = sat((0.55f + (_e282 * 0.35f)));
    albedo_2 = (_e264 + ((((vec3<f32>(0.83f, 0.286f, 0.18f) * (0.195f + (0.75f * _e271))) * (0.45f + _e276)) * _e279) * _e286));
    let _e289 = albedo_2;
    let _e296 = y;
    albedo_2 = (_e289 + (vec3<f32>(0.026f, 0.048f, 0.108f) * exp((-13f * _e296))));
    let _e301 = color_1;
    let _e302 = albedo_2;
    let _e303 = aa_3;
    let _e305 = aa_3;
    let _e306 = height;
    return mix(_e301, _e302, vec3(smoothstep(-(_e303), _e305, _e306)));
}

fn waves(p_17: vec2<f32>, t_4: f32) -> vec2<f32> {
    var p_18: vec2<f32>;
    var t_5: f32;
    var water: vec2<f32>;
    var a_4: f32;
    var b: f32;
    var c_5: f32;

    p_18 = p_17;
    t_5 = t_4;
    let _e12 = p_18;
    let _e15 = p_18;
    let _e22 = p_18;
    water = vec2<f32>(((_e12.x / (0.24f + _e15.y)) * 8f), (log((0.064f + _e22.y)) * 89f));
    let _e30 = water;
    let _e33 = t_5;
    let _e37 = t_5;
    let _e42 = valueNoise(((_e30 * 0.31f) + vec2<f32>((-(_e33) * 0.61f), (_e37 * 1.06f))));
    a_4 = _e42;
    let _e44 = water;
    let _e47 = t_5;
    let _e51 = t_5;
    let _e55 = a_4;
    let _e60 = valueNoise((((_e44 * 0.88f) + vec2<f32>((_e47 * 0.54f), (1.49f * _e51))) + vec2((_e55 * 1.54f))));
    b = _e60;
    let _e62 = water;
    let _e67 = t_5;
    let _e69 = t_5;
    let _e74 = b;
    let _e79 = valueNoise((((_e62 * 1.95f) + vec2<f32>((-0.34f * _e67), (_e69 * 2.1f))) + vec2((_e74 * 1.27f))));
    c_5 = _e79;
    let _e81 = b;
    let _e84 = c_5;
    let _e89 = a_4;
    let _e92 = b;
    let _e96 = c_5;
    return vec2<f32>(((_e81 * 0.61f) + (_e84 * 0.39f)), (((0.57f * _e89) + (0.27f * _e92)) + (0.16f * _e96)));
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var uv: vec2<f32>;
    var t_6: f32;
    var pan: f32;
    var scale: f32;
    var aa_4: f32;
    var v_2: vec2<f32>;
    var water_1: bool;
    var p_19: vec2<f32>;
    var depth_1: f32;
    var ripple: vec2<f32> = vec2(0f);
    var c_6: vec3<f32>;
    var sun_1: vec2<f32> = vec2<f32>(-0.164f, 0.092f);
    var d: vec2<f32>;
    var dist: f32;
    var gold: vec3<f32> = vec3<f32>(1f, 0.398f, 0.176f);
    var dusk: f32;
    var h_1: f32;
    var h2_: f32;
    var fog: f32;
    var b_1: vec2<f32>;
    var rim_1: f32;
    var edge_2: f32;
    var basalt: vec3<f32> = vec3<f32>(0.0006f, 0.0013f, 0.0045f);
    var crag: f32;
    var chips_1: f32;
    var haze: f32;
    var glint: f32;
    var path: f32;

    fragCoord_1 = fragCoord;
    let _e11 = fragCoord_1;
    let _e13 = frame;
    let _e15 = _e13.screen.xy;
    let _e23 = frame;
    let _e25 = _e23.screen.xy;
    uv = ((_e11 - (0.5f * vec3<f32>(_e15.x, _e15.y, 1f).xy)) / vec2(vec3<f32>(_e25.x, _e25.y, 1f).y));
    let _e34 = frame;
    t_6 = _e34.screen.z;
    let _e38 = frame;
    pan = sin(((_e38.pointer.w - 3.5f) * 0.317f));
    let _e49 = pan;
    let _e54 = frame;
    scale = ((1f - (0.086f * _e49)) * exp((-0.86f * _e54.pointer.z)));
    let _e62 = scale;
    let _e64 = frame;
    let _e66 = _e64.screen.xy;
    aa_4 = ((0.83f * _e62) / vec3<f32>(_e66.x, _e66.y, 1f).y);
    let _e74 = uv;
    let _e75 = scale;
    let _e78 = pan;
    let _e81 = frame;
    let _e88 = pan;
    let _e92 = frame;
    v_2 = ((_e74 * _e75) + vec2<f32>(((0.044f * _e78) + (0.47f * _e81.pointer.x)), ((0.193f + (0.034f * _e88)) + (0.54f * _e92.pointer.y))));
    let _e100 = v_2;
    water_1 = (_e100.y < 0f);
    let _e105 = v_2;
    let _e107 = v_2;
    p_19 = vec2<f32>(_e105.x, abs(_e107.y));
    let _e112 = p_19;
    depth_1 = _e112.y;
    let _e118 = water_1;
    if _e118 {
        {
            let _e119 = p_19;
            let _e120 = t_6;
            let _e121 = waves(_e119, _e120);
            ripple = _e121;
            let _e122 = p_19;
            let _e123 = ripple;
            let _e126 = depth_1;
            let _e131 = depth_1;
            p_19 = (_e122 + (_e123 * vec2<f32>((0.01f + (0.138f * _e126)), (0.01f + (0.59f * _e131)))));
            let _e138 = p_19;
            p_19.y = abs(_e138.y);
        }
    }
    let _e141 = p_19;
    let _e142 = water_1;
    let _e143 = sky(_e141, _e142);
    c_6 = _e143;
    let _e145 = c_6;
    let _e146 = p_19;
    let _e149 = t_6;
    let _e155 = aa_4;
    let _e156 = giant(_e145, _e146, (4.6f * sin(((0.158f * _e149) - 0.53f))), _e155);
    c_6 = _e156;
    let _e162 = p_19;
    let _e163 = sun_1;
    d = (_e162 - _e163);
    let _e166 = d;
    dist = length(_e166);
    let _e176 = d;
    dusk = exp((-6.2f * abs(_e176.x)));
    let _e182 = c_6;
    let _e189 = p_19;
    c_6 = (_e182 * mix(vec3(1f), vec3<f32>(0.91f, 0.36f, 0.225f), vec3(exp((-(_e189.y) * 7f)))));
    let _e198 = c_6;
    let _e205 = p_19;
    c_6 = (_e198 + (vec3<f32>(0.145f, 0.04f, 0.092f) * exp((-6.29f * _e205.y))));
    let _e211 = c_6;
    let _e216 = p_19;
    let _e220 = sq((_e216.y * 8f));
    c_6 = (_e211 + (vec3<f32>(0.45f, 0.15f, 0.054f) * exp(-(_e220))));
    let _e225 = c_6;
    let _e226 = gold;
    let _e230 = dist;
    let _e235 = dist;
    let _e243 = dist;
    c_6 = (_e225 + (_e226 * (((0.19f * exp((-4.6f * _e230))) + (0.017f / (_e235 + 0.0038f))) + (2.46f * exp((-112f * _e243))))));
    let _e250 = c_6;
    let _e251 = gold;
    let _e259 = aa_4;
    let _e262 = aa_4;
    let _e264 = dist;
    c_6 = (_e250 + (((_e251 * vec3<f32>(1.1f, 1.6f, 2.9f)) * (1f - smoothstep((0.012f - _e259), (0.012f + _e262), _e264))) * 3.3f));
    let _e273 = p_19;
    let _e280 = p_19;
    let _e284 = jagged((10f * _e280.x), 8.5f);
    h_1 = ((0.04f + (0.147f * abs(_e273.x))) + (0.086f * _e284));
    let _e292 = gold;
    let _e295 = dusk;
    let _e298 = c_6;
    let _e299 = h_1;
    let _e300 = aa_4;
    let _e302 = h_1;
    let _e303 = aa_4;
    let _e305 = p_19;
    c_6 = mix((vec3<f32>(0.069f, 0.056f, 0.127f) + ((_e292 * 0.36f) * _e295)), _e298, vec3(smoothstep((_e299 - _e300), (_e302 + _e303), _e305.y)));
    let _e312 = p_19;
    let _e321 = p_19;
    let _e327 = jagged(((21f * _e321.x) + 1.5f), 1f);
    h2_ = ((0.026f + (0.131f * abs((_e312.x - 0.07f)))) + (0.042f * _e327));
    let _e335 = gold;
    let _e338 = dusk;
    let _e341 = c_6;
    let _e342 = h2_;
    let _e343 = aa_4;
    let _e345 = h2_;
    let _e346 = aa_4;
    let _e348 = p_19;
    c_6 = mix((vec3<f32>(0.026f, 0.036f, 0.089f) + ((_e335 * 0.13f) * _e338)), _e341, vec3(smoothstep((_e342 - _e343), (_e345 + _e346), _e348.y)));
    let _e353 = c_6;
    let _e354 = gold;
    let _e357 = dusk;
    let _e363 = p_19;
    c_6 = (_e353 + ((_e354 * (0.058f + (0.39f * _e357))) * exp((-26f * _e363.y))));
    let _e369 = c_6;
    let _e370 = p_19;
    let _e372 = pan;
    let _e375 = frame;
    let _e383 = aa_4;
    let _e384 = peaks(_e369, (_e370 + vec2<f32>(((0.021f * _e372) + (0.055f * _e375.pointer.x)), 0f)), _e383);
    c_6 = _e384;
    let _e385 = p_19;
    let _e390 = t_6;
    let _e393 = p_19;
    let _e398 = fbm(vec2<f32>(((_e385.x * 4.5f) - (0.075f * _e390)), (_e393.y * 46f)));
    fog = _e398;
    let _e400 = c_6;
    let _e407 = p_19;
    let _e415 = fog;
    let _e418 = sat((_e415 + 0.24f));
    c_6 = (_e400 + ((vec3<f32>(0.22f, 0.19f, 0.36f) * exp((-30f * abs((_e407.y - 0.044f))))) * _e418));
    let _e421 = c_6;
    let _e422 = gold;
    let _e426 = dist;
    let _e431 = d;
    let _e437 = d;
    c_6 = (_e421 + (_e422 * ((0.132f * exp((-10f * _e426))) + (0.114f * exp(((-(abs(_e431.y)) * 172f) - (abs(_e437.x) * 6.8f)))))));
    let _e448 = p_19;
    let _e450 = pan;
    let _e453 = frame;
    b_1 = (_e448 + vec2<f32>(((0.102f * _e450) + (0.24f * _e453.pointer.x)), 0f));
    let _e464 = b_1;
    let _e470 = b_1;
    rim_1 = max((-0.445f * (_e464.x + 0.348f)), (0.36f * (_e470.x - 0.421f)));
    let _e480 = rim_1;
    edge_2 = smoothstep(-0.04f, 0.27f, _e480);
    let _e483 = rim_1;
    let _e486 = edge_2;
    let _e490 = b_1;
    let _e494 = jagged((15f * _e490.x), 13f);
    let _e498 = b_1;
    let _e502 = jagged((63f * _e498.x), 31f);
    rim_1 = (_e483 + (((0.023f + (0.095f * _e486)) * _e494) + (0.009f * _e502)));
    let _e506 = rim_1;
    let _e509 = b_1;
    let _e518 = b_1;
    let _e522 = jagged((58f * _e518.x), 2.32f);
    rim_1 = max(_e506, ((0.016f - (0.36f * abs((_e509.x - 0.31f)))) + (0.022f * _e522)));
    let _e526 = rim_1;
    let _e529 = b_1;
    let _e538 = b_1;
    let _e542 = jagged((65f * _e538.x), 4.34f);
    rim_1 = max(_e526, ((0.028f - (0.73f * abs((_e529.x + 0.289f)))) + (0.016f * _e542)));
    let _e551 = p_19;
    let _e553 = rim_1;
    let _e554 = aa_4;
    if (_e551.y < (_e553 + _e554)) {
        {
            let _e557 = b_1;
            let _e563 = b_1;
            let _e568 = fbm((_e563 * vec2<f32>(39f, 18f)));
            let _e572 = ridge(((_e557 * vec2<f32>(24f, 12f)) + vec2((0.45f * _e568))));
            crag = _e572;
            let _e574 = b_1;
            let _e578 = b_1;
            let _e582 = jagged((_e574.x * 169f), (_e578.y * 90f));
            chips_1 = _e582;
            let _e586 = rim_1;
            let _e587 = p_19;
            haze = exp((-13f * abs((_e586 - _e587.y))));
            let _e594 = basalt;
            let _e599 = crag;
            let _e600 = chips_1;
            let _e605 = haze;
            basalt = (_e594 + ((vec3<f32>(0.005f, 0.009f, 0.024f) * (_e599 + (_e600 * 0.18f))) * _e605));
            let _e608 = basalt;
            let _e615 = crag;
            let _e617 = chips_1;
            let _e622 = haze;
            basalt = (_e608 + ((vec3<f32>(0.126f, 0.091f, 0.138f) * smoothstep(0.68f, 0.92f, (_e615 + (0.35f * _e617)))) * _e622));
        }
    }
    let _e625 = basalt;
    let _e626 = c_6;
    let _e627 = rim_1;
    let _e628 = aa_4;
    let _e630 = rim_1;
    let _e631 = aa_4;
    let _e633 = p_19;
    c_6 = mix(_e625, _e626, vec3(smoothstep((_e627 - _e628), (_e630 + _e631), _e633.y)));
    let _e638 = water_1;
    if _e638 {
        {
            let _e641 = ripple;
            glint = smoothstep(0.074f, 0.33f, _e641.x);
            let _e645 = d;
            let _e651 = depth_1;
            path = exp((-(abs(_e645.x)) / (0.019f + (0.31f * _e651))));
            let _e657 = c_6;
            let _e664 = depth_1;
            c_6 = (_e657 * (vec3<f32>(0.54f, 0.611f, 0.748f) * (1f - (0.62f * _e664))));
            let _e669 = c_6;
            let _e675 = ripple;
            c_6 = (_e669 + (vec3<f32>(0.008f, 0.015f, 0.038f) * (0.36f + _e675.y)));
            let _e680 = c_6;
            let _e681 = gold;
            let _e684 = glint;
            let _e688 = path;
            c_6 = (_e680 + ((_e681 * (0.035f + (1.14f * _e684))) * _e688));
        }
    }
    let _e691 = c_6;
    let _e695 = uv;
    let _e696 = uv;
    c_6 = (_e691 * max(0.38f, (1.05f - (0.46f * dot(_e695, _e696)))));
    let _e705 = c_6;
    c_6 = pow((vec3(1f) - exp((-1.61f * max(_e705, vec3(0f))))), vec3(0.48f));
    let _e716 = c_6;
    let _e717 = fragCoord_1;
    let _e719 = hash(vec2<i32>(_e717));
    c_6 = (_e716 + vec3(((_e719 - 0.5f) / 255f)));
    let _e726 = c_6;
    (*fragColor) = vec4<f32>(_e726.x, _e726.y, _e726.z, 1f);
    return;
}

fn main_1() {
    var coord: vec2<f32>;
    var local_2: vec4<f32>;

    let _e9 = gl_FragCoord_1;
    let _e11 = frame;
    let _e14 = gl_FragCoord_1;
    let _e17 = frame;
    coord = vec2<f32>(_e9.x, ((_e11.screen.y - _e14.y) + _e17.screen.w));
    let _e24 = coord;
    mainImage((&local_2), _e24);
    let _e27 = local_2;
    finalColor = _e27;
    return;
}

@fragment 
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> FragmentOutput {
    gl_FragCoord_1 = gl_FragCoord;
    main_1();
    let _e14 = finalColor;
    return FragmentOutput(_e14);
}
