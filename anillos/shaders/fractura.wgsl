struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const keyLight: vec3<f32> = vec3<f32>(0.524f, 0.742f, -0.418f);
const glacier: vec3<f32> = vec3<f32>(0.126f, 0.534f, 1f);
const phosphor: vec3<f32> = vec3<f32>(0.008f, 0.903f, 1.22f);
const pearl: vec3<f32> = vec3<f32>(1f, 0.921f, 0.834f);

@group(0) @binding(0) 
var<uniform> frame: Frame;
var<private> finalColor: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn sat(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e12 = x_1;
    return clamp(_e12, 0f, 1f);
}

fn sq(x_2: f32) -> f32 {
    var x_3: f32;

    x_3 = x_2;
    let _e12 = x_3;
    let _e13 = x_3;
    return (_e12 * _e13);
}

fn turn(angle: f32) -> mat2x2<f32> {
    var angle_1: f32;

    angle_1 = angle;
    let _e12 = angle_1;
    let _e14 = angle_1;
    let _e16 = angle_1;
    let _e19 = angle_1;
    return mat2x2<f32>(vec2<f32>(cos(_e12), sin(_e14)), vec2<f32>(-(sin(_e16)), cos(_e19)));
}

fn spin(p: vec3<f32>, phase: f32) -> vec3<f32> {
    var p_1: vec3<f32>;
    var phase_1: f32;
    var q: vec2<f32>;

    p_1 = p;
    phase_1 = phase;
    let _e14 = phase_1;
    let _e15 = turn(_e14);
    let _e16 = p_1;
    q = (_e15 * _e16.xz);
    let _e20 = q;
    let _e22 = p_1;
    let _e24 = q;
    return vec3<f32>(_e20.x, _e22.y, _e24.y);
}

fn key3_(p_2: vec3<i32>) -> u32 {
    var p_3: vec3<i32>;

    p_3 = p_2;
    let _e12 = p_3;
    let _e17 = p_3;
    let _e23 = p_3;
    return (((u32(_e12.x) * 23579u) + (u32(_e17.y) * 125783u)) + (u32(_e23.z) * 2974589u));
}

fn jitter(n: u32) -> f32 {
    var n_1: u32;
    var k: u32;

    n_1 = n;
    let _e12 = n_1;
    let _e13 = n_1;
    k = ((_e12 ^ (_e13 >> 14u)) * 2654435769u);
    let _e20 = k;
    let _e21 = k;
    k = ((_e20 ^ (_e21 >> 13u)) * 2246822519u);
    let _e27 = k;
    let _e28 = k;
    return (f32((_e27 ^ (_e28 >> 15u))) * 0.00000000023283064f);
}

fn field(p_4: vec3<f32>) -> f32 {
    var p_5: vec3<f32>;
    var q_1: vec3<f32>;
    var u: vec3<f32>;
    var h: u32;
    var a: vec4<f32>;
    var b: vec4<f32>;
    var m: vec4<f32>;
    var v: vec2<f32>;

    p_5 = p_4;
    let _e12 = p_5;
    q_1 = fract(_e12);
    let _e15 = q_1;
    let _e16 = q_1;
    let _e20 = q_1;
    u = ((_e15 * _e16) * (vec3(3f) - (2f * _e20)));
    let _e26 = p_5;
    let _e29 = key3_(vec3<i32>(floor(_e26)));
    h = _e29;
    let _e31 = h;
    let _e32 = jitter(_e31);
    let _e33 = h;
    let _e36 = jitter((_e33 + 23579u));
    let _e37 = h;
    let _e40 = jitter((_e37 + 125783u));
    let _e41 = h;
    let _e44 = jitter((_e41 + 149362u));
    a = vec4<f32>(_e32, _e36, _e40, _e44);
    let _e47 = h;
    h = (_e47 + 2974589u);
    let _e50 = h;
    let _e51 = jitter(_e50);
    let _e52 = h;
    let _e55 = jitter((_e52 + 23579u));
    let _e56 = h;
    let _e59 = jitter((_e56 + 125783u));
    let _e60 = h;
    let _e63 = jitter((_e60 + 149362u));
    b = vec4<f32>(_e51, _e55, _e59, _e63);
    let _e66 = a;
    let _e67 = b;
    let _e68 = u;
    m = mix(_e66, _e67, vec4(_e68.z));
    let _e73 = m;
    let _e75 = m;
    let _e77 = u;
    v = mix(_e73.xz, _e75.yw, vec2(_e77.x));
    let _e82 = v;
    let _e84 = v;
    let _e86 = u;
    return (mix(_e82.x, _e84.y, _e86.y) - 0.5f);
}

fn frost(p_6: vec3<f32>) -> f32 {
    var p_7: vec3<f32>;
    var q_2: vec3<f32>;
    var amp: f32 = 1f;
    var total: f32 = 0f;
    var i: i32 = 0i;

    p_7 = p_6;
    let _e12 = p_7;
    q_2 = _e12;
    loop {
        let _e20 = i;
        if !((_e20 < 5i)) {
            break;
        }
        {
            let _e27 = total;
            let _e28 = amp;
            let _e29 = q_2;
            let _e30 = field(_e29);
            total = (_e27 + (_e28 * _e30));
            let _e33 = amp;
            amp = (_e33 * 0.537f);
            let _e36 = q_2;
            q_2 = ((_e36.yzx * 2.13f) + vec3<f32>(15.1f, 1.1f, -7.8f));
        }
        continuing {
            let _e24 = i;
            i = (_e24 + 1i);
        }
    }
    let _e46 = total;
    return _e46;
}

fn stars(p_8: vec2<f32>, threshold: f32, size: f32) -> vec3<f32> {
    var p_9: vec2<f32>;
    var threshold_1: f32;
    var size_1: f32;
    var h_1: u32;
    var lum: f32;
    var delta: vec2<f32>;
    var d: f32;
    var w: f32;

    p_9 = p_8;
    threshold_1 = threshold;
    size_1 = size;
    let _e16 = p_9;
    let _e18 = vec2<i32>(floor(_e16));
    let _e23 = key3_(vec3<i32>(_e18.x, _e18.y, 1i));
    h_1 = _e23;
    let _e25 = h_1;
    let _e26 = jitter(_e25);
    lum = _e26;
    let _e28 = lum;
    let _e29 = threshold_1;
    if (_e28 < _e29) {
        {
            return vec3(0f);
        }
    }
    let _e33 = p_9;
    let _e39 = h_1;
    let _e42 = jitter((_e39 + 2u));
    let _e43 = h_1;
    let _e46 = jitter((_e43 + 55u));
    delta = ((fract(_e33) - vec2(0.18f)) - (0.64f * vec2<f32>(_e42, _e46)));
    let _e51 = delta;
    let _e52 = delta;
    let _e54 = size_1;
    let _e55 = sq(_e54);
    d = (dot(_e51, _e52) / _e55);
    let _e58 = lum;
    let _e59 = threshold_1;
    let _e62 = threshold_1;
    let _e65 = sq(((_e58 - _e59) / (1f - _e62)));
    w = _e65;
    let _e75 = h_1;
    let _e78 = jitter((_e75 + 1u));
    let _e81 = w;
    let _e83 = d;
    let _e87 = d;
    return ((mix(vec3<f32>(0.43f, 0.58f, 1f), vec3<f32>(1f, 0.53f, 0.24f), vec3(_e78)) * _e81) * (exp(-(_e83)) + (0.053f * exp((-(_e87) * 0.111f)))));
}

fn night(ray: vec3<f32>) -> vec3<f32> {
    var ray_1: vec3<f32>;
    var p_10: vec2<f32>;
    var dust: f32;
    var glow: f32;
    var c: vec3<f32>;

    ray_1 = ray;
    let _e12 = ray_1;
    let _e16 = ray_1;
    p_10 = (_e12.xy / vec2(max(0.01f, (1f - _e16.z))));
    let _e23 = ray_1;
    let _e26 = frost((_e23 * 8.1f));
    dust = _e26;
    let _e29 = dust;
    let _e32 = ray_1;
    let _e36 = ray_1;
    let _e42 = dust;
    glow = exp(((3.1f * _e29) - (6.2f * abs(((((_e32.x * 0.46f) + _e36.y) + 0.38f) + (0.15f * _e42))))));
    let _e54 = glow;
    c = (vec3<f32>(0.00042f, 0.00079f, 0.00208f) + (_e54 * vec3<f32>(0.0082f, 0.0037f, 0.0099f)));
    let _e62 = c;
    let _e63 = p_10;
    let _e68 = stars((_e63 * 301f), 0.864f, 0.073f);
    c = (_e62 + (_e68 * 0.19f));
    let _e72 = c;
    let _e73 = p_10;
    let _e78 = stars((_e73 * 115f), 0.913f, 0.057f);
    c = (_e72 + (_e78 * 1.1f));
    let _e82 = c;
    let _e83 = p_10;
    let _e88 = stars((_e83 * 51f), 0.976f, 0.023f);
    c = (_e82 + (_e88 * 3.1f));
    let _e92 = c;
    return _e92;
}

fn strip(r: f32, center: f32, width: f32, px: f32) -> f32 {
    var r_1: f32;
    var center_1: f32;
    var width_1: f32;
    var px_1: f32;
    var edge: f32;

    r_1 = r;
    center_1 = center;
    width_1 = width;
    px_1 = px;
    let _e18 = width_1;
    let _e19 = px_1;
    let _e21 = width_1;
    let _e22 = px_1;
    let _e24 = r_1;
    let _e25 = center_1;
    edge = smoothstep((_e18 - _e19), (_e21 + _e22), abs((_e24 - _e25)));
    let _e31 = edge;
    let _e34 = width_1;
    let _e35 = px_1;
    return ((1f - _e31) * min(1f, (_e34 / _e35)));
}

fn radial(r_2: f32, frequency: f32, px_2: f32) -> f32 {
    var r_3: f32;
    var frequency_1: f32;
    var px_3: f32;
    var t: f32;
    var k_1: u32;
    var v_1: f32;

    r_3 = r_2;
    frequency_1 = frequency;
    px_3 = px_2;
    let _e16 = frequency_1;
    let _e17 = r_3;
    t = (_e16 * _e17);
    let _e20 = t;
    k_1 = u32(floor(_e20));
    let _e24 = k_1;
    let _e25 = jitter(_e24);
    let _e26 = k_1;
    let _e29 = jitter((_e26 + 1u));
    let _e32 = t;
    v_1 = mix(_e25, _e29, smoothstep(0f, 1f, fract(_e32)));
    let _e37 = v_1;
    let _e43 = px_3;
    let _e44 = frequency_1;
    return ((_e37 - 0.5f) * (1f - smoothstep(0.35f, 1.43f, (_e43 * _e44))));
}

fn lanes(r_4: f32, px_4: f32) -> f32 {
    var r_5: f32;
    var px_5: f32;
    var d_1: f32;

    r_5 = r_4;
    px_5 = px_4;
    let _e15 = r_5;
    let _e18 = px_5;
    let _e21 = strip(_e15, 1.41f, 0.198f, (_e18 + 0.095f));
    d_1 = (0.043f * _e21);
    let _e24 = d_1;
    let _e26 = r_5;
    let _e29 = px_5;
    let _e32 = strip(_e26, 1.43f, 0.025f, (_e29 + 0.008f));
    d_1 = (_e24 + (0.087f * _e32));
    let _e35 = d_1;
    let _e37 = r_5;
    let _e40 = px_5;
    let _e41 = strip(_e37, 1.524f, 0.013f, _e40);
    d_1 = (_e35 + (0.29f * _e41));
    let _e44 = d_1;
    let _e46 = r_5;
    let _e49 = px_5;
    let _e50 = strip(_e46, 1.64f, 0.045f, _e49);
    d_1 = (_e44 + (0.64f * _e50));
    let _e53 = d_1;
    let _e55 = r_5;
    let _e58 = px_5;
    let _e59 = strip(_e55, 1.702f, 0.011f, _e58);
    d_1 = (_e53 + (0.24f * _e59));
    let _e62 = d_1;
    let _e64 = r_5;
    let _e67 = px_5;
    let _e68 = strip(_e64, 1.76f, 0.007f, _e67);
    d_1 = (_e62 + (0.78f * _e68));
    let _e71 = d_1;
    let _e73 = r_5;
    let _e76 = px_5;
    let _e79 = strip(_e73, 1.852f, 0.066f, (_e76 + 0.018f));
    d_1 = (_e71 + (0.046f * _e79));
    let _e82 = d_1;
    let _e84 = r_5;
    let _e87 = px_5;
    let _e88 = strip(_e84, 1.964f, 0.016f, _e87);
    d_1 = (_e82 + (0.16f * _e88));
    let _e91 = d_1;
    let _e93 = r_5;
    let _e96 = px_5;
    let _e97 = strip(_e93, 2.023f, 0.006f, _e96);
    d_1 = (_e91 + (0.45f * _e97));
    let _e100 = d_1;
    let _e102 = r_5;
    let _e105 = px_5;
    let _e108 = strip(_e102, 2.182f, 0.096f, (_e105 + 0.06f));
    d_1 = (_e100 + (0.1f * _e108));
    let _e111 = d_1;
    let _e113 = r_5;
    let _e116 = px_5;
    let _e117 = strip(_e113, 2.145f, 0.029f, _e116);
    d_1 = (_e111 + (0.59f * _e117));
    let _e120 = d_1;
    let _e122 = r_5;
    let _e125 = px_5;
    let _e126 = strip(_e122, 2.244f, 0.007f, _e125);
    d_1 = (_e120 + (0.43f * _e126));
    let _e129 = d_1;
    let _e131 = r_5;
    let _e134 = px_5;
    let _e135 = strip(_e131, 2.424f, 0.008f, _e134);
    d_1 = (_e129 + (0.22f * _e135));
    let _e138 = d_1;
    let _e141 = r_5;
    let _e144 = px_5;
    let _e145 = strip(_e141, 1.661f, 0.006f, _e144);
    d_1 = (_e138 * (1f - (0.9f * _e145)));
    let _e149 = d_1;
    return _e149;
}

fn rings(behind: vec3<f32>, p_11: vec3<f32>, ray_2: vec3<f32>, r_6: f32, px_6: f32) -> vec3<f32> {
    var behind_1: vec3<f32>;
    var p_12: vec3<f32>;
    var ray_3: vec3<f32>;
    var r_7: f32;
    var px_7: f32;
    var x_4: f32;
    var d_2: f32;
    var illum: f32;
    var opacity: f32;
    var tint: vec3<f32>;
    var glint: vec3<f32>;
    var grains: vec3<f32>;
    var dust_1: f32;
    var c_1: vec3<f32>;

    behind_1 = behind;
    p_12 = p_11;
    ray_3 = ray_2;
    r_7 = r_6;
    px_7 = px_6;
    let _e20 = r_7;
    let _e22 = px_7;
    let _e23 = radial(_e20, 37f, _e22);
    let _e24 = r_7;
    let _e26 = px_7;
    let _e27 = radial(_e24, 102f, _e26);
    let _e30 = r_7;
    let _e32 = px_7;
    let _e33 = radial(_e30, 345f, _e32);
    x_4 = ((_e23 + _e27) + (0.8f * _e33));
    let _e37 = r_7;
    let _e38 = px_7;
    let _e39 = lanes(_e37, _e38);
    let _e41 = x_4;
    d_2 = (_e39 * exp2((2.05f * _e41)));
    let _e48 = p_12;
    let _e50 = p_12;
    illum = smoothstep(0.976f, 1.03f, length((_e48 - (keyLight * min(0f, dot(_e50, keyLight))))));
    let _e61 = d_2;
    let _e64 = ray_3;
    opacity = (1f - exp(((-2.3f * _e61) / max(0.011f, abs(_e64.y)))));
    let _e82 = x_4;
    let _e85 = r_7;
    let _e87 = px_7;
    let _e88 = radial(_e85, 11f, _e87);
    let _e90 = sat(((0.62f + (0.41f * _e82)) + _e88));
    tint = mix(vec3<f32>(0.19f, 0.41f, 0.72f), vec3<f32>(0.95f, 0.99f, 1f), vec3(_e90));
    let _e94 = illum;
    glint = ((pearl * _e94) + vec3<f32>(0.01512f, 0.06407999f, 0.12f));
    let _e107 = p_12;
    let _e108 = frame;
    let _e113 = spin(_e107, (_e108.screen.z * 0.057f));
    grains = _e113;
    let _e115 = grains;
    let _e118 = field((_e115 * 210f));
    let _e122 = px_7;
    dust_1 = (_e118 * (1f - smoothstep(0.002f, 0.013f, _e122)));
    let _e127 = tint;
    let _e128 = glint;
    let _e132 = d_2;
    let _e138 = dust_1;
    c_1 = (((_e127 * _e128) * (0.09f + (0.58f * sqrt(_e132)))) * exp2((0.64f * _e138)));
    let _e143 = behind_1;
    let _e144 = c_1;
    let _e145 = opacity;
    return mix(_e143, _e144, vec3(_e145));
}

fn seam(p_13: vec3<f32>) -> f32 {
    var p_14: vec3<f32>;
    var q_3: vec3<f32>;
    var a_1: vec3<f32>;
    var b_1: vec3<f32>;
    var high: f32;
    var mid: f32;
    var alt: f32;

    p_14 = p_13;
    let _e12 = p_14;
    q_3 = abs(_e12);
    let _e15 = q_3;
    let _e18 = q_3;
    a_1 = (_e15.xyz + (1.61803f * _e18.yzx));
    let _e23 = q_3;
    let _e26 = q_3;
    b_1 = abs((_e23.xyz - (1.61803f * _e26.yzx)));
    let _e32 = a_1;
    let _e34 = a_1;
    let _e37 = a_1;
    high = max(max(_e32.x, _e34.y), _e37.z);
    let _e41 = a_1;
    let _e43 = a_1;
    let _e46 = a_1;
    let _e48 = a_1;
    let _e50 = a_1;
    mid = max(min(_e41.x, _e43.y), min(_e46.z, max(_e48.x, _e50.y)));
    let _e56 = b_1;
    let _e58 = b_1;
    let _e61 = b_1;
    alt = max(max(_e56.x, _e58.y), _e61.z);
    let _e65 = high;
    let _e66 = mid;
    let _e67 = alt;
    return (_e65 - max(_e66, _e67));
}

fn shell(n_2: vec3<f32>, ray_4: vec3<f32>, px_8: f32) -> vec3<f32> {
    var n_3: vec3<f32>;
    var ray_5: vec3<f32>;
    var px_9: f32;
    var phase_2: f32;
    var p_15: vec3<f32>;
    var facing: f32;
    var mu: f32;
    var relief: vec3<f32>;
    var q_4: vec3<f32>;
    var rift: f32;
    var skew: vec3<f32>;
    var branch: f32;
    var tilt: f32;
    var ridge: f32;
    var shear: f32;
    var trace: f32;
    var layer: f32;
    var rough: f32;
    var value: f32;
    var width_2: f32;
    var d_3: f32;
    var cracks: f32;
    var gap: f32;
    var shoulder: f32;
    var strata: f32;
    var slopes: vec3<f32>;
    var grain: vec3<f32>;
    var normal: vec3<f32>;
    var direct: f32;
    var shade: f32 = 1f;
    var albedo: vec3<f32>;
    var spec: f32;
    var c_2: vec3<f32>;
    var pulse: f32;
    var strength: f32;
    var slit: f32;
    var line: f32;
    var lum_1: f32;

    n_3 = n_2;
    ray_5 = ray_4;
    px_9 = px_8;
    let _e17 = frame;
    phase_2 = (0.27f - (_e17.screen.z * 0.022f));
    let _e24 = n_3;
    let _e25 = phase_2;
    let _e26 = spin(_e24, _e25);
    p_15 = _e26;
    let _e28 = n_3;
    let _e29 = ray_5;
    let _e32 = sat(-(dot(_e28, _e29)));
    facing = _e32;
    let _e34 = n_3;
    mu = dot(_e34, keyLight);
    let _e38 = p_15;
    let _e40 = frost((4.1f * _e38));
    let _e42 = p_15;
    let _e47 = frost(((6.7f * _e42) + vec3(7f)));
    let _e49 = p_15;
    let _e54 = frost(((12.3f * _e49) + vec3(11f)));
    relief = vec3<f32>(_e40, _e47, _e54);
    let _e57 = p_15;
    let _e62 = relief;
    q_4 = (_e57 + (vec3<f32>(0.084f, 0.069f, 0.041f) * _e62));
    let _e66 = q_4;
    let _e67 = seam(_e66);
    rift = _e67;
    let _e69 = q_4;
    let _e72 = spin(_e69.zxy, 1.26f);
    skew = _e72;
    let _e74 = skew;
    let _e80 = relief;
    let _e83 = seam((_e74 + (vec3<f32>(0.025f, 0.019f, -0.042f) * _e80)));
    branch = _e83;
    let _e85 = skew;
    tilt = dot(_e85, vec3<f32>(0.19f, 0.75f, -0.63f));
    let _e93 = tilt;
    let _e95 = relief;
    ridge = abs(((_e93 + (0.011f * _e95.x)) + 0.291f));
    let _e103 = rift;
    let _e105 = branch;
    let _e108 = ridge;
    rift = min(_e103, min((1.49f * _e105), (2.81f * _e108)));
    let _e113 = q_4;
    let _e115 = field((5.2f * _e113));
    let _e118 = q_4;
    let _e120 = field((16.5f * _e118));
    let _e125 = q_4;
    let _e127 = field((39f * _e125));
    shear = ((_e115 + (0.28f * _e120)) + (0.13f * _e127));
    let _e131 = shear;
    trace = abs(_e131);
    let _e134 = p_15;
    let _e137 = frost((_e134 * 47f));
    layer = _e137;
    let _e139 = p_15;
    let _e145 = field(((_e139 * 151f) + vec3(17f)));
    rough = _e145;
    let _e147 = layer;
    let _e150 = rough;
    let _e154 = relief;
    value = (((_e147 * 0.72f) + (_e150 * 0.48f)) + _e154.y);
    let _e160 = px_9;
    let _e162 = facing;
    width_2 = min(0.042f, ((1.15f * _e160) / max(_e162, 0.18f)));
    let _e169 = rift;
    let _e171 = layer;
    let _e175 = rough;
    d_3 = max(0f, ((_e169 + (0.014f * _e171)) + (0.01f * _e175)));
    let _e181 = trace;
    let _e183 = layer;
    cracks = max(0f, (_e181 + (0.024f * _e183)));
    let _e188 = d_3;
    let _e189 = cracks;
    gap = min(_e188, (_e189 * 3.3f));
    let _e195 = gap;
    let _e199 = sq((25f * (_e195 - 0.048f)));
    shoulder = exp(-(_e199));
    let _e205 = gap;
    let _e209 = sq((70f * (_e205 - 0.056f)));
    let _e215 = gap;
    let _e219 = sq((65f * (_e215 - 0.086f)));
    strata = ((0.31f * exp(-(_e209))) + (0.14f * exp(-(_e219))));
    let _e226 = q_4;
    let _e228 = field((39f * _e226));
    let _e229 = layer;
    let _e231 = p_15;
    let _e233 = field((194f * _e231));
    slopes = vec3<f32>(_e228, _e229, _e233);
    let _e236 = relief;
    let _e239 = slopes;
    let _e241 = shoulder;
    let _e247 = phase_2;
    let _e249 = spin(((_e236 * 0.48f) + (_e239 * (0.22f + (_e241 * 0.85f)))), -(_e247));
    grain = _e249;
    let _e251 = n_3;
    let _e252 = grain;
    let _e254 = n_3;
    let _e255 = grain;
    let _e256 = n_3;
    normal = normalize(((_e251 + _e252) - (_e254 * dot(_e255, _e256))));
    let _e262 = normal;
    let _e264 = sat(dot(_e262, keyLight));
    direct = _e264;
    let _e268 = n_3;
    if (_e268.y < 0f) {
        {
            let _e274 = n_3;
            let _e275 = n_3;
            let _e287 = lanes(length((_e274 - ((keyLight * _e275.y) / vec3(0.742f)))), 0.009f);
            shade = exp((-3.4f * _e287));
        }
    }
    let _e301 = value;
    albedo = mix(vec3<f32>(0.093f, 0.3f, 0.5f), vec3<f32>(0.93f, 0.985f, 1f), vec3(smoothstep(-0.52f, 0.48f, (_e301 + 0.09f))));
    let _e308 = albedo;
    let _e313 = gap;
    let _e318 = shoulder;
    let _e321 = strata;
    albedo = (_e308 * (((0.081f + (0.85f * smoothstep(0.01f, 0.066f, _e313))) + (0.148f * _e318)) + _e321));
    let _e324 = normal;
    let _e325 = ray_5;
    let _e329 = sat(dot(_e324, normalize((keyLight - _e325))));
    spec = pow(_e329, 48f);
    let _e333 = albedo;
    let _e337 = n_3;
    let _e343 = sat(((_e337.y * 0.7f) + 0.5f));
    c_2 = ((_e333 * glacier) * (0.021f + (0.046f * _e343)));
    let _e348 = c_2;
    let _e349 = albedo;
    let _e350 = direct;
    let _e354 = spec;
    let _e360 = shade;
    let _e365 = mu;
    c_2 = (_e348 + ((((((_e349 * _e350) * 1.19f) + vec3((_e354 * 0.61f))) * pearl) * _e360) * smoothstep(-0.095f, 0.23f, _e365)));
    let _e371 = frame;
    let _e377 = p_15;
    let _e382 = p_15;
    pulse = (0.88f + (0.16f * sin((((_e371.screen.z * 0.77f) + (3.1f * _e377.x)) + (2.6f * _e382.z)))));
    let _e391 = relief;
    let _e397 = layer;
    let _e401 = p_15;
    let _e408 = sat((((0.43f + (_e391.x * 1.5f)) + (0.19f * _e397)) + (0.12f * sin((_e401.z * 8.3f)))));
    strength = _e408;
    let _e412 = width_2;
    let _e415 = width_2;
    let _e417 = d_3;
    let _e422 = width_2;
    slit = ((1f - smoothstep((0.003f - _e412), (0.012f + _e415), _e417)) * min(1f, (0.019f / _e422)));
    let _e427 = d_3;
    let _e433 = cracks;
    line = (exp((-(_e427) * 18f)) + (0.43f * exp((-(_e433) * 35f))));
    let _e442 = slit;
    let _e445 = line;
    let _e449 = d_3;
    let _e456 = strength;
    lum_1 = ((((1.91f * _e442) + (0.36f * _e445)) + (0.032f * exp((-(_e449) * 3.5f)))) * _e456);
    let _e459 = c_2;
    let _e460 = lum_1;
    let _e462 = pulse;
    let _e466 = facing;
    c_2 = (_e459 + (((phosphor * _e460) * _e462) * smoothstep(0.01f, 0.4f, _e466)));
    let _e470 = c_2;
    let _e473 = mu;
    let _e474 = sat(_e473);
    let _e479 = facing;
    c_2 = (_e470 + ((glacier * (0.08f + (0.38f * _e474))) * pow((1f - _e479), 4f)));
    let _e485 = c_2;
    return _e485;
}

fn plume(ro: vec3<f32>, rd: vec3<f32>, vent: vec3<f32>, nearest: f32, size_2: f32) -> vec3<f32> {
    var ro_1: vec3<f32>;
    var rd_1: vec3<f32>;
    var vent_1: vec3<f32>;
    var nearest_1: f32;
    var size_3: f32;
    var x_5: f32;
    var m_1: f32;
    var y: f32;
    var along: f32;
    var t_1: f32;
    var h_2: f32;
    var lateral: f32;
    var width_3: f32;
    var u_1: f32;
    var shear_1: f32;
    var mist: f32;
    var core: f32;
    var rays: f32;
    var amount: f32;
    var fade: f32;

    ro_1 = ro;
    rd_1 = rd;
    vent_1 = vent;
    nearest_1 = nearest;
    size_3 = size_2;
    let _e20 = rd_1;
    let _e21 = vent_1;
    x_5 = dot(_e20, _e21);
    let _e26 = x_5;
    let _e27 = x_5;
    m_1 = max(0.001f, (1f - (_e26 * _e27)));
    let _e32 = ro_1;
    let _e33 = vent_1;
    y = dot(_e32, _e33);
    let _e36 = y;
    let _e37 = x_5;
    let _e38 = ro_1;
    let _e39 = rd_1;
    let _e43 = m_1;
    along = ((_e36 - (_e37 * dot(_e38, _e39))) / _e43);
    let _e46 = x_5;
    let _e47 = along;
    let _e49 = ro_1;
    let _e50 = rd_1;
    t_1 = ((_e46 * _e47) - dot(_e49, _e50));
    let _e54 = along;
    let _e57 = size_3;
    h_2 = ((_e54 - 1f) / _e57);
    let _e60 = ro_1;
    let _e61 = rd_1;
    let _e62 = vent_1;
    let _e65 = m_1;
    lateral = (dot(_e60, cross(_e61, _e62)) / sqrt(_e65));
    let _e69 = size_3;
    let _e73 = h_2;
    width_3 = (_e69 * (0.049f + (0.29f * max(0f, _e73))));
    let _e79 = h_2;
    let _e83 = h_2;
    let _e87 = lateral;
    let _e89 = width_3;
    let _e94 = t_1;
    let _e95 = nearest_1;
    if ((((_e79 < -0.08f) || (_e83 > 1.44f)) || (abs(_e87) > (_e89 * 2.2f))) || (_e94 > _e95)) {
        {
            return vec3(0f);
        }
    }
    let _e100 = lateral;
    let _e101 = width_3;
    u_1 = (_e100 / _e101);
    let _e104 = h_2;
    let _e106 = frame;
    shear_1 = (_e104 - (0.41f * _e106.screen.z));
    let _e112 = u_1;
    let _e115 = shear_1;
    let _e118 = frame;
    let _e124 = frost(vec3<f32>((_e112 * 0.98f), (_e115 * 3.12f), (_e118.screen.z * 0.109f)));
    mist = _e124;
    let _e126 = u_1;
    let _e129 = mist;
    let _e133 = sq(((_e126 * 1.6f) + (_e129 * 0.89f)));
    core = exp(-(_e133));
    let _e137 = u_1;
    let _e140 = shear_1;
    let _e141 = frame;
    let _e147 = field(vec3<f32>((_e137 * 9.1f), _e140, (_e141.screen.z * 0.17f)));
    rays = _e147;
    let _e150 = mist;
    let _e153 = rays;
    let _e158 = h_2;
    amount = exp2((((2.1f * _e150) + (1.17f * _e153)) - (4.32f * max(0f, _e158))));
    let _e167 = h_2;
    let _e172 = h_2;
    fade = (smoothstep(-0.08f, 0f, _e167) * (1f - smoothstep(1.15f, 1.44f, _e172)));
    let _e181 = core;
    let _e184 = amount;
    let _e186 = fade;
    let _e189 = core;
    let _e192 = u_1;
    let _e195 = sq((_e192 * 1.03f));
    return (((mix(glacier, vec3<f32>(0.48f, 0.953f, 1f), vec3(_e181)) * _e184) * _e186) * ((1.08f * _e189) + (0.15f * exp(-(_e195)))));
}

fn moon(behind_2: vec3<f32>, ro_2: vec3<f32>, rd_2: vec3<f32>, nearest_2: f32, px_10: f32) -> vec3<f32> {
    var behind_3: vec3<f32>;
    var ro_3: vec3<f32>;
    var rd_3: vec3<f32>;
    var nearest_3: f32;
    var px_11: f32;
    var aspectMix: f32;
    var initial: vec3<f32>;
    var pos: vec3<f32>;
    var v_2: vec3<f32>;
    var t_2: f32;
    var foot: vec3<f32>;
    var d_4: f32;
    var r_8: f32 = 0.161f;
    var n_4: vec3<f32>;
    var rock: f32;
    var normal_1: vec3<f32>;
    var diffuse: f32;
    var bounce: f32;
    var c_3: vec3<f32>;

    behind_3 = behind_2;
    ro_3 = ro_2;
    rd_3 = rd_2;
    nearest_3 = nearest_2;
    px_11 = px_10;
    let _e22 = frame;
    let _e24 = _e22.screen.xy;
    let _e30 = frame;
    let _e32 = _e30.screen.xy;
    aspectMix = smoothstep(0.72f, 1.64f, (vec3<f32>(_e24.x, _e24.y, 1f).x / vec3<f32>(_e32.x, _e32.y, 1f).y));
    let _e53 = aspectMix;
    initial = mix(vec3<f32>(-1.557f, 0.733f, -0.199f), vec3<f32>(-0.91f, 1.46f, -0.48f), vec3(_e53));
    let _e57 = initial;
    let _e58 = frame;
    let _e64 = spin(_e57, (-(_e58.screen.z) * 0.06f));
    pos = _e64;
    let _e66 = ro_3;
    let _e67 = pos;
    v_2 = (_e66 - _e67);
    let _e70 = v_2;
    let _e71 = rd_3;
    t_2 = -(dot(_e70, _e71));
    let _e75 = v_2;
    let _e76 = t_2;
    let _e77 = rd_3;
    foot = (_e75 + (_e76 * _e77));
    let _e81 = foot;
    d_4 = length(_e81);
    let _e86 = d_4;
    let _e87 = r_8;
    let _e88 = px_11;
    let _e91 = t_2;
    let _e92 = nearest_3;
    if ((_e86 > (_e87 + _e88)) || (_e91 > _e92)) {
        {
            let _e95 = behind_3;
            return _e95;
        }
    }
    let _e96 = foot;
    let _e97 = rd_3;
    let _e99 = r_8;
    let _e100 = r_8;
    let _e102 = d_4;
    let _e103 = d_4;
    n_4 = normalize((_e96 - (_e97 * sqrt(max(0f, ((_e99 * _e100) - (_e102 * _e103)))))));
    let _e112 = n_4;
    let _e115 = frost((_e112 * 5.6f));
    let _e117 = n_4;
    let _e120 = frost((_e117 * 17.3f));
    rock = (_e115 + (0.54f * _e120));
    let _e124 = n_4;
    let _e126 = n_4;
    let _e129 = field((_e126 * 53f));
    let _e130 = rock;
    let _e131 = n_4;
    let _e134 = field((_e131 * 19.3f));
    normal_1 = normalize((_e124 + (0.16f * vec3<f32>(_e129, _e130, _e134))));
    let _e140 = normal_1;
    let _e142 = sat(dot(_e140, keyLight));
    let _e146 = n_4;
    diffuse = (_e142 * smoothstep(-0.06f, 0.18f, dot(_e146, keyLight)));
    let _e151 = n_4;
    let _e152 = pos;
    let _e156 = sat(dot(_e151, -(normalize(_e152))));
    bounce = _e156;
    let _e162 = diffuse;
    let _e173 = bounce;
    let _e180 = rock;
    c_3 = ((((vec3<f32>(0.79f, 0.66f, 0.53f) * _e162) + (vec3<f32>(0.009954001f, 0.042186f, 0.079f) * _e173)) + vec3(0.004f)) * exp2((1.51f * _e180)));
    let _e185 = c_3;
    let _e186 = behind_3;
    let _e187 = r_8;
    let _e188 = px_11;
    let _e190 = r_8;
    let _e191 = px_11;
    let _e193 = d_4;
    return mix(_e185, _e186, vec3(smoothstep((_e187 - _e188), (_e190 + _e191), _e193)));
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var uv: vec2<f32>;
    var u_2: f32;
    var yaw: f32;
    var pitch: f32;
    var back: vec3<f32>;
    var right: vec3<f32>;
    var up: vec3<f32>;
    var distanceToIce: f32;
    var focal: f32;
    var ro_4: vec3<f32>;
    var wide: f32;
    var offset: vec2<f32>;
    var p_16: vec2<f32>;
    var rd_4: vec3<f32>;
    var t_3: f32;
    var foot_1: vec3<f32>;
    var b_2: f32;
    var px_12: f32;
    var hit: f32;
    var nearest_4: f32 = 100f;
    var plane: f32;
    var x_6: vec3<f32>;
    var r_9: f32;
    var ringPixel: f32;
    var c_4: vec3<f32> = vec3(0f);
    var n_5: vec3<f32>;
    var rim: f32;
    var h_3: f32;

    fragCoord_1 = fragCoord;
    let _e13 = fragCoord_1;
    let _e15 = frame;
    let _e17 = _e15.screen.xy;
    let _e25 = frame;
    let _e27 = _e25.screen.xy;
    let _e33 = frame;
    let _e35 = _e33.screen.xy;
    uv = ((_e13 - (0.5f * vec3<f32>(_e17.x, _e17.y, 1f).xy)) / vec2(min(vec3<f32>(_e27.x, _e27.y, 1f).x, vec3<f32>(_e35.x, _e35.y, 1f).y)));
    let _e46 = frame;
    u_2 = sin((0.277f * (_e46.pointer.w - 3.5f)));
    let _e57 = u_2;
    let _e60 = frame;
    yaw = ((-0.13f + (0.35f * _e57)) + _e60.pointer.x);
    let _e68 = u_2;
    let _e71 = frame;
    pitch = max(0.065f, ((0.344f - (0.119f * _e68)) + _e71.pointer.y));
    let _e77 = yaw;
    let _e79 = pitch;
    let _e82 = pitch;
    let _e84 = yaw;
    let _e86 = pitch;
    back = vec3<f32>((sin(_e77) * cos(_e79)), sin(_e82), (cos(_e84) * cos(_e86)));
    let _e91 = yaw;
    let _e94 = yaw;
    right = vec3<f32>(cos(_e91), 0f, -(sin(_e94)));
    let _e99 = back;
    let _e100 = right;
    up = cross(_e99, _e100);
    let _e105 = u_2;
    distanceToIce = (4.25f - (0.674f * _e105));
    let _e110 = frame;
    focal = (1.408f * exp(_e110.pointer.z));
    let _e116 = back;
    let _e117 = distanceToIce;
    ro_4 = (_e116 * _e117);
    let _e122 = frame;
    let _e124 = _e122.screen.xy;
    let _e130 = frame;
    let _e132 = _e130.screen.xy;
    wide = smoothstep(0.82f, 1.7f, (vec3<f32>(_e124.x, _e124.y, 1f).x / vec3<f32>(_e132.x, _e132.y, 1f).y));
    let _e144 = u_2;
    let _e147 = wide;
    let _e152 = u_2;
    offset = vec2<f32>(((-0.052f + (0.096f * _e144)) * _e147), (-0.026f - (0.029f * _e152)));
    let _e160 = u_2;
    let _e163 = turn((-1.325f - (0.114f * _e160)));
    let _e164 = uv;
    let _e165 = offset;
    p_16 = (_e163 * (_e164 - _e165));
    let _e169 = p_16;
    let _e171 = right;
    let _e173 = p_16;
    let _e175 = up;
    let _e178 = focal;
    let _e179 = back;
    rd_4 = normalize((((_e169.x * _e171) + (_e173.y * _e175)) - (_e178 * _e179)));
    let _e184 = ro_4;
    let _e185 = rd_4;
    t_3 = -(dot(_e184, _e185));
    let _e189 = ro_4;
    let _e190 = t_3;
    let _e191 = rd_4;
    foot_1 = (_e189 + (_e190 * _e191));
    let _e195 = foot_1;
    b_2 = length(_e195);
    let _e199 = t_3;
    let _e201 = focal;
    let _e202 = frame;
    let _e204 = _e202.screen.xy;
    let _e210 = frame;
    let _e212 = _e210.screen.xy;
    px_12 = ((0.74f * _e199) / (_e201 * min(vec3<f32>(_e204.x, _e204.y, 1f).x, vec3<f32>(_e212.x, _e212.y, 1f).y)));
    let _e222 = t_3;
    let _e225 = b_2;
    let _e226 = b_2;
    hit = (_e222 - sqrt(max(0f, (1f - (_e225 * _e226)))));
    let _e235 = b_2;
    if (_e235 < 1f) {
        {
            let _e238 = hit;
            nearest_4 = _e238;
        }
    }
    let _e239 = ro_4;
    let _e244 = rd_4;
    plane = (-(_e239.y) / min(-0.00001f, _e244.y));
    let _e249 = ro_4;
    let _e250 = rd_4;
    let _e251 = plane;
    x_6 = (_e249 + (_e250 * _e251));
    let _e255 = x_6;
    r_9 = length(_e255);
    let _e260 = r_9;
    let _e261 = fwidth(_e260);
    ringPixel = max(0.0002f, (0.57f * _e261));
    let _e268 = b_2;
    let _e270 = px_12;
    if (_e268 > (1f - _e270)) {
        {
            let _e273 = rd_4;
            let _e274 = night(_e273);
            c_4 = _e274;
        }
    }
    let _e275 = b_2;
    let _e277 = px_12;
    if (_e275 < (1f + _e277)) {
        {
            let _e280 = ro_4;
            let _e281 = rd_4;
            let _e282 = hit;
            n_5 = normalize((_e280 + (_e281 * _e282)));
            let _e287 = n_5;
            let _e288 = rd_4;
            let _e289 = px_12;
            let _e290 = shell(_e287, _e288, _e289);
            let _e291 = c_4;
            let _e293 = px_12;
            let _e296 = px_12;
            let _e298 = b_2;
            c_4 = mix(_e290, _e291, vec3(smoothstep((1f - _e293), (1f + _e296), _e298)));
        }
    }
    let _e302 = foot_1;
    let _e303 = b_2;
    let _e311 = sat((dot((_e302 / vec3(max(_e303, 0.00001f))), keyLight) + 0.17f));
    rim = _e311;
    let _e313 = b_2;
    h_3 = abs((_e313 - 1f));
    let _e318 = c_4;
    let _e330 = rim;
    let _e338 = h_3;
    c_4 = (_e318 + ((mix(glacier, pearl, vec3(0.41f)) * ((_e330 * 1.26f) + 0.028f)) * exp((-169f * _e338))));
    let _e343 = c_4;
    let _e345 = rim;
    let _e352 = h_3;
    c_4 = (_e343 + ((glacier * ((0.129f * _e345) + 0.023f)) * exp((-23f * _e352))));
    let _e357 = c_4;
    let _e358 = ro_4;
    let _e359 = rd_4;
    let _e364 = nearest_4;
    let _e366 = plume(_e358, _e359, vec3<f32>(0f, 1f, 0f), _e364, 0.483f);
    c_4 = (_e357 + _e366);
    let _e368 = c_4;
    let _e369 = ro_4;
    let _e370 = rd_4;
    let _e376 = nearest_4;
    let _e378 = plume(_e369, _e370, normalize(vec3<f32>(0.149f, 1f, 0.079f)), _e376, 0.237f);
    c_4 = (_e368 + _e378);
    let _e380 = c_4;
    let _e381 = ro_4;
    let _e382 = rd_4;
    let _e390 = nearest_4;
    let _e392 = plume(_e381, _e382, normalize(vec3<f32>(-0.199f, 1f, -0.008f)), _e390, 0.296f);
    c_4 = (_e380 + _e392);
    let _e394 = c_4;
    let _e395 = ro_4;
    let _e396 = rd_4;
    let _e404 = nearest_4;
    let _e406 = plume(_e395, _e396, normalize(vec3<f32>(-0.43f, -1f, 0.31f)), _e404, 0.235f);
    c_4 = (_e394 + _e406);
    let _e408 = plane;
    let _e409 = nearest_4;
    let _e411 = r_9;
    let _e415 = r_9;
    if (((_e408 < _e409) && (_e411 > 1.07f)) && (_e415 < 2.54f)) {
        {
            let _e419 = c_4;
            let _e420 = x_6;
            let _e421 = rd_4;
            let _e422 = r_9;
            let _e423 = ringPixel;
            let _e424 = rings(_e419, _e420, _e421, _e422, _e423);
            c_4 = _e424;
        }
    }
    let _e425 = c_4;
    let _e426 = ro_4;
    let _e427 = rd_4;
    let _e428 = nearest_4;
    let _e429 = px_12;
    let _e430 = moon(_e425, _e426, _e427, _e428, _e429);
    c_4 = _e430;
    let _e431 = c_4;
    let _e435 = uv;
    let _e436 = uv;
    c_4 = (_e431 * max(0.27f, (1.13f - (0.52f * dot(_e435, _e436)))));
    let _e445 = c_4;
    let _e455 = pow((vec3(1f) - exp((-1.58f * max(_e445, vec3(0f))))), vec3(0.464f));
    (*fragColor) = vec4<f32>(_e455.x, _e455.y, _e455.z, 1f);
    return;
}

fn main_1() {
    var coord: vec2<f32>;
    var local: vec4<f32>;

    let _e11 = gl_FragCoord_1;
    let _e13 = frame;
    let _e16 = gl_FragCoord_1;
    let _e19 = frame;
    coord = vec2<f32>(_e11.x, ((_e13.screen.y - _e16.y) + _e19.screen.w));
    let _e26 = coord;
    mainImage((&local), _e26);
    let _e29 = local;
    finalColor = _e29;
    return;
}

@fragment 
fn main(@builtin(position) gl_FragCoord: vec4<f32>) -> FragmentOutput {
    gl_FragCoord_1 = gl_FragCoord;
    main_1();
    let _e18 = finalColor;
    return FragmentOutput(_e18);
}
