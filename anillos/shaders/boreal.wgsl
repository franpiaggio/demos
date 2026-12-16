struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const sunColor: vec3<f32> = vec3<f32>(1f, 0.89f, 0.8f);
const scatter: vec3<f32> = vec3<f32>(0.19f, 0.42f, 1f);
const sun: vec3<f32> = vec3<f32>(-0.958f, 0.283f, -0.044f);

@group(0) @binding(0) 
var<uniform> frame: Frame;
var<private> finalColor: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn sat(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e8 = x_1;
    return clamp(_e8, 0f, 1f);
}

fn sq(x_2: f32) -> f32 {
    var x_3: f32;

    x_3 = x_2;
    let _e8 = x_3;
    let _e9 = x_3;
    return (_e8 * _e9);
}

fn rot(a: f32) -> mat2x2<f32> {
    var a_1: f32;

    a_1 = a;
    let _e8 = a_1;
    let _e10 = a_1;
    let _e12 = a_1;
    let _e15 = a_1;
    return mat2x2<f32>(vec2<f32>(cos(_e8), sin(_e10)), vec2<f32>(-(sin(_e12)), cos(_e15)));
}

fn hashCell(cell: vec2<i32>) -> vec2<u32> {
    var cell_1: vec2<i32>;
    var i: vec2<u32>;

    cell_1 = cell;
    let _e8 = cell_1;
    i = (vec2<u32>(_e8) * vec2<u32>(2246822519u, 3266489917u));
    let _e15 = i;
    let _e16 = i;
    i = ((_e15 ^ (_e16.yx >> vec2(13u))) * vec2<u32>(2246822519u, 668265263u));
    let _e26 = i;
    let _e27 = i;
    return ((_e26 ^ (_e27.yx >> vec2(15u))) * 2246822519u);
}

fn hash(c: vec2<i32>) -> f32 {
    var c_1: vec2<i32>;

    c_1 = c;
    let _e8 = c_1;
    let _e9 = hashCell(_e8);
    return (f32(_e9.x) * 0.00000000023283064f);
}

fn valueNoise(p: vec2<f32>) -> f32 {
    var p_1: vec2<f32>;
    var v: vec2<i32>;
    var u: vec2<f32>;

    p_1 = p;
    let _e8 = p_1;
    v = vec2<i32>(floor(_e8));
    let _e12 = p_1;
    u = fract(_e12);
    let _e15 = u;
    let _e16 = u;
    let _e20 = u;
    u = ((_e15 * _e16) * (vec2(3f) - (2f * _e20)));
    let _e25 = v;
    let _e26 = hash(_e25);
    let _e27 = v;
    let _e32 = hash((_e27 + vec2<i32>(1i, 0i)));
    let _e33 = u;
    let _e36 = v;
    let _e41 = hash((_e36 + vec2<i32>(0i, 1i)));
    let _e42 = v;
    let _e46 = hash((_e42 + vec2(1i)));
    let _e47 = u;
    let _e50 = u;
    return (mix(mix(_e26, _e32, _e33.x), mix(_e41, _e46, _e47.x), _e50.y) - 0.5f);
}

fn fbm(p_2: vec2<f32>) -> f32 {
    var p_3: vec2<f32>;
    var a_2: f32 = 0f;
    var w: f32 = 1f;
    var i_1: i32 = 0i;

    p_3 = p_2;
    loop {
        let _e14 = i_1;
        if !((_e14 < 5i)) {
            break;
        }
        {
            let _e21 = a_2;
            let _e22 = w;
            let _e23 = p_3;
            let _e24 = valueNoise(_e23);
            a_2 = (_e21 + (_e22 * _e24));
            let _e35 = p_3;
            p_3 = ((mat2x2<f32>(vec2<f32>(1.61f, 1.23f), vec2<f32>(-1.23f, 1.61f)) * _e35) + vec2(13.051f));
            let _e40 = w;
            w = (_e40 * 0.53f);
        }
        continuing {
            let _e18 = i_1;
            i_1 = (_e18 + 1i);
        }
    }
    let _e43 = a_2;
    return _e43;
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
    let _e12 = freq_1;
    let _e13 = r_1;
    a_3 = (_e12 * _e13);
    let _e16 = a_3;
    i_2 = i32(floor(_e16));
    let _e20 = i_2;
    let _e23 = hash(vec2<i32>(_e20, 955i));
    let _e24 = i_2;
    let _e29 = hash(vec2<i32>((_e24 + 1i), 955i));
    let _e32 = a_3;
    let _e41 = width_1;
    let _e42 = freq_1;
    return ((mix(_e23, _e29, smoothstep(0f, 1f, fract(_e32))) - 0.5f) * (1f - smoothstep(0.35f, 1.8f, (_e41 * _e42))));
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
    let _e15 = x_5;
    let _e16 = w_2;
    let _e18 = x_5;
    let _e19 = w_2;
    let _e21 = r_3;
    let _e22 = edge_1;
    return (1f - smoothstep((_e15 - _e16), (_e18 + _e19), abs((_e21 - _e22))));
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
    let _e12 = p_5;
    i_3 = vec2<i32>(floor(_e12));
    let _e16 = i_3;
    let _e17 = hash(_e16);
    fade = _e17;
    let _e19 = fade;
    let _e20 = th_1;
    if (_e19 < _e20) {
        return vec3(0f);
    }
    let _e24 = fade;
    let _e25 = th_1;
    let _e28 = th_1;
    k = ((_e24 - _e25) / (1f - _e28));
    let _e32 = p_5;
    let _e38 = i_3;
    let _e42 = hashCell((_e38 + vec2(15i)));
    v_1 = ((fract(_e32) - vec2(0.14f)) - ((0.72f * vec2<f32>(_e42)) * 0.00000000023283064f));
    let _e49 = v_1;
    let _e50 = v_1;
    let _e52 = rad_1;
    let _e53 = sq(_e52);
    q = (dot(_e49, _e50) / _e53);
    let _e64 = i_3;
    let _e68 = hash((_e64 - vec2(50i)));
    let _e71 = q;
    let _e75 = q;
    let _e83 = k;
    let _e85 = k;
    let _e87 = k;
    return ((((mix(vec3<f32>(1f, 0.61f, 0.3f), vec3<f32>(0.36f, 0.63f, 1f), vec3(_e68)) * (exp(-(_e71)) + (0.068f * exp((-(_e75) * 0.099f))))) * _e83) * _e85) * _e87);
}

fn sky(ray: vec3<f32>) -> vec3<f32> {
    var ray_1: vec3<f32>;
    var p_6: vec2<f32>;
    var dust: f32;
    var band: f32;
    var tint: vec3<f32>;
    var c_2: vec3<f32>;

    ray_1 = ray;
    let _e11 = ray_1;
    let _e14 = ray_1;
    p_6 = (_e11.xz / vec2((1f - _e14.y)));
    let _e21 = p_6;
    let _e23 = fbm((9.5f * _e21));
    let _e26 = p_6;
    let _e28 = fbm((52f * _e26));
    dust = (_e23 + (0.33f * _e28));
    let _e33 = dust;
    let _e36 = p_6;
    let _e40 = p_6;
    let _e45 = dust;
    band = exp(((3.8f * _e33) - (6f * abs((((_e36.x - 0.24f) - (_e40.y * 0.42f)) - (_e45 * 0.1f))))));
    let _e63 = dust;
    let _e65 = sat((0.5f + _e63));
    tint = mix(vec3<f32>(0.06f, 0.21f, 0.42f), vec3<f32>(0.51f, 0.25f, 0.21f), vec3(_e65));
    let _e73 = tint;
    let _e76 = band;
    c_2 = (vec3<f32>(0.00036f, 0.00055f, 0.00185f) + ((_e73 * 0.013f) * _e76));
    let _e80 = c_2;
    let _e81 = p_6;
    let _e86 = starLayer((_e81 * 298f), 0.82f, 0.074f);
    c_2 = (_e80 + (_e86 * 0.19f));
    let _e90 = c_2;
    let _e91 = p_6;
    let _e96 = starLayer((_e91 * 121f), 0.956f, 0.048f);
    c_2 = (_e90 + (_e96 * 0.87f));
    let _e100 = c_2;
    let _e101 = p_6;
    let _e106 = starLayer((_e101 * 48f), 0.987f, 0.024f);
    c_2 = (_e100 + (_e106 * 4.7f));
    let _e110 = c_2;
    return _e110;
}

fn profile(r_4: f32, w_3: f32) -> f32 {
    var r_5: f32;
    var w_4: f32;
    var h: f32;
    var grain: f32;

    r_5 = r_4;
    w_4 = w_3;
    let _e14 = r_5;
    let _e16 = w_4;
    let _e20 = section(_e14, 1.32f, (_e16 + 0.081f), 0.18f);
    let _e23 = r_5;
    let _e25 = w_4;
    let _e29 = section(_e23, 1.395f, (_e25 + 0.004f), 0.028f);
    let _e33 = r_5;
    let _e35 = w_4;
    let _e37 = section(_e33, 1.455f, _e35, 0.005f);
    let _e41 = r_5;
    let _e43 = w_4;
    let _e47 = section(_e41, 1.661f, (_e43 + 0.002f), 0.12f);
    let _e51 = r_5;
    let _e53 = w_4;
    let _e55 = section(_e51, 1.842f, _e53, 0.036f);
    let _e59 = r_5;
    let _e61 = w_4;
    let _e63 = section(_e59, 1.922f, _e61, 0.026f);
    let _e67 = r_5;
    let _e69 = w_4;
    let _e71 = section(_e67, 2.118f, _e69, 0.091f);
    let _e75 = r_5;
    let _e77 = w_4;
    let _e79 = section(_e75, 2.239f, _e77, 0.005f);
    let _e83 = r_5;
    let _e85 = w_4;
    let _e87 = section(_e83, 2.267f, _e85, 0.003f);
    let _e91 = r_5;
    let _e93 = w_4;
    let _e97 = section(_e91, 2.55f, (_e93 + 0.13f), 0.16f);
    h = ((((((((((0.028f * _e20) + (0.24f * _e29)) + (0.63f * _e37)) + (0.53f * _e47)) + (0.26f * _e55)) + (0.13f * _e63)) + (0.52f * _e71)) + (0.38f * _e79)) + (0.64f * _e87)) + (0.06f * _e97));
    let _e101 = h;
    let _e104 = r_5;
    let _e106 = w_4;
    let _e108 = section(_e104, 1.669f, _e106, 0.008f);
    h = (_e101 * (1f - (0.89f * _e108)));
    let _e112 = h;
    let _e115 = r_5;
    let _e117 = w_4;
    let _e119 = section(_e115, 1.583f, _e117, 0.01f);
    h = (_e112 * (1f - (0.63f * _e119)));
    let _e123 = h;
    let _e126 = r_5;
    let _e128 = w_4;
    let _e130 = section(_e126, 2.09f, _e128, 0.006f);
    h = (_e123 * (1f - (0.91f * _e130)));
    let _e134 = r_5;
    let _e136 = w_4;
    let _e137 = radial(_e134, 19f, _e136);
    let _e139 = r_5;
    let _e141 = w_4;
    let _e142 = radial(_e139, 72f, _e141);
    let _e146 = r_5;
    let _e148 = w_4;
    let _e149 = radial(_e146, 201f, _e148);
    let _e153 = r_5;
    let _e155 = w_4;
    let _e156 = radial(_e153, 411f, _e155);
    let _e160 = r_5;
    let _e162 = w_4;
    let _e163 = radial(_e160, 999f, _e162);
    grain = ((((_e137 + (0.81f * _e142)) + (0.77f * _e149)) + (0.54f * _e156)) + (0.36f * _e163));
    let _e167 = h;
    let _e169 = grain;
    return (_e167 * exp2((2.25f * _e169)));
}

fn ice(c_3: vec3<f32>, x_6: vec3<f32>, dir: vec3<f32>, radius: f32, w_5: f32) -> vec3<f32> {
    var c_4: vec3<f32>;
    var x_7: vec3<f32>;
    var dir_1: vec3<f32>;
    var radius_1: f32;
    var w_6: f32;
    var d: f32;
    var shade: f32;
    var onDaySide: f32;
    var opacity: f32;
    var iron: f32;
    var dust_1: vec3<f32>;
    var grain_1: f32;
    var albedo: vec3<f32>;
    var light: vec3<f32>;

    c_4 = c_3;
    x_7 = x_6;
    dir_1 = dir;
    radius_1 = radius;
    w_6 = w_5;
    let _e19 = radius_1;
    let _e20 = w_6;
    let _e21 = profile(_e19, _e20);
    d = _e21;
    let _e23 = x_7;
    let _e25 = x_7;
    shade = length((_e23 - (sun * min(0f, dot(_e25, sun)))));
    let _e34 = shade;
    onDaySide = smoothstep(0.981f, 1.032f, _e34);
    let _e38 = d;
    let _e43 = dir_1;
    opacity = (1f - exp(((-(_e38) * 2.4f) / max(0.03f, abs(_e43.y)))));
    let _e53 = radius_1;
    let _e62 = radius_1;
    let _e64 = w_6;
    let _e65 = radial(_e62, 41f, _e64);
    let _e68 = sat(((0.4f + (0.61f * sin(((_e53 * 13f) + 2.7f)))) + (0.29f * _e65)));
    iron = _e68;
    let _e78 = iron;
    dust_1 = mix(vec3<f32>(0.26f, 0.45f, 0.72f), vec3<f32>(0.7f, 0.47f, 0.32f), vec3(_e78));
    let _e83 = frame;
    let _e87 = rot((0.08f * _e83.screen.z));
    let _e88 = x_7;
    let _e93 = valueNoise(((_e87 * _e88.xz) * 289f));
    grain_1 = _e93;
    let _e95 = dust_1;
    let _e97 = d;
    let _e103 = grain_1;
    albedo = (_e95 * ((0.16f + (sqrt(_e97) * 0.43f)) + (0.051f * _e103)));
    let _e108 = onDaySide;
    light = ((sunColor * _e108) + vec3<f32>(0.0075999997f, 0.0168f, 0.04f));
    let _e121 = c_4;
    let _e122 = albedo;
    let _e123 = light;
    let _e125 = opacity;
    return mix(_e121, (_e122 * _e123), vec3(_e125));
}

fn eddy(p_7: vec2<f32>, center: vec2<f32>, diameter: f32, turns: f32) -> vec2<f32> {
    var p_8: vec2<f32>;
    var center_1: vec2<f32>;
    var diameter_1: f32;
    var turns_1: f32;
    var delta: vec2<f32>;

    p_8 = p_7;
    center_1 = center;
    diameter_1 = diameter;
    turns_1 = turns;
    let _e17 = p_8;
    let _e18 = center_1;
    delta = (_e17 - _e18);
    let _e21 = center_1;
    let _e22 = turns_1;
    let _e23 = delta;
    let _e24 = delta;
    let _e27 = diameter_1;
    let _e28 = sq(_e27);
    let _e32 = rot((_e22 * exp((-(dot(_e23, _e24)) / _e28))));
    let _e33 = delta;
    return (_e21 + (_e32 * _e33));
}

fn weather(n: vec3<f32>) -> vec3<f32> {
    var n_1: vec3<f32>;
    var p_9: vec2<f32>;
    var r_6: f32;
    var core: f32;
    var phase: f32;
    var q_1: vec2<f32>;
    var a_4: f32;
    var b: f32;
    var warp: vec2<f32>;
    var drift: f32;
    var lace: f32;
    var lat: f32;
    var spiral: f32;
    var belts: f32;
    var eye: f32;
    var v_2: f32;
    var cloud: vec3<f32>;

    n_1 = n;
    let _e12 = frame;
    let _e16 = rot((0.08f * _e12.screen.z));
    let _e17 = n_1;
    let _e22 = n_1;
    p_9 = ((_e16 * _e17.xz) * sqrt((2f / (1f + _e22.y))));
    let _e29 = p_9;
    let _e36 = eddy(_e29, vec2<f32>(0.84f, -0.11f), 0.151f, 3.75f);
    p_9 = _e36;
    let _e37 = p_9;
    let _e45 = eddy(_e37, vec2<f32>(-0.24f, 0.72f), 0.065f, -3.8f);
    p_9 = _e45;
    let _e46 = p_9;
    let _e53 = eddy(_e46, vec2<f32>(-0.62f, 0.76f), 0.123f, 4f);
    p_9 = _e53;
    let _e54 = p_9;
    let _e62 = eddy(_e54, vec2<f32>(-0.21f, -0.65f), 0.08f, 5.6f);
    p_9 = _e62;
    let _e63 = p_9;
    r_6 = length(_e63);
    let _e68 = r_6;
    let _e70 = r_6;
    core = exp(((-5.2f * _e68) * _e70));
    let _e74 = r_6;
    let _e77 = core;
    let _e83 = r_6;
    let _e89 = frame;
    let _e94 = r_6;
    phase = (((_e74 * (3.8f + (5.5f * _e77))) + (2.6f * atan((3.8f * _e83)))) + (0.21f * sin(((_e89.screen.z * 0.37f) + (_e94 * 10f)))));
    let _e102 = phase;
    let _e103 = rot(_e102);
    let _e104 = p_9;
    q_1 = (_e103 * _e104);
    let _e107 = p_9;
    let _e110 = fbm((_e107 * 8f));
    a_4 = _e110;
    let _e112 = q_1;
    let _e115 = a_4;
    let _e120 = fbm(((_e112 * 5.6f) - vec2((_e115 * 0.91f))));
    b = _e120;
    let _e122 = a_4;
    let _e123 = b;
    warp = vec2<f32>(_e122, _e123);
    let _e127 = p_9;
    let _e129 = warp;
    let _e133 = fbm(((19f * _e127) + (_e129 * 2.12f)));
    drift = _e133;
    let _e136 = p_9;
    let _e138 = warp;
    let _e142 = drift;
    let _e147 = fbm((((24f * _e136) + (_e138 * 2.76f)) + vec2((_e142 * 1.15f))));
    lace = _e147;
    let _e149 = r_6;
    let _e151 = b;
    let _e155 = a_4;
    let _e159 = drift;
    let _e163 = lace;
    lat = ((((_e149 + (0.055f * _e151)) + (0.018f * _e155)) + (0.011f * _e159)) + (0.006f * _e163));
    let _e168 = q_1;
    let _e172 = q_1;
    let _e177 = r_6;
    spiral = ((1f + (((_e168.x * 0.71f) + (_e172.y * 0.71f)) / max(_e177, 0.01f))) * 0.5f);
    let _e187 = lat;
    let _e194 = lat;
    let _e202 = lat;
    let _e206 = valueNoise(vec2<f32>(4f, (_e202 * 62f)));
    let _e211 = lat;
    let _e215 = valueNoise(vec2<f32>(5f, (_e211 * 175f)));
    belts = ((((0.41f + (0.135f * sin((_e187 * 22f)))) - (0.096f * sin((_e194 * 68.5f)))) + (0.15f * _e206)) + (0.09f * _e215));
    let _e219 = r_6;
    let _e221 = a_4;
    let _e228 = sq((((_e219 + (0.023f * _e221)) - 0.085f) * 37f));
    eye = exp(-(_e228));
    let _e232 = belts;
    let _e233 = b;
    let _e237 = drift;
    let _e241 = lace;
    let _e245 = core;
    let _e247 = spiral;
    let _e254 = eye;
    v_2 = (((((_e232 + (_e233 * 0.44f)) + (_e237 * 0.23f)) + (_e241 * 0.16f)) + (_e245 * ((0.48f * _e247) - 0.11f))) + (0.42f * _e254));
    let _e269 = v_2;
    cloud = mix(vec3<f32>(0.007f, 0.016f, 0.07f), vec3<f32>(0.04f, 0.107f, 0.41f), vec3(smoothstep(-0.13f, 0.49f, _e269)));
    let _e274 = cloud;
    let _e281 = v_2;
    cloud = mix(_e274, vec3<f32>(0.39f, 0.28f, 0.65f), vec3(smoothstep(0.23f, 0.73f, _e281)));
    let _e285 = cloud;
    let _e292 = v_2;
    cloud = mix(_e285, vec3<f32>(0.86f, 0.86f, 1.05f), vec3(smoothstep(0.54f, 0.99f, _e292)));
    let _e296 = cloud;
    let _e301 = r_6;
    let _e303 = a_4;
    cloud = (_e296 * (0.06f + (0.94f * smoothstep(0.041f, 0.067f, (_e301 + (0.02f * _e303))))));
    let _e310 = cloud;
    let _e313 = a_4;
    let _e316 = sat((_e313 + 0.5f));
    let _e322 = r_6;
    let _e324 = r_6;
    cloud = (_e310 + (((0.04f + (0.2f * _e316)) * scatter) * exp(((-155f * _e322) * _e324))));
    let _e329 = cloud;
    let _e332 = lace;
    let _e336 = drift;
    return (_e329 * ((1.04f + (0.39f * _e332)) + (0.19f * _e336)));
}

fn aurora(foot: vec3<f32>, ray_2: vec3<f32>) -> vec3<f32> {
    var foot_1: vec3<f32>;
    var ray_3: vec3<f32>;
    var rr: f32;
    var emission: vec3<f32> = vec3(0f);
    var spin: mat2x2<f32>;
    var t0_: f32;
    var t1_: f32;
    var dt: f32;
    var k_1: i32 = 0i;
    var x_8: vec3<f32>;
    var h_1: f32;
    var q_2: vec2<f32>;
    var d_1: f32;
    var v_3: vec2<f32>;
    var arc: f32;
    var u_1: f32;
    var lines: f32;
    var curtain: f32;
    var streak: f32;
    var glow: f32;
    var emissionColor: vec3<f32>;
    var weight: f32;

    foot_1 = foot;
    ray_3 = ray_2;
    let _e13 = foot_1;
    let _e14 = foot_1;
    rr = dot(_e13, _e14);
    let _e20 = frame;
    let _e25 = rot((_e20.screen.z * 0.115f));
    spin = _e25;
    let _e28 = rr;
    t0_ = sqrt(max((1f - _e28), 0f));
    let _e37 = rr;
    t1_ = sqrt(max((1.21f - _e37), 0f));
    let _e43 = foot_1;
    let _e45 = ray_3;
    let _e47 = t1_;
    if ((_e43.y - (_e45.y * _e47)) < 0.56f) {
        return vec3(0f);
    }
    let _e54 = t1_;
    let _e55 = t0_;
    dt = ((_e54 - _e55) / 20f);
    loop {
        let _e62 = k_1;
        if !((_e62 < 20i)) {
            break;
        }
        {
            let _e69 = foot_1;
            let _e70 = ray_3;
            let _e71 = t0_;
            let _e72 = dt;
            let _e73 = k_1;
            x_8 = (_e69 - (_e70 * (_e71 + (_e72 * (f32(_e73) + 0.5f)))));
            let _e83 = x_8;
            h_1 = (10f * (length(_e83) - 1f));
            let _e89 = spin;
            let _e90 = x_8;
            q_2 = ((_e89 * _e90.xz) - vec2<f32>(0.043f, -0.041f));
            let _e99 = q_2;
            d_1 = length(_e99);
            let _e102 = q_2;
            let _e103 = d_1;
            v_3 = (_e102 / vec2(max(_e103, 0.001f)));
            let _e109 = v_3;
            let _e112 = frame;
            let _e119 = valueNoise(((_e109 * 5.5f) + vec2((_e112.screen.z * 0.25f))));
            let _e121 = v_3;
            let _e124 = frame;
            let _e131 = valueNoise(((_e121 * 17f) - vec2((_e124.screen.z * 0.39f))));
            arc = (_e119 + (0.41f * _e131));
            let _e135 = d_1;
            let _e139 = h_1;
            let _e142 = arc;
            u_1 = (((_e135 - 0.55f) - (0.085f * _e139)) + (_e142 * 0.089f));
            let _e147 = v_3;
            let _e150 = arc;
            let _e156 = frame;
            let _e162 = valueNoise((((_e147 * 59f) + vec2((_e150 * 5f))) + vec2((0.47f * _e156.screen.z))));
            lines = _e162;
            let _e164 = u_1;
            let _e167 = sq((_e164 * 105f));
            let _e171 = u_1;
            let _e176 = sq(((_e171 + 0.034f) * 142f));
            curtain = (exp(-(_e167)) + (0.36f * exp(-(_e176))));
            let _e183 = lines;
            let _e186 = h_1;
            let _e190 = arc;
            streak = exp2((((2.3f * _e183) - (4.7f * _e186)) + (1.36f * _e190)));
            let _e195 = u_1;
            glow = exp((-(abs(_e195)) * 20f));
            let _e210 = h_1;
            emissionColor = mix(vec3<f32>(0.031f, 1f, 0.38f), vec3<f32>(0.08f, 0.5f, 1f), vec3(_e210));
            let _e216 = x_8;
            let _e221 = h_1;
            weight = (smoothstep(0.56f, 0.69f, _e216.y) * smoothstep(0f, 0.15f, _e221));
            let _e225 = emission;
            let _e226 = weight;
            let _e227 = emissionColor;
            let _e229 = curtain;
            let _e230 = streak;
            let _e232 = glow;
            let _e236 = h_1;
            emission = (_e225 + ((_e226 * _e227) * ((_e229 * _e230) + ((_e232 * 0.071f) * (1f - _e236)))));
        }
        continuing {
            let _e66 = k_1;
            k_1 = (_e66 + 1i);
        }
    }
    let _e242 = emission;
    let _e244 = dt;
    return (_e242 * min(0.35f, (_e244 * 50f)));
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var uv: vec2<f32>;
    var s: f32;
    var tilt: f32;
    var yaw: f32;
    var dist: f32;
    var f: f32;
    var back: vec3<f32>;
    var right: vec3<f32>;
    var up: vec3<f32>;
    var q_3: vec2<f32>;
    var ro: vec3<f32>;
    var rd: vec3<f32>;
    var t: f32;
    var foot_2: vec3<f32>;
    var b_1: f32;
    var aa: f32;
    var hit: f32;
    var plane: f32;
    var x_9: vec3<f32>;
    var r_7: f32;
    var w_7: f32;
    var c_5: vec3<f32> = vec3(0f);
    var n_2: vec3<f32>;
    var mu: f32;
    var facing: f32;
    var planet: vec3<f32>;
    var shadow: f32 = 1f;
    var ambient: vec3<f32>;
    var light_1: vec3<f32>;
    var rim: f32;

    fragCoord_1 = fragCoord;
    let _e12 = fragCoord_1;
    let _e14 = frame;
    let _e16 = _e14.screen.xy;
    let _e24 = frame;
    let _e26 = _e24.screen.xy;
    uv = ((_e12 - (0.5f * vec3<f32>(_e16.x, _e16.y, 1f).xy)) / vec2(vec3<f32>(_e26.x, _e26.y, 1f).y));
    let _e37 = frame;
    s = (0.5f + (0.5f * sin(((_e37.pointer.w * 0.333f) - 1.16f))));
    let _e50 = s;
    let _e54 = frame;
    tilt = min(1.56f, ((1.31f - (_e50 * 0.55f)) + _e54.pointer.y));
    let _e63 = s;
    let _e66 = frame;
    yaw = ((-0.34f + (0.83f * _e63)) + _e66.pointer.x);
    let _e73 = s;
    dist = (5.01f - (1.82f * _e73));
    let _e78 = frame;
    f = (1.45f * exp(_e78.pointer.z));
    let _e84 = yaw;
    let _e86 = tilt;
    let _e89 = tilt;
    let _e91 = yaw;
    let _e93 = tilt;
    back = vec3<f32>((sin(_e84) * cos(_e86)), sin(_e89), (cos(_e91) * cos(_e93)));
    let _e98 = yaw;
    let _e101 = yaw;
    right = vec3<f32>(cos(_e98), 0f, -(sin(_e101)));
    let _e106 = back;
    let _e107 = right;
    up = cross(_e106, _e107);
    let _e112 = s;
    let _e115 = rot((0.065f + (0.738f * _e112)));
    let _e116 = uv;
    let _e120 = s;
    let _e125 = s;
    q_3 = (_e115 * (_e116 - vec2<f32>((-0.1f + (0.33f * _e120)), (0.046f - (0.125f * _e125)))));
    let _e132 = dist;
    let _e133 = back;
    ro = (_e132 * _e133);
    let _e136 = q_3;
    let _e138 = right;
    let _e140 = q_3;
    let _e142 = up;
    let _e145 = f;
    let _e146 = back;
    rd = normalize((((_e136.x * _e138) + (_e140.y * _e142)) - (_e145 * _e146)));
    let _e151 = ro;
    let _e152 = rd;
    t = -(dot(_e151, _e152));
    let _e156 = ro;
    let _e157 = rd;
    let _e158 = t;
    foot_2 = (_e156 + (_e157 * _e158));
    let _e162 = foot_2;
    b_1 = length(_e162);
    let _e166 = t;
    let _e168 = f;
    let _e169 = frame;
    let _e171 = _e169.screen.xy;
    aa = ((0.7f * _e166) / (_e168 * vec3<f32>(_e171.x, _e171.y, 1f).y));
    let _e180 = t;
    let _e183 = b_1;
    let _e184 = b_1;
    hit = (_e180 - sqrt(max(0f, (1f - (_e183 * _e184)))));
    let _e191 = ro;
    let _e196 = rd;
    plane = (-(_e191.y) / min(-0.0001f, _e196.y));
    let _e201 = ro;
    let _e202 = rd;
    let _e203 = plane;
    x_9 = (_e201 + (_e202 * _e203));
    let _e207 = x_9;
    r_7 = length(_e207);
    let _e211 = r_7;
    let _e212 = fwidth(_e211);
    w_7 = (0.59f * _e212);
    let _e218 = b_1;
    let _e220 = aa;
    if (_e218 > (1f - _e220)) {
        let _e223 = rd;
        let _e224 = sky(_e223);
        c_5 = _e224;
    }
    let _e225 = b_1;
    let _e227 = aa;
    if (_e225 < (1f + _e227)) {
        {
            let _e230 = ro;
            let _e231 = rd;
            let _e232 = hit;
            n_2 = normalize((_e230 + (_e231 * _e232)));
            let _e237 = n_2;
            mu = dot(_e237, sun);
            let _e240 = rd;
            let _e241 = n_2;
            let _e244 = sat(-(dot(_e240, _e241)));
            facing = _e244;
            let _e246 = n_2;
            let _e247 = weather(_e246);
            planet = _e247;
            let _e251 = n_2;
            if (_e251.y < 0f) {
                let _e257 = n_2;
                let _e258 = n_2;
                let _e270 = profile(length((_e257 - ((sun * _e258.y) / vec3(0.283f)))), 0.008f);
                shadow = exp((-3.2f * _e270));
            }
            let _e288 = n_2;
            ambient = (vec3<f32>(0.012f, 0.021f, 0.039f) + (vec3<f32>(0.00513f, 0.01134f, 0.027f) * exp((-6f * abs(_e288.y)))));
            let _e305 = mu;
            let _e313 = shadow;
            light_1 = ((vec3<f32>(1.74f, 1.5486f, 1.3920001f) * pow(max((_e305 + 0.075f), 0f), 0.76f)) * _e313);
            let _e316 = planet;
            let _e317 = light_1;
            let _e318 = ambient;
            let _e322 = facing;
            planet = (_e316 * ((_e317 + _e318) * (0.5f + (0.5f * pow(_e322, 0.3f)))));
            let _e329 = planet;
            let _e339 = mu;
            let _e342 = sat((_e339 + 0.18f));
            let _e355 = facing;
            planet = (_e329 + (((vec3<f32>(0.0874f, 0.19319999f, 0.46f) * _e342) + vec3<f32>(0.0055099996f, 0.01218f, 0.029f)) * pow((1f - _e355), 3.2f)));
            let _e361 = planet;
            let _e362 = c_5;
            let _e364 = aa;
            let _e367 = aa;
            let _e369 = b_1;
            c_5 = mix(_e361, _e362, vec3(smoothstep((1f - _e364), (1f + _e367), _e369)));
        }
    }
    let _e373 = foot_2;
    let _e374 = b_1;
    let _e382 = sat((dot((_e373 / vec3(max(_e374, 0.000001f))), sun) + 0.24f));
    rim = _e382;
    let _e384 = c_5;
    let _e400 = b_1;
    let _e407 = rim;
    c_5 = (_e384 + (((1.04f * mix(scatter, sunColor, vec3(0.28f))) * exp((-123f * abs((_e400 - 1f))))) * (_e407 + 0.011f)));
    let _e412 = c_5;
    let _e424 = b_1;
    let _e431 = rim;
    let _e432 = sq(_e431);
    c_5 = (_e412 + ((vec3<f32>(0.01957f, 0.043259997f, 0.103f) * exp((-17f * abs((_e424 - 1f))))) * _e432));
    let _e435 = plane;
    let _e436 = hit;
    let _e438 = b_1;
    let _e442 = r_7;
    let _e446 = r_7;
    if ((((_e435 < _e436) || (_e438 > 1f)) && (_e442 > 1.04f)) && (_e446 < 2.91f)) {
        let _e450 = c_5;
        let _e451 = x_9;
        let _e452 = rd;
        let _e453 = r_7;
        let _e454 = w_7;
        let _e455 = ice(_e450, _e451, _e452, _e453, _e454);
        c_5 = _e455;
    }
    let _e456 = b_1;
    if (_e456 < 1.1f) {
        let _e459 = c_5;
        let _e460 = foot_2;
        let _e461 = rd;
        let _e462 = aurora(_e460, _e461);
        c_5 = (_e459 + _e462);
    }
    let _e464 = c_5;
    let _e468 = uv;
    let _e469 = uv;
    c_5 = (_e464 * max(0.26f, (1.12f - (0.48f * dot(_e468, _e469)))));
    let _e478 = c_5;
    let _e488 = pow((vec3(1f) - exp((-1.64f * max(_e478, vec3(0f))))), vec3(0.467f));
    (*fragColor) = vec4<f32>(_e488.x, _e488.y, _e488.z, 1f);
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
