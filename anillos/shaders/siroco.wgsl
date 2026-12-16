struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const ember: vec3<f32> = vec3<f32>(1f, 0.35f, 0.095f);
const sunlight: vec3<f32> = vec3<f32>(1f, 0.83f, 0.64f);

@group(0) @binding(0) 
var<uniform> frame: Frame;
var<private> finalColor: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn saturateSand(x: f32) -> f32 {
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

fn rotate2_(a: f32) -> mat2x2<f32> {
    var a_1: f32;

    a_1 = a;
    let _e10 = a_1;
    let _e12 = a_1;
    let _e14 = a_1;
    let _e17 = a_1;
    return mat2x2<f32>(vec2<f32>(cos(_e10), sin(_e12)), vec2<f32>(-(sin(_e14)), cos(_e17)));
}

fn grain(v: u32) -> f32 {
    var v_1: u32;
    var n: u32;
    var m: u32;

    v_1 = v;
    let _e10 = v_1;
    let _e11 = v_1;
    n = ((_e10 ^ (_e11 >> 16u)) * 2146121005u);
    let _e18 = n;
    let _e19 = n;
    m = ((_e18 ^ (_e19 >> 15u)) * 2221713035u);
    let _e26 = m;
    let _e27 = m;
    return (f32((_e26 ^ (_e27 >> 16u))) * 0.00000000023283064f);
}

fn cellSeed(v_2: vec2<f32>) -> u32 {
    var v_3: vec2<f32>;
    var g: vec2<i32>;

    v_3 = v_2;
    let _e10 = v_3;
    g = vec2<i32>(floor(_e10));
    let _e14 = g;
    let _e18 = g;
    return (u32(_e14.x) + (11971u * u32(_e18.y)));
}

fn sandNoise(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var k: u32;
    var x_4: vec2<f32>;
    var y: vec2<f32>;
    var h0_: f32;
    var h1_: f32;

    p_1 = p;
    let _e10 = p_1;
    let _e11 = cellSeed(_e10);
    k = _e11;
    let _e13 = p_1;
    x_4 = fract(_e13);
    let _e16 = x_4;
    let _e17 = x_4;
    let _e21 = x_4;
    y = ((_e16 * _e17) * (vec2(3f) - (2f * _e21)));
    let _e27 = k;
    let _e28 = grain(_e27);
    let _e29 = k;
    let _e32 = grain((_e29 + 1u));
    let _e33 = y;
    h0_ = mix(_e28, _e32, _e33.x);
    let _e37 = k;
    let _e40 = grain((_e37 + 11971u));
    let _e41 = k;
    let _e44 = grain((_e41 + 11972u));
    let _e45 = y;
    h1_ = mix(_e40, _e44, _e45.x);
    let _e49 = h0_;
    let _e50 = h1_;
    let _e51 = y;
    return (mix(_e49, _e50, _e51.y) - 0.5f);
}

fn rough(uv: vec2<f32>, count: i32, gain: f32) -> f32 {
    var uv_1: vec2<f32>;
    var count_1: i32;
    var gain_1: f32;
    var amp: f32 = 1f;
    var sum: f32 = 0f;
    var p_2: vec2<f32>;
    var i: i32 = 0i;

    uv_1 = uv;
    count_1 = count;
    gain_1 = gain;
    let _e18 = uv_1;
    p_2 = _e18;
    loop {
        let _e22 = i;
        let _e23 = count_1;
        if !((_e22 < _e23)) {
            break;
        }
        {
            let _e29 = sum;
            let _e30 = amp;
            let _e31 = p_2;
            let _e32 = sandNoise(_e31);
            sum = (_e29 + (_e30 * _e32));
            let _e43 = p_2;
            p_2 = ((mat2x2<f32>(vec2<f32>(1.694f, 1.17f), vec2<f32>(-1.17f, 1.694f)) * _e43) + vec2(13.361f));
            let _e48 = amp;
            let _e49 = gain_1;
            amp = (_e48 * _e49);
        }
        continuing {
            let _e26 = i;
            i = (_e26 + 1i);
        }
    }
    let _e51 = sum;
    return _e51;
}

fn stars(p_3: vec2<f32>, width: f32, k_1: f32) -> vec3<f32> {
    var p_4: vec2<f32>;
    var width_1: f32;
    var k_2: f32;
    var id: u32;
    var lum: f32;
    var d: vec2<f32>;
    var r: f32;
    var color: vec3<f32>;

    p_4 = p_3;
    width_1 = width;
    k_2 = k_1;
    let _e14 = p_4;
    let _e15 = cellSeed(_e14);
    id = _e15;
    let _e17 = id;
    let _e20 = grain((_e17 + 49u));
    lum = _e20;
    let _e22 = lum;
    let _e23 = k_2;
    if (_e22 > _e23) {
        {
            return vec3(0f);
        }
    }
    let _e27 = p_4;
    let _e33 = id;
    let _e36 = grain((_e33 + 77u));
    let _e37 = id;
    let _e40 = grain((_e37 + 44u));
    let _e44 = width_1;
    d = (((fract(_e27) - vec2(0.08f)) - (0.84f * vec2<f32>(_e36, _e40))) / vec2(_e44));
    let _e48 = d;
    let _e49 = d;
    r = dot(_e48, _e49);
    let _e60 = id;
    let _e61 = grain(_e60);
    color = mix(vec3<f32>(0.5f, 0.71f, 1f), vec3<f32>(1f, 0.78f, 0.58f), vec3(_e61));
    let _e65 = color;
    let _e67 = lum;
    let _e68 = k_2;
    let _e74 = r;
    let _e80 = r;
    return ((_e65 * pow((1f - (_e67 / _e68)), 3f)) * (exp(-(_e74)) + (0.05f * exp((-0.069f * _e80)))));
}

fn band(r_1: f32, a_2: f32, b: f32, w: f32) -> f32 {
    var r_2: f32;
    var a_3: f32;
    var b_1: f32;
    var w_1: f32;

    r_2 = r_1;
    a_3 = a_2;
    b_1 = b;
    w_1 = w;
    let _e16 = a_3;
    let _e17 = w_1;
    let _e19 = a_3;
    let _e20 = w_1;
    let _e22 = r_2;
    let _e24 = b_1;
    let _e25 = w_1;
    let _e27 = b_1;
    let _e28 = w_1;
    let _e30 = r_2;
    return (smoothstep((_e16 - _e17), (_e19 + _e20), _e22) - smoothstep((_e24 - _e25), (_e27 + _e28), _e30));
}

fn radial(r_3: f32, scale: f32, w_2: f32) -> f32 {
    var r_4: f32;
    var scale_1: f32;
    var w_3: f32;
    var x_5: f32;
    var k_3: u32;
    var n_1: f32;

    r_4 = r_3;
    scale_1 = scale;
    w_3 = w_2;
    let _e14 = scale_1;
    let _e15 = r_4;
    x_5 = (_e14 * _e15);
    let _e18 = x_5;
    k_3 = u32(floor(_e18));
    let _e22 = k_3;
    let _e23 = grain(_e22);
    let _e24 = k_3;
    let _e27 = grain((_e24 + 1u));
    let _e30 = x_5;
    n_1 = mix(_e23, _e27, smoothstep(0f, 1f, fract(_e30)));
    let _e35 = n_1;
    let _e41 = scale_1;
    let _e42 = w_3;
    return ((_e35 - 0.5f) * (1f - smoothstep(0.34f, 1.2f, (_e41 * _e42))));
}

fn belts(r_5: f32, w_4: f32) -> f32 {
    var r_6: f32;
    var w_5: f32;
    var a_4: f32;
    var waves: f32;

    r_6 = r_5;
    w_5 = w_4;
    let _e13 = r_6;
    let _e16 = w_5;
    let _e19 = band(_e13, 1.29f, 2.26f, (_e16 + 0.23f));
    a_4 = (0.035f * _e19);
    let _e22 = a_4;
    let _e24 = r_6;
    let _e27 = w_5;
    let _e30 = band(_e24, 1.49f, 1.61f, (_e27 + 0.018f));
    a_4 = (_e22 + (0.12f * _e30));
    let _e33 = a_4;
    let _e35 = r_6;
    let _e38 = w_5;
    let _e39 = band(_e35, 1.65f, 1.735f, _e38);
    a_4 = (_e33 + (0.58f * _e39));
    let _e42 = a_4;
    let _e44 = r_6;
    let _e47 = w_5;
    let _e48 = band(_e44, 1.758f, 1.798f, _e47);
    a_4 = (_e42 + (0.084f * _e48));
    let _e51 = a_4;
    let _e53 = r_6;
    let _e56 = w_5;
    let _e57 = band(_e53, 1.938f, 2.07f, _e56);
    a_4 = (_e51 + (0.61f * _e57));
    let _e60 = a_4;
    let _e62 = r_6;
    let _e65 = w_5;
    let _e66 = band(_e62, 2.11f, 2.141f, _e65);
    a_4 = (_e60 + (0.79f * _e66));
    let _e69 = a_4;
    let _e71 = r_6;
    let _e74 = w_5;
    let _e77 = band(_e71, 2.29f, 2.4f, (_e74 + 0.01f));
    a_4 = (_e69 + (0.13f * _e77));
    let _e80 = a_4;
    let _e82 = r_6;
    let _e85 = w_5;
    let _e86 = band(_e82, 2.64f, 2.655f, _e85);
    a_4 = (_e80 + (0.18f * _e86));
    let _e89 = a_4;
    let _e92 = r_6;
    let _e95 = w_5;
    let _e96 = band(_e92, 1.986f, 2.011f, _e95);
    a_4 = (_e89 * (1f - (0.84f * _e96)));
    let _e100 = r_6;
    let _e102 = w_5;
    let _e103 = radial(_e100, 42f, _e102);
    let _e104 = r_6;
    let _e106 = w_5;
    let _e107 = radial(_e104, 95f, _e106);
    let _e109 = r_6;
    let _e111 = w_5;
    let _e112 = radial(_e109, 355f, _e111);
    waves = ((_e103 + _e107) + _e112);
    let _e115 = a_4;
    let _e117 = waves;
    return (_e115 * exp2((1.92f * _e117)));
}

fn sky(d_1: vec3<f32>, starPos: vec3<f32>) -> vec3<f32> {
    var d_2: vec3<f32>;
    var starPos_1: vec3<f32>;
    var p_5: vec2<f32>;
    var dust: f32;
    var s: f32;
    var lane: f32;
    var c: vec3<f32>;
    var dSun: f32;

    d_2 = d_1;
    starPos_1 = starPos;
    let _e12 = d_2;
    let _e14 = d_2;
    let _e17 = d_2;
    p_5 = vec2<f32>(atan2(_e12.y, _e14.x), asin(clamp(_e17.z, -1f, 1f)));
    let _e26 = p_5;
    let _e31 = rough((_e26 * 7f), 5i, 0.57f);
    dust = _e31;
    let _e33 = p_5;
    let _e36 = p_5;
    let _e43 = dust;
    s = abs((((_e33.y - (0.5f * _e36.x)) - 0.09f) + (0.13f * _e43)));
    let _e49 = dust;
    let _e52 = s;
    lane = exp(((3.2f * _e49) - (7.2f * _e52)));
    let _e61 = lane;
    c = (vec3<f32>(0.00045f, 0.00116f, 0.0033f) + (_e61 * vec3<f32>(0.0031f, 0.0041f, 0.0064f)));
    let _e69 = c;
    let _e70 = p_5;
    let _e75 = stars((_e70 * 82f), 0.084f, 0.17f);
    c = (_e69 + (_e75 * 0.32f));
    let _e79 = c;
    let _e80 = p_5;
    let _e85 = stars((_e80 * 27f), 0.039f, 0.059f);
    c = (_e79 + (_e85 * 0.96f));
    let _e89 = d_2;
    let _e90 = starPos_1;
    dSun = length((_e89 - _e90));
    let _e94 = c;
    let _e107 = dSun;
    c = (_e94 + (vec3<f32>(4f, 3.32f, 2.56f) * (1f - smoothstep(0.018f, 0.02f, _e107))));
    let _e112 = c;
    let _e122 = dSun;
    let _e123 = dSun;
    c = (_e112 + (vec3<f32>(0.00034f, 0.000187f, 0.000085f) / vec3(((_e122 * _e123) + 0.00003f))));
    let _e130 = c;
    return _e130;
}

fn skyBelt(c_1: vec3<f32>, hit: vec3<f32>, d_3: vec3<f32>, key: vec3<f32>, r_7: f32, w_6: f32) -> vec3<f32> {
    var c_2: vec3<f32>;
    var hit_1: vec3<f32>;
    var d_4: vec3<f32>;
    var key_1: vec3<f32>;
    var r_8: f32;
    var w_7: f32;
    var op: f32;
    var daylight: f32;
    var glint: f32;
    var color_1: vec3<f32>;

    c_2 = c_1;
    hit_1 = hit;
    d_4 = d_3;
    key_1 = key;
    r_8 = r_7;
    w_7 = w_6;
    let _e20 = r_8;
    let _e21 = w_7;
    let _e22 = belts(_e20, _e21);
    op = _e22;
    let _e26 = hit_1;
    let _e27 = key_1;
    let _e28 = hit_1;
    let _e29 = key_1;
    daylight = smoothstep(0.963f, 1.037f, length((_e26 - (_e27 * min(dot(_e28, _e29), 0f)))));
    let _e38 = key_1;
    let _e39 = d_4;
    let _e41 = saturateSand(dot(_e38, _e39));
    glint = pow(_e41, 4f);
    let _e54 = r_8;
    let _e56 = w_7;
    let _e57 = radial(_e54, 29f, _e56);
    color_1 = mix(vec3<f32>(0.62f, 0.51f, 0.43f), vec3<f32>(0.92f, 0.75f, 0.57f), vec3((0.5f + _e57)));
    let _e62 = color_1;
    let _e63 = daylight;
    let _e66 = op;
    let _e70 = glint;
    color_1 = (_e62 * ((_e63 * ((0.19f + (0.56f * sqrt(_e66))) + (_e70 * 0.46f))) + 0.081f));
    let _e78 = c_2;
    let _e79 = color_1;
    let _e83 = op;
    let _e86 = d_4;
    return mix(_e78, _e79, vec3((1f - exp(((-1.04f * _e83) / max(0.04f, abs(_e86.y)))))));
}

fn atlas(n_2: vec3<f32>) -> vec2<f32> {
    var n_3: vec3<f32>;

    n_3 = n_2;
    let _e10 = n_3;
    let _e12 = n_3;
    let _e15 = n_3;
    return vec2<f32>(atan2(_e10.x, _e12.z), asin(clamp(_e15.y, -1f, 1f)));
}

fn fault(p_6: vec2<f32>) -> f32 {
    var p_7: vec2<f32>;
    var q: vec2<f32>;
    var erosion: f32;
    var flank: f32;

    p_7 = p_6;
    let _e10 = p_7;
    let _e14 = p_7;
    q = vec2<f32>((_e10.x * 9.5f), (_e14.y * 6.5f));
    let _e20 = q;
    let _e25 = rough((_e20 * 1.21f), 6i, 0.52f);
    erosion = _e25;
    let _e28 = q;
    let _e35 = q;
    flank = ((0.34f * sin((_e28.y * 2.22f))) + (0.21f * sin((_e35.y * 5.48f))));
    let _e43 = q;
    let _e47 = flank;
    let _e50 = erosion;
    return abs((((_e43.x - 2.41f) + _e47) + (0.61f * _e50)));
}

fn depthAt(x_6: f32) -> f32 {
    var x_7: f32;
    var base: f32;

    x_7 = x_6;
    let _e13 = x_7;
    base = (0.25f * smoothstep(0.081f, 0.159f, _e13));
    let _e17 = base;
    let _e21 = x_7;
    base = (_e17 + (0.42f * smoothstep(0.16f, 0.229f, _e21)));
    let _e25 = base;
    let _e29 = x_7;
    base = (_e25 + (0.33f * smoothstep(0.26f, 0.38f, _e29)));
    let _e33 = base;
    let _e36 = x_7;
    let _e42 = x_7;
    base = (_e33 + ((0.025f * sin((89f * _e36))) * exp((-2.4f * _e42))));
    let _e48 = base;
    return (1f - _e48);
}

fn cut(uv_2: vec2<f32>, dir: vec2<f32>) -> vec2<f32> {
    var uv_3: vec2<f32>;
    var dir_1: vec2<f32>;
    var depth: f32;
    var lo: f32 = 0f;
    var hi: f32 = 1f;
    var i_1: i32 = 0i;
    var k_4: f32;

    uv_3 = uv_2;
    dir_1 = dir;
    let _e12 = uv_3;
    let _e13 = fault(_e12);
    let _e14 = depthAt(_e13);
    depth = _e14;
    let _e16 = depth;
    if (_e16 < 0.01f) {
        {
            let _e19 = uv_3;
            return _e19;
        }
    }
    loop {
        let _e26 = i_1;
        if !((_e26 < 9i)) {
            break;
        }
        {
            let _e34 = lo;
            let _e35 = hi;
            k_4 = (0.5f * (_e34 + _e35));
            let _e39 = uv_3;
            let _e40 = k_4;
            let _e41 = dir_1;
            let _e44 = fault((_e39 + (_e40 * _e41)));
            let _e45 = depthAt(_e44);
            let _e46 = k_4;
            if (_e45 > _e46) {
                {
                    let _e48 = k_4;
                    lo = _e48;
                }
            } else {
                {
                    let _e49 = k_4;
                    hi = _e49;
                }
            }
        }
        continuing {
            let _e30 = i_1;
            i_1 = (_e30 + 1i);
        }
    }
    let _e50 = uv_3;
    let _e52 = lo;
    let _e53 = hi;
    let _e56 = dir_1;
    return (_e50 + ((0.5f * (_e52 + _e53)) * _e56));
}

fn strata(p_8: vec2<f32>) -> f32 {
    var p_9: vec2<f32>;
    var z: vec2<f32>;
    var h: f32 = 0f;
    var a_5: f32 = 0.85f;
    var i_2: i32 = 0i;

    p_9 = p_8;
    let _e10 = p_9;
    z = (_e10 * vec2<f32>(23f, 31f));
    loop {
        let _e22 = i_2;
        if !((_e22 < 7i)) {
            break;
        }
        {
            let _e29 = h;
            let _e30 = a_5;
            let _e32 = z;
            let _e33 = sandNoise(_e32);
            h = (_e29 + (_e30 * (0.13f - abs((_e33 * 0.93f)))));
            let _e48 = z;
            z = ((mat2x2<f32>(vec2<f32>(1.44f, -1.48f), vec2<f32>(1.48f, 1.44f)) * _e48) + vec2(2.22f));
            let _e53 = a_5;
            a_5 = (_e53 * 0.61f);
        }
        continuing {
            let _e26 = i_2;
            i_2 = (_e26 + 1i);
        }
    }
    let _e56 = h;
    return _e56;
}

fn ripples(p_10: vec2<f32>, scale_2: f32) -> f32 {
    var p_11: vec2<f32>;
    var scale_3: f32;
    var drift: f32;
    var wav: f32;
    var dunes: f32;
    var small: f32;

    p_11 = p_10;
    scale_3 = scale_2;
    let _e12 = p_11;
    let _e19 = rough((_e12 * vec2<f32>(27f, 37f)), 4i, 0.47f);
    drift = _e19;
    let _e21 = p_11;
    let _e25 = p_11;
    let _e31 = drift;
    let _e35 = p_11;
    wav = ((((_e21.x * 716f) + (_e25.y * 483f)) + (22f * _e31)) + (6f * sin((_e35.y * 61f))));
    let _e43 = wav;
    let _e47 = wav;
    dunes = (sin(_e43) + (0.38f * cos((2f * _e47))));
    let _e54 = wav;
    let _e57 = drift;
    small = (sin(((2.5f * _e54) + (18f * _e57))) * 0.46f);
    let _e64 = dunes;
    let _e65 = small;
    let _e69 = scale_3;
    let _e77 = scale_3;
    return ((_e64 + (_e65 * (1f - smoothstep(0.0004f, 0.0012f, _e69)))) * (1f - smoothstep(0.001f, 0.0024f, _e77)));
}

fn desert(uv_4: vec2<f32>, n_4: vec3<f32>, ray: vec3<f32>, distancePx: f32) -> vec3<f32> {
    var uv_5: vec2<f32>;
    var n_5: vec3<f32>;
    var ray_1: vec3<f32>;
    var distancePx_1: f32;
    var f: f32;
    var shift: vec2<f32>;
    var p_12: vec2<f32>;
    var channel: f32;
    var rift: f32;
    var grainSize: f32;
    var u: vec2<f32>;
    var bedrelief: f32;
    var fine: f32;
    var rock: f32;
    var diff: f32;
    var sunlightSide: f32;
    var roughLight: f32;
    var cliffs: f32;
    var basin: f32;
    var rows: f32;
    var expanse: f32;
    var sand: f32;
    var bed: vec3<f32>;
    var dunes_1: vec3<f32>;
    var mesa: vec3<f32>;
    var ledges: f32;
    var sulfur: f32;
    var bedrock: vec3<f32>;

    uv_5 = uv_4;
    n_5 = n_4;
    ray_1 = ray;
    distancePx_1 = distancePx;
    let _e16 = ray_1;
    let _e18 = n_5;
    f = max(dot(-(_e16), _e18), 0.16f);
    let _e23 = n_5;
    let _e24 = ray_1;
    let _e27 = f;
    let _e32 = atlas(normalize((_e23 + ((_e24 * 0.011f) / vec3(_e27)))));
    let _e33 = uv_5;
    shift = (_e32 - _e33);
    let _e36 = uv_5;
    let _e37 = shift;
    let _e38 = cut(_e36, _e37);
    p_12 = _e38;
    let _e40 = p_12;
    let _e41 = fault(_e40);
    channel = _e41;
    let _e43 = channel;
    let _e44 = depthAt(_e43);
    rift = _e44;
    let _e48 = distancePx_1;
    grainSize = max(0.00039f, (0.53f * _e48));
    let _e56 = grainSize;
    u = (vec2<f32>(0.78f, -0.63f) * _e56);
    let _e59 = p_12;
    let _e60 = strata(_e59);
    bedrelief = _e60;
    let _e62 = p_12;
    let _e70 = rough(((_e62 * 291f) + vec2(2.4f)), 4i, 0.57f);
    fine = _e70;
    let _e72 = bedrelief;
    let _e73 = p_12;
    let _e74 = u;
    let _e76 = strata((_e73 + _e74));
    let _e80 = grainSize;
    rock = (((_e72 - _e76) * 0.0051f) / _e80);
    let _e83 = p_12;
    let _e84 = u;
    let _e86 = fault((_e83 + _e84));
    let _e87 = depthAt(_e86);
    let _e88 = rift;
    let _e92 = grainSize;
    diff = (((_e87 - _e88) * 0.0062f) / _e92);
    let _e95 = diff;
    sunlightSide = clamp(_e95, -0.95f, 1.45f);
    let _e101 = rock;
    roughLight = clamp(_e101, -0.92f, 1.18f);
    let _e110 = channel;
    cliffs = (1f - smoothstep(0.36f, 0.6f, _e110));
    let _e117 = channel;
    basin = (1f - smoothstep(0.045f, 0.14f, _e117));
    let _e121 = p_12;
    let _e122 = distancePx_1;
    let _e123 = ripples(_e121, _e122);
    rows = _e123;
    let _e125 = p_12;
    let _e130 = rough((_e125 * 11.7f), 5i, 0.49f);
    expanse = _e130;
    let _e135 = expanse;
    sand = smoothstep(-0.09f, 0.19f, _e135);
    let _e147 = bedrelief;
    let _e149 = saturateSand((0.66f + _e147));
    bed = mix(vec3<f32>(0.186f, 0.029f, 0.009f), vec3<f32>(0.53f, 0.129f, 0.025f), vec3(_e149));
    let _e153 = bed;
    let _e155 = roughLight;
    let _e158 = fine;
    bed = (_e153 * exp2(((1.7f * _e155) + (0.29f * _e158))));
    let _e168 = rows;
    let _e171 = roughLight;
    let _e175 = fine;
    dunes_1 = (vec3<f32>(0.56f, 0.195f, 0.057f) * exp2((((0.42f * _e168) + (0.45f * _e171)) + (0.26f * _e175))));
    let _e181 = bed;
    let _e182 = dunes_1;
    let _e183 = sand;
    bed = mix(_e181, _e182, vec3(_e183));
    let _e196 = rift;
    let _e199 = saturateSand((0.98f - (1.1f * _e196)));
    mesa = mix(vec3<f32>(0.036f, 0.0048f, 0.0035f), vec3<f32>(0.27f, 0.065f, 0.02f), vec3(_e199));
    let _e204 = rift;
    let _e207 = bedrelief;
    let _e211 = fine;
    ledges = (((0.31f * _e204) + (0.16f * _e207)) + (0.026f * _e211));
    let _e215 = channel;
    let _e219 = bedrelief;
    let _e224 = sq((((_e215 - 0.269f) - (0.071f * _e219)) * 37f));
    sulfur = exp(-(_e224));
    let _e228 = mesa;
    let _e229 = sulfur;
    mesa = (_e228 + (_e229 * vec3<f32>(0.31f, 0.215f, 0.036f)));
    let _e236 = mesa;
    let _e238 = sunlightSide;
    let _e241 = roughLight;
    let _e245 = ledges;
    mesa = (_e236 * exp2((((2.43f * _e238) + (0.86f * _e241)) + (0.18f * sin((_e245 * 174f))))));
    let _e253 = bed;
    let _e254 = mesa;
    let _e255 = cliffs;
    bedrock = mix(_e253, _e254, vec3(_e255));
    let _e259 = bedrock;
    let _e264 = fine;
    let _e266 = roughLight;
    let _e271 = basin;
    return mix(_e259, (vec3<f32>(0.042f, 0.008f, 0.006f) * exp2((_e264 + (0.53f * _e266)))), vec3(_e271));
}

fn storm(p_13: vec2<f32>, t: f32) -> f32 {
    var p_14: vec2<f32>;
    var t_1: f32;
    var v_4: vec2<f32>;
    var head: f32;
    var detail: f32;
    var drift_1: f32;
    var cloud: f32;

    p_14 = p_13;
    t_1 = t;
    let _e12 = p_14;
    let _e17 = t_1;
    v_4 = (_e12 + (vec2<f32>(-0.0028f, 0.005f) * _e17));
    let _e21 = v_4;
    let _e26 = rough((_e21 * 9f), 5i, 0.58f);
    head = _e26;
    let _e28 = v_4;
    let _e34 = head;
    let _e40 = rough(((_e28 * vec2<f32>(25f, 62f)) + vec2((2f * _e34))), 5i, 0.59f);
    detail = _e40;
    let _e42 = v_4;
    let _e45 = v_4;
    let _e51 = head;
    drift_1 = (((_e42.y + (0.49f * _e45.x)) - 0.435f) + (_e51 * 0.107f));
    let _e58 = drift_1;
    let _e60 = detail;
    let _e66 = drift_1;
    cloud = (smoothstep(0f, 0.05f, (_e58 + (0.036f * _e60))) * exp((-10f * abs(_e66))));
    let _e72 = cloud;
    let _e73 = detail;
    let _e74 = head;
    let _e82 = saturateSand(((_e72 * exp2((_e73 + (_e74 * 0.8f)))) * 1.38f));
    return _e82;
}

fn world(n_6: vec3<f32>, d_5: vec3<f32>, key_2: vec3<f32>, px: f32, t_2: f32) -> vec3<f32> {
    var n_7: vec3<f32>;
    var d_6: vec3<f32>;
    var key_3: vec3<f32>;
    var px_1: f32;
    var t_3: f32;
    var face: f32;
    var size: f32;
    var p_15: vec2<f32>;
    var c_3: vec3<f32>;
    var mu: f32;
    var light: f32;
    var skyUV: vec2<f32>;
    var wind: f32;
    var shadow: f32;
    var cream: vec3<f32>;
    var eddies: f32;
    var fog: f32;

    n_7 = n_6;
    d_6 = d_5;
    key_3 = key_2;
    px_1 = px;
    t_3 = t_2;
    let _e18 = n_7;
    let _e19 = d_6;
    let _e22 = saturateSand(-(dot(_e18, _e19)));
    face = _e22;
    let _e24 = px_1;
    let _e26 = face;
    size = (_e24 / max(0.04f, _e26));
    let _e30 = n_7;
    let _e31 = atlas(_e30);
    p_15 = _e31;
    let _e33 = p_15;
    let _e34 = n_7;
    let _e35 = d_6;
    let _e36 = size;
    let _e37 = desert(_e33, _e34, _e35, _e36);
    c_3 = _e37;
    let _e39 = n_7;
    let _e40 = key_3;
    mu = dot(_e39, _e40);
    let _e46 = mu;
    light = (0.14f + (1.28f * max(0f, _e46)));
    let _e51 = c_3;
    let _e52 = light;
    c_3 = (_e51 * (_e52 * sunlight));
    let _e55 = n_7;
    let _e57 = d_6;
    let _e59 = face;
    let _e66 = atlas(normalize((_e55 - ((0.011f * _e57) / vec3((_e59 + 0.16f))))));
    skyUV = _e66;
    let _e68 = skyUV;
    let _e69 = t_3;
    let _e70 = storm(_e68, _e69);
    wind = _e70;
    let _e72 = n_7;
    let _e73 = key_3;
    let _e78 = atlas(normalize((_e72 + (_e73 * 0.013f))));
    let _e79 = t_3;
    let _e80 = storm(_e78, _e79);
    shadow = _e80;
    let _e82 = c_3;
    let _e85 = shadow;
    c_3 = (_e82 * (1f - (0.81f * _e85)));
    let _e95 = shadow;
    let _e99 = light;
    cream = ((vec3<f32>(0.87f, 0.525f, 0.29f) * (1.08f - (0.32f * _e95))) * _e99);
    let _e102 = skyUV;
    let _e111 = t_3;
    let _e116 = rough(((_e102 * vec2<f32>(292f, 439f)) + (vec2<f32>(-0.8f, 2.2f) * _e111)), 4i, 0.53f);
    eddies = _e116;
    let _e118 = c_3;
    let _e119 = cream;
    let _e121 = eddies;
    let _e125 = wind;
    c_3 = mix(_e118, (_e119 * exp2((0.34f * _e121))), vec3(_e125));
    let _e128 = face;
    fog = exp((-(_e128) * 6.87f));
    let _e134 = c_3;
    let _e139 = fog;
    return mix(_e134, vec3<f32>(0.71f, 0.25f, 0.095f), vec3(_e139));
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var lon: f32;
    var lat: f32;
    var radius: f32;
    var portrait: f32;
    var heading: f32;
    var pole: vec3<f32>;
    var east: vec3<f32>;
    var north: vec3<f32>;
    var aim: vec3<f32>;
    var right: vec3<f32>;
    var focal: f32;
    var pitch: f32;
    var forward: vec3<f32>;
    var up: vec3<f32>;
    var ro: vec3<f32>;
    var uv_6: vec2<f32>;
    var roll: f32;
    var q_1: vec2<f32>;
    var rd: vec3<f32>;
    var key_4: vec3<f32>;
    var starPos_2: vec3<f32>;
    var tc: f32;
    var foot: vec3<f32>;
    var b_2: f32;
    var tp: f32;
    var px_2: f32;
    var tr: f32;
    var hit_2: vec3<f32>;
    var r_9: f32;
    var w_8: f32;
    var col: vec3<f32> = vec3(0f);
    var n_8: vec3<f32>;
    var planet: vec3<f32>;
    var edge: f32;
    var sunDist: f32;
    var flare: vec3<f32> = vec3<f32>(1f, 0.56f, 0.23f);
    var clear: f32;
    var filmUp: vec3<f32>;
    var lens: f32;
    var flareOffset: f32;
    var radiance: f32;

    fragCoord_1 = fragCoord;
    let _e11 = frame;
    let _e15 = frame;
    lon = (_e11.pointer.x + (0.153f * sin(((_e15.pointer.w * 0.222f) - 0.72f))));
    let _e27 = frame;
    let _e32 = frame;
    lat = ((0.395f + _e27.pointer.y) + (0.072f * cos(((_e32.pointer.w * 0.34f) + 0.46f))));
    let _e45 = frame;
    radius = (1.22f + (0.117f * cos(((_e45.pointer.w * 0.338f) + 0.51f))));
    let _e59 = frame;
    let _e61 = _e59.screen.xy;
    let _e67 = frame;
    let _e69 = _e67.screen.xy;
    portrait = (1f - smoothstep(0.59f, 1.35f, (vec3<f32>(_e61.x, _e61.y, 1f).x / vec3<f32>(_e69.x, _e69.y, 1f).y)));
    let _e82 = frame;
    heading = (-0.32f + (0.15f * sin(((_e82.pointer.w * 0.217f) - 0.54f))));
    let _e93 = heading;
    let _e94 = portrait;
    let _e97 = frame;
    heading = (_e93 + (_e94 * (0.06f - (0.117f * sin(((_e97.pointer.w * 0.317f) - 1.14f))))));
    let _e109 = lon;
    let _e111 = lat;
    let _e114 = lat;
    let _e116 = lon;
    let _e118 = lat;
    pole = vec3<f32>((sin(_e109) * cos(_e111)), sin(_e114), (cos(_e116) * cos(_e118)));
    let _e123 = lon;
    let _e126 = lon;
    east = vec3<f32>(cos(_e123), 0f, -(sin(_e126)));
    let _e131 = pole;
    let _e132 = east;
    north = cross(_e131, _e132);
    let _e135 = heading;
    let _e137 = east;
    let _e139 = heading;
    let _e141 = north;
    aim = ((cos(_e135) * _e137) + (sin(_e139) * _e141));
    let _e145 = aim;
    let _e146 = pole;
    right = cross(_e145, _e146);
    let _e150 = frame;
    focal = (1.03f * exp(_e150.pointer.z));
    let _e157 = radius;
    let _e161 = focal;
    pitch = (acos((1f / _e157)) + (0.147f / _e161));
    let _e165 = aim;
    let _e166 = pitch;
    let _e169 = pole;
    let _e170 = pitch;
    forward = ((_e165 * cos(_e166)) - (_e169 * sin(_e170)));
    let _e175 = right;
    let _e176 = forward;
    up = cross(_e175, _e176);
    let _e179 = pole;
    let _e180 = radius;
    ro = (_e179 * _e180);
    let _e183 = fragCoord_1;
    let _e185 = frame;
    let _e187 = _e185.screen.xy;
    let _e195 = frame;
    let _e197 = _e195.screen.xy;
    uv_6 = ((_e183 - (0.5f * vec3<f32>(_e187.x, _e187.y, 1f).xy)) / vec2(vec3<f32>(_e197.x, _e197.y, 1f).y));
    let _e207 = frame;
    roll = (0.29f * sin(((_e207.pointer.w * 0.297f) - 0.89f)));
    let _e217 = roll;
    let _e218 = rotate2_(_e217);
    let _e219 = uv_6;
    q_1 = (_e218 * _e219);
    let _e222 = q_1;
    let _e224 = right;
    let _e226 = q_1;
    let _e228 = up;
    let _e231 = focal;
    let _e232 = forward;
    rd = normalize((((_e222.x * _e224) + (_e226.y * _e228)) + (_e231 * _e232)));
    key_4 = normalize(vec3<f32>(0.76f, 0.29f, 0.52f));
    starPos_2 = normalize(vec3<f32>(0.827f, -0.532f, -0.187f));
    let _e251 = ro;
    let _e252 = rd;
    tc = -(dot(_e251, _e252));
    let _e256 = ro;
    let _e257 = rd;
    let _e258 = tc;
    foot = (_e256 + (_e257 * max(_e258, 0f)));
    let _e264 = foot;
    b_2 = length(_e264);
    let _e267 = tc;
    let _e270 = b_2;
    let _e271 = b_2;
    tp = (_e267 - sqrt(max(0f, (1f - (_e270 * _e271)))));
    let _e278 = tc;
    let _e281 = focal;
    let _e282 = frame;
    let _e284 = _e282.screen.xy;
    px_2 = (max(_e278, 0.01f) / (_e281 * vec3<f32>(_e284.x, _e284.y, 1f).y));
    let _e293 = ro;
    let _e298 = rd;
    tr = (-(_e293.y) / min(-0.0001f, _e298.y));
    let _e303 = ro;
    let _e304 = rd;
    let _e305 = tr;
    hit_2 = (_e303 + (_e304 * _e305));
    let _e309 = hit_2;
    r_9 = length(_e309);
    let _e313 = r_9;
    let _e314 = fwidth(_e313);
    w_8 = max(0.0002f, (_e314 * 0.56f));
    let _e322 = b_2;
    let _e324 = px_2;
    if (_e322 > (1f - _e324)) {
        {
            let _e327 = rd;
            let _e328 = starPos_2;
            let _e329 = sky(_e327, _e328);
            col = _e329;
            let _e330 = r_9;
            let _e333 = r_9;
            if ((_e330 > 1.14f) && (_e333 < 2.73f)) {
                {
                    let _e337 = col;
                    let _e338 = hit_2;
                    let _e339 = rd;
                    let _e340 = key_4;
                    let _e341 = r_9;
                    let _e342 = w_8;
                    let _e343 = skyBelt(_e337, _e338, _e339, _e340, _e341, _e342);
                    col = _e343;
                }
            }
        }
    }
    let _e344 = b_2;
    let _e346 = px_2;
    if (_e344 < (1f + _e346)) {
        {
            let _e349 = ro;
            let _e350 = rd;
            let _e351 = tp;
            n_8 = normalize((_e349 + (_e350 * _e351)));
            let _e356 = n_8;
            let _e357 = rd;
            let _e358 = key_4;
            let _e359 = tp;
            let _e360 = focal;
            let _e361 = frame;
            let _e363 = _e361.screen.xy;
            let _e371 = frame;
            let _e374 = world(_e356, _e357, _e358, (_e359 / (_e360 * vec3<f32>(_e363.x, _e363.y, 1f).y)), _e371.screen.z);
            planet = _e374;
            let _e376 = planet;
            let _e377 = col;
            let _e379 = px_2;
            let _e382 = px_2;
            let _e384 = b_2;
            col = mix(_e376, _e377, vec3(smoothstep((1f - _e379), (1f + _e382), _e384)));
        }
    }
    let _e388 = b_2;
    edge = abs((_e388 - 1f));
    let _e393 = rd;
    let _e394 = starPos_2;
    sunDist = length((_e393 - _e394));
    let _e405 = ro;
    let _e406 = starPos_2;
    let _e408 = ro;
    let _e409 = starPos_2;
    clear = smoothstep(0.99f, 1.015f, length((_e405 - (_e406 * min(0f, dot(_e408, _e409))))));
    let _e417 = col;
    let _e418 = clear;
    let _e419 = flare;
    let _e423 = sunDist;
    let _e430 = sunDist;
    col = (_e417 + ((_e418 * _e419) * ((exp((-8f * _e423)) * 0.37f) + (exp((-39f * _e430)) * 1.84f))));
    let _e438 = roll;
    let _e440 = up;
    let _e442 = roll;
    let _e444 = right;
    filmUp = ((cos(_e438) * _e440) - (sin(_e442) * _e444));
    let _e448 = filmUp;
    let _e449 = starPos_2;
    let _e452 = forward;
    let _e453 = starPos_2;
    lens = (dot(_e448, _e449) / max(0.01f, dot(_e452, _e453)));
    let _e458 = filmUp;
    let _e459 = rd;
    let _e461 = lens;
    let _e462 = forward;
    let _e463 = rd;
    flareOffset = (dot(_e458, _e459) - (_e461 * dot(_e462, _e463)));
    let _e468 = col;
    let _e469 = clear;
    let _e470 = flare;
    let _e476 = flareOffset;
    let _e480 = sunDist;
    col = (_e468 + (((_e469 * _e470) * 0.19f) * exp(((-127f * abs(_e476)) - (3.8f * _e480)))));
    let _e488 = sunDist;
    radiance = exp((-3.6f * _e488));
    let _e492 = col;
    let _e493 = edge;
    let _e501 = radiance;
    col = (_e492 + ((ember * exp((-(_e493) * 46f))) * (0.12f + (0.94f * _e501))));
    let _e506 = col;
    let _e507 = edge;
    let _e515 = radiance;
    col = (_e506 + ((sunlight * exp((-(_e507) * 129f))) * (0.66f + (1.45f * _e515))));
    let _e520 = col;
    let _e522 = uv_6;
    let _e523 = uv_6;
    col = (_e520 * (1f - min((dot(_e522, _e523) * 0.41f), 0.67f)));
    let _e532 = col;
    let _e541 = pow((vec3(1f) - exp((-(_e532) * 1.56f))), vec3(0.4545f));
    (*fragColor) = vec4<f32>(_e541.x, _e541.y, _e541.z, 1f);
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
