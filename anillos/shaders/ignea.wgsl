struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const sun: vec3<f32> = vec3<f32>(0.882f, 0.46f, -0.102f);
const frost: vec3<f32> = vec3<f32>(0.48f, 0.7f, 1f);
const fire: vec3<f32> = vec3<f32>(1f, 0.12f, 0.012f);

@group(0) @binding(0) 
var<uniform> frame: Frame;
var<private> finalColor: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn rotate(a: f32) -> mat2x2<f32> {
    var a_1: f32;

    a_1 = a;
    let _e11 = a_1;
    let _e13 = a_1;
    let _e15 = a_1;
    let _e18 = a_1;
    return mat2x2<f32>(vec2<f32>(cos(_e11), sin(_e13)), vec2<f32>(-(sin(_e15)), cos(_e18)));
}

fn sat(a_2: f32) -> f32 {
    var a_3: f32;

    a_3 = a_2;
    let _e11 = a_3;
    return clamp(_e11, 0f, 1f);
}

fn square(a_4: f32) -> f32 {
    var a_5: f32;

    a_5 = a_4;
    let _e11 = a_5;
    let _e12 = a_5;
    return (_e11 * _e12);
}

fn mixBits(a_6: u32) -> u32 {
    var a_7: u32;

    a_7 = a_6;
    let _e11 = a_7;
    let _e12 = a_7;
    a_7 = ((_e11 ^ (_e12 >> 16u)) * 2146121005u);
    let _e18 = a_7;
    let _e19 = a_7;
    a_7 = ((_e18 ^ (_e19 >> 15u)) * 2221713035u);
    let _e25 = a_7;
    let _e26 = a_7;
    return (_e25 ^ (_e26 >> 16u));
}

fn seed(a_8: u32) -> f32 {
    var a_9: u32;

    a_9 = a_8;
    let _e11 = a_9;
    let _e12 = mixBits(_e11);
    return (f32(_e12) * 0.00000000023283064f);
}

fn cell(p: vec2<i32>) -> u32 {
    var p_1: vec2<i32>;

    p_1 = p;
    let _e11 = p_1;
    let _e16 = p_1;
    return ((u32(_e11.x) * 10530823u) + (u32(_e16.y) * 30391739u));
}

fn rockNoise(p_2: vec3<f32>) -> vec4<f32> {
    var p_3: vec3<f32>;
    var q: vec3<i32>;
    var k: u32;
    var f: vec3<f32>;
    var u: vec3<f32>;
    var a_10: vec4<f32>;
    var b: vec4<f32>;
    var z: vec4<f32>;
    var x: vec2<f32>;
    var dz: vec4<f32>;
    var g: vec3<f32>;

    p_3 = p_2;
    let _e11 = p_3;
    q = vec3<i32>(floor(_e11));
    let _e15 = q;
    let _e17 = cell(_e15.xy);
    let _e19 = q;
    k = (_e17 + (928543u * u32(_e19.z)));
    let _e25 = p_3;
    f = fract(_e25);
    let _e28 = f;
    let _e29 = f;
    let _e33 = f;
    u = ((_e28 * _e29) * (vec3(3f) - (2f * _e33)));
    let _e39 = k;
    let _e40 = seed(_e39);
    let _e41 = k;
    let _e44 = seed((_e41 + 10530823u));
    let _e45 = k;
    let _e48 = seed((_e45 + 30391739u));
    let _e49 = k;
    let _e52 = seed((_e49 + 40922562u));
    a_10 = vec4<f32>(_e40, _e44, _e48, _e52);
    let _e55 = k;
    k = (_e55 + 928543u);
    let _e58 = k;
    let _e59 = seed(_e58);
    let _e60 = k;
    let _e63 = seed((_e60 + 10530823u));
    let _e64 = k;
    let _e67 = seed((_e64 + 30391739u));
    let _e68 = k;
    let _e71 = seed((_e68 + 40922562u));
    b = vec4<f32>(_e59, _e63, _e67, _e71);
    let _e74 = a_10;
    let _e75 = b;
    let _e76 = u;
    z = mix(_e74, _e75, vec4(_e76.z));
    let _e81 = z;
    let _e83 = z;
    let _e85 = u;
    x = mix(_e81.xz, _e83.yw, vec2(_e85.x));
    let _e90 = b;
    let _e91 = a_10;
    dz = (_e90 - _e91);
    let _e94 = z;
    let _e96 = z;
    let _e99 = z;
    let _e101 = z;
    let _e104 = u;
    let _e107 = x;
    let _e109 = x;
    let _e112 = dz;
    let _e114 = dz;
    let _e116 = u;
    let _e119 = dz;
    let _e121 = dz;
    let _e123 = u;
    let _e126 = u;
    g = vec3<f32>(mix((_e94.y - _e96.x), (_e99.w - _e101.z), _e104.y), (_e107.y - _e109.x), mix(mix(_e112.x, _e114.y, _e116.x), mix(_e119.z, _e121.w, _e123.x), _e126.y));
    let _e131 = x;
    let _e133 = x;
    let _e135 = u;
    let _e140 = g;
    let _e141 = f;
    let _e144 = f;
    let _e149 = (((_e140 * _e141) * (vec3(1f) - _e144)) * 6f);
    return vec4<f32>((mix(_e131.x, _e133.y, _e135.y) - 0.5f), _e149.x, _e149.y, _e149.z);
}

fn basalt(p_4: vec3<f32>) -> f32 {
    var p_5: vec3<f32>;
    var sum: f32 = 0f;
    var a_11: f32 = 1f;
    var i: i32 = 0i;

    p_5 = p_4;
    loop {
        let _e17 = i;
        if !((_e17 < 5i)) {
            break;
        }
        {
            let _e24 = sum;
            let _e25 = p_5;
            let _e26 = rockNoise(_e25);
            let _e28 = a_11;
            sum = (_e24 + (_e26.x * _e28));
            let _e31 = p_5;
            p_5 = ((_e31.zxy * 2.09f) + vec3<f32>(5.1f, 19.6f, 9.8f));
            let _e40 = a_11;
            a_11 = (_e40 * 0.52f);
        }
        continuing {
            let _e21 = i;
            i = (_e21 + 1i);
        }
    }
    let _e43 = sum;
    return _e43;
}

fn faults(p_6: vec3<f32>) -> f32 {
    var p_7: vec3<f32>;
    var id: vec3<i32>;
    var f_1: vec3<f32>;
    var nearest: vec2<f32> = vec2(9f);
    var k_1: i32 = -1i;
    var j: i32;
    var i_1: i32;
    var c: vec3<i32>;
    var v: vec3<i32>;
    var h: u32;
    var center: vec3<f32>;
    var d: vec3<f32>;
    var r: f32;

    p_7 = p_6;
    let _e11 = p_7;
    id = vec3<i32>(floor(_e11));
    let _e15 = p_7;
    f_1 = fract(_e15);
    loop {
        let _e24 = k_1;
        if !((_e24 <= 1i)) {
            break;
        }
        j = -1i;
        loop {
            let _e34 = j;
            if !((_e34 <= 1i)) {
                break;
            }
            i_1 = -1i;
            loop {
                let _e44 = i_1;
                if !((_e44 <= 1i)) {
                    break;
                }
                {
                    let _e51 = i_1;
                    let _e52 = j;
                    let _e53 = k_1;
                    c = vec3<i32>(_e51, _e52, _e53);
                    let _e56 = id;
                    let _e57 = c;
                    v = (_e56 + _e57);
                    let _e60 = v;
                    let _e62 = cell(_e60.xy);
                    let _e63 = v;
                    let _e69 = mixBits((_e62 + (u32(_e63.z) * 928543u)));
                    h = _e69;
                    let _e73 = h;
                    let _e74 = h;
                    let _e77 = h;
                    center = (vec3(0.07f) + ((0.86f * vec3<f32>((vec3<u32>(_e73, (_e74 >> 10u), (_e77 >> 20u)) & vec3(1023u)))) / vec3(1023f)));
                    let _e92 = c;
                    let _e94 = center;
                    let _e96 = f_1;
                    d = ((vec3<f32>(_e92) + _e94) - _e96);
                    let _e99 = d;
                    let _e100 = d;
                    r = dot(_e99, _e100);
                    let _e104 = nearest;
                    let _e106 = nearest;
                    let _e108 = r;
                    nearest.y = min(_e104.y, max(_e106.x, _e108));
                    let _e112 = nearest;
                    let _e114 = r;
                    nearest.x = min(_e112.x, _e114);
                }
                continuing {
                    let _e48 = i_1;
                    i_1 = (_e48 + 1i);
                }
            }
            continuing {
                let _e38 = j;
                j = (_e38 + 1i);
            }
        }
        continuing {
            let _e28 = k_1;
            k_1 = (_e28 + 1i);
        }
    }
    let _e116 = nearest;
    let _e119 = nearest;
    return (sqrt(_e116.y) - sqrt(_e119.x));
}

fn band(r_1: f32, c_1: f32, h_1: f32, px: f32) -> f32 {
    var r_2: f32;
    var c_2: f32;
    var h_2: f32;
    var px_1: f32;

    r_2 = r_1;
    c_2 = c_1;
    h_2 = h_1;
    px_1 = px;
    let _e18 = h_2;
    let _e19 = px_1;
    let _e21 = h_2;
    let _e22 = px_1;
    let _e24 = r_2;
    let _e25 = c_2;
    let _e31 = h_2;
    let _e32 = px_1;
    return ((1f - smoothstep((_e18 - _e19), (_e21 + _e22), abs((_e24 - _e25)))) * min(1f, (_e31 / _e32)));
}

fn radialNoise(r_3: f32, f_2: f32, px_2: f32) -> f32 {
    var r_4: f32;
    var f_3: f32;
    var px_3: f32;
    var t: f32;
    var k_2: u32;
    var n: f32;

    r_4 = r_3;
    f_3 = f_2;
    px_3 = px_2;
    let _e15 = r_4;
    let _e16 = f_3;
    t = (_e15 * _e16);
    let _e19 = t;
    k_2 = u32(floor(_e19));
    let _e23 = k_2;
    let _e24 = seed(_e23);
    let _e25 = k_2;
    let _e28 = seed((_e25 + 1u));
    let _e31 = t;
    n = mix(_e24, _e28, smoothstep(0f, 1f, fract(_e31)));
    let _e36 = n;
    let _e42 = f_3;
    let _e43 = px_3;
    return ((_e36 - 0.5f) * (1f - smoothstep(0.25f, 1.45f, (_e42 * _e43))));
}

fn lanes(r_5: f32, px_4: f32) -> f32 {
    var r_6: f32;
    var px_5: f32;
    var d_1: f32;

    r_6 = r_5;
    px_5 = px_4;
    let _e14 = r_6;
    let _e18 = px_5;
    let _e20 = band(_e14, 1.35f, 0.19f, (0.15f + _e18));
    let _e23 = r_6;
    let _e26 = px_5;
    let _e29 = band(_e23, 1.511f, 0.078f, (_e26 + 0.009f));
    let _e33 = r_6;
    let _e36 = px_5;
    let _e39 = band(_e33, 1.665f, 0.082f, (_e36 + 0.005f));
    let _e43 = r_6;
    let _e46 = px_5;
    let _e47 = band(_e43, 1.861f, 0.108f, _e46);
    let _e51 = r_6;
    let _e54 = px_5;
    let _e57 = band(_e51, 2.012f, 0.048f, (_e54 + 0.012f));
    let _e61 = r_6;
    let _e64 = px_5;
    let _e65 = band(_e61, 2.146f, 0.007f, _e64);
    let _e69 = r_6;
    let _e72 = px_5;
    let _e75 = band(_e69, 2.29f, 0.087f, (_e72 + 0.03f));
    let _e79 = r_6;
    let _e82 = px_5;
    let _e85 = band(_e79, 2.53f, 0.112f, (_e82 + 0.13f));
    let _e89 = r_6;
    let _e92 = px_5;
    let _e93 = band(_e89, 2.451f, 0.005f, _e92);
    d_1 = (((((((((0.042f * _e20) + (0.41f * _e29)) + (0.078f * _e39)) + (0.67f * _e47)) + (0.17f * _e57)) + (0.3f * _e65)) + (0.34f * _e75)) + (0.07f * _e85)) + (0.15f * _e93));
    let _e97 = d_1;
    let _e100 = r_6;
    let _e103 = px_5;
    let _e104 = band(_e100, 1.927f, 0.016f, _e103);
    d_1 = (_e97 * (1f - (0.9f * _e104)));
    let _e108 = d_1;
    let _e111 = r_6;
    let _e114 = px_5;
    let _e115 = band(_e111, 1.834f, 0.005f, _e114);
    d_1 = (_e108 * (1f - (0.86f * _e115)));
    let _e119 = d_1;
    let _e122 = r_6;
    let _e125 = px_5;
    let _e126 = band(_e122, 2.286f, 0.009f, _e125);
    d_1 = (_e119 * (1f - (0.76f * _e126)));
    let _e130 = d_1;
    return _e130;
}

fn ringLight(p_8: vec3<f32>) -> f32 {
    var p_9: vec3<f32>;
    var offset: vec3<f32>;

    p_9 = p_8;
    let _e11 = p_9;
    let _e13 = p_9;
    offset = (_e11 - (sun * min(0f, dot(_e13, sun))));
    let _e21 = offset;
    return smoothstep(0.965f, 1.041f, length(_e21));
}

fn stars(p_10: vec2<f32>, density: f32, width: f32) -> vec3<f32> {
    var p_11: vec2<f32>;
    var density_1: f32;
    var width_1: f32;
    var h_3: u32;
    var a_12: f32;
    var d_2: vec2<f32>;
    var r_7: f32;

    p_11 = p_10;
    density_1 = density;
    width_1 = width;
    let _e15 = p_11;
    let _e18 = cell(vec2<i32>(floor(_e15)));
    h_3 = _e18;
    let _e20 = h_3;
    let _e21 = seed(_e20);
    a_12 = _e21;
    let _e23 = a_12;
    let _e24 = density_1;
    if (_e23 > _e24) {
        return vec3(0f);
    }
    let _e29 = p_11;
    let _e35 = h_3;
    let _e38 = seed((_e35 + 9u));
    let _e39 = h_3;
    let _e42 = seed((_e39 + 2u));
    d_2 = ((fract(_e29) - vec2(0.13f)) - (0.74f * vec2<f32>(_e38, _e42)));
    let _e47 = d_2;
    let _e48 = d_2;
    let _e50 = width_1;
    let _e51 = square(_e50);
    r_7 = (dot(_e47, _e48) / _e51);
    let _e54 = a_12;
    let _e55 = density_1;
    let _e57 = square((_e54 / _e55));
    let _e58 = r_7;
    let _e62 = r_7;
    let _e74 = h_3;
    let _e77 = seed((_e74 + 4u));
    return ((_e57 * (exp(-(_e58)) + (0.036f * exp((-(_e62) * 0.08f))))) * mix(frost, vec3<f32>(1f, 0.65f, 0.34f), vec3(_e77)));
}

fn space(ray: vec3<f32>) -> vec3<f32> {
    var ray_1: vec3<f32>;
    var uv: vec2<f32>;
    var dust: f32;
    var l: f32;
    var sky: vec3<f32>;

    ray_1 = ray;
    let _e11 = ray_1;
    let _e13 = ray_1;
    let _e17 = ray_1;
    uv = vec2<f32>(atan2(_e11.x, -(_e13.z)), asin(clamp(_e17.y, -1f, 1f)));
    let _e26 = ray_1;
    let _e29 = basalt((_e26 * 8.9f));
    dust = _e29;
    let _e32 = dust;
    let _e35 = ray_1;
    let _e38 = ray_1;
    let _e45 = dust;
    l = exp2(((3.6f * _e32) - (7f * abs((((_e35.y + (0.77f * _e38.x)) + 0.12f) + (0.29f * _e45))))));
    let _e58 = l;
    sky = (vec3<f32>(0.00054f, 0.0008f, 0.0022f) + ((0.015f * _e58) * frost));
    let _e63 = sky;
    let _e64 = uv;
    let _e69 = stars((_e64 * 138f), 0.151f, 0.092f);
    let _e72 = uv;
    let _e77 = stars((_e72 * 39f), 0.059f, 0.043f);
    sky = (_e63 + ((_e69 * 0.28f) + (_e77 * 1.1f)));
    let _e82 = sky;
    return _e82;
}

fn lithosphere(n_1: vec3<f32>, ray_2: vec3<f32>, t_1: f32, px_6: f32) -> vec3<f32> {
    var n_2: vec3<f32>;
    var ray_3: vec3<f32>;
    var t_2: f32;
    var px_7: f32;
    var p_12: vec3<f32>;
    var spin: mat2x2<f32>;
    var mu: f32;
    var face: f32;
    var warp: vec3<f32>;
    var q_1: vec3<f32>;
    var fissure: f32;
    var a_13: vec4<f32>;
    var b_1: vec4<f32>;
    var c_3: vec4<f32>;
    var fine: f32;
    var grain: f32;
    var g_1: vec3<f32>;
    var normal: vec3<f32>;
    var slope: f32;
    var shine: f32;
    var shade: f32 = 1f;
    var rock: vec3<f32>;
    var color: vec3<f32>;
    var vent: f32;
    var pressure: f32;
    var d_3: f32;
    var heat: f32;
    var hot: f32;
    var pulse: f32;
    var channel: f32;
    var pool: f32;
    var fault: f32;
    var vein: f32;
    var energy: f32;
    var melt: vec3<f32>;

    n_2 = n_1;
    ray_3 = ray_2;
    t_2 = t_1;
    px_7 = px_6;
    let _e17 = n_2;
    p_12 = _e17;
    let _e20 = t_2;
    let _e24 = rotate((0.08f - (_e20 * 0.046f)));
    spin = _e24;
    let _e26 = p_12;
    let _e28 = spin;
    let _e29 = p_12;
    let _e31 = (_e28 * _e29.xz);
    p_12.x = _e31.x;
    p_12.z = _e31.y;
    let _e36 = n_2;
    mu = dot(_e36, sun);
    let _e39 = ray_3;
    let _e40 = n_2;
    let _e43 = sat(-(dot(_e39, _e40)));
    face = _e43;
    let _e46 = p_12;
    let _e48 = basalt((3.5f * _e46));
    let _e50 = p_12;
    let _e55 = basalt(((4.9f * _e50) + vec3(9f)));
    let _e57 = p_12;
    let _e62 = basalt(((8.7f * _e57) - vec3(5f)));
    warp = vec3<f32>(_e48, _e55, _e62);
    let _e65 = p_12;
    let _e66 = warp;
    q_1 = (_e65 + (_e66 * vec3<f32>(0.168f, 0.112f, 0.095f)));
    let _e74 = q_1;
    let _e80 = faults(((_e74 * 3.36f) + vec3(8.75f)));
    fissure = _e80;
    let _e82 = q_1;
    let _e85 = rockNoise((_e82 * 37f));
    a_13 = _e85;
    let _e87 = p_12;
    let _e90 = rockNoise((_e87 * 82f));
    b_1 = _e90;
    let _e92 = p_12;
    let _e95 = rockNoise((_e92 * 204f));
    c_3 = _e95;
    let _e100 = px_7;
    let _e104 = face;
    fine = (1f - smoothstep(0.4f, 1.8f, ((_e100 * 204f) / max(0.1f, _e104))));
    let _e110 = a_13;
    let _e113 = b_1;
    let _e118 = c_3;
    let _e121 = fine;
    grain = ((_e110.x + (0.71f * _e113.x)) + ((0.48f * _e118.x) * _e121));
    let _e125 = a_13;
    let _e128 = b_1;
    let _e133 = c_3;
    let _e135 = fine;
    g_1 = ((-(_e125.yzw) + (_e128.yzw * 0.75f)) + ((_e133.yzw * _e135) * 0.58f));
    let _e141 = g_1;
    let _e143 = spin;
    let _e145 = g_1;
    let _e147 = (transpose(_e143) * _e145.xz);
    g_1.x = _e147.x;
    g_1.z = _e147.y;
    let _e152 = n_2;
    let _e153 = g_1;
    let _e154 = g_1;
    let _e155 = n_2;
    let _e157 = n_2;
    normal = normalize((_e152 + ((_e153 - (dot(_e154, _e155) * _e157)) * 0.39f)));
    let _e165 = normal;
    let _e167 = sat(dot(_e165, sun));
    slope = _e167;
    let _e169 = normal;
    let _e170 = ray_3;
    let _e174 = sat(dot(_e169, normalize((sun - _e170))));
    shine = (pow(_e174, 14f) * 0.15f);
    let _e182 = n_2;
    if (_e182.y < 0f) {
        let _e188 = n_2;
        let _e189 = n_2;
        let _e201 = lanes(length((_e188 - ((sun * _e189.y) / vec3(0.46f)))), 0.011f);
        shade = exp((-4.2f * _e201));
    }
    let _e213 = warp;
    let _e217 = grain;
    let _e220 = sat(((0.5f + _e213.y) + (0.3f * _e217)));
    rock = mix(vec3<f32>(0.085f, 0.071f, 0.072f), vec3<f32>(0.28f, 0.298f, 0.335f), vec3(_e220));
    let _e224 = rock;
    let _e226 = grain;
    let _e229 = warp;
    rock = (_e224 * exp2(((1.6f * _e226) + (0.9f * _e229.z))));
    let _e235 = rock;
    color = (_e235 * vec3<f32>(0.029f, 0.046f, 0.096f));
    let _e242 = color;
    let _e243 = rock;
    let _e244 = slope;
    let _e248 = shine;
    let _e259 = mu;
    let _e262 = shade;
    color = (_e242 + ((((((_e243 * _e244) * 1.04f) + vec3(_e248)) * vec3<f32>(0.72f, 0.86f, 1f)) * smoothstep(-0.05f, 0.31f, _e259)) * _e262));
    let _e265 = p_12;
    let _e271 = basalt(((_e265 * 2.55f) + vec3(5.91f)));
    vent = _e271;
    let _e275 = vent;
    let _e279 = warp;
    pressure = ((0.47f + (0.91f * _e275)) + (0.63f * _e279.y));
    let _e285 = fissure;
    let _e287 = grain;
    let _e291 = pressure;
    d_3 = max(0f, ((_e285 + (0.061f * _e287)) - (0.021f * _e291)));
    let _e298 = pressure;
    let _e300 = grain;
    heat = smoothstep(0.14f, 0.91f, (_e298 + (0.31f * _e300)));
    let _e308 = t_2;
    let _e310 = warp;
    let _e315 = q_1;
    hot = (0.85f + (0.34f * sin((((1.07f * _e308) + (_e310.z * 11.1f)) + (_e315.y * 17f)))));
    let _e326 = p_12;
    let _e329 = t_2;
    let _e334 = rockNoise(((_e326 * 49f) + vec3((_e329 * 0.4f))));
    pulse = (0.94f + (0.27f * _e334.x));
    let _e339 = d_3;
    let _e343 = heat;
    channel = exp((-(_e339) * (52f - (25f * _e343))));
    let _e351 = pressure;
    let _e353 = grain;
    let _e357 = d_3;
    pool = smoothstep(0.88f, 1.38f, ((_e351 + (0.26f * _e353)) - (1.1f * _e357)));
    let _e363 = channel;
    let _e364 = pool;
    fault = min(1f, (_e363 + _e364));
    let _e370 = q_1;
    let _e373 = rockNoise((_e370 * 8.77f));
    let _e375 = grain;
    vein = exp((-40f * abs((_e373.x + (_e375 * 0.076f)))));
    let _e383 = vein;
    let _e385 = grain;
    let _e389 = sat((0.56f + (_e385 * 1.7f)));
    vein = (_e383 * _e389);
    let _e391 = fault;
    let _e395 = vein;
    let _e398 = heat;
    let _e400 = hot;
    let _e402 = pulse;
    energy = (((((_e391 * 4.27f) + (1.3f * _e395)) * _e398) * _e400) * _e402);
    let _e405 = energy;
    let _e411 = energy;
    let _e413 = energy;
    melt = ((fire * _e405) + (((vec3<f32>(1.1f, 0.31f, 0.041f) * _e411) * _e413) * 0.21f));
    let _e419 = melt;
    let _e424 = heat;
    let _e427 = d_3;
    melt = (_e419 + ((vec3<f32>(1f, 0.068f, 0.009f) * _e424) * ((0.78f * exp((-(_e427) * 8.5f))) + 0.046f)));
    let _e437 = color;
    let _e438 = melt;
    let _e441 = face;
    color = (_e437 + (_e438 * smoothstep(0.015f, 0.32f, _e441)));
    let _e445 = color;
    let _e448 = mu;
    let _e449 = sat(_e448);
    let _e451 = shade;
    let _e456 = face;
    return (_e445 + ((frost * (0.014f + ((0.65f * _e449) * _e451))) * pow((1f - _e456), 3.5f)));
}

fn belt(behind: vec3<f32>, x_1: vec3<f32>, ray_4: vec3<f32>, px_8: f32) -> vec3<f32> {
    var behind_1: vec3<f32>;
    var x_2: vec3<f32>;
    var ray_5: vec3<f32>;
    var px_9: f32;
    var r_8: f32;
    var base: f32;
    var lit: f32;
    var grains: f32;
    var d_4: f32;
    var weight: f32;
    var mineral: vec3<f32>;
    var drift: vec3<f32>;
    var rock_1: f32;
    var light: vec3<f32>;
    var bandColor: vec3<f32>;

    behind_1 = behind;
    x_2 = x_1;
    ray_5 = ray_4;
    px_9 = px_8;
    let _e17 = x_2;
    r_8 = length(_e17);
    let _e20 = r_8;
    let _e21 = px_9;
    let _e22 = lanes(_e20, _e21);
    base = _e22;
    let _e24 = x_2;
    let _e25 = ringLight(_e24);
    lit = _e25;
    let _e27 = r_8;
    let _e29 = px_9;
    let _e30 = radialNoise(_e27, 32f, _e29);
    let _e31 = r_8;
    let _e33 = px_9;
    let _e34 = radialNoise(_e31, 76f, _e33);
    let _e37 = r_8;
    let _e39 = px_9;
    let _e40 = radialNoise(_e37, 231f, _e39);
    let _e44 = r_8;
    let _e46 = px_9;
    let _e47 = radialNoise(_e44, 683f, _e46);
    grains = (((_e30 + _e34) + (0.86f * _e40)) + (0.72f * _e47));
    let _e51 = base;
    let _e53 = grains;
    d_4 = (_e51 * exp2((1.77f * _e53)));
    let _e61 = d_4;
    let _e64 = ray_5;
    weight = (1f - exp(((-3.75f * _e61) / max(0.025f, abs(_e64.y)))));
    let _e81 = r_8;
    let _e83 = px_9;
    let _e84 = radialNoise(_e81, 18f, _e83);
    let _e87 = grains;
    let _e90 = sat(((0.48f + _e84) + (0.62f * _e87)));
    mineral = mix(vec3<f32>(0.47f, 0.21f, 0.08f), vec3<f32>(0.98f, 0.77f, 0.51f), vec3(_e90));
    let _e94 = x_2;
    drift = _e94;
    let _e96 = drift;
    let _e100 = frame;
    let _e104 = rotate((-0.05f * _e100.screen.z));
    let _e105 = x_2;
    let _e107 = (_e104 * _e105.xz);
    drift.x = _e107.x;
    drift.z = _e107.y;
    let _e112 = drift;
    let _e115 = rockNoise((_e112 * 227f));
    let _e121 = px_9;
    rock_1 = (_e115.x * (1f - smoothstep(0.86f, 4f, (227f * _e121))));
    let _e131 = lit;
    light = (vec3<f32>(0.011f, 0.02f, 0.038f) + (_e131 * vec3<f32>(0.87f, 0.95f, 1f)));
    let _e139 = mineral;
    let _e140 = light;
    let _e144 = d_4;
    let _e150 = rock_1;
    bandColor = (((_e139 * _e140) * (0.08f + (0.59f * sqrt(_e144)))) * exp2((0.98f * _e150)));
    let _e155 = bandColor;
    let _e166 = r_8;
    let _e167 = r_8;
    bandColor = (_e155 + (vec3<f32>(0.032f, 0.0038400001f, 0.000384f) / vec3(max(0.1f, ((_e166 * _e167) - 1f)))));
    let _e175 = behind_1;
    let _e176 = bandColor;
    let _e177 = weight;
    return mix(_e175, _e176, vec3(_e177));
}

fn rubble(color_1: vec3<f32>, ro: vec3<f32>, rd: vec3<f32>, limit: f32, height: f32, size: f32, motion: f32) -> vec3<f32> {
    var color_2: vec3<f32>;
    var ro_1: vec3<f32>;
    var rd_1: vec3<f32>;
    var limit_1: f32;
    var height_1: f32;
    var size_1: f32;
    var motion_1: f32;
    var t_3: f32;
    var x_3: vec3<f32>;
    var r_9: f32;
    var turn: mat2x2<f32>;
    var q_2: vec2<f32>;
    var id_1: u32;
    var f_4: f32;
    var d_5: vec2<f32>;
    var radius: f32;
    var aa: f32;
    var u_1: vec2<f32>;
    var offset_1: vec3<f32>;
    var foot: vec3<f32>;
    var b_2: f32;
    var density_2: f32;
    var lit_1: f32;
    var projected: f32;
    var grain_1: f32;
    var coverage: f32;
    var n_3: f32;
    var normal_1: vec3<f32>;
    var tint: vec3<f32>;
    var dust_1: vec3<f32>;

    color_2 = color_1;
    ro_1 = ro;
    rd_1 = rd;
    limit_1 = limit;
    height_1 = height;
    size_1 = size;
    motion_1 = motion;
    let _e23 = rd_1;
    if (_e23.y >= -0.004f) {
        let _e28 = color_2;
        return _e28;
    }
    let _e29 = height_1;
    let _e30 = ro_1;
    let _e33 = rd_1;
    t_3 = ((_e29 - _e30.y) / _e33.y);
    let _e37 = ro_1;
    let _e38 = rd_1;
    let _e39 = t_3;
    x_3 = (_e37 + (_e38 * _e39));
    let _e43 = x_3;
    r_9 = length(_e43);
    let _e46 = t_3;
    let _e47 = limit_1;
    let _e49 = r_9;
    let _e53 = r_9;
    if (((_e46 > _e47) || (_e49 < 1.24f)) || (_e53 > 2.88f)) {
        let _e57 = color_2;
        return _e57;
    }
    let _e58 = motion_1;
    let _e59 = frame;
    let _e63 = rotate((_e58 * _e59.screen.z));
    turn = _e63;
    let _e65 = turn;
    let _e66 = x_3;
    let _e69 = size_1;
    q_2 = ((_e65 * _e66.xz) / vec2(_e69));
    let _e73 = q_2;
    let _e76 = cell(vec2<i32>(floor(_e73)));
    id_1 = _e76;
    let _e78 = id_1;
    let _e79 = seed(_e78);
    f_4 = _e79;
    let _e81 = f_4;
    if (_e81 < 0.32f) {
        let _e84 = color_2;
        return _e84;
    }
    let _e85 = q_2;
    let _e91 = id_1;
    let _e94 = seed((_e91 + 15u));
    let _e95 = id_1;
    let _e98 = seed((_e95 + 22u));
    d_5 = ((fract(_e85) - vec2(0.5f)) - (0.4f * (vec2<f32>(_e94, _e98) - vec2(0.5f))));
    let _e108 = f_4;
    let _e110 = f_4;
    let _e112 = f_4;
    radius = (0.012f + (((0.052f * _e108) * _e110) * _e112));
    let _e116 = t_3;
    let _e118 = size_1;
    let _e120 = frame;
    let _e122 = _e120.screen.xy;
    aa = (_e116 / ((1.45f * _e118) * vec3<f32>(_e122.x, _e122.y, 1f).y));
    let _e131 = turn;
    let _e133 = d_5;
    u_1 = (transpose(_e131) * _e133);
    let _e136 = u_1;
    let _e139 = u_1;
    offset_1 = vec3<f32>(_e136.x, 0f, _e139.y);
    let _e143 = offset_1;
    let _e144 = rd_1;
    let _e145 = offset_1;
    let _e146 = rd_1;
    foot = (_e143 - (_e144 * dot(_e145, _e146)));
    let _e151 = foot;
    b_2 = length(_e151);
    let _e154 = b_2;
    let _e155 = radius;
    let _e158 = aa;
    if (_e154 > ((_e155 * 1.2f) + _e158)) {
        let _e161 = color_2;
        return _e161;
    }
    let _e164 = r_9;
    let _e169 = r_9;
    density_2 = (smoothstep(1.33f, 1.69f, _e164) * (1f - smoothstep(2.47f, 2.78f, _e169)));
    let _e174 = x_3;
    let _e175 = ringLight(_e174);
    lit_1 = _e175;
    let _e179 = rd_1;
    projected = smoothstep(0.08f, 0.3f, abs(_e179.y));
    let _e184 = projected;
    let _e188 = d_5;
    let _e191 = d_5;
    projected = (_e184 * (1f - smoothstep(0.226f, 0.3f, max(abs(_e188.x), abs(_e191.y)))));
    let _e198 = foot;
    let _e201 = radius;
    let _e204 = f_4;
    let _e209 = rockNoise((((_e198 * 1.5f) / vec3(_e201)) + vec3((_e204 * 300f))));
    grain_1 = _e209.x;
    let _e212 = radius;
    let _e215 = grain_1;
    radius = (_e212 * (1f + (0.38f * _e215)));
    let _e219 = density_2;
    let _e221 = radius;
    let _e222 = aa;
    let _e227 = radius;
    let _e228 = aa;
    let _e230 = radius;
    let _e231 = aa;
    let _e233 = b_2;
    let _e237 = projected;
    coverage = (((_e219 * min(1f, (_e221 / _e222))) * (1f - smoothstep((_e227 - _e228), (_e230 + _e231), _e233))) * _e237);
    let _e241 = radius;
    let _e242 = radius;
    let _e244 = b_2;
    let _e245 = b_2;
    n_3 = sqrt(max(0f, ((_e241 * _e242) - (_e244 * _e245))));
    let _e251 = foot;
    let _e252 = rd_1;
    let _e253 = n_3;
    normal_1 = normalize((_e251 - (_e252 * _e253)));
    let _e266 = id_1;
    let _e269 = seed((_e266 + 28u));
    tint = mix(vec3<f32>(0.26f, 0.16f, 0.1f), vec3<f32>(0.86f, 0.68f, 0.52f), vec3(_e269));
    let _e273 = normal_1;
    let _e276 = normal_1;
    let _e278 = rockNoise((5.1f * _e276));
    normal_1 = normalize((_e273 + (0.18f * _e278.yzw)));
    let _e283 = tint;
    let _e284 = lit_1;
    let _e285 = normal_1;
    let _e287 = sat(dot(_e285, sun));
    let _e292 = r_9;
    dust_1 = (_e283 * ((vec3(((_e284 * _e287) * 1.69f)) + (fire * (0.09f / _e292))) + vec3(0.023f)));
    let _e302 = color_2;
    let _e303 = dust_1;
    let _e304 = coverage;
    return mix(_e302, _e303, vec3(_e304));
}

fn satellite(col: vec3<f32>, ro_2: vec3<f32>, rd_2: vec3<f32>, limit_2: f32, t_4: f32, px_10: f32) -> vec3<f32> {
    var col_1: vec3<f32>;
    var ro_3: vec3<f32>;
    var rd_3: vec3<f32>;
    var limit_3: f32;
    var t_5: f32;
    var px_11: f32;
    var pos: vec3<f32> = vec3<f32>(1.23f, 1.26f, 0.39f);
    var v_1: vec3<f32>;
    var tm: f32;
    var hit: vec3<f32>;
    var dist: f32;
    var R: f32 = 0.157f;
    var n_4: vec3<f32>;
    var grain_2: f32;
    var normal_2: vec3<f32>;
    var light_1: f32;
    var bounce: vec3<f32>;
    var moon: vec3<f32>;

    col_1 = col;
    ro_3 = ro_2;
    rd_3 = rd_2;
    limit_3 = limit_2;
    t_5 = t_4;
    px_11 = px_10;
    let _e26 = pos;
    let _e30 = t_5;
    let _e32 = rotate((-0.034f * _e30));
    let _e33 = pos;
    let _e35 = (_e32 * _e33.xz);
    pos.x = _e35.x;
    pos.z = _e35.y;
    let _e40 = ro_3;
    let _e41 = pos;
    v_1 = (_e40 - _e41);
    let _e44 = v_1;
    let _e45 = rd_3;
    tm = -(dot(_e44, _e45));
    let _e49 = v_1;
    let _e50 = rd_3;
    let _e51 = tm;
    hit = (_e49 + (_e50 * _e51));
    let _e55 = hit;
    dist = length(_e55);
    let _e60 = dist;
    let _e61 = R;
    let _e62 = px_11;
    let _e65 = tm;
    let _e66 = limit_3;
    if ((_e60 > (_e61 + _e62)) || (_e65 > _e66)) {
        let _e69 = col_1;
        return _e69;
    }
    let _e70 = hit;
    let _e71 = rd_3;
    let _e73 = R;
    let _e74 = R;
    let _e76 = dist;
    let _e77 = dist;
    n_4 = normalize((_e70 - (_e71 * sqrt(max(0f, ((_e73 * _e74) - (_e76 * _e77)))))));
    let _e86 = n_4;
    let _e89 = basalt((_e86 * 7.3f));
    let _e91 = n_4;
    let _e94 = basalt((_e91 * 23.7f));
    grain_2 = (_e89 + (0.42f * _e94));
    let _e98 = n_4;
    let _e100 = n_4;
    let _e103 = rockNoise((_e100 * 17.4f));
    normal_2 = normalize((_e98 + (0.24f * _e103.yzw)));
    let _e109 = normal_2;
    let _e111 = sat(dot(_e109, sun));
    let _e115 = n_4;
    light_1 = (_e111 * smoothstep(-0.08f, 0.32f, dot(_e115, sun)));
    let _e129 = n_4;
    let _e130 = pos;
    let _e134 = sat(dot(_e129, -(normalize(_e130))));
    bounce = (vec3<f32>(0.065f, 0.0077999993f, 0.00078f) * _e134);
    let _e146 = bounce;
    let _e152 = light_1;
    let _e156 = grain_2;
    moon = (((vec3<f32>(0.00336f, 0.0049f, 0.007f) + _e146) + (vec3<f32>(0.76f, 0.65f, 0.5f) * _e152)) * exp2((2.11f * _e156)));
    let _e161 = moon;
    let _e162 = col_1;
    let _e163 = R;
    let _e164 = px_11;
    let _e166 = R;
    let _e167 = px_11;
    let _e169 = dist;
    return mix(_e161, _e162, vec3(smoothstep((_e163 - _e164), (_e166 + _e167), _e169)));
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var uv_1: vec2<f32>;
    var t_6: f32;
    var u_2: f32;
    var yaw: f32;
    var elev: f32;
    var distanceToPlanet: f32;
    var eye: vec3<f32>;
    var right: vec3<f32>;
    var up: vec3<f32>;
    var ro_4: vec3<f32>;
    var focal: f32;
    var screen: vec2<f32>;
    var rd_4: vec3<f32>;
    var center_1: f32;
    var foot_1: vec3<f32>;
    var impact: f32;
    var px_12: f32;
    var nearHit: f32;
    var local: f32;
    var limit_4: f32;
    var plane: f32;
    var x_4: vec3<f32>;
    var r_10: f32;
    var ringPx: f32;
    var color_3: vec3<f32> = vec3(0f);
    var n_5: vec3<f32>;
    var crust: vec3<f32>;
    var rim: f32;
    var h_4: f32;

    fragCoord_1 = fragCoord;
    let _e12 = fragCoord_1;
    let _e14 = frame;
    let _e16 = _e14.screen.xy;
    let _e24 = frame;
    let _e26 = _e24.screen.xy;
    uv_1 = ((_e12 - (0.5f * vec3<f32>(_e16.x, _e16.y, 1f).xy)) / vec2(vec3<f32>(_e26.x, _e26.y, 1f).y));
    let _e35 = frame;
    t_6 = _e35.screen.z;
    let _e40 = frame;
    u_2 = sin((0.249f * (_e40.pointer.w - 3.5f)));
    let _e49 = u_2;
    let _e51 = frame;
    yaw = ((0.303f * _e49) + _e51.pointer.x);
    let _e59 = u_2;
    let _e62 = frame;
    elev = max(0.038f, ((0.233f - (0.12f * _e59)) + _e62.pointer.y));
    let _e70 = u_2;
    distanceToPlanet = (4.18f - (0.68f * _e70));
    let _e74 = yaw;
    let _e76 = elev;
    let _e79 = elev;
    let _e81 = yaw;
    let _e83 = elev;
    eye = vec3<f32>((sin(_e74) * cos(_e76)), sin(_e79), (cos(_e81) * cos(_e83)));
    let _e88 = yaw;
    let _e91 = yaw;
    right = vec3<f32>(cos(_e88), 0f, -(sin(_e91)));
    let _e97 = eye;
    let _e98 = right;
    up = cross(_e97, _e98);
    let _e101 = eye;
    let _e102 = distanceToPlanet;
    ro_4 = (_e101 * _e102);
    let _e106 = frame;
    focal = (1.36f * exp(_e106.pointer.z));
    let _e114 = u_2;
    let _e117 = rotate((0.52f - (0.17f * _e114)));
    let _e118 = uv_1;
    let _e122 = u_2;
    let _e127 = u_2;
    screen = (_e117 * (_e118 - vec2<f32>((-0.047f + (0.078f * _e122)), (0.014f + (0.046f * _e127)))));
    let _e134 = right;
    let _e135 = screen;
    let _e138 = up;
    let _e139 = screen;
    let _e143 = eye;
    let _e144 = focal;
    rd_4 = normalize((((_e134 * _e135.x) + (_e138 * _e139.y)) - (_e143 * _e144)));
    let _e149 = ro_4;
    let _e150 = rd_4;
    center_1 = -(dot(_e149, _e150));
    let _e154 = ro_4;
    let _e155 = rd_4;
    let _e156 = center_1;
    foot_1 = (_e154 + (_e155 * _e156));
    let _e160 = foot_1;
    impact = length(_e160);
    let _e163 = center_1;
    let _e164 = frame;
    let _e166 = _e164.screen.xy;
    let _e172 = focal;
    px_12 = (_e163 / (vec3<f32>(_e166.x, _e166.y, 1f).y * _e172));
    let _e176 = center_1;
    let _e179 = impact;
    let _e180 = impact;
    nearHit = (_e176 - sqrt(max(0f, (1f - (_e179 * _e180)))));
    let _e187 = impact;
    if (_e187 < 1f) {
        let _e190 = nearHit;
        local = _e190;
    } else {
        local = 10000f;
    }
    let _e193 = local;
    limit_4 = _e193;
    let _e195 = ro_4;
    let _e200 = rd_4;
    plane = (-(_e195.y) / min(-0.0001f, _e200.y));
    let _e205 = ro_4;
    let _e206 = rd_4;
    let _e207 = plane;
    x_4 = (_e205 + (_e206 * _e207));
    let _e211 = x_4;
    r_10 = length(_e211);
    let _e216 = r_10;
    let _e217 = fwidth(_e216);
    ringPx = max(0.00018f, (0.59f * _e217));
    let _e225 = impact;
    let _e227 = px_12;
    if (_e225 > (1f - _e227)) {
        let _e230 = rd_4;
        let _e231 = space(_e230);
        color_3 = _e231;
    }
    let _e232 = impact;
    let _e234 = px_12;
    if (_e232 < (1f + _e234)) {
        {
            let _e237 = ro_4;
            let _e238 = rd_4;
            let _e239 = nearHit;
            n_5 = normalize((_e237 + (_e238 * _e239)));
            let _e244 = n_5;
            let _e245 = rd_4;
            let _e246 = t_6;
            let _e247 = px_12;
            let _e248 = lithosphere(_e244, _e245, _e246, _e247);
            crust = _e248;
            let _e250 = crust;
            let _e251 = color_3;
            let _e253 = px_12;
            let _e256 = px_12;
            let _e258 = impact;
            color_3 = mix(_e250, _e251, vec3(smoothstep((1f - _e253), (1f + _e256), _e258)));
        }
    }
    let _e262 = foot_1;
    let _e264 = impact;
    let _e271 = sat((dot((_e262 / vec3(max(0.0001f, _e264))), sun) + 0.09f));
    rim = _e271;
    let _e273 = impact;
    h_4 = abs((_e273 - 1f));
    let _e278 = color_3;
    let _e279 = rim;
    let _e293 = h_4;
    color_3 = (_e278 + ((((frost * _e279) * 1.59f) + vec3<f32>(0.19f, 0.022799999f, 0.00228f)) * exp((-(_e293) * 133f))));
    let _e300 = color_3;
    let _e301 = rim;
    let _e303 = rim;
    let _e317 = h_4;
    color_3 = (_e300 + (((((frost * _e301) * _e303) * 0.117f) + vec3<f32>(0.064f, 0.0076800003f, 0.000768f)) * exp((-(_e317) * 17f))));
    let _e324 = plane;
    let _e325 = limit_4;
    let _e327 = r_10;
    let _e331 = r_10;
    if (((_e324 < _e325) && (_e327 > 1f)) && (_e331 < 2.81f)) {
        let _e335 = color_3;
        let _e336 = x_4;
        let _e337 = rd_4;
        let _e338 = ringPx;
        let _e339 = belt(_e335, _e336, _e337, _e338);
        color_3 = _e339;
    }
    let _e340 = color_3;
    let _e341 = ro_4;
    let _e342 = rd_4;
    let _e343 = limit_4;
    let _e348 = rubble(_e340, _e341, _e342, _e343, 0.033f, 0.098f, -0.052f);
    color_3 = _e348;
    let _e349 = color_3;
    let _e350 = ro_4;
    let _e351 = rd_4;
    let _e352 = limit_4;
    let _e357 = rubble(_e349, _e350, _e351, _e352, 0.083f, 0.186f, -0.041f);
    color_3 = _e357;
    let _e358 = color_3;
    let _e359 = ro_4;
    let _e360 = rd_4;
    let _e361 = limit_4;
    let _e362 = t_6;
    let _e363 = px_12;
    let _e364 = satellite(_e358, _e359, _e360, _e361, _e362, _e363);
    color_3 = _e364;
    let _e365 = color_3;
    let _e369 = uv_1;
    let _e370 = uv_1;
    color_3 = (_e365 * max(0.19f, (1.18f - (0.51f * dot(_e369, _e370)))));
    let _e377 = color_3;
    color_3 = pow((vec3(1f) - exp((-(_e377) * 1.37f))), vec3(0.462f));
    let _e387 = color_3;
    (*fragColor) = vec4<f32>(_e387.x, _e387.y, _e387.z, 1f);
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
