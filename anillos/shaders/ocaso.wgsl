struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const amber: vec3<f32> = vec3<f32>(1f, 0.54f, 0.235f);
const ice: vec3<f32> = vec3<f32>(0.198f, 0.414f, 0.87f);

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

fn turn(a: f32) -> mat2x2<f32> {
    var a_1: f32;

    a_1 = a;
    let _e10 = a_1;
    let _e12 = a_1;
    let _e14 = a_1;
    let _e17 = a_1;
    return mat2x2<f32>(vec2<f32>(cos(_e10), sin(_e12)), vec2<f32>(-(sin(_e14)), cos(_e17)));
}

fn seed(c: vec2<i32>) -> f32 {
    var c_1: vec2<i32>;
    var n: u32;

    c_1 = c;
    let _e10 = c_1;
    let _e15 = c_1;
    n = ((u32(_e10.x) * 3259249681u) + (u32(_e15.y) * 1121748277u));
    let _e22 = n;
    let _e23 = n;
    n = ((_e22 ^ (_e23 >> 16u)) * 2246822519u);
    let _e30 = n;
    let _e31 = n;
    n = ((_e30 ^ (_e31 >> 13u)) * 3266489917u);
    let _e38 = n;
    let _e39 = n;
    return (f32((_e38 ^ (_e39 >> 16u))) * 0.00000000023283064f);
}

fn noise2D(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var c_2: vec2<i32>;
    var u: vec2<f32>;

    p_1 = p;
    let _e10 = p_1;
    c_2 = vec2<i32>(floor(_e10));
    let _e18 = p_1;
    u = smoothstep(vec2(0f), vec2(1f), fract(_e18));
    let _e22 = c_2;
    let _e23 = seed(_e22);
    let _e24 = c_2;
    let _e29 = seed((_e24 + vec2<i32>(1i, 0i)));
    let _e30 = u;
    let _e33 = c_2;
    let _e38 = seed((_e33 + vec2<i32>(0i, 1i)));
    let _e39 = c_2;
    let _e43 = seed((_e39 + vec2(1i)));
    let _e44 = u;
    let _e47 = u;
    return (mix(mix(_e23, _e29, _e30.x), mix(_e38, _e43, _e44.x), _e47.y) - 0.5f);
}

fn cloud(p_2: vec2<f32>) -> f32 {
    var p_3: vec2<f32>;
    var v: f32 = 0f;
    var a_2: f32 = 1f;
    var i: i32 = 0i;

    p_3 = p_2;
    loop {
        let _e16 = i;
        if !((_e16 < 5i)) {
            break;
        }
        {
            let _e23 = v;
            let _e24 = a_2;
            let _e25 = p_3;
            let _e26 = noise2D(_e25);
            v = (_e23 + (_e24 * _e26));
            let _e37 = p_3;
            p_3 = ((mat2x2<f32>(vec2<f32>(1.47f, 1.41f), vec2<f32>(-1.41f, 1.47f)) * _e37) + vec2(7.83f));
            let _e42 = a_2;
            a_2 = (_e42 * 0.55f);
        }
        continuing {
            let _e20 = i;
            i = (_e20 + 1i);
        }
    }
    let _e45 = v;
    return _e45;
}

fn field(p_4: vec2<f32>, size: f32, cut: f32) -> vec3<f32> {
    var p_5: vec2<f32>;
    var size_1: f32;
    var cut_1: f32;
    var c_3: vec2<i32>;
    var a_3: f32;
    var v_1: vec2<f32>;
    var q: f32;
    var mag: f32;
    var hue: vec3<f32>;

    p_5 = p_4;
    size_1 = size;
    cut_1 = cut;
    let _e14 = p_5;
    c_3 = vec2<i32>(floor(_e14));
    let _e18 = c_3;
    let _e19 = seed(_e18);
    a_3 = _e19;
    let _e21 = a_3;
    let _e22 = cut_1;
    if (_e21 < _e22) {
        return vec3(0f);
    }
    let _e26 = p_5;
    let _e32 = c_3;
    let _e36 = seed((_e32 + vec2(97i)));
    let _e37 = c_3;
    let _e41 = seed((_e37 - vec2(127i)));
    v_1 = ((fract(_e26) - vec2(0.15f)) - (0.7f * vec2<f32>(_e36, _e41)));
    let _e46 = v_1;
    let _e47 = v_1;
    let _e49 = size_1;
    let _e50 = sq(_e49);
    q = (dot(_e46, _e47) / _e50);
    let _e53 = a_3;
    let _e54 = cut_1;
    let _e57 = cut_1;
    let _e60 = sq(((_e53 - _e54) / (1f - _e57)));
    mag = _e60;
    let _e70 = c_3;
    let _e74 = seed((_e70 + vec2(11i)));
    hue = mix(vec3<f32>(1f, 0.58f, 0.32f), vec3<f32>(0.47f, 0.68f, 1f), vec3(_e74));
    let _e78 = hue;
    let _e79 = q;
    let _e85 = q;
    let _e91 = mag;
    return ((_e78 * (exp(-(_e79)) + (0.062f * exp((-0.062f * _e85))))) * _e91);
}

fn night(rd: vec3<f32>) -> vec3<f32> {
    var rd_1: vec3<f32>;
    var p_6: vec2<f32>;
    var clouds: f32;
    var lat: f32;
    var stars: f32;
    var color: vec3<f32> = vec3<f32>(0.00035f, 0.00081f, 0.0023f);

    rd_1 = rd;
    let _e10 = rd_1;
    p_6 = _e10.xy;
    let _e13 = p_6;
    let _e16 = cloud((_e13 * 13f));
    clouds = _e16;
    let _e18 = p_6;
    let _e21 = p_6;
    let _e28 = clouds;
    lat = abs((((_e18.y + (0.55f * _e21.x)) + 0.36f) + (0.07f * _e28)));
    let _e35 = lat;
    let _e38 = clouds;
    let _e42 = p_6;
    let _e45 = cloud((_e42 * 49f));
    stars = exp((((-10f * _e35) + (3.45f * _e38)) + (1.5f * _e45)));
    let _e55 = color;
    let _e56 = stars;
    let _e65 = lat;
    color = (_e55 + ((_e56 * 0.009f) * mix(vec3<f32>(0.91f, 0.59f, 0.52f), ice, vec3(smoothstep(0.02f, 0.13f, _e65)))));
    let _e71 = color;
    let _e72 = p_6;
    let _e77 = field((_e72 * 204f), 0.079f, 0.914f);
    let _e80 = stars;
    let _e81 = sat(_e80);
    color = (_e71 + (_e77 * (0.05f + (0.15f * _e81))));
    let _e86 = color;
    let _e87 = p_6;
    let _e92 = field((_e87 * 62f), 0.042f, 0.843f);
    color = (_e86 + (_e92 * 0.33f));
    let _e96 = color;
    let _e97 = p_6;
    let _e102 = field((_e97 * 17f), 0.017f, 0.918f);
    color = (_e96 + (_e102 * 1.2f));
    let _e106 = color;
    return _e106;
}

fn grain(x_4: f32, f: f32, w: f32) -> f32 {
    var x_5: f32;
    var f_1: f32;
    var w_1: f32;
    var a_4: f32;
    var k: i32;
    var v_2: f32;

    x_5 = x_4;
    f_1 = f;
    w_1 = w;
    let _e14 = x_5;
    let _e15 = f_1;
    a_4 = (_e14 * _e15);
    let _e18 = a_4;
    k = i32(floor(_e18));
    let _e22 = k;
    let _e25 = seed(vec2<i32>(_e22, 37i));
    let _e26 = k;
    let _e31 = seed(vec2<i32>((_e26 + 1i), 37i));
    let _e34 = a_4;
    v_2 = mix(_e25, _e31, smoothstep(0f, 1f, fract(_e34)));
    let _e39 = v_2;
    let _e45 = f_1;
    let _e46 = w_1;
    return ((_e39 - 0.5f) * (1f - smoothstep(0.22f, 1.55f, (_e45 * _e46))));
}

fn strip(r: f32, c_4: f32, h: f32, w_2: f32) -> f32 {
    var r_1: f32;
    var c_5: f32;
    var h_1: f32;
    var w_3: f32;

    r_1 = r;
    c_5 = c_4;
    h_1 = h;
    w_3 = w_2;
    let _e16 = c_5;
    let _e17 = h_1;
    let _e19 = w_3;
    let _e21 = c_5;
    let _e22 = h_1;
    let _e24 = w_3;
    let _e26 = r_1;
    let _e28 = c_5;
    let _e29 = h_1;
    let _e31 = w_3;
    let _e33 = c_5;
    let _e34 = h_1;
    let _e36 = w_3;
    let _e38 = r_1;
    return (smoothstep(((_e16 - _e17) - _e19), ((_e21 - _e22) + _e24), _e26) - smoothstep(((_e28 + _e29) - _e31), ((_e33 + _e34) + _e36), _e38));
}

fn dust(r_2: f32, w_4: f32) -> f32 {
    var r_3: f32;
    var w_5: f32;
    var d: f32;

    r_3 = r_2;
    w_5 = w_4;
    let _e13 = r_3;
    let _e16 = w_5;
    let _e19 = strip(_e13, 1.274f, 0.151f, (_e16 + 0.093f));
    let _e22 = r_3;
    let _e25 = w_5;
    let _e28 = strip(_e22, 1.414f, 0.053f, (_e25 + 0.002f));
    let _e32 = r_3;
    let _e35 = w_5;
    let _e36 = strip(_e32, 1.657f, 0.162f, _e35);
    let _e40 = r_3;
    let _e43 = w_5;
    let _e44 = strip(_e40, 1.868f, 0.057f, _e43);
    let _e48 = r_3;
    let _e51 = w_5;
    let _e54 = strip(_e48, 2.037f, 0.116f, (_e51 + 0.006f));
    let _e58 = r_3;
    let _e61 = w_5;
    let _e62 = strip(_e58, 2.205f, 0.035f, _e61);
    let _e66 = r_3;
    let _e69 = w_5;
    let _e72 = strip(_e66, 2.39f, 0.106f, (_e69 + 0.091f));
    let _e76 = r_3;
    let _e79 = w_5;
    let _e80 = strip(_e76, 2.296f, 0.0046f, _e79);
    let _e84 = r_3;
    let _e87 = w_5;
    let _e88 = strip(_e84, 2.626f, 0.0065f, _e87);
    d = (((((((((0.045f * _e19) + (0.124f * _e28)) + (0.51f * _e36)) + (0.046f * _e44)) + (0.32f * _e54)) + (0.19f * _e62)) + (0.038f * _e72)) + (0.48f * _e80)) + (0.075f * _e88));
    let _e92 = d;
    let _e95 = r_3;
    let _e98 = w_5;
    let _e99 = strip(_e95, 1.733f, 0.012f, _e98);
    d = (_e92 * (1f - (0.94f * _e99)));
    let _e103 = d;
    let _e106 = r_3;
    let _e109 = w_5;
    let _e110 = strip(_e106, 1.617f, 0.004f, _e109);
    d = (_e103 * (1f - (0.83f * _e110)));
    let _e114 = d;
    let _e117 = r_3;
    let _e120 = w_5;
    let _e121 = strip(_e117, 2.093f, 0.011f, _e120);
    d = (_e114 * (1f - (0.96f * _e121)));
    let _e125 = d;
    let _e126 = r_3;
    let _e128 = w_5;
    let _e129 = grain(_e126, 23f, _e128);
    let _e131 = r_3;
    let _e133 = w_5;
    let _e134 = grain(_e131, 67f, _e133);
    let _e138 = r_3;
    let _e140 = w_5;
    let _e141 = grain(_e138, 174f, _e140);
    let _e145 = r_3;
    let _e147 = w_5;
    let _e148 = grain(_e145, 484f, _e147);
    let _e152 = r_3;
    let _e154 = w_5;
    let _e155 = grain(_e152, 1398f, _e154);
    return (_e125 * exp2(((((_e129 + (1.64f * _e134)) + (1.76f * _e141)) + (1.6f * _e148)) + (1.25f * _e155))));
}

fn rings(p_7: vec3<f32>, rd_2: vec3<f32>, sun: vec3<f32>, r_4: f32, w_6: f32) -> vec4<f32> {
    var p_8: vec3<f32>;
    var rd_3: vec3<f32>;
    var sun_1: vec3<f32>;
    var r_5: f32;
    var w_7: f32;
    var d_1: f32;
    var nearSide: f32;
    var b: f32;
    var s: f32;
    var fleck: f32;
    var hue_1: vec3<f32>;
    var phase: f32;
    var lit: vec3<f32>;
    var dark: vec3<f32>;
    var c_6: vec3<f32>;
    var a_5: f32;

    p_8 = p_7;
    rd_3 = rd_2;
    sun_1 = sun;
    r_5 = r_4;
    w_7 = w_6;
    let _e18 = r_5;
    let _e19 = w_7;
    let _e20 = dust(_e18, _e19);
    d_1 = _e20;
    let _e23 = sun_1;
    let _e24 = p_8;
    nearSide = max(0f, -(dot(_e23, _e24)));
    let _e29 = p_8;
    let _e30 = sun_1;
    let _e31 = nearSide;
    b = length((_e29 + (_e30 * _e31)));
    let _e38 = b;
    s = smoothstep(0.97f, 1.04f, _e38);
    let _e43 = p_8;
    let _e47 = noise2D((_e43.xz * 700f));
    fleck = (1f + (0.34f * _e47));
    let _e60 = r_5;
    let _e62 = w_7;
    let _e63 = grain(_e60, 16f, _e62);
    let _e66 = r_5;
    let _e68 = w_7;
    let _e69 = grain(_e66, 99f, _e68);
    let _e72 = sat(((0.39f + _e63) + (0.57f * _e69)));
    hue_1 = mix(vec3<f32>(0.73f, 0.243f, 0.108f), vec3<f32>(1f, 0.844f, 0.62f), vec3(_e72));
    let _e79 = rd_3;
    let _e80 = sun_1;
    let _e82 = rd_3;
    let _e83 = sun_1;
    phase = (0.37f + (0.121f / (0.047f + dot((_e79 - _e80), (_e82 - _e83)))));
    let _e90 = hue_1;
    let _e91 = phase;
    let _e95 = d_1;
    lit = ((_e90 * _e91) * (0.23f + (0.71f * sqrt(_e95))));
    let _e106 = d_1;
    dark = (vec3<f32>(0.044f, 0.061f, 0.101f) * (0.42f + sqrt(_e106)));
    let _e111 = dark;
    let _e112 = lit;
    let _e113 = s;
    let _e116 = hue_1;
    let _e119 = b;
    c_6 = (mix(_e111, _e112, vec3(_e113)) + ((_e116 * 0.056f) * exp((-(abs((_e119 - 1f))) * 10f))));
    let _e133 = d_1;
    let _e136 = rd_3;
    a_5 = (1f - exp(((-1.33f * _e133) / max(0.04f, abs(_e136.y)))));
    let _e144 = c_6;
    let _e145 = fleck;
    let _e146 = (_e144 * _e145);
    let _e147 = a_5;
    return vec4<f32>(_e146.x, _e146.y, _e146.z, _e147);
}

fn spiral(p_9: vec2<f32>, center: vec2<f32>, extent: vec2<f32>, angle: f32) -> vec2<f32> {
    var p_10: vec2<f32>;
    var center_1: vec2<f32>;
    var extent_1: vec2<f32>;
    var angle_1: f32;
    var u_1: vec2<f32>;

    p_10 = p_9;
    center_1 = center;
    extent_1 = extent;
    angle_1 = angle;
    let _e16 = p_10;
    let _e17 = center_1;
    let _e19 = extent_1;
    u_1 = ((_e16 - _e17) / _e19);
    let _e22 = center_1;
    let _e23 = extent_1;
    let _e24 = angle_1;
    let _e25 = u_1;
    let _e26 = u_1;
    let _e31 = turn((_e24 * exp(-(dot(_e25, _e26)))));
    let _e32 = u_1;
    return (_e22 + (_e23 * (_e31 * _e32)));
}

fn weather(p_11: vec2<f32>, t: f32) -> vec3<f32> {
    var p_12: vec2<f32>;
    var t_1: f32;
    var turbulence: f32;
    var wisps: f32;
    var y: f32;
    var f_2: f32;

    p_12 = p_11;
    t_1 = t;
    let _e12 = p_12;
    let _e22 = t_1;
    let _e28 = spiral(_e12, vec2<f32>(-0.54f, 0.43f), vec2<f32>(0.32f, 0.133f), (4.91f + (0.78f * sin((_e22 * 0.49f)))));
    p_12 = _e28;
    let _e29 = p_12;
    let _e38 = spiral(_e29, vec2<f32>(0.18f, 0.17f), vec2<f32>(0.21f, 0.099f), -4.52f);
    p_12 = _e38;
    let _e39 = p_12;
    let _e49 = spiral(_e39, vec2<f32>(-0.65f, -0.23f), vec2<f32>(0.13f, 0.068f), 3.57f);
    p_12 = _e49;
    let _e50 = p_12;
    let _e55 = cloud((_e50 * vec2<f32>(12f, 22f)));
    turbulence = _e55;
    let _e57 = p_12;
    let _e62 = turbulence;
    let _e67 = cloud(((_e57 * vec2<f32>(29f, 84f)) + vec2((_e62 * 2.1f))));
    wisps = _e67;
    let _e69 = p_12;
    let _e72 = turbulence;
    let _e76 = wisps;
    y = ((_e69.y + (0.042f * _e72)) + (0.013f * _e76));
    let _e83 = y;
    let _e90 = y;
    f_2 = ((0.52f + (0.15f * sin((27f * _e83)))) + (0.14f * cos((40f * _e90))));
    let _e96 = f_2;
    let _e99 = y;
    let _e103 = noise2D(vec2<f32>(17.2f, (_e99 * 35f)));
    let _e107 = y;
    let _e111 = noise2D(vec2<f32>(52.1f, (_e107 * 163f)));
    f_2 = (_e96 + ((0.55f * _e103) + (0.29f * _e111)));
    let _e115 = f_2;
    let _e117 = turbulence;
    let _e120 = wisps;
    f_2 = (_e115 + ((0.21f * _e117) + (0.22f * _e120)));
    let _e132 = f_2;
    let _e133 = sat(_e132);
    let _e138 = f_2;
    return (mix(vec3<f32>(0.14f, 0.09f, 0.14f), vec3<f32>(0.97f, 0.79f, 0.68f), vec3(_e133)) * (0.78f + (0.55f * _e138)));
}

fn giant(n_1: vec3<f32>, sun_2: vec3<f32>, rd_4: vec3<f32>, t_2: f32) -> vec3<f32> {
    var n_2: vec3<f32>;
    var sun_3: vec3<f32>;
    var rd_5: vec3<f32>;
    var t_3: f32;
    var mu: f32;
    var face: f32;
    var u_2: f32;
    var p_13: vec2<f32>;
    var albedo: vec3<f32>;
    var back: vec3<f32>;
    var shade: f32 = 1f;
    var r_6: f32;
    var twilight: vec3<f32>;
    var sunlit: vec3<f32>;
    var c_7: vec3<f32>;
    var spot: vec2<f32>;
    var halo: f32;
    var pulse: f32;

    n_2 = n_1;
    sun_3 = sun_2;
    rd_5 = rd_4;
    t_3 = t_2;
    let _e16 = sun_3;
    let _e17 = n_2;
    mu = dot(_e16, _e17);
    let _e20 = n_2;
    let _e21 = rd_5;
    let _e24 = sat(-(dot(_e20, _e21)));
    face = _e24;
    let _e26 = n_2;
    let _e29 = n_2;
    let _e35 = t_3;
    let _e40 = n_2;
    let _e44 = t_3;
    u_2 = ((atan2(-(_e26.x), (_e29.z + 0.00000001f)) + (0.043f * _e35)) + (0.029f * sin(((22f * _e40.y) + (0.31f * _e44)))));
    let _e51 = u_2;
    let _e53 = (_e51 + 3.1415927f);
    u_2 = ((_e53 - (floor((_e53 / 6.2831855f)) * 6.2831855f)) - 3.1415927f);
    let _e61 = u_2;
    let _e62 = n_2;
    p_13 = vec2<f32>(_e61, _e62.y);
    let _e66 = p_13;
    let _e67 = t_3;
    let _e68 = weather(_e66, _e67);
    albedo = _e68;
    let _e70 = u_2;
    if (abs(_e70) > 2.8f) {
        {
            let _e74 = u_2;
            let _e75 = u_2;
            let _e80 = n_2;
            let _e83 = t_3;
            let _e84 = weather(vec2<f32>((_e74 - (sign(_e75) * 6.2831855f)), _e80.y), _e83);
            back = _e84;
            let _e86 = albedo;
            let _e87 = back;
            let _e91 = u_2;
            albedo = mix(_e86, _e87, vec3((0.5f * smoothstep(2.8f, 3.1415927f, abs(_e91)))));
        }
    }
    let _e99 = n_2;
    let _e103 = mu;
    if ((_e99.y > 0f) && (_e103 > -0.12f)) {
        {
            let _e108 = n_2;
            let _e109 = sun_3;
            let _e110 = n_2;
            let _e112 = sun_3;
            r_6 = length((_e108 - (_e109 * (_e110.y / _e112.y))));
            let _e119 = r_6;
            let _e121 = dust(_e119, 0.021f);
            shade = exp((-(_e121) * 4.6f));
        }
    }
    let _e134 = n_2;
    twilight = (vec3<f32>(0.009f, 0.018f, 0.044f) * (0.28f + (3.15f * exp((-4.5f * abs(_e134.y))))));
    let _e143 = twilight;
    let _e154 = face;
    let _e156 = sat((1f - _e154));
    let _e160 = n_2;
    let _e162 = sat(_e160.x);
    twilight = (_e143 + ((vec3<f32>(0.019404f, 0.040572f, 0.08526f) * _e156) * (0.22f + (0.78f * _e162))));
    let _e169 = mu;
    let _e175 = mu;
    let _e184 = mu;
    let _e191 = shade;
    sunlit = ((amber * (((3.7f * max(0f, _e169)) + (0.21f * exp((-7f * abs(_e175))))) + (0.62f * exp((-23f * abs(_e184)))))) * _e191);
    let _e194 = sunlit;
    let _e195 = twilight;
    let _e197 = albedo;
    let _e201 = face;
    c_7 = (((_e194 + _e195) * _e197) * (0.66f + (0.34f * sqrt(_e201))));
    let _e207 = c_7;
    let _e210 = face;
    let _e212 = sq((1f - _e210));
    let _e217 = mu;
    c_7 = (_e207 + (ice * ((0.065f * _e212) + (0.03f * exp((-4.5f * abs(_e217)))))));
    let _e225 = p_13;
    spot = (_e225 - vec2<f32>(0.255f, 0.138f));
    let _e231 = spot;
    halo = exp((-(length((_e231 * vec2<f32>(0.8f, 1.23f)))) * 13f));
    let _e243 = t_3;
    let _e255 = t_3;
    let _e258 = sq(sin((22f * _e255)));
    pulse = (pow(max(0f, cos(((_e243 * 1.58f) - 1.97f))), 16f) * (0.45f + (0.54f * _e258)));
    let _e263 = c_7;
    let _e268 = pulse;
    let _e270 = halo;
    let _e273 = albedo;
    c_7 = (_e263 + (((vec3<f32>(0.2f, 0.52f, 1f) * _e268) * _e270) * ((0.8f * _e273) + vec3(0.055f))));
    let _e280 = c_7;
    return _e280;
}

fn rock(n_3: vec3<f32>, sun_4: vec3<f32>, rd_6: vec3<f32>, pos: vec3<f32>) -> vec3<f32> {
    var n_4: vec3<f32>;
    var sun_5: vec3<f32>;
    var rd_7: vec3<f32>;
    var pos_1: vec3<f32>;
    var p_14: vec2<f32>;
    var craters: f32;
    var m: f32;
    var limb: f32;
    var ambient: vec3<f32>;
    var reflected: vec3<f32>;

    n_4 = n_3;
    sun_5 = sun_4;
    rd_7 = rd_6;
    pos_1 = pos;
    let _e16 = n_4;
    let _e18 = n_4;
    let _e21 = n_4;
    p_14 = (vec2<f32>(atan2(_e16.x, _e18.z), _e21.y) * 7f);
    let _e27 = p_14;
    let _e28 = cloud(_e27);
    let _e30 = p_14;
    let _e33 = cloud((_e30 * 3.7f));
    craters = (_e28 + (0.54f * _e33));
    let _e37 = n_4;
    let _e38 = sun_5;
    let _e41 = craters;
    m = (dot(_e37, _e38) + (0.064f * _e41));
    let _e46 = n_4;
    let _e47 = rd_7;
    let _e50 = sat((1f + dot(_e46, _e47)));
    limb = _e50;
    let _e62 = n_4;
    let _e63 = pos_1;
    let _e67 = sat(dot(_e62, -(normalize(_e63))));
    ambient = (vec3(0.003f) + (vec3<f32>(0.009306f, 0.019458f, 0.040889997f) * _e67));
    let _e73 = m;
    let _e80 = limb;
    let _e84 = m;
    let _e87 = sat((_e84 + 0.3f));
    reflected = (amber * ((pow(max(0f, _e73), 0.69f) * 1.78f) + ((0.56f * pow(_e80, 4f)) * _e87)));
    let _e92 = ambient;
    let _e93 = reflected;
    let _e96 = craters;
    return ((_e92 + _e93) * exp2((1.65f * _e96)));
}

fn glint(p_15: vec2<f32>, visible: f32) -> vec3<f32> {
    var p_16: vec2<f32>;
    var visible_1: f32;
    var r_7: f32;
    var star: f32;
    var a_6: f32;
    var ray: f32;
    var streak: f32;
    var beam: f32;
    var c_8: vec3<f32>;

    p_16 = p_15;
    visible_1 = visible;
    let _e12 = p_16;
    r_7 = length(_e12);
    let _e16 = r_7;
    let _e17 = sq(_e16);
    star = (0.00079f / (_e17 + 0.000076f));
    let _e22 = p_16;
    let _e24 = p_16;
    a_6 = atan2(_e22.y, (_e24.x + 0.00000001f));
    let _e31 = a_6;
    let _e39 = r_7;
    ray = (pow(abs(cos(((3f * _e31) + 0.68f))), 65f) * exp((-(_e39) * 14f)));
    let _e46 = p_16;
    let _e52 = r_7;
    streak = exp(((-(abs(_e46.y)) * 650f) - (_e52 * 2.9f)));
    let _e59 = p_16;
    let _e61 = r_7;
    let _e66 = noise2D(((92f * _e59) / vec2(max(_e61, 0.0001f))));
    beam = _e66;
    let _e72 = star;
    let _e74 = ray;
    let _e78 = streak;
    c_8 = (vec3<f32>(1f, 0.865f, 0.67f) * ((_e72 + (0.32f * _e74)) + (0.085f * _e78)));
    let _e83 = c_8;
    let _e85 = r_7;
    let _e92 = r_7;
    let _e100 = beam;
    c_8 = (_e83 + (amber * ((0.34f * exp((-(_e85) * 9.2f))) + ((1.23f * exp((-(_e92) * 22f))) * (1f + (0.63f * _e100))))));
    let _e107 = visible_1;
    let _e108 = c_8;
    return (_e107 * _e108);
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var t_4: f32;
    var s_1: f32;
    var azimuth: f32;
    var elevation: f32;
    var roll: f32;
    var sun_6: vec3<f32>;
    var eye: vec3<f32>;
    var right: vec3<f32>;
    var up: vec3<f32>;
    var ro: vec3<f32>;
    var focal: f32;
    var uv: vec2<f32>;
    var center_2: vec2<f32>;
    var q_1: vec2<f32>;
    var rd_8: vec3<f32>;
    var solar: vec2<f32>;
    var light: f32;
    var visible_2: f32;
    var pixel: f32;
    var m_1: f32;
    var tangent: vec3<f32>;
    var b_1: f32;
    var aa: f32;
    var depth: f32;
    var plane: f32;
    var rp: vec3<f32>;
    var r_8: f32;
    var w_8: f32;
    var hit: f32;
    var c_9: vec3<f32> = vec3(0f);
    var n_5: vec3<f32>;
    var day: f32;
    var limb_1: f32;
    var haze: vec3<f32>;
    var corona: f32;
    var dustSheet: vec4<f32>;
    var local: f32;
    var coverage: f32;
    var moon: vec3<f32>;
    var rel: vec3<f32>;
    var nearMoon: f32;
    var foot: vec3<f32>;
    var d_2: f32;
    var radius: f32 = 0.156f;
    var n_6: vec3<f32>;

    fragCoord_1 = fragCoord;
    let _e11 = frame;
    t_4 = _e11.screen.z;
    let _e17 = frame;
    s_1 = (0.5f + (0.612f * sin(((_e17.pointer.w - 3.5f) * 0.27f))));
    let _e30 = s_1;
    let _e34 = frame;
    azimuth = ((0.098f + (0.138f * _e30)) + (0.63f * _e34.pointer.x));
    let _e43 = s_1;
    let _e47 = frame;
    elevation = max(0.06f, ((0.226f + (0.038f * _e43)) + (0.61f * _e47.pointer.y)));
    let _e56 = s_1;
    roll = (0.51f - (0.407f * _e56));
    sun_6 = normalize(vec3<f32>(0f, -0.1f, -1f));
    let _e68 = azimuth;
    let _e70 = elevation;
    let _e73 = elevation;
    let _e75 = azimuth;
    let _e77 = elevation;
    eye = vec3<f32>((sin(_e68) * cos(_e70)), sin(_e73), (cos(_e75) * cos(_e77)));
    let _e82 = azimuth;
    let _e85 = azimuth;
    right = vec3<f32>(cos(_e82), 0f, -(sin(_e85)));
    let _e90 = eye;
    let _e91 = right;
    up = cross(_e90, _e91);
    let _e94 = eye;
    let _e97 = s_1;
    ro = (_e94 * (5.62f - (1.41f * _e97)));
    let _e103 = frame;
    focal = (1.65f * exp(_e103.pointer.z));
    let _e109 = fragCoord_1;
    let _e111 = frame;
    let _e113 = _e111.screen.xy;
    let _e121 = frame;
    let _e123 = _e121.screen.xy;
    uv = ((_e109 - (0.5f * vec3<f32>(_e113.x, _e113.y, 1f).xy)) / vec2(vec3<f32>(_e123.x, _e123.y, 1f).y));
    let _e135 = s_1;
    let _e141 = s_1;
    center_2 = vec2<f32>((-0.165f + (0.273f * _e135)), (-0.044f + (0.075f * _e141)));
    let _e146 = roll;
    let _e148 = turn(-(_e146));
    let _e149 = uv;
    let _e150 = center_2;
    q_1 = (_e148 * (_e149 - _e150));
    let _e154 = right;
    let _e155 = q_1;
    let _e158 = up;
    let _e159 = q_1;
    let _e163 = eye;
    let _e164 = focal;
    rd_8 = normalize((((_e154 * _e155.x) + (_e158 * _e159.y)) - (_e163 * _e164)));
    let _e169 = roll;
    let _e170 = turn(_e169);
    let _e171 = sun_6;
    let _e172 = right;
    let _e174 = sun_6;
    let _e175 = up;
    let _e179 = focal;
    let _e181 = eye;
    let _e183 = sun_6;
    let _e187 = center_2;
    solar = ((((_e170 * vec2<f32>(dot(_e171, _e172), dot(_e174, _e175))) * _e179) / vec2(dot(-(_e181), _e183))) + _e187);
    let _e190 = ro;
    let _e191 = sun_6;
    let _e192 = ro;
    let _e193 = sun_6;
    light = length((_e190 - (_e191 * dot(_e192, _e193))));
    let _e201 = light;
    visible_2 = smoothstep(0.995f, 1.059f, _e201);
    let _e205 = frame;
    let _e207 = _e205.screen.xy;
    let _e213 = focal;
    pixel = (1f / (vec3<f32>(_e207.x, _e207.y, 1f).y * _e213));
    let _e217 = ro;
    let _e218 = rd_8;
    m_1 = -(dot(_e217, _e218));
    let _e222 = ro;
    let _e223 = rd_8;
    let _e224 = m_1;
    tangent = (_e222 + (_e223 * _e224));
    let _e228 = tangent;
    b_1 = length(_e228);
    let _e231 = pixel;
    let _e232 = m_1;
    aa = (_e231 * _e232);
    let _e235 = m_1;
    let _e238 = b_1;
    let _e239 = b_1;
    depth = (_e235 - sqrt(max(0f, (1f - (_e238 * _e239)))));
    let _e246 = ro;
    let _e251 = rd_8;
    plane = (-(_e246.y) / min(-0.0001f, _e251.y));
    let _e256 = ro;
    let _e257 = rd_8;
    let _e258 = plane;
    rp = (_e256 + (_e257 * _e258));
    let _e262 = rp;
    r_8 = length(_e262);
    let _e267 = r_8;
    let _e268 = fwidth(_e267);
    w_8 = max(0.0004f, (0.59f * _e268));
    let _e274 = aa;
    let _e277 = aa;
    let _e279 = b_1;
    hit = (1f - smoothstep((1f - _e274), (1f + _e277), _e279));
    let _e286 = hit;
    if (_e286 < 1f) {
        let _e289 = rd_8;
        let _e290 = night(_e289);
        c_9 = _e290;
    }
    let _e291 = hit;
    if (_e291 > 0f) {
        {
            let _e294 = ro;
            let _e295 = depth;
            let _e296 = rd_8;
            n_5 = normalize((_e294 + (_e295 * _e296)));
            let _e301 = c_9;
            let _e302 = n_5;
            let _e303 = sun_6;
            let _e304 = rd_8;
            let _e305 = t_4;
            let _e306 = giant(_e302, _e303, _e304, _e305);
            let _e307 = hit;
            c_9 = mix(_e301, _e306, vec3(_e307));
        }
    }
    let _e310 = tangent;
    let _e311 = b_1;
    let _e316 = sun_6;
    let _e322 = sat(((dot((_e310 / vec3(max(_e311, 0.0001f))), _e316) * 2.6f) + 0.34f));
    day = _e322;
    let _e325 = b_1;
    limb_1 = abs((1f - _e325));
    let _e347 = day;
    haze = mix(vec3<f32>(0.04158f, 0.08694f, 0.1827f), vec3<f32>(1.3f, 0.702f, 0.3055f), vec3(_e347));
    let _e351 = uv;
    let _e352 = solar;
    corona = exp((-(length((_e351 - _e352))) * 6.2f));
    let _e360 = c_9;
    let _e361 = haze;
    let _e363 = limb_1;
    let _e370 = limb_1;
    let _e379 = day;
    let _e382 = corona;
    c_9 = (_e360 + ((_e361 * ((1.73f * exp((-(_e363) * 188f))) + (0.14f * exp((-(_e370) * 29f))))) * ((0.15f + _e379) + (5.2f * _e382))));
    let _e387 = c_9;
    let _e389 = hit;
    let _e392 = corona;
    let _e395 = limb_1;
    c_9 = (_e387 + (((amber * (1f - _e389)) * _e392) * ((0.62f * exp((-(_e395) * 6.8f))) + 0.135f)));
    let _e405 = r_8;
    let _e408 = r_8;
    if ((_e405 > 1.013f) && (_e408 < 2.71f)) {
        {
            let _e412 = rp;
            let _e413 = rd_8;
            let _e414 = sun_6;
            let _e415 = r_8;
            let _e416 = w_8;
            let _e417 = rings(_e412, _e413, _e414, _e415, _e416);
            dustSheet = _e417;
            let _e419 = plane;
            let _e420 = depth;
            if (_e419 < _e420) {
                local = 1f;
            } else {
                let _e424 = hit;
                local = (1f - _e424);
            }
            let _e427 = local;
            coverage = _e427;
            let _e429 = c_9;
            let _e430 = dustSheet;
            let _e432 = coverage;
            let _e433 = dustSheet;
            c_9 = mix(_e429, _e430.xyz, vec3((_e432 * _e433.w)));
        }
    }
    let _e442 = t_4;
    let _e450 = t_4;
    let _e458 = t_4;
    moon = vec3<f32>((-1.06f - (0.11f * sin((0.31f * _e442)))), (0.892f + (0.051f * cos((0.31f * _e450)))), (0.39f + (0.35f * cos((0.31f * _e458)))));
    let _e465 = ro;
    let _e466 = moon;
    rel = (_e465 - _e466);
    let _e469 = rd_8;
    let _e470 = rel;
    nearMoon = -(dot(_e469, _e470));
    let _e474 = rel;
    let _e475 = rd_8;
    let _e476 = nearMoon;
    foot = (_e474 + (_e475 * _e476));
    let _e480 = foot;
    d_2 = length(_e480);
    let _e485 = pixel;
    let _e486 = nearMoon;
    aa = (_e485 * _e486);
    let _e488 = d_2;
    let _e489 = radius;
    let _e490 = aa;
    if (_e488 < (_e489 + _e490)) {
        {
            let _e493 = foot;
            let _e494 = rd_8;
            let _e496 = radius;
            let _e497 = radius;
            let _e499 = d_2;
            let _e500 = d_2;
            n_6 = normalize((_e493 - (_e494 * sqrt(max(0f, ((_e496 * _e497) - (_e499 * _e500)))))));
            let _e509 = n_6;
            let _e510 = sun_6;
            let _e511 = rd_8;
            let _e512 = moon;
            let _e513 = rock(_e509, _e510, _e511, _e512);
            let _e514 = c_9;
            let _e515 = radius;
            let _e516 = aa;
            let _e518 = radius;
            let _e519 = aa;
            let _e521 = d_2;
            c_9 = mix(_e513, _e514, vec3(smoothstep((_e515 - _e516), (_e518 + _e519), _e521)));
        }
    }
    let _e525 = c_9;
    let _e526 = uv;
    let _e527 = solar;
    let _e529 = visible_2;
    let _e530 = glint((_e526 - _e527), _e529);
    c_9 = (_e525 + _e530);
    let _e532 = c_9;
    let _e536 = uv;
    let _e537 = uv;
    c_9 = (_e532 * max(0.31f, (1f - (0.42f * dot(_e536, _e537)))));
    let _e546 = c_9;
    c_9 = pow((vec3(1f) - exp((-1.37f * max(_e546, vec3(0f))))), vec3(0.468f));
    let _e557 = c_9;
    (*fragColor) = vec4<f32>(_e557.x, _e557.y, _e557.z, 1f);
    return;
}

fn main_1() {
    var coord: vec2<f32>;
    var local_1: vec4<f32>;

    let _e9 = gl_FragCoord_1;
    let _e11 = frame;
    let _e14 = gl_FragCoord_1;
    let _e17 = frame;
    coord = vec2<f32>(_e9.x, ((_e11.screen.y - _e14.y) + _e17.screen.w));
    let _e24 = coord;
    mainImage((&local_1), _e24);
    let _e27 = local_1;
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
