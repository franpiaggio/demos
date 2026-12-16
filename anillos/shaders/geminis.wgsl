struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const opal: vec3<f32> = vec3<f32>(-0.94f, -0.17f, 1.05f);
const indigo: vec3<f32> = vec3<f32>(1.62f, 0.56f, -3.67f);
const outerRadius: f32 = 1.48f;

@group(0) @binding(0) 
var<uniform> frame: Frame;
var<private> finalColor: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn sq(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e11 = x_1;
    let _e12 = x_1;
    return (_e11 * _e12);
}

fn unit(x_2: f32) -> f32 {
    var x_3: f32;

    x_3 = x_2;
    let _e11 = x_3;
    return clamp(_e11, 0f, 1f);
}

fn hash(p: vec2<i32>) -> f32 {
    var p_1: vec2<i32>;
    var k: u32;

    p_1 = p;
    let _e11 = p_1;
    let _e16 = p_1;
    k = ((u32(_e11.x) * 3284926211u) + (u32(_e16.y) * 1673163877u));
    let _e23 = k;
    let _e24 = k;
    k = ((_e23 ^ (_e24 >> 16u)) * 2146121005u);
    let _e30 = k;
    let _e31 = k;
    k = ((_e30 ^ (_e31 >> 15u)) * 2221713035u);
    let _e37 = k;
    let _e38 = k;
    return (f32((_e37 ^ (_e38 >> 16u))) * 0.00000000023283064f);
}

fn dust(p_2: vec2<f32>) -> f32 {
    var p_3: vec2<f32>;
    var n: vec2<i32>;
    var h: vec2<f32>;
    var u: vec2<f32>;
    var a: f32;
    var b: f32;

    p_3 = p_2;
    let _e11 = p_3;
    n = vec2<i32>(floor(_e11));
    let _e15 = p_3;
    h = fract(_e15);
    let _e18 = h;
    let _e19 = h;
    let _e24 = h;
    u = ((_e18 * _e19) * (vec2(3f) - (2f * _e24)));
    let _e29 = n;
    let _e30 = hash(_e29);
    let _e31 = n;
    let _e36 = hash((_e31 + vec2<i32>(1i, 0i)));
    let _e37 = u;
    a = mix(_e30, _e36, _e37.x);
    let _e41 = n;
    let _e46 = hash((_e41 + vec2<i32>(0i, 1i)));
    let _e47 = n;
    let _e52 = hash((_e47 + vec2<i32>(1i, 1i)));
    let _e53 = u;
    b = mix(_e46, _e52, _e53.x);
    let _e57 = a;
    let _e58 = b;
    let _e59 = u;
    return (mix(_e57, _e58, _e59.y) - 0.5f);
}

fn fBm(point: vec2<f32>) -> f32 {
    var point_1: vec2<f32>;
    var p_4: vec2<f32>;
    var w: f32 = 1f;
    var v: f32 = 0f;
    var i: i32 = 0i;

    point_1 = point;
    let _e11 = point_1;
    p_4 = _e11;
    loop {
        let _e19 = i;
        if !((_e19 < 5i)) {
            break;
        }
        {
            let _e26 = v;
            let _e27 = w;
            let _e28 = p_4;
            let _e29 = dust(_e28);
            v = (_e26 + (_e27 * _e29));
            let _e33 = p_4;
            let _e37 = p_4;
            let _e42 = p_4;
            let _e46 = p_4;
            p_4 = (vec2<f32>(((1.45f * _e33.x) - (1.43f * _e37.y)), ((1.43f * _e42.x) + (1.45f * _e46.y))) + vec2<f32>(7.23f, 1.217f));
            let _e55 = w;
            w = (_e55 * 0.54f);
        }
        continuing {
            let _e23 = i;
            i = (_e23 + 1i);
        }
    }
    let _e58 = v;
    return _e58;
}

fn twist(v_1: vec2<f32>, a_1: f32) -> vec2<f32> {
    var v_2: vec2<f32>;
    var a_2: f32;

    v_2 = v_1;
    a_2 = a_1;
    let _e13 = v_2;
    let _e15 = a_2;
    let _e18 = v_2;
    let _e20 = a_2;
    let _e24 = v_2;
    let _e26 = a_2;
    let _e29 = v_2;
    let _e31 = a_2;
    return vec2<f32>(((_e13.x * cos(_e15)) - (_e18.y * sin(_e20))), ((_e24.y * cos(_e26)) + (_e29.x * sin(_e31))));
}

fn stars(p_5: vec2<f32>, cutoff: f32, blur: f32) -> vec3<f32> {
    var p_6: vec2<f32>;
    var cutoff_1: f32;
    var blur_1: f32;
    var id: vec2<i32>;
    var glow: f32;
    var jitter: vec2<f32>;
    var q: vec2<f32>;
    var h_1: f32;
    var power: f32;
    var tone: vec3<f32>;

    p_6 = p_5;
    cutoff_1 = cutoff;
    blur_1 = blur;
    let _e15 = p_6;
    id = vec2<i32>(floor(_e15));
    let _e19 = id;
    let _e20 = hash(_e19);
    glow = _e20;
    let _e22 = glow;
    let _e23 = cutoff_1;
    if (_e22 < _e23) {
        {
            return vec3(0f);
        }
    }
    let _e27 = id;
    let _e32 = hash((_e27 + vec2<i32>(27i, 8i)));
    let _e33 = id;
    let _e38 = hash((_e33 - vec2<i32>(7i, 64i)));
    jitter = vec2<f32>(_e32, _e38);
    let _e41 = p_6;
    let _e47 = jitter;
    let _e50 = blur_1;
    q = (((fract(_e41) - vec2(0.18f)) - (0.64f * _e47)) / vec2(_e50));
    let _e54 = q;
    let _e55 = q;
    h_1 = dot(_e54, _e55);
    let _e58 = glow;
    let _e59 = cutoff_1;
    let _e62 = cutoff_1;
    let _e65 = sq(((_e58 - _e59) / (1f - _e62)));
    power = _e65;
    let _e75 = jitter;
    tone = mix(vec3<f32>(1f, 0.62f, 0.41f), vec3<f32>(0.43f, 0.71f, 1f), vec3(_e75.y));
    let _e80 = tone;
    let _e81 = h_1;
    let _e87 = h_1;
    let _e93 = power;
    return ((_e80 * (exp(-(_e81)) + (0.05f * exp((-0.087f * _e87))))) * _e93);
}

fn deepField(dir: vec3<f32>) -> vec3<f32> {
    var dir_1: vec3<f32>;
    var p_7: vec2<f32>;
    var n_1: f32;
    var m: f32;
    var b_1: f32;
    var milky: f32;
    var mist: vec3<f32>;
    var c: vec3<f32>;

    dir_1 = dir;
    let _e11 = dir_1;
    let _e14 = dir_1;
    p_7 = ((_e11.xy / vec2((1f - _e14.z))) * 2f);
    let _e22 = p_7;
    let _e27 = fBm((_e22 * vec2<f32>(8f, 12f)));
    n_1 = _e27;
    let _e29 = p_7;
    let _e32 = fBm((_e29 * 41f));
    m = _e32;
    let _e34 = p_7;
    let _e37 = p_7;
    let _e44 = n_1;
    b_1 = abs((((_e34.y + (0.29f * _e37.x)) - 0.032f) + (0.122f * _e44)));
    let _e51 = b_1;
    let _e54 = n_1;
    let _e58 = m;
    milky = exp((((-13.4f * _e51) + (3.56f * _e54)) + (1.84f * _e58)));
    let _e74 = p_7;
    let _e76 = n_1;
    mist = mix(vec3<f32>(0.59f, 0.31f, 0.28f), vec3<f32>(0.16f, 0.28f, 0.64f), vec3(smoothstep(-0.23f, 0.37f, (_e74.x + _e76))));
    let _e87 = mist;
    let _e89 = milky;
    c = (vec3<f32>(0.00056f, 0.00091f, 0.0024f) + ((0.022f * _e87) * _e89));
    let _e93 = c;
    let _e94 = p_7;
    let _e99 = stars((_e94 * 128f), 0.85f, 0.066f);
    let _e102 = milky;
    let _e103 = unit(_e102);
    c = (_e93 + (_e99 * (0.071f + (0.29f * _e103))));
    let _e108 = c;
    let _e109 = p_7;
    let _e114 = stars((_e109 * 63f), 0.93f, 0.046f);
    c = (_e108 + (_e114 * 0.42f));
    let _e118 = c;
    let _e119 = p_7;
    let _e124 = stars((_e119 * 19f), 0.913f, 0.018f);
    c = (_e118 + (_e124 * 1.76f));
    let _e128 = c;
    return _e128;
}

fn lane(r: f32, width: f32, a_3: f32, b_2: f32) -> f32 {
    var r_1: f32;
    var width_1: f32;
    var a_4: f32;
    var b_3: f32;

    r_1 = r;
    width_1 = width;
    a_4 = a_3;
    b_3 = b_2;
    let _e17 = a_4;
    let _e18 = width_1;
    let _e20 = a_4;
    let _e21 = width_1;
    let _e23 = r_1;
    let _e25 = b_3;
    let _e26 = width_1;
    let _e28 = b_3;
    let _e29 = width_1;
    let _e31 = r_1;
    return (smoothstep((_e17 - _e18), (_e20 + _e21), _e23) - smoothstep((_e25 - _e26), (_e28 + _e29), _e31));
}

fn ridge(x_4: f32, w_1: f32, scale: f32) -> f32 {
    var x_5: f32;
    var w_2: f32;
    var scale_1: f32;
    var a_5: f32;
    var k_1: i32;
    var v_3: f32;

    x_5 = x_4;
    w_2 = w_1;
    scale_1 = scale;
    let _e15 = x_5;
    let _e16 = scale_1;
    a_5 = (_e15 * _e16);
    let _e19 = a_5;
    k_1 = i32(floor(_e19));
    let _e24 = k_1;
    let _e26 = hash(vec2<i32>(117i, _e24));
    let _e28 = k_1;
    let _e32 = hash(vec2<i32>(117i, (_e28 + 1i)));
    let _e35 = a_5;
    v_3 = (mix(_e26, _e32, smoothstep(0f, 1f, fract(_e35))) - 0.5f);
    let _e42 = v_3;
    let _e46 = w_2;
    let _e47 = scale_1;
    return (_e42 * (1f - smoothstep(0.32f, 1.6f, (_e46 * _e47))));
}

fn radial(r_2: f32, w_3: f32, body: f32) -> f32 {
    var r_3: f32;
    var w_4: f32;
    var body_1: f32;
    var v_4: f32 = 0f;
    var strata: f32;

    r_3 = r_2;
    w_4 = w_3;
    body_1 = body;
    let _e17 = body_1;
    if (_e17 < 0.5f) {
        {
            let _e21 = r_3;
            let _e22 = w_4;
            let _e27 = lane(_e21, (_e22 + 0.068f), 1.132f, 1.35f);
            v_4 = (0.055f * _e27);
            let _e29 = v_4;
            let _e31 = r_3;
            let _e32 = w_4;
            let _e35 = lane(_e31, _e32, 1.328f, 1.385f);
            v_4 = (_e29 + (0.073f * _e35));
            let _e38 = v_4;
            let _e40 = r_3;
            let _e41 = w_4;
            let _e44 = lane(_e40, _e41, 1.427f, 1.574f);
            v_4 = (_e38 + (0.327f * _e44));
            let _e47 = v_4;
            let _e49 = r_3;
            let _e50 = w_4;
            let _e53 = lane(_e49, _e50, 1.58f, 1.781f);
            v_4 = (_e47 + (0.611f * _e53));
            let _e56 = v_4;
            let _e58 = r_3;
            let _e59 = w_4;
            let _e62 = lane(_e58, _e59, 1.801f, 1.822f);
            v_4 = (_e56 + (0.074f * _e62));
            let _e65 = v_4;
            let _e67 = r_3;
            let _e68 = w_4;
            let _e71 = lane(_e67, _e68, 1.885f, 2.02f);
            v_4 = (_e65 + (0.323f * _e71));
            let _e74 = v_4;
            let _e76 = r_3;
            let _e77 = w_4;
            let _e82 = lane(_e76, (_e77 + 0.045f), 2.032f, 2.146f);
            v_4 = (_e74 + (0.053f * _e82));
            let _e85 = v_4;
            let _e87 = r_3;
            let _e88 = w_4;
            let _e91 = lane(_e87, _e88, 2.162f, 2.173f);
            v_4 = (_e85 + (0.261f * _e91));
            let _e94 = v_4;
            let _e97 = r_3;
            let _e98 = w_4;
            let _e101 = lane(_e97, _e98, 1.667f, 1.688f);
            v_4 = (_e94 * (1f - (0.88f * _e101)));
            let _e105 = v_4;
            let _e108 = r_3;
            let _e109 = w_4;
            let _e112 = lane(_e108, _e109, 1.984f, 1.993f);
            v_4 = (_e105 * (1f - (0.92f * _e112)));
        }
    } else {
        {
            let _e117 = r_3;
            let _e118 = w_4;
            let _e121 = lane(_e117, _e118, 1.176f, 1.185f);
            v_4 = (0.151f * _e121);
            let _e123 = v_4;
            let _e125 = r_3;
            let _e126 = w_4;
            let _e131 = lane(_e125, (_e126 + 0.1f), 1.24f, 1.616f);
            v_4 = (_e123 + (0.056f * _e131));
            let _e134 = v_4;
            let _e136 = r_3;
            let _e137 = w_4;
            let _e140 = lane(_e136, _e137, 1.356f, 1.414f);
            v_4 = (_e134 + (0.112f * _e140));
            let _e143 = v_4;
            let _e145 = r_3;
            let _e146 = w_4;
            let _e149 = lane(_e145, _e146, 1.538f, 1.628f);
            v_4 = (_e143 + (0.22f * _e149));
            let _e152 = v_4;
            let _e154 = r_3;
            let _e155 = w_4;
            let _e158 = lane(_e154, _e155, 1.664f, 1.788f);
            v_4 = (_e152 + (0.62f * _e158));
            let _e161 = v_4;
            let _e163 = r_3;
            let _e164 = w_4;
            let _e167 = lane(_e163, _e164, 1.839f, 1.964f);
            v_4 = (_e161 + (0.227f * _e167));
            let _e170 = v_4;
            let _e172 = r_3;
            let _e173 = w_4;
            let _e176 = lane(_e172, _e173, 2.118f, 2.133f);
            v_4 = (_e170 + (0.16f * _e176));
            let _e179 = v_4;
            let _e181 = r_3;
            let _e182 = w_4;
            let _e187 = lane(_e181, (_e182 + 0.022f), 2.14f, 2.202f);
            v_4 = (_e179 + (0.041f * _e187));
            let _e190 = v_4;
            let _e193 = r_3;
            let _e194 = w_4;
            let _e197 = lane(_e193, _e194, 1.729f, 1.735f);
            v_4 = (_e190 * (1f - (0.78f * _e197)));
            let _e201 = v_4;
            let _e204 = r_3;
            let _e205 = w_4;
            let _e208 = lane(_e204, _e205, 1.914f, 1.925f);
            v_4 = (_e201 * (1f - (0.87f * _e208)));
        }
    }
    let _e213 = r_3;
    let _e214 = w_4;
    let _e216 = ridge(_e213, _e214, 34f);
    let _e219 = r_3;
    let _e220 = w_4;
    let _e222 = ridge(_e219, _e220, 91f);
    let _e226 = r_3;
    let _e227 = w_4;
    let _e229 = ridge(_e226, _e227, 217f);
    strata = (((1.17f * _e216) + (1.72f * _e222)) + (1.48f * _e229));
    let _e233 = strata;
    let _e235 = r_3;
    let _e236 = w_4;
    let _e238 = ridge(_e235, _e236, 629f);
    let _e241 = r_3;
    let _e242 = w_4;
    let _e244 = ridge(_e241, _e242, 1755f);
    strata = (_e233 + ((1.43f * _e238) + (1.15f * _e244)));
    let _e249 = v_4;
    let _e250 = strata;
    return max(0f, (_e249 * exp2(_e250)));
}

fn ringPlane(origin: vec3<f32>, dir_2: vec3<f32>, axis: vec3<f32>) -> f32 {
    var origin_1: vec3<f32>;
    var dir_3: vec3<f32>;
    var axis_1: vec3<f32>;
    var k_2: f32;

    origin_1 = origin;
    dir_3 = dir_2;
    axis_1 = axis;
    let _e15 = dir_3;
    let _e16 = axis_1;
    k_2 = dot(_e15, _e16);
    let _e19 = k_2;
    if (abs(_e19) < 0.0001f) {
        {
            return -1f;
        }
    }
    let _e25 = origin_1;
    let _e26 = axis_1;
    let _e29 = k_2;
    return (-(dot(_e25, _e26)) / _e29);
}

fn belts(x_6: vec3<f32>, dir_4: vec3<f32>, axis_2: vec3<f32>, sun: vec3<f32>, body_2: f32, px: f32) -> vec4<f32> {
    var x_7: vec3<f32>;
    var dir_5: vec3<f32>;
    var axis_3: vec3<f32>;
    var sun_1: vec3<f32>;
    var body_3: f32;
    var px_1: f32;
    var r_4: f32;
    var d: f32;
    var w_5: f32;
    var depth: f32;
    var transmission: f32;
    var shadow: f32;
    var lit: f32;
    var hue: f32;
    var silicate: vec3<f32>;
    var crystals: vec3<f32>;
    var material: vec3<f32>;
    var grain: f32;
    var diffuse: f32;
    var scatter: f32;
    var c_1: vec3<f32>;
    var face: f32;

    x_7 = x_6;
    dir_5 = dir_4;
    axis_3 = axis_2;
    sun_1 = sun;
    body_3 = body_2;
    px_1 = px;
    let _e21 = x_7;
    r_4 = length(_e21);
    let _e24 = r_4;
    let _e27 = r_4;
    if ((_e24 < 1.035f) || (_e27 > 2.24f)) {
        {
            return vec4(0f);
        }
    }
    let _e34 = dir_5;
    let _e35 = axis_3;
    d = max(0.00001f, abs(dot(_e34, _e35)));
    let _e41 = px_1;
    let _e44 = x_7;
    let _e45 = dir_5;
    let _e47 = r_4;
    let _e48 = d;
    let _e51 = sq((dot(_e44, _e45) / (_e47 * _e48)));
    w_5 = clamp(((0.64f * _e41) * sqrt((1f + _e51))), 0.00043f, 0.051f);
    let _e59 = r_4;
    let _e60 = w_5;
    let _e61 = body_3;
    let _e62 = radial(_e59, _e60, _e61);
    depth = _e62;
    let _e64 = depth;
    let _e67 = d;
    transmission = exp((-(_e64) / max(0.026f, _e67)));
    let _e72 = x_7;
    let _e73 = sun_1;
    let _e74 = x_7;
    let _e75 = sun_1;
    shadow = length((_e72 - (_e73 * min(dot(_e74, _e75), 0f))));
    let _e85 = shadow;
    lit = smoothstep(0.974f, 1.026f, _e85);
    let _e90 = r_4;
    let _e91 = w_5;
    let _e93 = ridge(_e90, _e91, 10f);
    let _e97 = r_4;
    let _e98 = w_5;
    let _e100 = ridge(_e97, _e98, 79f);
    let _e103 = unit(((0.52f + (0.96f * _e93)) + (0.58f * _e100)));
    hue = _e103;
    let _e113 = hue;
    silicate = mix(vec3<f32>(0.82f, 0.454f, 0.332f), vec3<f32>(1f, 0.912f, 0.856f), vec3(_e113));
    let _e125 = hue;
    crystals = mix(vec3<f32>(0.273f, 0.397f, 0.86f), vec3<f32>(0.765f, 0.942f, 1f), vec3(_e125));
    let _e129 = silicate;
    let _e130 = crystals;
    let _e131 = body_3;
    material = mix(_e129, _e130, vec3(_e131));
    let _e135 = x_7;
    let _e139 = dust((_e135.xz * 568f));
    grain = _e139;
    let _e143 = depth;
    diffuse = (0.17f + (0.68f * sqrt(_e143)));
    let _e150 = dir_5;
    let _e151 = sun_1;
    let _e153 = dir_5;
    let _e154 = sun_1;
    scatter = (0.104f / (0.092f + dot((_e150 - _e151), (_e153 - _e154))));
    let _e160 = material;
    let _e161 = diffuse;
    let _e163 = lit;
    let _e166 = scatter;
    let _e169 = grain;
    c_1 = (((_e160 * _e161) * _e163) * ((0.94f + _e166) + (0.21f * _e169)));
    let _e174 = c_1;
    let _e183 = body_3;
    let _e188 = depth;
    c_1 = (_e174 + (mix(vec3<f32>(0.088f, 0.048f, 0.069f), vec3<f32>(0.027f, 0.043f, 0.099f), vec3(_e183)) * (0.45f + (0.64f * _e188))));
    let _e194 = px_1;
    let _e197 = px_1;
    let _e199 = d;
    face = smoothstep((0.42f * _e194), (2.5f * _e197), _e199);
    let _e202 = c_1;
    let _e204 = transmission;
    let _e206 = face;
    return vec4<f32>(_e202.x, _e202.y, _e202.z, ((1f - _e204) * _e206));
}

fn eddy(p_8: vec2<f32>, center: vec2<f32>, radius: vec2<f32>, strength: f32) -> vec2<f32> {
    var p_9: vec2<f32>;
    var center_1: vec2<f32>;
    var radius_1: vec2<f32>;
    var strength_1: f32;
    var u_1: vec2<f32>;

    p_9 = p_8;
    center_1 = center;
    radius_1 = radius;
    strength_1 = strength;
    let _e17 = p_9;
    let _e18 = center_1;
    let _e20 = radius_1;
    u_1 = ((_e17 - _e18) / _e20);
    let _e23 = center_1;
    let _e24 = u_1;
    let _e25 = strength_1;
    let _e26 = u_1;
    let _e27 = u_1;
    let _e32 = twist(_e24, (_e25 * exp(-(dot(_e26, _e27)))));
    let _e33 = radius_1;
    return (_e23 + (_e32 * _e33));
}

fn nacre(p_10: vec2<f32>, t: f32) -> vec3<f32> {
    var p_11: vec2<f32>;
    var t_1: f32;
    var q_1: vec2<f32>;
    var storm: f32;
    var front: f32;
    var veil: f32;
    var y: f32;
    var tide: f32;
    var c_2: vec3<f32>;

    p_11 = p_10;
    t_1 = t;
    let _e13 = p_11;
    let _e15 = t_1;
    let _e21 = p_11;
    q_1 = (_e13 + vec2<f32>(((0.31f * sin((_e15 * 0.22f))) + (0.036f * sin((_e21.y * 31f)))), 0f));
    let _e32 = q_1;
    let _e43 = t_1;
    let _e48 = eddy(_e32, vec2<f32>(0.48f, 0.445f), vec2<f32>(0.31f, 0.158f), (-4.8f + (0.61f * sin((0.31f * _e43)))));
    q_1 = _e48;
    let _e49 = q_1;
    let _e58 = eddy(_e49, vec2<f32>(-0.35f, 0.13f), vec2<f32>(0.25f, 0.083f), 4.62f);
    q_1 = _e58;
    let _e59 = q_1;
    let _e68 = eddy(_e59, vec2<f32>(0.96f, -0.135f), vec2<f32>(0.22f, 0.116f), 4.47f);
    q_1 = _e68;
    let _e69 = q_1;
    let _e79 = eddy(_e69, vec2<f32>(0.04f, -0.322f), vec2<f32>(0.48f, 0.148f), -5.32f);
    q_1 = _e79;
    let _e80 = q_1;
    let _e85 = fBm((_e80 * vec2<f32>(7.9f, 14.2f)));
    storm = _e85;
    let _e87 = q_1;
    let _e92 = storm;
    let _e97 = fBm(((_e87 * vec2<f32>(19f, 51f)) + vec2((_e92 * 1.76f))));
    front = _e97;
    let _e99 = q_1;
    let _e105 = front;
    let _e108 = storm;
    let _e113 = fBm(((_e99 * vec2<f32>(56f, 138f)) + vec2(((2.6f * _e105) + (1.21f * _e108)))));
    veil = _e113;
    let _e115 = q_1;
    let _e118 = storm;
    let _e122 = front;
    let _e126 = veil;
    y = (((_e115.y + (0.062f * _e118)) + (0.028f * _e122)) + (0.012f * _e126));
    let _e133 = y;
    let _e142 = y;
    tide = ((0.48f + (0.174f * sin(((17f * _e133) - 1.35f)))) + (0.085f * cos(((38f * _e142) + 0.4f))));
    let _e150 = tide;
    let _e153 = y;
    let _e156 = dust(vec2<f32>(4.1f, (21f * _e153)));
    let _e161 = y;
    let _e164 = dust(vec2<f32>(8.5f, (132f * _e161)));
    tide = (_e150 + ((_e156 * 0.39f) + (_e164 * 0.29f)));
    let _e169 = tide;
    let _e171 = front;
    let _e174 = veil;
    let _e178 = storm;
    tide = (_e169 + (((0.16f * _e171) + (0.188f * _e174)) + (0.24f * _e178)));
    let _e192 = tide;
    c_2 = mix(vec3<f32>(0.182f, 0.032f, 0.07f), vec3<f32>(1f, 0.351f, 0.287f), vec3(smoothstep(0.05f, 0.49f, _e192)));
    let _e197 = c_2;
    let _e204 = tide;
    c_2 = mix(_e197, vec3<f32>(1f, 0.896f, 0.768f), vec3(smoothstep(0.47f, 0.735f, _e204)));
    let _e208 = c_2;
    let _e215 = y;
    let _e218 = front;
    c_2 = mix(_e208, vec3<f32>(0.36f, 0.63f, 0.82f), vec3((smoothstep(0.52f, 0.95f, (abs(_e215) + (0.135f * _e218))) * 0.85f)));
    let _e226 = c_2;
    let _e228 = front;
    let _e231 = veil;
    let _e235 = storm;
    return (_e226 * exp2((((0.172f * _e228) + (0.243f * _e231)) + (0.302f * _e235))));
}

fn tempest(p_12: vec2<f32>, t_2: f32) -> vec3<f32> {
    var p_13: vec2<f32>;
    var t_3: f32;
    var q_2: vec2<f32>;
    var flow: f32;
    var storm_1: f32;
    var lat: f32;
    var v_5: f32;
    var a_6: vec3<f32>;
    var b_4: vec3<f32>;

    p_13 = p_12;
    t_3 = t_2;
    let _e13 = p_13;
    let _e16 = t_3;
    q_2 = (_e13 + vec2<f32>((0.41f * cos((0.21f * _e16))), 0f));
    let _e24 = q_2;
    let _e33 = eddy(_e24, vec2<f32>(0.4f, 0.15f), vec2<f32>(0.23f, 0.16f), -5.32f);
    q_2 = _e33;
    let _e34 = q_2;
    let _e39 = fBm((_e34 * vec2<f32>(9f, 31f)));
    flow = _e39;
    let _e41 = q_2;
    let _e47 = flow;
    let _e51 = fBm(((_e41 * vec2<f32>(20f, 48f)) + vec2((1.81f * _e47))));
    storm_1 = _e51;
    let _e53 = q_2;
    let _e56 = flow;
    let _e60 = storm_1;
    lat = ((_e53.y + (0.034f * _e56)) + (0.011f * _e60));
    let _e66 = flow;
    let _e70 = storm_1;
    let _e75 = lat;
    let _e82 = lat;
    v_5 = ((((0.48f + (0.21f * _e66)) + (0.16f * _e70)) + (0.15f * sin((35.7f * _e75)))) + (0.106f * cos((78f * _e82))));
    let _e98 = v_5;
    a_6 = mix(vec3<f32>(0.029f, 0.017f, 0.111f), vec3<f32>(0.161f, 0.08f, 0.592f), vec3(smoothstep(0.168f, 0.77f, _e98)));
    let _e113 = v_5;
    b_4 = mix(vec3<f32>(0.033f, 0.089f, 0.648f), vec3<f32>(0.282f, 0.552f, 0.996f), vec3(smoothstep(0.18f, 0.85f, _e113)));
    let _e118 = a_6;
    let _e119 = b_4;
    let _e122 = lat;
    return mix(_e118, _e119, vec3(smoothstep(0f, 0.7f, abs(_e122))));
}

fn sphere(n_2: vec3<f32>, axis_4: vec3<f32>, rd: vec3<f32>, sun_2: vec3<f32>, body_4: f32, t_4: f32) -> vec3<f32> {
    var n_3: vec3<f32>;
    var axis_5: vec3<f32>;
    var rd_1: vec3<f32>;
    var sun_3: vec3<f32>;
    var body_5: f32;
    var t_5: f32;
    var right: vec3<f32>;
    var pole: vec3<f32>;
    var lat_1: f32;
    var lon: f32;
    var p_14: vec2<f32>;
    var albedo: vec3<f32> = vec3(0f);
    var mu: f32;
    var view: f32;
    var cap: vec2<f32>;
    var vortex: f32;
    var layers: f32;
    var frost: vec3<f32>;
    var jet: f32;
    var shadow_1: f32 = 1f;
    var dr: f32;
    var r_5: f32;
    var bounce: vec3<f32>;
    var lambert: f32;
    var c_3: vec3<f32>;
    var rim: vec3<f32>;
    var flame: f32;
    var arc: f32;
    var fold: f32;

    n_3 = n_2;
    axis_5 = axis_4;
    rd_1 = rd;
    sun_3 = sun_2;
    body_5 = body_4;
    t_5 = t_4;
    let _e21 = axis_5;
    right = normalize(cross(_e21, vec3<f32>(0f, 0f, 1f)));
    let _e29 = right;
    let _e30 = axis_5;
    pole = cross(_e29, _e30);
    let _e33 = n_3;
    let _e34 = axis_5;
    lat_1 = dot(_e33, _e34);
    let _e37 = n_3;
    let _e38 = right;
    let _e40 = n_3;
    let _e41 = pole;
    lon = atan2(dot(_e37, _e38), (dot(_e40, _e41) + 0.0000001f));
    let _e47 = lon;
    let _e48 = lat_1;
    p_14 = vec2<f32>(_e47, _e48);
    let _e54 = body_5;
    if (_e54 < 0.5f) {
        {
            let _e57 = p_14;
            let _e58 = t_5;
            let _e59 = nacre(_e57, _e58);
            albedo = _e59;
        }
    } else {
        {
            let _e60 = p_14;
            let _e61 = t_5;
            let _e62 = tempest(_e60, _e61);
            albedo = _e62;
        }
    }
    let _e63 = n_3;
    let _e64 = sun_3;
    mu = dot(_e63, _e64);
    let _e67 = n_3;
    let _e68 = rd_1;
    let _e71 = unit(-(dot(_e67, _e68)));
    view = _e71;
    let _e73 = lat_1;
    if (abs(_e73) > 0.79f) {
        {
            let _e77 = n_3;
            let _e78 = right;
            let _e80 = n_3;
            let _e81 = pole;
            let _e85 = t_5;
            let _e87 = twist(vec2<f32>(dot(_e77, _e78), dot(_e80, _e81)), (0.21f * _e85));
            cap = _e87;
            let _e89 = cap;
            let _e92 = fBm((_e89 * 16f));
            vortex = _e92;
            let _e94 = cap;
            let _e97 = vortex;
            let _e100 = fBm(((_e94 * 39f) + vec2(_e97)));
            layers = _e100;
            let _e110 = body_5;
            frost = mix(vec3<f32>(0.67f, 0.76f, 0.836f), vec3<f32>(0.177f, 0.21f, 0.557f), vec3(_e110));
            let _e115 = vortex;
            let _e118 = layers;
            jet = exp2(((0.57f * _e115) + (0.265f * _e118)));
            let _e123 = albedo;
            let _e124 = frost;
            let _e125 = jet;
            let _e129 = lat_1;
            albedo = mix(_e123, (_e124 * _e125), vec3(smoothstep(0.79f, 0.995f, abs(_e129))));
        }
    }
    let _e136 = n_3;
    let _e137 = sun_3;
    let _e138 = axis_5;
    let _e139 = ringPlane(_e136, _e137, _e138);
    dr = _e139;
    let _e141 = dr;
    let _e144 = dr;
    if ((_e141 > 0f) && (_e144 < 3f)) {
        {
            let _e148 = n_3;
            let _e149 = dr;
            let _e150 = sun_3;
            r_5 = length((_e148 + (_e149 * _e150)));
            let _e155 = r_5;
            let _e157 = body_5;
            let _e158 = radial(_e155, 0.013f, _e157);
            shadow_1 = exp((-(_e158) * 3.62f));
        }
    }
    let _e171 = body_5;
    bounce = mix(vec3<f32>(0.051f, 0.056f, 0.119f), vec3<f32>(0.054f, 0.081f, 0.137f), vec3(_e171));
    let _e175 = bounce;
    let _e180 = lat_1;
    bounce = (_e175 * (0.35f + (1.35f * exp((-4.2f * abs(_e180))))));
    let _e189 = mu;
    let _e199 = mu;
    lambert = ((1.42f * pow(max(0f, (_e189 + 0.026f)), 0.76f)) + (0.11f * exp((-10f * abs(_e199)))));
    let _e206 = albedo;
    let _e207 = lambert;
    let _e208 = shadow_1;
    let _e211 = bounce;
    let _e216 = view;
    c_3 = ((_e206 * (vec3((_e207 * _e208)) + _e211)) * (0.49f + (0.51f * pow(_e216, 0.31f))));
    let _e231 = body_5;
    rim = mix(vec3<f32>(0.68f, 0.32f, 0.418f), vec3<f32>(0.185f, 0.292f, 0.995f), vec3(_e231));
    let _e235 = c_3;
    let _e236 = rim;
    let _e239 = mu;
    let _e242 = unit((_e239 + 0.24f));
    let _e244 = shadow_1;
    let _e249 = view;
    c_3 = (_e235 + ((_e236 * (0.027f + ((1.013f * _e242) * _e244))) * pow((1f - _e249), 3.1f)));
    let _e255 = body_5;
    if (_e255 > 0.5f) {
        {
            let _e258 = lon;
            let _e262 = t_5;
            let _e265 = lat_1;
            let _e269 = fBm(vec2<f32>(((_e258 * 15f) + (0.78f * _e262)), (_e265 * 4f)));
            flame = _e269;
            let _e272 = lat_1;
            let _e275 = flame;
            let _e279 = lon;
            let _e283 = t_5;
            arc = abs((((0.785f - _e272) + (0.031f * _e275)) + (0.037f * sin(((_e279 * 5f) + (0.41f * _e283))))));
            let _e295 = arc;
            let _e303 = arc;
            fold = ((0.15f + (0.8f * exp((-31f * _e295)))) + (1.25f * exp((-121f * _e303))));
            let _e309 = c_3;
            let _e314 = fold;
            let _e318 = arc;
            let _e323 = flame;
            c_3 = (_e309 + (((vec3<f32>(0.08f, 0.307f, 0.83f) * _e314) * exp((-10f * _e318))) * exp2((1.9f * _e323))));
        }
    }
    let _e328 = c_3;
    return _e328;
}

fn globe(sky: vec3<f32>, origin_2: vec3<f32>, dir_6: vec3<f32>, axis_6: vec3<f32>, sun_4: vec3<f32>, body_6: f32, pixel: f32) -> vec3<f32> {
    var sky_1: vec3<f32>;
    var origin_3: vec3<f32>;
    var dir_7: vec3<f32>;
    var axis_7: vec3<f32>;
    var sun_5: vec3<f32>;
    var body_7: f32;
    var pixel_1: f32;
    var m_1: f32;
    var foot: vec3<f32>;
    var b_5: f32;
    var aa: f32;
    var c_4: vec3<f32>;
    var n_4: vec3<f32>;
    var land: vec3<f32>;
    var edge: f32;
    var day: f32;
    var glow_1: vec3<f32>;

    sky_1 = sky;
    origin_3 = origin_2;
    dir_7 = dir_6;
    axis_7 = axis_6;
    sun_5 = sun_4;
    body_7 = body_6;
    pixel_1 = pixel;
    let _e23 = dir_7;
    let _e24 = origin_3;
    m_1 = -(dot(_e23, _e24));
    let _e28 = m_1;
    if (_e28 < 0f) {
        {
            let _e31 = sky_1;
            return _e31;
        }
    }
    let _e32 = origin_3;
    let _e33 = dir_7;
    let _e34 = m_1;
    foot = (_e32 + (_e33 * _e34));
    let _e38 = foot;
    b_5 = length(_e38);
    let _e41 = m_1;
    let _e42 = pixel_1;
    aa = (_e41 * _e42);
    let _e45 = sky_1;
    c_4 = _e45;
    let _e47 = b_5;
    let _e49 = aa;
    if (_e47 < (1f + _e49)) {
        {
            let _e52 = foot;
            let _e53 = dir_7;
            let _e56 = b_5;
            let _e57 = b_5;
            n_4 = normalize((_e52 - (_e53 * sqrt(max(0f, (1f - (_e56 * _e57)))))));
            let _e66 = n_4;
            let _e67 = axis_7;
            let _e68 = dir_7;
            let _e69 = sun_5;
            let _e70 = body_7;
            let _e71 = frame;
            let _e74 = sphere(_e66, _e67, _e68, _e69, _e70, _e71.screen.z);
            land = _e74;
            let _e76 = land;
            let _e77 = sky_1;
            let _e79 = aa;
            let _e82 = aa;
            let _e84 = b_5;
            c_4 = mix(_e76, _e77, vec3(smoothstep((1f - _e79), (1f + _e82), _e84)));
        }
    }
    let _e88 = b_5;
    edge = abs((_e88 - 1f));
    let _e93 = foot;
    let _e95 = b_5;
    let _e99 = sun_5;
    let _e103 = unit((dot((_e93 / vec3(max(0.0001f, _e95))), _e99) + 0.19f));
    day = _e103;
    let _e113 = body_7;
    glow_1 = mix(vec3<f32>(1f, 0.637f, 0.723f), vec3<f32>(0.346f, 0.564f, 1f), vec3(_e113));
    let _e117 = c_4;
    let _e118 = glow_1;
    let _e121 = day;
    let _e127 = edge;
    c_4 = (_e117 + ((_e118 * (0.024f + (2.41f * _e121))) * exp((-176f * _e127))));
    let _e132 = c_4;
    let _e133 = glow_1;
    let _e134 = day;
    let _e135 = sq(_e134);
    let _e141 = edge;
    c_4 = (_e132 + (((_e133 * _e135) * 0.115f) * exp((-18f * _e141))));
    let _e146 = c_4;
    return _e146;
}

fn surfaceDepth(origin_4: vec3<f32>, dir_8: vec3<f32>, radius_2: f32) -> f32 {
    var origin_5: vec3<f32>;
    var dir_9: vec3<f32>;
    var radius_3: f32;
    var m_2: f32;
    var p_15: vec3<f32>;
    var h_2: f32;

    origin_5 = origin_4;
    dir_9 = dir_8;
    radius_3 = radius_2;
    let _e15 = dir_9;
    let _e16 = origin_5;
    m_2 = -(dot(_e15, _e16));
    let _e20 = origin_5;
    let _e21 = dir_9;
    let _e22 = m_2;
    p_15 = (_e20 + (_e21 * _e22));
    let _e26 = radius_3;
    let _e27 = radius_3;
    let _e29 = p_15;
    let _e30 = p_15;
    h_2 = ((_e26 * _e27) - dot(_e29, _e30));
    let _e34 = h_2;
    let _e37 = m_2;
    if ((_e34 < 0f) || (_e37 < 0f)) {
        {
            return 100f;
        }
    }
    let _e42 = m_2;
    let _e43 = h_2;
    return (_e42 - sqrt(_e43));
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var s: f32;
    var az: f32;
    var tilt: f32;
    var eye: vec3<f32>;
    var right_1: vec3<f32>;
    var up: vec3<f32>;
    var ro: vec3<f32>;
    var aspect: f32;
    var portrait: f32;
    var focal: f32;
    var roll: f32;
    var uv: vec2<f32>;
    var q_3: vec2<f32>;
    var dir_10: vec3<f32>;
    var sun_6: vec3<f32>;
    var axisA: vec3<f32>;
    var axisB: vec3<f32>;
    var pixel_2: f32;
    var a_7: vec3<f32>;
    var b_6: vec3<f32>;
    var depthA: f32;
    var depthB: f32;
    var nearest: f32;
    var c_5: vec3<f32> = vec3(0f);
    var planeA: f32;
    var planeB: f32;
    var sheetA: vec4<f32> = vec4(0f);
    var sheetB: vec4<f32> = vec4(0f);

    fragCoord_1 = fragCoord;
    let _e13 = frame;
    s = sin((0.238f * (_e13.pointer.w - 3.5f)));
    let _e23 = s;
    let _e26 = frame;
    az = ((0.084f + (0.189f * _e23)) + _e26.pointer.x);
    let _e33 = s;
    let _e36 = frame;
    tilt = ((0.071f + (0.061f * _e33)) + _e36.pointer.y);
    let _e41 = az;
    let _e43 = tilt;
    let _e46 = tilt;
    let _e48 = az;
    let _e50 = tilt;
    eye = vec3<f32>((sin(_e41) * cos(_e43)), sin(_e46), (cos(_e48) * cos(_e50)));
    let _e55 = az;
    let _e58 = az;
    right_1 = vec3<f32>(cos(_e55), 0f, -(sin(_e58)));
    let _e63 = eye;
    let _e64 = right_1;
    up = cross(_e63, _e64);
    let _e67 = eye;
    let _e70 = s;
    let _e74 = frame;
    let _e79 = unit((_e74.pointer.z * 1.72f));
    ro = ((_e67 * (6.04f - (0.36f * _e70))) + (opal * _e79));
    let _e83 = frame;
    let _e85 = _e83.screen.xy;
    let _e91 = frame;
    let _e93 = _e91.screen.xy;
    aspect = (vec3<f32>(_e85.x, _e85.y, 1f).x / vec3<f32>(_e93.x, _e93.y, 1f).y);
    let _e104 = aspect;
    portrait = (1f - smoothstep(0.56f, 1.31f, _e104));
    let _e110 = portrait;
    let _e113 = frame;
    focal = ((1.615f - (0.713f * _e110)) * exp(_e113.pointer.z));
    let _e121 = s;
    let _e125 = portrait;
    roll = ((0.057f - (0.132f * _e121)) + (1.047f * _e125));
    let _e129 = fragCoord_1;
    let _e131 = frame;
    let _e133 = _e131.screen.xy;
    let _e141 = frame;
    let _e143 = _e141.screen.xy;
    uv = ((_e129 - (0.5f * vec3<f32>(_e133.x, _e133.y, 1f).xy)) / vec2(vec3<f32>(_e143.x, _e143.y, 1f).y));
    let _e152 = uv;
    let _e153 = roll;
    let _e155 = twist(_e152, -(_e153));
    q_3 = _e155;
    let _e157 = q_3;
    let _e159 = right_1;
    let _e161 = q_3;
    let _e163 = up;
    let _e166 = focal;
    let _e167 = eye;
    dir_10 = normalize((((_e157.x * _e159) + (_e161.y * _e163)) - (_e166 * _e167)));
    sun_6 = normalize(vec3<f32>(0.94f, 0.43f, -0.421f));
    axisA = normalize(vec3<f32>(-0.604f, 0.692f, 0.385f));
    axisB = normalize(vec3<f32>(0.39f, 0.91f, 0.272f));
    let _e193 = focal;
    let _e194 = frame;
    let _e196 = _e194.screen.xy;
    pixel_2 = (1f / (_e193 * vec3<f32>(_e196.x, _e196.y, 1f).y));
    let _e205 = ro;
    a_7 = (_e205 - opal);
    let _e208 = ro;
    b_6 = (_e208 - indigo);
    let _e211 = a_7;
    let _e212 = dir_10;
    let _e214 = surfaceDepth(_e211, _e212, 1f);
    depthA = _e214;
    let _e216 = b_6;
    let _e217 = dir_10;
    let _e218 = surfaceDepth(_e216, _e217, outerRadius);
    depthB = _e218;
    let _e220 = depthA;
    let _e221 = depthB;
    nearest = min(_e220, _e221);
    let _e227 = nearest;
    if (_e227 > 90f) {
        {
            let _e230 = dir_10;
            let _e231 = deepField(_e230);
            c_5 = _e231;
        }
    }
    let _e232 = c_5;
    let _e233 = b_6;
    let _e237 = dir_10;
    let _e238 = axisB;
    let _e239 = sun_6;
    let _e241 = pixel_2;
    let _e242 = globe(_e232, (_e233 / vec3(1.48f)), _e237, _e238, _e239, 1f, _e241);
    c_5 = _e242;
    let _e243 = c_5;
    let _e244 = a_7;
    let _e245 = dir_10;
    let _e246 = axisA;
    let _e247 = sun_6;
    let _e249 = pixel_2;
    let _e250 = globe(_e243, _e244, _e245, _e246, _e247, 0f, _e249);
    c_5 = _e250;
    let _e251 = a_7;
    let _e252 = dir_10;
    let _e253 = axisA;
    let _e254 = ringPlane(_e251, _e252, _e253);
    planeA = _e254;
    let _e256 = b_6;
    let _e257 = dir_10;
    let _e258 = axisB;
    let _e259 = ringPlane(_e256, _e257, _e258);
    planeB = _e259;
    let _e267 = planeA;
    let _e270 = planeA;
    let _e271 = nearest;
    if ((_e267 > 0f) && (_e270 < _e271)) {
        {
            let _e274 = a_7;
            let _e275 = dir_10;
            let _e276 = planeA;
            let _e279 = dir_10;
            let _e280 = axisA;
            let _e281 = sun_6;
            let _e283 = pixel_2;
            let _e284 = planeA;
            let _e286 = belts((_e274 + (_e275 * _e276)), _e279, _e280, _e281, 0f, (_e283 * _e284));
            sheetA = _e286;
        }
    }
    let _e287 = planeB;
    let _e290 = planeB;
    let _e291 = nearest;
    if ((_e287 > 0f) && (_e290 < _e291)) {
        {
            let _e294 = b_6;
            let _e295 = dir_10;
            let _e296 = planeB;
            let _e302 = dir_10;
            let _e303 = axisB;
            let _e304 = sun_6;
            let _e306 = pixel_2;
            let _e307 = planeB;
            let _e310 = belts(((_e294 + (_e295 * _e296)) / vec3(1.48f)), _e302, _e303, _e304, 1f, ((_e306 * _e307) / outerRadius));
            sheetB = _e310;
        }
    }
    let _e311 = planeB;
    let _e312 = planeA;
    if (_e311 < _e312) {
        {
            let _e314 = c_5;
            let _e315 = sheetA;
            let _e317 = sheetA;
            c_5 = mix(_e314, _e315.xyz, vec3(_e317.w));
            let _e321 = c_5;
            let _e322 = sheetB;
            let _e324 = sheetB;
            c_5 = mix(_e321, _e322.xyz, vec3(_e324.w));
        }
    } else {
        {
            let _e328 = c_5;
            let _e329 = sheetB;
            let _e331 = sheetB;
            c_5 = mix(_e328, _e329.xyz, vec3(_e331.w));
            let _e335 = c_5;
            let _e336 = sheetA;
            let _e338 = sheetA;
            c_5 = mix(_e335, _e336.xyz, vec3(_e338.w));
        }
    }
    let _e342 = c_5;
    let _e346 = uv;
    let _e347 = uv;
    c_5 = (_e342 * max(0.35f, (1f - (0.31f * dot(_e346, _e347)))));
    let _e357 = c_5;
    c_5 = pow((vec3(1f) - exp((-1.53f * max(_e357, vec3(0f))))), vec3(0.463f));
    let _e367 = c_5;
    (*fragColor) = vec4<f32>(_e367.x, _e367.y, _e367.z, 1f);
    return;
}

fn main_1() {
    var coord: vec2<f32>;
    var local: vec4<f32>;

    let _e10 = gl_FragCoord_1;
    let _e12 = frame;
    let _e15 = gl_FragCoord_1;
    let _e18 = frame;
    coord = vec2<f32>(_e10.x, ((_e12.screen.y - _e15.y) + _e18.screen.w));
    let _e25 = coord;
    mainImage((&local), _e25);
    let _e28 = local;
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
