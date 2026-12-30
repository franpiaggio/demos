struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const solar: vec3<f32> = vec3<f32>(1f, 0.912f, 0.807f);
const frost: vec3<f32> = vec3<f32>(0.18f, 0.53f, 1f);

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

fn starLayer(p_4: vec2<f32>, th: f32, rad: f32) -> vec3<f32> {
    var p_5: vec2<f32>;
    var th_1: f32;
    var rad_1: f32;
    var i_3: vec2<i32>;
    var fade: f32;
    var k: f32;
    var v_1: vec2<f32>;
    var q: f32;

    p_5 = p_4;
    th_1 = th;
    rad_1 = rad;
    let _e14 = p_5;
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
    let _e34 = p_5;
    let _e40 = i_3;
    let _e44 = hashCell((_e40 + vec2(15i)));
    v_1 = ((fract(_e34) - vec2(0.14f)) - ((0.72f * vec2<f32>(_e44)) * 0.00000000023283064f));
    let _e51 = v_1;
    let _e52 = v_1;
    let _e54 = rad_1;
    let _e55 = sq(_e54);
    q = (dot(_e51, _e52) / _e55);
    let _e66 = i_3;
    let _e70 = hash((_e66 - vec2(50i)));
    let _e73 = q;
    let _e77 = q;
    let _e85 = k;
    let _e87 = k;
    let _e89 = k;
    return ((((mix(vec3<f32>(1f, 0.61f, 0.3f), vec3<f32>(0.36f, 0.63f, 1f), vec3(_e70)) * (exp(-(_e73)) + (0.068f * exp((-(_e77) * 0.099f))))) * _e85) * _e87) * _e89);
}

fn sky(dir: vec3<f32>, sun: vec3<f32>) -> vec3<f32> {
    var dir_1: vec3<f32>;
    var sun_1: vec3<f32>;
    var p_6: vec2<f32>;
    var n: f32;
    var y: f32;
    var a_4: f32;
    var space: vec3<f32>;

    dir_1 = dir;
    sun_1 = sun;
    let _e12 = dir_1;
    let _e14 = dir_1;
    let _e18 = dir_1;
    p_6 = vec2<f32>(atan2(_e12.x, -(_e14.z)), asin(_e18.y));
    let _e23 = p_6;
    let _e28 = fbm((_e23 * vec2<f32>(13f, 16f)));
    n = _e28;
    let _e30 = dir_1;
    let _e33 = dir_1;
    let _e40 = n;
    y = abs((((_e30.y + (0.23f * _e33.x)) - 0.18f) + (0.091f * _e40)));
    let _e47 = y;
    let _e50 = n;
    let _e54 = p_6;
    let _e57 = fbm((_e54 * 44f));
    a_4 = exp((((-7.2f * _e47) + (3.15f * _e50)) + (1.2f * _e57)));
    let _e66 = a_4;
    let _e87 = y;
    space = (vec3<f32>(0.00028f, 0.00071f, 0.0019f) + (_e66 * mix(vec3<f32>(0.004f, 0.00312f, 0.00208f), vec3<f32>(0.00252f, 0.0074199997f, 0.014f), vec3(smoothstep(0.013f, 0.23f, _e87)))));
    let _e94 = space;
    let _e95 = p_6;
    let _e100 = starLayer((_e95 * 202f), 0.891f, 0.069f);
    let _e103 = a_4;
    space = (_e94 + (_e100 * (0.16f + (0.31f * min(_e103, 1f)))));
    let _e110 = space;
    let _e111 = p_6;
    let _e116 = starLayer((_e111 * 89f), 0.94f, 0.049f);
    let _e119 = p_6;
    let _e124 = starLayer((_e119 * 29f), 0.976f, 0.024f);
    space = (_e110 + ((_e116 * 0.72f) + (_e124 * 3.1f)));
    let _e129 = space;
    let _e139 = dir_1;
    let _e140 = sun_1;
    let _e142 = sat(dot(_e139, _e140));
    return (_e129 + (vec3<f32>(0.17f, 0.15504f, 0.13719f) * pow(_e142, 17f)));
}

fn whirl(p_7: vec2<f32>, center: vec2<f32>, radius: vec2<f32>, turn: f32) -> vec2<f32> {
    var p_8: vec2<f32>;
    var center_1: vec2<f32>;
    var radius_1: vec2<f32>;
    var turn_1: f32;
    var q_1: vec2<f32>;

    p_8 = p_7;
    center_1 = center;
    radius_1 = radius;
    turn_1 = turn;
    let _e16 = p_8;
    let _e17 = center_1;
    let _e19 = radius_1;
    q_1 = ((_e16 - _e17) / _e19);
    let _e22 = center_1;
    let _e23 = radius_1;
    let _e24 = turn_1;
    let _e27 = q_1;
    let _e28 = q_1;
    let _e33 = rot((_e24 * exp((-0.78f * dot(_e27, _e28)))));
    let _e34 = q_1;
    return (_e22 + (_e23 * (_e33 * _e34)));
}

fn opticalDepth(r_4: f32, w_3: f32) -> f32 {
    var r_5: f32;
    var w_4: f32;
    var a_5: f32;
    var dust: f32;

    r_5 = r_4;
    w_4 = w_3;
    let _e13 = r_5;
    let _e15 = w_4;
    let _e19 = section(_e13, 1.33f, (_e15 + 0.07f), 0.17f);
    a_5 = (0.13f * _e19);
    let _e22 = a_5;
    let _e24 = r_5;
    let _e26 = w_4;
    let _e28 = section(_e24, 1.49f, _e26, 0.051f);
    a_5 = (_e22 + (0.3f * _e28));
    let _e31 = a_5;
    let _e33 = r_5;
    let _e35 = w_4;
    let _e37 = section(_e33, 1.716f, _e35, 0.17f);
    a_5 = (_e31 + (0.93f * _e37));
    let _e40 = a_5;
    let _e42 = r_5;
    let _e44 = w_4;
    let _e46 = section(_e42, 1.943f, _e44, 0.028f);
    a_5 = (_e40 + (0.33f * _e46));
    let _e49 = a_5;
    let _e51 = r_5;
    let _e53 = w_4;
    let _e57 = section(_e51, 2.021f, (_e53 + 0.016f), 0.071f);
    a_5 = (_e49 + (0.072f * _e57));
    let _e60 = a_5;
    let _e62 = r_5;
    let _e64 = w_4;
    let _e66 = section(_e62, 2.202f, _e64, 0.128f);
    a_5 = (_e60 + (0.5f * _e66));
    let _e69 = a_5;
    let _e71 = r_5;
    let _e73 = w_4;
    let _e75 = section(_e71, 2.432f, _e73, 0.009f);
    a_5 = (_e69 + (0.23f * _e75));
    let _e78 = a_5;
    let _e80 = r_5;
    let _e82 = w_4;
    let _e86 = section(_e80, 2.471f, (_e82 + 0.036f), 0.082f);
    a_5 = (_e78 + (0.044f * _e86));
    let _e89 = a_5;
    let _e91 = r_5;
    let _e93 = w_4;
    let _e95 = section(_e91, 2.576f, _e93, 0.004f);
    a_5 = (_e89 + (0.13f * _e95));
    let _e98 = a_5;
    let _e101 = r_5;
    let _e103 = w_4;
    let _e105 = section(_e101, 1.61f, _e103, 0.008f);
    a_5 = (_e98 * (1f - (0.96f * _e105)));
    let _e109 = a_5;
    let _e112 = r_5;
    let _e114 = w_4;
    let _e116 = section(_e112, 1.852f, _e114, 0.014f);
    a_5 = (_e109 * (1f - (0.76f * _e116)));
    let _e120 = a_5;
    let _e123 = r_5;
    let _e125 = w_4;
    let _e127 = section(_e123, 2.114f, _e125, 0.006f);
    a_5 = (_e120 * (1f - (0.93f * _e127)));
    let _e131 = a_5;
    let _e134 = r_5;
    let _e136 = w_4;
    let _e138 = section(_e134, 2.28f, _e136, 0.013f);
    a_5 = (_e131 * (1f - (0.9f * _e138)));
    let _e143 = r_5;
    let _e145 = w_4;
    let _e146 = radial(_e143, 47f, _e145);
    let _e149 = r_5;
    let _e151 = w_4;
    let _e152 = radial(_e149, 113f, _e151);
    let _e156 = r_5;
    let _e158 = w_4;
    let _e159 = radial(_e156, 267f, _e158);
    let _e163 = r_5;
    let _e165 = w_4;
    let _e166 = radial(_e163, 624f, _e165);
    let _e170 = r_5;
    let _e172 = w_4;
    let _e173 = radial(_e170, 1571f, _e172);
    dust = (((((0.67f * _e146) + (0.69f * _e152)) + (0.59f * _e159)) + (0.56f * _e166)) + (0.62f * _e173));
    let _e178 = a_5;
    let _e180 = dust;
    return max(0f, (_e178 * exp2((1.94f * _e180))));
}

fn cloudTops(n_1: vec3<f32>, t: f32) -> vec3<f32> {
    var n_2: vec3<f32>;
    var t_1: f32;
    var u_1: f32;
    var p_9: vec2<f32>;
    var shear: f32;
    var wind: vec2<f32>;
    var zone: f32;
    var q_2: vec2<f32>;
    var flow: f32;
    var cirrus: f32;
    var y_1: f32;
    var cloud: f32;
    var polar: f32;
    var deep: vec3<f32>;
    var pigment: vec3<f32>;
    var albedo: vec3<f32>;
    var ochre: f32;

    n_2 = n_1;
    t_1 = t;
    let _e12 = n_2;
    let _e14 = n_2;
    let _e18 = t_1;
    u_1 = (atan2(_e12.x, _e14.z) - (0.24f * sin((_e18 * 0.18f))));
    let _e25 = u_1;
    let _e26 = n_2;
    p_9 = vec2<f32>(_e25, _e26.y);
    let _e32 = p_9;
    let _e39 = p_9;
    shear = ((0.017f * sin((22f * _e32.y))) - (0.013f * cos((33f * _e39.y))));
    let _e47 = p_9;
    let _e49 = shear;
    let _e51 = t_1;
    p_9.x = (_e47.x + (_e49 * sin((0.39f * _e51))));
    let _e56 = p_9;
    let _e65 = t_1;
    let _e71 = whirl(_e56, vec2<f32>(0.06f, 0.294f), vec2<f32>(0.27f, 0.109f), (5.04f + (0.84f * sin((_e65 * 0.35f)))));
    p_9 = _e71;
    let _e72 = p_9;
    let _e81 = whirl(_e72, vec2<f32>(0.564f, 0.225f), vec2<f32>(0.119f, 0.068f), -4.35f);
    p_9 = _e81;
    let _e82 = p_9;
    let _e92 = whirl(_e82, vec2<f32>(-0.314f, 0.213f), vec2<f32>(0.108f, 0.057f), -4.65f);
    p_9 = _e92;
    let _e93 = p_9;
    let _e104 = whirl(_e93, vec2<f32>(-0.26f, -0.167f), vec2<f32>(0.226f, 0.087f), -4.9f);
    p_9 = _e104;
    let _e105 = p_9;
    let _e114 = whirl(_e105, vec2<f32>(0.71f, -0.13f), vec2<f32>(0.171f, 0.077f), 4.54f);
    p_9 = _e114;
    let _e115 = p_9;
    let _e124 = whirl(_e115, vec2<f32>(-0.468f, 0.598f), vec2<f32>(0.211f, 0.07f), 4.49f);
    p_9 = _e124;
    let _e126 = p_9;
    let _e128 = shear;
    p_9.x = (_e126.x + (_e128 * 2.5f));
    let _e132 = t_1;
    let _e136 = t_1;
    wind = vec2<f32>(sin((_e132 * 0.32f)), cos((_e136 * 0.32f)));
    let _e142 = p_9;
    let _e147 = wind;
    let _e151 = fbm(((_e142 * vec2<f32>(7f, 17f)) + (_e147 * 0.16f)));
    zone = _e151;
    let _e153 = p_9;
    let _e159 = zone;
    q_2 = ((_e153 * vec2<f32>(21f, 48f)) + vec2((1.82f * _e159)));
    let _e164 = q_2;
    let _e166 = wind;
    let _e169 = fbm((_e164 + (0.23f * _e166)));
    flow = _e169;
    let _e171 = q_2;
    let _e177 = flow;
    let _e180 = fbm(((_e171 * 3.5f) + (vec2<f32>(2.55f, 3.75f) * _e177)));
    cirrus = _e180;
    let _e182 = p_9;
    let _e185 = zone;
    let _e189 = flow;
    let _e193 = cirrus;
    y_1 = (((_e182.y + (0.028f * _e185)) + (0.016f * _e189)) + (0.007f * _e193));
    let _e200 = y_1;
    let _e209 = y_1;
    cloud = ((0.47f + (0.145f * sin(((21f * _e200) - 0.48f)))) + (0.1f * sin(((54f * _e209) + 0.6f))));
    let _e217 = cloud;
    let _e220 = y_1;
    let _e224 = valueNoise(vec2<f32>(3f, (_e220 * 28f)));
    let _e228 = y_1;
    let _e232 = valueNoise(vec2<f32>(3f, (_e228 * 69f)));
    let _e237 = y_1;
    let _e241 = valueNoise(vec2<f32>(9f, (_e237 * 174f)));
    let _e246 = y_1;
    let _e250 = valueNoise(vec2<f32>(2f, (_e246 * 407f)));
    cloud = (_e217 + ((((0.36f * _e224) + (0.27f * _e232)) + (0.21f * _e241)) + (0.12f * _e250)));
    let _e254 = cloud;
    let _e256 = zone;
    let _e259 = flow;
    let _e263 = cirrus;
    cloud = (_e254 + (((0.17f * _e256) + (0.12f * _e259)) + (0.11f * _e263)));
    let _e269 = y_1;
    let _e272 = flow;
    polar = smoothstep(0.38f, 0.82f, (abs(_e269) - (0.14f * _e272)));
    let _e285 = polar;
    deep = mix(vec3<f32>(0.008f, 0.043f, 0.085f), vec3<f32>(0.014f, 0.029f, 0.116f), vec3(_e285));
    let _e297 = polar;
    pigment = mix(vec3<f32>(0.033f, 0.39f, 0.42f), vec3<f32>(0.064f, 0.159f, 0.306f), vec3(_e297));
    let _e301 = deep;
    let _e302 = pigment;
    let _e305 = cloud;
    albedo = mix(_e301, _e302, vec3(smoothstep(0.16f, 0.53f, _e305)));
    let _e310 = albedo;
    let _e317 = cloud;
    albedo = mix(_e310, vec3<f32>(0.42f, 0.87f, 0.81f), vec3(smoothstep(0.47f, 0.81f, _e317)));
    let _e321 = albedo;
    let _e328 = cloud;
    albedo = mix(_e321, vec3<f32>(1f, 0.894f, 0.69f), vec3(smoothstep(0.605f, 0.83f, _e328)));
    let _e335 = y_1;
    ochre = (1f - smoothstep(0.019f, 0.06f, abs((_e335 - 0.18f))));
    let _e342 = ochre;
    let _e346 = y_1;
    ochre = (_e342 + (1f - smoothstep(0.01f, 0.036f, abs((_e346 + 0.34f)))));
    let _e353 = albedo;
    let _e358 = ochre;
    let _e360 = cloud;
    let _e362 = zone;
    let _e364 = sat(((0.65f + _e360) + _e362));
    albedo = mix(_e353, vec3<f32>(0.8f, 0.44f, 0.204f), vec3((_e358 * _e364)));
    let _e368 = albedo;
    let _e370 = cirrus;
    let _e373 = flow;
    let _e377 = zone;
    return (_e368 * exp2((((0.24f * _e370) + (0.3f * _e373)) + (0.21f * _e377))));
}

fn satellite(c_2: vec3<f32>, ro: vec3<f32>, rd: vec3<f32>, sun_2: vec3<f32>, center_2: vec3<f32>, r_6: f32, farT: f32, pixel: f32) -> vec3<f32> {
    var c_3: vec3<f32>;
    var ro_1: vec3<f32>;
    var rd_1: vec3<f32>;
    var sun_3: vec3<f32>;
    var center_3: vec3<f32>;
    var r_7: f32;
    var farT_1: f32;
    var pixel_1: f32;
    var v_2: vec3<f32>;
    var d: f32;
    var p_10: vec3<f32>;
    var b: f32;
    var aa: f32;
    var n_3: vec3<f32>;
    var uv: vec2<f32>;
    var f: f32;
    var rock: vec3<f32>;
    var nn: vec3<f32>;
    var mu: f32;
    var bounce: f32;
    var lit: vec3<f32>;

    c_3 = c_2;
    ro_1 = ro;
    rd_1 = rd;
    sun_3 = sun_2;
    center_3 = center_2;
    r_7 = r_6;
    farT_1 = farT;
    pixel_1 = pixel;
    let _e24 = ro_1;
    let _e25 = center_3;
    v_2 = (_e24 - _e25);
    let _e28 = rd_1;
    let _e29 = v_2;
    d = -(dot(_e28, _e29));
    let _e33 = v_2;
    let _e34 = rd_1;
    let _e35 = d;
    p_10 = (_e33 + (_e34 * _e35));
    let _e39 = p_10;
    b = length(_e39);
    let _e42 = pixel_1;
    let _e43 = d;
    aa = (_e42 * _e43);
    let _e46 = d;
    let _e47 = r_7;
    let _e49 = d;
    let _e50 = farT_1;
    let _e53 = b;
    let _e54 = r_7;
    let _e55 = aa;
    if (((_e46 > _e47) && (_e49 < _e50)) && (_e53 < (_e54 + _e55))) {
        {
            let _e59 = p_10;
            let _e60 = rd_1;
            let _e62 = r_7;
            let _e63 = r_7;
            let _e65 = b;
            let _e66 = b;
            n_3 = normalize((_e59 - (_e60 * sqrt(max(0f, ((_e62 * _e63) - (_e65 * _e66)))))));
            let _e75 = n_3;
            let _e77 = n_3;
            let _e80 = n_3;
            uv = vec2<f32>(atan2(_e75.x, _e77.z), asin(clamp(_e80.y, -1f, 1f)));
            let _e89 = uv;
            let _e92 = fbm((_e89 * 5f));
            let _e94 = uv;
            let _e97 = fbm((_e94 * 24f));
            f = (_e92 + (0.46f * _e97));
            let _e109 = f;
            let _e112 = sat((_e109 + 0.5f));
            rock = mix(vec3<f32>(0.26f, 0.202f, 0.176f), vec3<f32>(0.57f, 0.46f, 0.37f), vec3(_e112));
            let _e116 = n_3;
            let _e118 = uv;
            let _e121 = valueNoise((_e118 * 95f));
            let _e122 = f;
            let _e123 = uv;
            let _e126 = fbm((_e123 * 45f));
            nn = normalize((_e116 + (0.09f * vec3<f32>(_e121, _e122, _e126))));
            let _e132 = nn;
            let _e133 = sun_3;
            let _e135 = sat(dot(_e132, _e133));
            mu = _e135;
            let _e137 = nn;
            let _e138 = center_3;
            let _e142 = sat(dot(_e137, -(normalize(_e138))));
            bounce = _e142;
            let _e144 = rock;
            let _e146 = f;
            let _e150 = mu;
            let _e156 = bounce;
            lit = ((_e144 * exp2((0.72f * _e146))) * ((solar * pow(_e150, 0.71f)) + (frost * (0.014f + (0.19f * _e156)))));
            let _e163 = lit;
            let _e164 = c_3;
            let _e165 = r_7;
            let _e166 = aa;
            let _e168 = r_7;
            let _e169 = aa;
            let _e171 = b;
            c_3 = mix(_e163, _e164, vec3(smoothstep((_e165 - _e166), (_e168 + _e169), _e171)));
        }
    }
    let _e175 = c_3;
    return _e175;
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var t_2: f32;
    var s: f32;
    var yaw: f32;
    var tilt: f32;
    var axis: vec3<f32>;
    var right: vec3<f32>;
    var up: vec3<f32>;
    var sun_4: vec3<f32>;
    var f_1: f32;
    var ro_2: vec3<f32>;
    var p_11: vec2<f32>;
    var q_3: vec2<f32>;
    var rd_2: vec3<f32>;
    var pixel_2: f32;
    var d_1: f32;
    var foot: vec3<f32>;
    var b_1: f32;
    var aa_1: f32;
    var farT_2: f32 = 100f;
    var tRing: f32;
    var pos: vec3<f32>;
    var r_8: f32;
    var w_5: f32;
    var c_4: vec3<f32> = vec3(0f);
    var nearT: f32;
    var n_4: vec3<f32>;
    var mu_1: f32;
    var limb: f32;
    var shadow: f32 = 1f;
    var sr: f32;
    var day: vec3<f32>;
    var night: vec3<f32>;
    var surface: vec3<f32>;
    var zenith: f32;
    var h: f32;
    var eclipsed: f32;
    var lit_1: f32;
    var tau: f32;
    var opacity: f32;
    var tint: vec3<f32>;
    var band: vec3<f32>;

    fragCoord_1 = fragCoord;
    let _e11 = frame;
    t_2 = _e11.screen.z;
    let _e17 = frame;
    s = (0.5f + (0.5f * sin(((_e17.pointer.w - 3.5f) * 0.284f))));
    let _e30 = s;
    let _e33 = frame;
    yaw = ((0.31f - (0.51f * _e30)) + _e33.pointer.x);
    let _e41 = s;
    let _e44 = frame;
    tilt = max(0.052f, ((0.39f - (0.238f * _e41)) + _e44.pointer.y));
    let _e50 = yaw;
    let _e52 = tilt;
    let _e55 = tilt;
    let _e57 = yaw;
    let _e59 = tilt;
    axis = vec3<f32>((sin(_e50) * cos(_e52)), sin(_e55), (cos(_e57) * cos(_e59)));
    let _e64 = yaw;
    let _e67 = yaw;
    right = vec3<f32>(cos(_e64), 0f, -(sin(_e67)));
    let _e73 = axis;
    let _e74 = right;
    up = cross(_e73, _e74);
    sun_4 = normalize(vec3<f32>(1f, 0.526f, 0.31f));
    let _e84 = frame;
    f_1 = (1.55f * exp(_e84.pointer.z));
    let _e90 = axis;
    let _e93 = s;
    ro_2 = (_e90 * (5.29f - (1.96f * _e93)));
    let _e98 = fragCoord_1;
    let _e100 = frame;
    let _e102 = _e100.screen.xy;
    let _e110 = frame;
    let _e112 = _e110.screen.xy;
    p_11 = ((_e98 - (0.5f * vec3<f32>(_e102.x, _e102.y, 1f).xy)) / vec2(vec3<f32>(_e112.x, _e112.y, 1f).y));
    let _e123 = s;
    let _e126 = rot((0.39f - (0.53f * _e123)));
    let _e127 = p_11;
    let _e130 = s;
    let _e134 = s;
    q_3 = (_e126 * (_e127 - vec2<f32>((0.097f - (0.266f * _e130)), (0.018f * _e134))));
    let _e140 = q_3;
    let _e142 = right;
    let _e144 = q_3;
    let _e146 = up;
    let _e149 = f_1;
    let _e150 = axis;
    rd_2 = normalize((((_e140.x * _e142) + (_e144.y * _e146)) - (_e149 * _e150)));
    let _e156 = f_1;
    let _e157 = frame;
    let _e159 = _e157.screen.xy;
    pixel_2 = (1f / (_e156 * vec3<f32>(_e159.x, _e159.y, 1f).y));
    let _e168 = ro_2;
    let _e169 = rd_2;
    d_1 = -(dot(_e168, _e169));
    let _e173 = ro_2;
    let _e174 = rd_2;
    let _e175 = d_1;
    foot = (_e173 + (_e174 * _e175));
    let _e179 = foot;
    b_1 = length(_e179);
    let _e182 = pixel_2;
    let _e183 = d_1;
    aa_1 = ((_e182 * _e183) * 0.78f);
    let _e190 = ro_2;
    let _e193 = rd_2;
    tRing = (-(_e190.y) / min(_e193.y, -0.00001f));
    let _e200 = ro_2;
    let _e201 = tRing;
    let _e202 = rd_2;
    pos = (_e200 + (_e201 * _e202));
    let _e206 = pos;
    r_8 = length(_e206);
    let _e210 = r_8;
    let _e211 = fwidth(_e210);
    w_5 = max(0.00035f, (_e211 * 0.53f));
    let _e219 = b_1;
    let _e221 = aa_1;
    if (_e219 > (1f - _e221)) {
        let _e224 = rd_2;
        let _e225 = sun_4;
        let _e226 = sky(_e224, _e225);
        c_4 = _e226;
    }
    let _e227 = b_1;
    let _e229 = aa_1;
    if (_e227 < (1f + _e229)) {
        {
            let _e232 = d_1;
            let _e235 = b_1;
            let _e236 = b_1;
            nearT = (_e232 - sqrt(max(0f, (1f - (_e235 * _e236)))));
            let _e243 = b_1;
            if (_e243 <= 1f) {
                let _e246 = nearT;
                farT_2 = _e246;
            }
            let _e247 = ro_2;
            let _e248 = nearT;
            let _e249 = rd_2;
            n_4 = normalize((_e247 + (_e248 * _e249)));
            let _e254 = n_4;
            let _e255 = sun_4;
            mu_1 = dot(_e254, _e255);
            let _e259 = n_4;
            let _e260 = rd_2;
            let _e263 = sat((1f + dot(_e259, _e260)));
            limb = _e263;
            let _e267 = n_4;
            if (_e267.y < 0f) {
                {
                    let _e271 = n_4;
                    let _e272 = n_4;
                    let _e274 = sun_4;
                    let _e276 = sun_4;
                    sr = length((_e271 - ((_e272.y * _e274) / vec3(_e276.y))));
                    let _e283 = sr;
                    let _e285 = opticalDepth(_e283, 0.0056f);
                    shadow = exp((-(_e285) * 2.85f));
                }
            }
            let _e291 = mu_1;
            let _e294 = sat((_e291 + 0.035f));
            let _e301 = mu_1;
            let _e308 = shadow;
            day = ((solar * ((1.68f * pow(_e294, 0.78f)) + (0.044f * exp((-7f * abs(_e301)))))) * _e308);
            let _e326 = n_4;
            night = (vec3<f32>(0.009f, 0.022f, 0.053f) + (vec3<f32>(0.00846f, 0.024909997f, 0.047f) * exp((-4f * abs(_e326.y)))));
            let _e334 = n_4;
            let _e335 = t_2;
            let _e336 = cloudTops(_e334, _e335);
            let _e337 = day;
            let _e338 = night;
            let _e343 = limb;
            let _e345 = limb;
            surface = ((_e336 * (_e337 + _e338)) * (1f - ((0.51f * _e343) * _e345)));
            let _e350 = surface;
            let _e363 = mu_1;
            let _e366 = sat((_e363 + 0.26f));
            let _e368 = shadow;
            let _e373 = limb;
            surface = (_e350 + ((mix(frost, solar, vec3(0.28f)) * (((0.57f * _e366) * _e368) + 0.035f)) * pow(_e373, 3.27f)));
            let _e378 = surface;
            let _e379 = c_4;
            let _e381 = aa_1;
            let _e384 = aa_1;
            let _e386 = b_1;
            c_4 = mix(_e378, _e379, vec3(smoothstep((1f - _e381), (1f + _e384), _e386)));
        }
    }
    let _e390 = foot;
    let _e391 = sun_4;
    let _e394 = b_1;
    let _e399 = sat(((dot(_e390, _e391) / max(0.001f, _e394)) + 0.13f));
    zenith = _e399;
    let _e401 = b_1;
    h = abs((_e401 - 1f));
    let _e406 = c_4;
    let _e420 = zenith;
    let _e426 = h;
    c_4 = (_e406 + ((mix(frost, solar, vec3(0.36f)) * (0.044f + (1.17f * _e420))) * exp((-131f * _e426))));
    let _e431 = c_4;
    let _e434 = zenith;
    let _e436 = zenith;
    let _e442 = h;
    c_4 = (_e431 + ((frost * (0.006f + ((0.084f * _e434) * _e436))) * exp((-17f * _e442))));
    let _e447 = r_8;
    let _e450 = r_8;
    let _e454 = tRing;
    let _e455 = farT_2;
    if (((_e447 > 1.045f) && (_e450 < 2.65f)) && (_e454 < _e455)) {
        {
            let _e458 = pos;
            let _e459 = sun_4;
            let _e461 = pos;
            let _e462 = sun_4;
            eclipsed = length((_e458 - (_e459 * min(0f, dot(_e461, _e462)))));
            let _e471 = eclipsed;
            lit_1 = smoothstep(0.986f, 1.014f, _e471);
            let _e474 = r_8;
            let _e475 = w_5;
            let _e476 = opticalDepth(_e474, _e475);
            tau = _e476;
            let _e479 = tau;
            let _e484 = rd_2;
            opacity = (1f - exp(((-(_e479) * 1.22f) / max(0.03f, abs(_e484.y)))));
            let _e502 = r_8;
            let _e504 = w_5;
            let _e505 = radial(_e502, 15f, _e504);
            let _e509 = r_8;
            let _e511 = w_5;
            let _e512 = radial(_e509, 145f, _e511);
            let _e515 = sat(((0.58f + (1f * _e505)) + (0.59f * _e512)));
            tint = mix(vec3<f32>(0.62f, 0.35f, 0.203f), vec3<f32>(0.817f, 0.868f, 0.92f), vec3(_e515));
            let _e519 = tint;
            let _e522 = tau;
            let _e527 = lit_1;
            band = (_e519 * ((((0.116f + (0.77f * sqrt(_e522))) * solar) * _e527) + vec3<f32>(0.00918f, 0.027029999f, 0.051f)));
            let _e541 = c_4;
            let _e542 = band;
            let _e545 = pos;
            let _e549 = valueNoise((_e545.xz * 400f));
            let _e553 = opacity;
            c_4 = mix(_e541, (_e542 * (1f + (0.115f * _e549))), vec3(_e553));
            let _e556 = opacity;
            if (_e556 > 0.43f) {
                let _e559 = tRing;
                farT_2 = _e559;
            }
        }
    }
    let _e560 = c_4;
    let _e561 = ro_2;
    let _e562 = rd_2;
    let _e563 = sun_4;
    let _e569 = t_2;
    let _e577 = farT_2;
    let _e578 = pixel_2;
    let _e579 = satellite(_e560, _e561, _e562, _e563, vec3<f32>(-1.78f, (0.65f + (0.058f * sin((0.2f * _e569)))), 1.25f), 0.163f, _e577, _e578);
    c_4 = _e579;
    let _e580 = c_4;
    let _e581 = ro_2;
    let _e582 = rd_2;
    let _e583 = sun_4;
    let _e589 = farT_2;
    let _e590 = pixel_2;
    let _e591 = satellite(_e580, _e581, _e582, _e583, vec3<f32>(1.26f, 1.1f, 0.62f), 0.085f, _e589, _e590);
    c_4 = _e591;
    let _e592 = c_4;
    let _e593 = ro_2;
    let _e594 = rd_2;
    let _e595 = sun_4;
    let _e601 = farT_2;
    let _e602 = pixel_2;
    let _e603 = satellite(_e592, _e593, _e594, _e595, vec3<f32>(1.63f, 1.04f, 0.54f), 0.029f, _e601, _e602);
    c_4 = _e603;
    let _e604 = c_4;
    let _e608 = p_11;
    let _e609 = p_11;
    c_4 = (_e604 * max(0.36f, (1.07f - (0.35f * dot(_e608, _e609)))));
    let _e616 = c_4;
    c_4 = pow((vec3(1f) - exp((-(max(_e616, vec3(0f))) * 1.43f))), vec3(0.473f));
    let _e629 = c_4;
    (*fragColor) = vec4<f32>(_e629.x, _e629.y, _e629.z, 1f);
    return;
}

fn main_1() {
    var coord: vec2<f32>;
    var local: vec4<f32>;

    let _e9 = gl_FragCoord_1;
    let _e11 = frame;
    let _e14 = gl_FragCoord_1;
    let _e17 = frame;
    coord = vec2<f32>(_e9.x, ((_e11.screen.y - _e14.y) + _e17.screen.w));
    let _e24 = coord;
    mainImage((&local), _e24);
    let _e27 = local;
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
