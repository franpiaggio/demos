struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const sun: vec3<f32> = vec3<f32>(-0.87771004f, 0.46184742f, 0.12775779f);
const sunlight: vec3<f32> = vec3<f32>(1.04f, 0.975f, 0.87f);
const skyBlue: vec3<f32> = vec3<f32>(0.072f, 0.415f, 1f);

@group(0) @binding(0) 
var<uniform> frame: Frame;
var<private> finalColor: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn turn(a: f32) -> mat2x2<f32> {
    var a_1: f32;

    a_1 = a;
    let _e11 = a_1;
    let _e13 = a_1;
    let _e15 = a_1;
    let _e18 = a_1;
    return mat2x2<f32>(vec2<f32>(cos(_e11), sin(_e13)), vec2<f32>(-(sin(_e15)), cos(_e18)));
}

fn sat(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e11 = x_1;
    return clamp(_e11, 0f, 1f);
}

fn permute(i: vec4<u32>) -> vec4<u32> {
    var i_1: vec4<u32>;

    i_1 = i;
    let _e11 = i_1;
    let _e12 = i_1;
    i_1 = (_e11 ^ (_e12 >> vec4(16u)));
    let _e17 = i_1;
    i_1 = (_e17 * 2146121005u);
    let _e20 = i_1;
    let _e21 = i_1;
    i_1 = (_e20 ^ (_e21 >> vec4(15u)));
    let _e26 = i_1;
    i_1 = (_e26 * 2221713035u);
    let _e29 = i_1;
    let _e30 = i_1;
    return (_e29 ^ (_e30 >> vec4(16u)));
}

fn field(p: vec3<f32>) -> f32 {
    var p_1: vec3<f32>;
    var u: vec3<f32>;
    var c: vec3<u32>;
    var row: u32;
    var k: vec4<u32>;
    var v: vec4<f32>;
    var f: vec2<f32>;

    p_1 = p;
    let _e11 = p_1;
    u = fract(_e11);
    let _e14 = u;
    let _e15 = u;
    let _e19 = u;
    u = ((_e14 * _e15) * (vec3(3f) - (2f * _e19)));
    let _e24 = p_1;
    c = vec3<u32>(vec3<i32>(floor(_e24)));
    let _e29 = c;
    let _e31 = c;
    let _e36 = c;
    row = ((_e29.x + (_e31.y * 1499u)) + (_e36.z * 11717u));
    let _e42 = row;
    k = (vec4(_e42) + vec4<u32>(0u, 1u, 1499u, 1500u));
    let _e55 = k;
    let _e56 = permute(_e55);
    let _e58 = k;
    let _e62 = permute((_e58 + vec4(11717u)));
    let _e64 = u;
    v = mix(vec4<f32>(_e56), vec4<f32>(_e62), vec4(_e64.z));
    let _e69 = v;
    let _e71 = v;
    let _e73 = u;
    f = mix(_e69.xz, _e71.yw, vec2(_e73.x));
    let _e78 = f;
    let _e80 = f;
    let _e82 = u;
    return ((mix(_e78.x, _e80.y, _e82.y) * 0.00000000023283064f) - 0.5f);
}

fn fractal(p_2: vec3<f32>, count: i32, gain: f32) -> f32 {
    var p_3: vec3<f32>;
    var count_1: i32;
    var gain_1: f32;
    var a_2: f32 = 1f;
    var f_1: f32 = 0f;
    var i_2: i32 = 0i;

    p_3 = p_2;
    count_1 = count;
    gain_1 = gain;
    loop {
        let _e21 = i_2;
        let _e22 = count_1;
        if !((_e21 < _e22)) {
            break;
        }
        {
            let _e28 = f_1;
            let _e29 = a_2;
            let _e30 = p_3;
            let _e31 = field(_e30);
            f_1 = (_e28 + (_e29 * _e31));
            let _e51 = p_3;
            p_3 = (((mat3x3<f32>(vec3<f32>(0f, 0.8f, 0.6f), vec3<f32>(-0.8f, 0.36f, -0.48f), vec3<f32>(-0.6f, -0.48f, 0.64f)) * _e51) * 2.07f) + vec3(18.219f));
            let _e58 = a_2;
            let _e59 = gain_1;
            a_2 = (_e58 * _e59);
        }
        continuing {
            let _e25 = i_2;
            i_2 = (_e25 + 1i);
        }
    }
    let _e61 = f_1;
    return _e61;
}

fn stars(p_4: vec2<f32>, radius: f32, amount: f32) -> vec3<f32> {
    var p_5: vec2<f32>;
    var radius_1: f32;
    var amount_1: f32;
    var cell: vec2<u32>;
    var h: vec4<f32>;
    var d: vec2<f32>;
    var r: f32;
    var tint: vec3<f32>;

    p_5 = p_4;
    radius_1 = radius;
    amount_1 = amount;
    let _e15 = p_5;
    cell = vec2<u32>(vec2<i32>(floor(_e15)));
    let _e20 = cell;
    let _e23 = cell;
    let _e38 = permute((vec4((_e20.x + (11131u * _e23.y))) + vec4<u32>(0u, 38419u, 98232u, 19849u)));
    h = (vec4<f32>(_e38) * 0.00000000023283064f);
    let _e43 = h;
    let _e45 = amount_1;
    if (_e43.w > _e45) {
        return vec3(0f);
    }
    let _e50 = p_5;
    let _e56 = h;
    let _e60 = radius_1;
    d = (((fract(_e50) - vec2(0.11f)) - (0.78f * _e56.xy)) / vec2(_e60));
    let _e64 = d;
    let _e65 = d;
    r = dot(_e64, _e65);
    let _e76 = h;
    tint = mix(vec3<f32>(1f, 0.7f, 0.48f), vec3<f32>(0.51f, 0.79f, 1f), vec3(_e76.z));
    let _e81 = tint;
    let _e82 = r;
    let _e86 = r;
    let _e95 = h;
    let _e97 = amount_1;
    return ((_e81 * (exp(-(_e82)) + (0.054f * exp((-(_e86) * 0.11f))))) * pow((1f - (_e95.w / _e97)), 3f));
}

fn sky(d_1: vec3<f32>) -> vec3<f32> {
    var d_2: vec3<f32>;
    var p_6: vec2<f32>;
    var fog: f32;
    var b: f32;
    var mist: f32;
    var c_1: vec3<f32> = vec3<f32>(0.00018f, 0.00049f, 0.0013f);

    d_2 = d_1;
    let _e11 = d_2;
    let _e13 = d_2;
    let _e17 = d_2;
    p_6 = vec2<f32>(atan2(_e11.x, -(_e13.z)), asin(clamp(_e17.y, -1f, 1f)));
    let _e26 = d_2;
    let _e31 = fractal((_e26 * 12f), 5i, 0.57f);
    fog = _e31;
    let _e33 = d_2;
    let _e38 = d_2;
    let _e43 = fog;
    b = abs((((_e33.y + 0.35f) + (0.43f * _e38.x)) + (0.094f * _e43)));
    let _e49 = fog;
    let _e51 = b;
    mist = exp(((3.9f * _e49) - (_e51 * 11f)));
    let _e62 = c_1;
    let _e63 = mist;
    let _e72 = b;
    let _e75 = sat((_e72 * 15f));
    c_1 = (_e62 + (_e63 * mix(vec3<f32>(0.0023f, 0.0025f, 0.003f), vec3<f32>(0.00086f, 0.0021f, 0.0042f), vec3(_e75))));
    let _e80 = c_1;
    let _e82 = p_6;
    let _e87 = stars((_e82 * 137f), 0.089f, 0.23f);
    let _e90 = p_6;
    let _e95 = stars((_e90 * 60f), 0.051f, 0.089f);
    c_1 = (_e80 + ((0.21f * _e87) + (0.8f * _e95)));
    let _e99 = c_1;
    let _e101 = p_6;
    let _e106 = stars((_e101 * 21f), 0.024f, 0.05f);
    c_1 = (_e99 + (3.2f * _e106));
    let _e109 = c_1;
    return _e109;
}

fn annulus(r_1: f32, a_3: f32, b_1: f32, w: f32) -> f32 {
    var r_2: f32;
    var a_4: f32;
    var b_2: f32;
    var w_1: f32;

    r_2 = r_1;
    a_4 = a_3;
    b_2 = b_1;
    w_1 = w;
    let _e17 = a_4;
    let _e18 = w_1;
    let _e20 = a_4;
    let _e21 = w_1;
    let _e23 = r_2;
    let _e25 = b_2;
    let _e26 = w_1;
    let _e28 = b_2;
    let _e29 = w_1;
    let _e31 = r_2;
    return (smoothstep((_e17 - _e18), (_e20 + _e21), _e23) - smoothstep((_e25 - _e26), (_e28 + _e29), _e31));
}

fn rib(r_3: f32, freq: f32, w_2: f32) -> f32 {
    var r_4: f32;
    var freq_1: f32;
    var w_3: f32;
    var x_2: f32;
    var k_1: vec4<u32>;
    var h_1: vec2<f32>;

    r_4 = r_3;
    freq_1 = freq;
    w_3 = w_2;
    let _e15 = freq_1;
    let _e16 = r_4;
    x_2 = (_e15 * _e16);
    let _e19 = x_2;
    k_1 = (vec4(u32(_e19)) + vec4<u32>(0u, 1u, 3u, 5u));
    let _e33 = k_1;
    let _e34 = permute(_e33);
    h_1 = ((vec2<f32>(_e34.xy) * 0.00000000023283064f) - vec2(0.5f));
    let _e43 = h_1;
    let _e45 = h_1;
    let _e49 = x_2;
    let _e56 = freq_1;
    let _e57 = w_3;
    return (mix(_e43.x, _e45.y, smoothstep(0f, 1f, fract(_e49))) * (1f - smoothstep(0.28f, 1.35f, (_e56 * _e57))));
}

fn ice(r_5: f32, w_4: f32) -> f32 {
    var r_6: f32;
    var w_5: f32;
    var depth: f32;
    var detail: f32;

    r_6 = r_5;
    w_5 = w_4;
    let _e14 = r_6;
    let _e17 = w_5;
    let _e20 = annulus(_e14, 1.21f, 1.63f, (_e17 + 0.12f));
    depth = (0.065f * _e20);
    let _e23 = depth;
    let _e25 = r_6;
    let _e28 = w_5;
    let _e29 = annulus(_e25, 1.352f, 1.364f, _e28);
    depth = (_e23 + (0.33f * _e29));
    let _e32 = depth;
    let _e34 = r_6;
    let _e37 = w_5;
    let _e40 = annulus(_e34, 1.41f, 1.58f, (_e37 + 0.04f));
    depth = (_e32 + (0.08f * _e40));
    let _e43 = depth;
    let _e45 = r_6;
    let _e48 = w_5;
    let _e49 = annulus(_e45, 1.58f, 1.79f, _e48);
    depth = (_e43 + (0.92f * _e49));
    let _e52 = depth;
    let _e54 = r_6;
    let _e57 = w_5;
    let _e58 = annulus(_e54, 1.805f, 1.896f, _e57);
    depth = (_e52 + (0.45f * _e58));
    let _e61 = depth;
    let _e63 = r_6;
    let _e66 = w_5;
    let _e69 = annulus(_e63, 1.91f, 2.047f, (_e66 + 0.01f));
    depth = (_e61 + (0.097f * _e69));
    let _e72 = depth;
    let _e74 = r_6;
    let _e77 = w_5;
    let _e78 = annulus(_e74, 2.003f, 2.137f, _e77);
    depth = (_e72 + (0.73f * _e78));
    let _e81 = depth;
    let _e83 = r_6;
    let _e86 = w_5;
    let _e87 = annulus(_e83, 2.201f, 2.22f, _e86);
    depth = (_e81 + (0.28f * _e87));
    let _e90 = depth;
    let _e92 = r_6;
    let _e95 = w_5;
    let _e98 = annulus(_e92, 2.25f, 2.56f, (_e95 + 0.106f));
    depth = (_e90 + (0.04f * _e98));
    let _e101 = depth;
    let _e103 = r_6;
    let _e106 = w_5;
    let _e107 = annulus(_e103, 2.37f, 2.376f, _e106);
    depth = (_e101 + (0.24f * _e107));
    let _e110 = depth;
    let _e113 = r_6;
    let _e116 = w_5;
    let _e117 = annulus(_e113, 1.712f, 1.724f, _e116);
    depth = (_e110 * (1f - (0.88f * _e117)));
    let _e121 = depth;
    let _e124 = r_6;
    let _e127 = w_5;
    let _e128 = annulus(_e124, 2.067f, 2.074f, _e127);
    depth = (_e121 * (1f - (0.96f * _e128)));
    let _e133 = r_6;
    let _e135 = w_5;
    let _e136 = rib(_e133, 16f, _e135);
    let _e138 = r_6;
    let _e140 = w_5;
    let _e141 = rib(_e138, 56f, _e140);
    let _e144 = r_6;
    let _e146 = w_5;
    let _e147 = rib(_e144, 223f, _e146);
    detail = (((0.8f * _e136) + _e141) + (0.75f * _e147));
    let _e151 = detail;
    let _e153 = r_6;
    let _e155 = w_5;
    let _e156 = rib(_e153, 577f, _e155);
    let _e159 = r_6;
    let _e161 = w_5;
    let _e162 = rib(_e159, 1387f, _e161);
    detail = (_e151 + ((0.68f * _e156) + (0.51f * _e162)));
    let _e166 = depth;
    let _e167 = detail;
    return (_e166 * exp2((_e167 * 1.87f)));
}

fn cyclone(p_7: ptr<function, vec3<f32>>, axis: vec3<f32>, size: f32, turns: f32) -> f32 {
    var axis_1: vec3<f32>;
    var size_1: f32;
    var turns_1: f32;
    var r_7: f32;
    var a_5: f32;
    var along: vec3<f32>;

    axis_1 = axis;
    size_1 = size;
    turns_1 = turns;
    let _e16 = (*p_7);
    let _e17 = axis_1;
    let _e20 = size_1;
    r_7 = (length((_e16 - _e17)) / _e20);
    let _e23 = turns_1;
    let _e26 = r_7;
    a_5 = (_e23 * exp((-1.2f * _e26)));
    let _e31 = axis_1;
    let _e32 = axis_1;
    let _e33 = (*p_7);
    along = (_e31 * dot(_e32, _e33));
    let _e37 = along;
    let _e38 = (*p_7);
    let _e39 = along;
    let _e41 = a_5;
    let _e45 = axis_1;
    let _e46 = (*p_7);
    let _e48 = a_5;
    (*p_7) = ((_e37 + ((_e38 - _e39) * cos(_e41))) + (cross(_e45, _e46) * sin(_e48)));
    let _e52 = r_7;
    return _e52;
}

fn weather(p_8: vec3<f32>, wind: f32) -> f32 {
    var p_9: vec3<f32>;
    var wind_1: f32;
    var small: f32;
    var r_8: f32;
    var s: f32;
    var v_1: f32;
    var air: f32;
    var q: vec3<f32>;
    var clumps: f32;
    var sheet: f32;

    p_9 = p_8;
    wind_1 = wind;
    let _e13 = p_9;
    let _e16 = wind_1;
    let _e18 = turn((0.035f * _e16));
    let _e19 = p_9;
    let _e21 = (_e18 * _e19.xz);
    p_9.x = _e21.x;
    p_9.z = _e21.y;
    let _e26 = p_9;
    let _e31 = fractal((_e26 * 48f), 4i, 0.65f);
    small = _e31;
    let _e33 = p_9;
    let _e39 = small;
    p_9 = (_e33 + (vec3<f32>(0.008f, -0.011f, 0.007f) * _e39));
    let _e52 = wind_1;
    let _e59 = cyclone((&p_9), normalize(vec3<f32>(-0.23f, 0.44f, 0.9f)), 0.22f, (6.7f + (0.37f * sin((_e52 * 0.4f)))));
    r_8 = _e59;
    let _e71 = cyclone((&p_9), normalize(vec3<f32>(0.61f, 0.08f, 0.77f)), 0.16f, -4.8f);
    s = _e71;
    let _e73 = r_8;
    let _e74 = s;
    v_1 = min(_e73, _e74);
    let _e77 = p_9;
    let _e85 = fractal(((_e77 * 7f) + vec3(2.9f)), 4i, 0.48f);
    air = _e85;
    let _e87 = p_9;
    let _e94 = air;
    q = ((_e87 * vec3<f32>(13f, 24f, 16f)) + vec3((1.87f * _e94)));
    let _e99 = q;
    let _e102 = fractal(_e99, 5i, 0.61f);
    clumps = _e102;
    let _e105 = air;
    let _e107 = clumps;
    let _e112 = q;
    let _e118 = field(((_e112 * 0.45f) - vec3(29f)));
    let _e122 = small;
    sheet = ((((0.25f * _e105) + (_e107 * 0.41f)) + (0.28f * _e118)) + (0.153f * _e122));
    let _e126 = sheet;
    let _e128 = v_1;
    sheet = (_e126 + (0.51f * exp((-(_e128) * 2.1f))));
    let _e137 = sheet;
    let _e141 = v_1;
    return (smoothstep(0.017f, 0.39f, _e137) * smoothstep(0.053f, 0.096f, _e141));
}

fn oceanWorld(n: vec3<f32>, ray: vec3<f32>, time: f32) -> vec3<f32> {
    var n_1: vec3<f32>;
    var ray_1: vec3<f32>;
    var time_1: f32;
    var p_10: vec3<f32>;
    var q_1: vec3<f32>;
    var plate: f32;
    var rock: f32;
    var h_2: f32;
    var coastal: f32;
    var land: f32;
    var water: vec3<f32>;
    var forest: vec3<f32>;
    var albedo: vec3<f32>;
    var mu: f32;
    var face: f32;
    var local: f32;
    var ringShadow: f32;
    var cirrus: vec3<f32>;
    var cloud: f32;
    var shade: f32;
    var f_2: f32;
    var glint: f32;
    var c_2: vec3<f32>;
    var rim: f32;
    var night: f32;
    var port: f32;
    var roads: f32;
    var lamps: f32;
    var city: f32;
    var lit: f32;
    var towns: f32;

    n_1 = n;
    ray_1 = ray;
    time_1 = time;
    let _e15 = n_1;
    p_10 = _e15;
    let _e17 = p_10;
    let _e20 = time_1;
    let _e22 = turn((0.026f * _e20));
    let _e23 = p_10;
    let _e25 = (_e22 * _e23.xz);
    p_10.x = _e25.x;
    p_10.z = _e25.y;
    let _e30 = p_10;
    q_1 = ((_e30 * 4.85f) + vec3<f32>(1.42f, 8.6f, 4.19f));
    let _e39 = q_1;
    let _e42 = fractal(_e39, 6i, 0.58f);
    plate = _e42;
    let _e44 = q_1;
    let _e52 = fractal(((_e44 * 12f) + vec3(2.4f)), 3i, 0.64f);
    rock = _e52;
    let _e54 = plate;
    let _e56 = rock;
    h_2 = (_e54 + (0.12f * _e56));
    let _e62 = h_2;
    coastal = smoothstep(0.043f, 0.223f, _e62);
    let _e67 = h_2;
    land = smoothstep(0.201f, 0.238f, _e67);
    let _e79 = h_2;
    let _e83 = sat(((1.25f * _e79) + 0.25f));
    water = mix(vec3<f32>(0.003f, 0.026f, 0.092f), vec3<f32>(0f, 0.091f, 0.214f), vec3(_e83));
    let _e87 = water;
    let _e92 = coastal;
    let _e93 = coastal;
    water = mix(_e87, vec3<f32>(0.035f, 0.3f, 0.292f), vec3((_e92 * _e93)));
    let _e107 = rock;
    let _e110 = sat((0.41f + (1.32f * _e107)));
    forest = mix(vec3<f32>(0.014f, 0.065f, 0.021f), vec3<f32>(0.098f, 0.205f, 0.07f), vec3(_e110));
    let _e114 = forest;
    let _e121 = h_2;
    forest = mix(_e114, vec3<f32>(0.21f, 0.157f, 0.077f), vec3(smoothstep(0.28f, 0.64f, _e121)));
    let _e125 = water;
    let _e126 = forest;
    let _e127 = land;
    albedo = mix(_e125, _e126, vec3(_e127));
    let _e131 = albedo;
    let _e138 = n_1;
    let _e142 = rock;
    albedo = mix(_e131, vec3<f32>(0.65f, 0.77f, 0.87f), vec3(smoothstep(0.85f, 0.99f, (abs(_e138.y) + (0.094f * _e142)))));
    let _e148 = n_1;
    mu = dot(_e148, sun);
    let _e151 = n_1;
    let _e152 = ray_1;
    let _e155 = sat(-(dot(_e151, _e152)));
    face = _e155;
    let _e157 = n_1;
    if (_e157.y < 0f) {
        let _e163 = n_1;
        let _e164 = n_1;
        let _e176 = ice(length((_e163 - ((sun * _e164.y) / vec3(0.46184742f)))), 0.009f);
        local = exp((-2.8f * _e176));
    } else {
        local = 1f;
    }
    let _e181 = local;
    ringShadow = _e181;
    let _e183 = n_1;
    let _e184 = ray_1;
    let _e187 = face;
    cirrus = normalize((_e183 - ((_e184 * 0.006f) / vec3((_e187 + 0.12f)))));
    let _e195 = cirrus;
    let _e196 = time_1;
    let _e197 = weather(_e195, _e196);
    cloud = _e197;
    let _e199 = n_1;
    let _e210 = mu;
    let _e218 = time_1;
    let _e219 = weather(normalize((_e199 + (vec3<f32>(-0.0061439704f, 0.0032329322f, 0.00089430454f) / vec3((max(0f, _e210) + 0.19f))))), _e218);
    shade = _e219;
    let _e221 = n_1;
    let _e222 = ray_1;
    let _e226 = sat(dot(_e221, normalize((sun - _e222))));
    f_2 = _e226;
    let _e228 = f_2;
    let _e232 = p_10;
    let _e235 = field((_e232 * 358f));
    let _e241 = f_2;
    glint = ((pow(_e228, 184f) * (0.96f + (_e235 * 0.62f))) + (0.17f * pow(_e241, 38f)));
    let _e247 = albedo;
    let _e249 = land;
    let _e251 = glint;
    albedo = (_e247 + (((1f - _e249) * _e251) * vec3<f32>(1.2f, 1f, 0.66f)));
    let _e259 = albedo;
    let _e262 = shade;
    let _e272 = shade;
    let _e276 = cloud;
    c_2 = mix((_e259 * (1f - (0.78f * _e262))), (vec3<f32>(0.76f, 0.82f, 0.87f) * (1.19f - (0.33f * _e272))), vec3(_e276));
    let _e280 = c_2;
    let _e282 = mu;
    let _e285 = sat((_e282 + 0.02f));
    let _e289 = ringShadow;
    c_2 = (_e280 * ((sunlight * ((1.58f * pow(_e285, 0.88f)) * _e289)) + vec3<f32>(0.0026f, 0.0067f, 0.014f)));
    let _e299 = face;
    rim = pow((1f - _e299), 2.2f);
    let _e304 = c_2;
    let _e306 = rim;
    let _e312 = face;
    let _e317 = mu;
    let _e320 = sat((_e317 + 0.15f));
    let _e324 = ringShadow;
    c_2 = (_e304 + (((skyBlue * ((0.0117f + (_e306 * 0.73f)) + (0.083f * (1f - _e312)))) * _e320) * (0.35f + (0.65f * _e324))));
    let _e329 = c_2;
    let _e335 = rim;
    let _e338 = mu;
    let _e340 = mu;
    c_2 = (_e329 + (vec3<f32>(0.1f, 0.34f, 0.63f) * ((0.013f * _e335) + (0.025f * exp(((-(_e338) * _e340) * 68f))))));
    let _e353 = mu;
    let _e357 = cloud;
    night = ((1f - smoothstep(-0.18f, 0f, _e353)) * (1f - _e357));
    let _e361 = night;
    let _e364 = land;
    if ((_e361 > 0f) && (_e364 > 0f)) {
        {
            let _e369 = p_10;
            let _e373 = fractal((23f * _e369), 3i, 0.53f);
            let _e375 = rock;
            port = (_e373 + (0.22f * _e375));
            let _e380 = p_10;
            let _e382 = field((126f * _e380));
            roads = abs(_e382);
            let _e386 = p_10;
            let _e388 = field((379f * _e386));
            lamps = _e388;
            let _e392 = port;
            city = smoothstep(0.12f, 0.4f, _e392);
            let _e397 = lamps;
            let _e401 = roads;
            lit = (smoothstep(0.05f, 0.45f, _e397) + (exp((-48f * _e401)) * 0.25f));
            let _e408 = city;
            let _e409 = city;
            let _e412 = lit;
            let _e413 = lit;
            let _e417 = land;
            let _e422 = h_2;
            towns = ((((_e408 * _e409) * (0.047f + (_e412 * _e413))) * _e417) * (1f - smoothstep(0.24f, 0.44f, _e422)));
            let _e427 = c_2;
            let _e428 = night;
            let _e434 = towns;
            c_2 = (_e427 + (((_e428 * vec3<f32>(1f, 0.43f, 0.089f)) * _e434) * 1.1f));
        }
    }
    let _e439 = c_2;
    return _e439;
}

fn satellite(ro: vec3<f32>, rd: vec3<f32>, t: f32, depth_1: ptr<function, f32>) -> vec4<f32> {
    var ro_1: vec3<f32>;
    var rd_1: vec3<f32>;
    var t_1: f32;
    var a_6: f32;
    var pos: vec3<f32>;
    var m: vec3<f32>;
    var foot: vec3<f32>;
    var r_9: f32 = 0.246f;
    var d_3: f32;
    var w_6: f32;
    var n_2: vec3<f32>;
    var craters: f32;
    var broken: f32;
    var relief: f32;
    var albedo_1: vec3<f32>;
    var bump: vec3<f32>;
    var occult: f32;
    var direct: f32;
    var blue: f32;
    var lit_1: vec3<f32>;

    ro_1 = ro;
    rd_1 = rd;
    t_1 = t;
    let _e18 = t_1;
    a_6 = (0.34f - (0.084f * _e18));
    let _e23 = a_6;
    let _e27 = a_6;
    let _e32 = a_6;
    pos = vec3<f32>((0.82f * cos(_e23)), (3.157f * sin(_e27)), (-3.05f * cos(_e32)));
    let _e37 = ro_1;
    let _e38 = pos;
    m = (_e37 - _e38);
    let _e41 = m;
    let _e42 = rd_1;
    (*depth_1) = -(dot(_e41, _e42));
    let _e45 = m;
    let _e46 = (*depth_1);
    let _e47 = rd_1;
    foot = (_e45 + (_e46 * _e47));
    let _e53 = foot;
    d_3 = length(_e53);
    let _e57 = (*depth_1);
    let _e59 = frame;
    let _e61 = _e59.screen.xy;
    w_6 = ((0.5f * _e57) / vec3<f32>(_e61.x, _e61.y, 1f).y);
    let _e69 = d_3;
    let _e70 = r_9;
    let _e71 = w_6;
    let _e74 = (*depth_1);
    let _e75 = r_9;
    if ((_e69 > (_e70 + _e71)) || (_e74 < _e75)) {
        return vec4(0f);
    }
    let _e81 = foot;
    let _e82 = rd_1;
    let _e84 = r_9;
    let _e85 = r_9;
    let _e87 = d_3;
    let _e88 = d_3;
    n_2 = normalize((_e81 - (_e82 * sqrt(max(0f, ((_e84 * _e85) - (_e87 * _e88)))))));
    let _e97 = n_2;
    let _e102 = fractal((_e97 * 6f), 5i, 0.61f);
    craters = _e102;
    let _e104 = n_2;
    let _e109 = fractal((_e104 * 23f), 3i, 0.51f);
    broken = _e109;
    let _e111 = craters;
    let _e113 = broken;
    relief = (_e111 + (0.62f * _e113));
    let _e122 = relief;
    albedo_1 = (vec3<f32>(0.43f, 0.39f, 0.32f) * exp2((1.64f * _e122)));
    let _e127 = n_2;
    let _e129 = broken;
    let _e130 = craters;
    let _e131 = n_2;
    let _e134 = field((_e131 * 67f));
    bump = normalize((_e127 + (0.24f * vec3<f32>(_e129, _e130, _e134))));
    let _e140 = pos;
    let _e141 = r_9;
    let _e142 = n_2;
    let _e146 = pos;
    let _e147 = r_9;
    let _e148 = n_2;
    occult = length(((_e140 + (_e141 * _e142)) - (sun * min(0f, dot((_e146 + (_e147 * _e148)), sun)))));
    let _e157 = bump;
    let _e159 = sat(dot(_e157, sun));
    let _e162 = occult;
    direct = (_e159 * smoothstep(0.95f, 1.05f, _e162));
    let _e166 = bump;
    let _e167 = pos;
    let _e171 = sat(-(dot(_e166, normalize(_e167))));
    blue = _e171;
    let _e173 = albedo_1;
    let _e174 = direct;
    let _e177 = blue;
    lit_1 = (_e173 * (((_e174 * sunlight) + ((0.23f * _e177) * skyBlue)) + vec3(0.002f)));
    let _e186 = lit_1;
    let _e188 = r_9;
    let _e189 = w_6;
    let _e191 = r_9;
    let _e192 = w_6;
    let _e194 = d_3;
    return vec4<f32>(_e186.x, _e186.y, _e186.z, (1f - smoothstep((_e188 - _e189), (_e191 + _e192), _e194)));
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var a_7: f32;
    var b_3: f32;
    var dist: f32;
    var eye: vec3<f32>;
    var right: vec3<f32>;
    var up: vec3<f32>;
    var uv: vec2<f32>;
    var center: vec2<f32>;
    var p_11: vec2<f32>;
    var focal: f32;
    var ro_2: vec3<f32>;
    var rd_2: vec3<f32>;
    var along_1: f32;
    var tangent: vec3<f32>;
    var miss: f32;
    var nearHit: f32;
    var px: f32;
    var ringHit: f32;
    var x_3: vec3<f32>;
    var r_10: f32;
    var w_7: f32;
    var c_3: vec3<f32> = vec3(0f);
    var moonDist: f32;
    var moon: vec4<f32>;
    var n_3: vec3<f32>;
    var mu_1: f32;
    var limb: f32;
    var occ: f32;
    var eclipse: f32;
    var iceDepth: f32;
    var alpha: f32;
    var fleck: f32;
    var material: vec3<f32>;
    var direct_1: vec3<f32>;
    var dusk: vec3<f32>;

    fragCoord_1 = fragCoord;
    let _e14 = frame;
    let _e22 = frame;
    a_7 = ((0.64f * sin(((0.207f * _e14.pointer.w) - 0.78f))) + _e22.pointer.x);
    let _e31 = frame;
    let _e38 = frame;
    b_3 = max(0.055f, ((0.46f + (0.16f * cos((0.38f * _e31.pointer.w)))) + _e38.pointer.y));
    let _e47 = frame;
    dist = (4.23f + (0.72f * cos(((0.33f * _e47.pointer.w) + 0.48f))));
    let _e57 = a_7;
    let _e59 = b_3;
    let _e62 = b_3;
    let _e64 = a_7;
    let _e66 = b_3;
    eye = vec3<f32>((sin(_e57) * cos(_e59)), sin(_e62), (cos(_e64) * cos(_e66)));
    let _e71 = a_7;
    let _e74 = a_7;
    right = vec3<f32>(cos(_e71), 0f, -(sin(_e74)));
    let _e80 = eye;
    let _e81 = right;
    up = cross(_e80, _e81);
    let _e84 = fragCoord_1;
    let _e86 = frame;
    let _e88 = _e86.screen.xy;
    let _e96 = frame;
    let _e98 = _e96.screen.xy;
    uv = ((_e84 - (0.5f * vec3<f32>(_e88.x, _e88.y, 1f).xy)) / vec2(vec3<f32>(_e98.x, _e98.y, 1f).y));
    let _e109 = frame;
    let _e119 = frame;
    center = vec2<f32>((0.11f * sin(((0.31f * _e109.pointer.w) - 1.25f))), (0.036f * cos(((0.37f * _e119.pointer.w) - 1.95f))));
    let _e132 = frame;
    let _e142 = turn((-0.65f + (0.33f * sin(((_e132.pointer.w * 0.32f) - 0.88f)))));
    let _e143 = uv;
    let _e144 = center;
    p_11 = (_e142 * (_e143 - _e144));
    let _e149 = frame;
    focal = (1.5f * exp(_e149.pointer.z));
    let _e155 = dist;
    let _e156 = eye;
    ro_2 = (_e155 * _e156);
    let _e159 = right;
    let _e160 = p_11;
    let _e163 = up;
    let _e164 = p_11;
    let _e168 = focal;
    let _e169 = eye;
    rd_2 = normalize((((_e159 * _e160.x) + (_e163 * _e164.y)) - (_e168 * _e169)));
    let _e174 = ro_2;
    let _e175 = rd_2;
    along_1 = -(dot(_e174, _e175));
    let _e179 = ro_2;
    let _e180 = rd_2;
    let _e181 = along_1;
    tangent = (_e179 + (_e180 * _e181));
    let _e185 = tangent;
    miss = length(_e185);
    let _e188 = along_1;
    let _e191 = miss;
    let _e192 = miss;
    nearHit = (_e188 - sqrt(max(0f, (1f - (_e191 * _e192)))));
    let _e200 = along_1;
    let _e202 = focal;
    let _e203 = frame;
    let _e205 = _e203.screen.xy;
    px = ((0.71f * _e200) / (_e202 * vec3<f32>(_e205.x, _e205.y, 1f).y));
    let _e214 = ro_2;
    let _e217 = rd_2;
    ringHit = (-(_e214.y) / min(_e217.y, -0.001f));
    let _e224 = ro_2;
    let _e225 = rd_2;
    let _e226 = ringHit;
    x_3 = (_e224 + (_e225 * _e226));
    let _e230 = x_3;
    r_10 = length(_e230);
    let _e235 = r_10;
    let _e236 = fwidth(_e235);
    w_7 = max(0.00005f, (0.53f * _e236));
    let _e244 = ro_2;
    let _e245 = rd_2;
    let _e246 = frame;
    let _e251 = satellite(_e244, _e245, _e246.screen.z, (&moonDist));
    moon = _e251;
    let _e253 = miss;
    let _e255 = px;
    if (_e253 > (1f - _e255)) {
        {
            let _e258 = rd_2;
            let _e259 = sky(_e258);
            c_3 = _e259;
            let _e260 = moonDist;
            let _e261 = along_1;
            if (_e260 > _e261) {
                let _e263 = c_3;
                let _e264 = moon;
                let _e266 = moon;
                c_3 = mix(_e263, _e264.xyz, vec3(_e266.w));
            }
        }
    }
    let _e270 = miss;
    let _e272 = px;
    if (_e270 < (1f + _e272)) {
        {
            let _e275 = ro_2;
            let _e276 = rd_2;
            let _e277 = nearHit;
            n_3 = normalize((_e275 + (_e276 * _e277)));
            let _e282 = n_3;
            let _e283 = rd_2;
            let _e284 = frame;
            let _e287 = oceanWorld(_e282, _e283, _e284.screen.z);
            let _e288 = c_3;
            let _e290 = px;
            let _e293 = px;
            let _e295 = miss;
            c_3 = mix(_e287, _e288, vec3(smoothstep((1f - _e290), (1f + _e293), _e295)));
        }
    }
    let _e299 = tangent;
    let _e301 = miss;
    let _e307 = sat(((dot(_e299, sun) / max(_e301, 0.001f)) + 0.08f));
    mu_1 = _e307;
    let _e309 = miss;
    limb = abs((_e309 - 1f));
    let _e314 = c_3;
    let _e319 = mu_1;
    let _e320 = mu_1;
    let _e327 = mu_1;
    let _e332 = limb;
    c_3 = (_e314 + ((mix(skyBlue, vec3<f32>(0.83f, 0.96f, 1f), vec3(((_e319 * _e320) * 0.58f))) * (0.022f + (_e327 * 1.73f))) * exp((-(_e332) * 91f))));
    let _e339 = c_3;
    let _e340 = limb;
    let _e346 = mu_1;
    let _e347 = mu_1;
    c_3 = (_e339 + ((skyBlue * exp((-(_e340) * 16f))) * (((_e346 * _e347) * 0.144f) + 0.002f)));
    let _e355 = miss;
    let _e358 = ringHit;
    let _e359 = nearHit;
    let _e362 = r_10;
    let _e366 = r_10;
    if ((((_e355 > 1f) || (_e358 < _e359)) && (_e362 > 1.05f)) && (_e366 < 2.68f)) {
        {
            let _e370 = x_3;
            let _e372 = x_3;
            occ = length((_e370 - (sun * min(0f, dot(_e372, sun)))));
            let _e381 = occ;
            eclipse = smoothstep(0.986f, 1.014f, _e381);
            let _e384 = r_10;
            let _e385 = w_7;
            let _e386 = ice(_e384, _e385);
            iceDepth = _e386;
            let _e391 = iceDepth;
            let _e394 = rd_2;
            alpha = (1f - exp(((-1.21f * _e391) / max(0.04f, -(_e394.y)))));
            let _e402 = x_3;
            let _e405 = field((_e402 * 457f));
            fleck = _e405;
            let _e416 = r_10;
            let _e418 = w_7;
            let _e419 = rib(_e416, 23f, _e418);
            let _e421 = r_10;
            let _e423 = w_7;
            let _e424 = rib(_e421, 99f, _e423);
            let _e428 = sat(((0.53f + _e419) + (_e424 * 0.4f)));
            material = mix(vec3<f32>(0.3f, 0.43f, 0.58f), vec3<f32>(0.91f, 0.95f, 1f), vec3(_e428));
            let _e432 = eclipse;
            let _e436 = iceDepth;
            direct_1 = ((sunlight * _e432) * (0.17f + (0.67f * sqrt(_e436))));
            let _e445 = r_10;
            dusk = (skyBlue * ((0.092f * exp((-2.1f * (_e445 - 1f)))) + 0.008f));
            let _e455 = c_3;
            let _e456 = material;
            let _e457 = direct_1;
            let _e458 = dusk;
            let _e462 = fleck;
            let _e467 = alpha;
            c_3 = mix(_e455, ((_e456 * (_e457 + _e458)) * (1f + (_e462 * 0.21f))), vec3(_e467));
        }
    }
    let _e470 = moonDist;
    let _e471 = along_1;
    if (_e470 < _e471) {
        let _e473 = c_3;
        let _e474 = moon;
        let _e476 = moon;
        c_3 = mix(_e473, _e474.xyz, vec3(_e476.w));
    }
    let _e480 = c_3;
    let _e484 = uv;
    let _e485 = uv;
    c_3 = (_e480 * max(0.45f, (1.06f - (0.33f * dot(_e484, _e485)))));
    let _e494 = c_3;
    let _e501 = pow((vec3(1f) - exp((-1.54f * _e494))), vec3(0.46f));
    (*fragColor) = vec4<f32>(_e501.x, _e501.y, _e501.z, 1f);
    return;
}

fn main_1() {
    var coord: vec2<f32>;
    var local_1: vec4<f32>;

    let _e10 = gl_FragCoord_1;
    let _e12 = frame;
    let _e15 = gl_FragCoord_1;
    let _e18 = frame;
    coord = vec2<f32>(_e10.x, ((_e12.screen.y - _e15.y) + _e18.screen.w));
    let _e25 = coord;
    mainImage((&local_1), _e25);
    let _e28 = local_1;
    finalColor = _e28;
    return;
}

@fragment 
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> FragmentOutput {
    gl_FragCoord_1 = gl_FragCoord;
    main_1();
    let _e16 = finalColor;
    return FragmentOutput(_e16);
}
