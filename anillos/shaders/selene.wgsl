struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const solar: vec3<f32> = vec3<f32>(1f, 0.845f, 0.656f);
const frost: vec3<f32> = vec3<f32>(0.38f, 0.73f, 1f);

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
    let _e23 = u;
    u = ((_e17 * _e18) * (vec2(3f) - (2f * _e23)));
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

fn stripe(r_2: f32, edge: f32, w_1: f32, x_4: f32) -> f32 {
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
        {
            return vec3(0f);
        }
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

fn sky(dir: vec3<f32>) -> vec3<f32> {
    var dir_1: vec3<f32>;
    var p_6: vec2<f32>;
    var n: f32;
    var y: f32;
    var a_4: f32;
    var space: vec3<f32>;

    dir_1 = dir;
    let _e10 = dir_1;
    let _e12 = dir_1;
    let _e16 = dir_1;
    p_6 = vec2<f32>(atan2(_e10.x, -(_e12.z)), asin(_e16.y));
    let _e21 = p_6;
    let _e26 = fbm((_e21 * vec2<f32>(13f, 16f)));
    n = _e26;
    let _e28 = dir_1;
    let _e31 = dir_1;
    let _e38 = n;
    y = abs((((_e28.y + (0.23f * _e31.x)) - 0.18f) + (0.091f * _e38)));
    let _e45 = y;
    let _e48 = n;
    let _e52 = p_6;
    let _e55 = fbm((_e52 * 44f));
    a_4 = exp((((-7.2f * _e45) + (3.15f * _e48)) + (1.2f * _e55)));
    let _e64 = a_4;
    let _e85 = y;
    space = (vec3<f32>(0.00028f, 0.00071f, 0.0019f) + (_e64 * mix(vec3<f32>(0.004f, 0.00312f, 0.00208f), vec3<f32>(0.00532f, 0.0102200005f, 0.014f), vec3(smoothstep(0.013f, 0.23f, _e85)))));
    let _e92 = space;
    let _e93 = p_6;
    let _e98 = starLayer((_e93 * 202f), 0.889f, 0.089f);
    let _e101 = a_4;
    space = (_e92 + (_e98 * (0.16f + (0.31f * min(_e101, 1f)))));
    let _e108 = space;
    let _e109 = p_6;
    let _e114 = starLayer((_e109 * 89f), 0.934f, 0.061f);
    let _e117 = p_6;
    let _e122 = starLayer((_e117 * 29f), 0.976f, 0.024f);
    space = (_e108 + ((_e114 * 0.72f) + (_e122 * 3.1f)));
    let _e127 = space;
    return _e127;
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
    let _e19 = stripe(_e13, 1.33f, (_e15 + 0.07f), 0.17f);
    a_5 = (0.13f * _e19);
    let _e22 = a_5;
    let _e24 = r_5;
    let _e26 = w_4;
    let _e28 = stripe(_e24, 1.49f, _e26, 0.051f);
    a_5 = (_e22 + (0.3f * _e28));
    let _e31 = a_5;
    let _e33 = r_5;
    let _e35 = w_4;
    let _e37 = stripe(_e33, 1.716f, _e35, 0.17f);
    a_5 = (_e31 + (0.93f * _e37));
    let _e40 = a_5;
    let _e42 = r_5;
    let _e44 = w_4;
    let _e46 = stripe(_e42, 1.943f, _e44, 0.028f);
    a_5 = (_e40 + (0.33f * _e46));
    let _e49 = a_5;
    let _e51 = r_5;
    let _e53 = w_4;
    let _e57 = stripe(_e51, 2.021f, (_e53 + 0.016f), 0.071f);
    a_5 = (_e49 + (0.072f * _e57));
    let _e60 = a_5;
    let _e62 = r_5;
    let _e64 = w_4;
    let _e66 = stripe(_e62, 2.202f, _e64, 0.128f);
    a_5 = (_e60 + (0.5f * _e66));
    let _e69 = a_5;
    let _e71 = r_5;
    let _e73 = w_4;
    let _e75 = stripe(_e71, 2.432f, _e73, 0.009f);
    a_5 = (_e69 + (0.23f * _e75));
    let _e78 = a_5;
    let _e80 = r_5;
    let _e82 = w_4;
    let _e86 = stripe(_e80, 2.471f, (_e82 + 0.036f), 0.082f);
    a_5 = (_e78 + (0.044f * _e86));
    let _e89 = a_5;
    let _e91 = r_5;
    let _e93 = w_4;
    let _e95 = stripe(_e91, 2.576f, _e93, 0.004f);
    a_5 = (_e89 + (0.13f * _e95));
    let _e98 = a_5;
    let _e101 = r_5;
    let _e103 = w_4;
    let _e105 = stripe(_e101, 1.61f, _e103, 0.008f);
    a_5 = (_e98 * (1f - (0.96f * _e105)));
    let _e109 = a_5;
    let _e112 = r_5;
    let _e114 = w_4;
    let _e116 = stripe(_e112, 1.852f, _e114, 0.014f);
    a_5 = (_e109 * (1f - (0.76f * _e116)));
    let _e120 = a_5;
    let _e123 = r_5;
    let _e125 = w_4;
    let _e127 = stripe(_e123, 2.114f, _e125, 0.006f);
    a_5 = (_e120 * (1f - (0.93f * _e127)));
    let _e131 = a_5;
    let _e134 = r_5;
    let _e136 = w_4;
    let _e138 = stripe(_e134, 2.28f, _e136, 0.013f);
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

fn marble(n_1: vec3<f32>, t: f32) -> vec3<f32> {
    var n_2: vec3<f32>;
    var t_1: f32;
    var p_9: vec2<f32>;
    var wind: f32;
    var drift: f32;
    var rift: f32;
    var polar: f32;
    var spin: vec2<f32>;
    var ice: f32;
    var y_1: f32;
    var v_2: f32;
    var jade: vec3<f32>;
    var snow: vec3<f32>;
    var tint: vec3<f32>;

    n_2 = n_1;
    t_1 = t;
    let _e12 = n_2;
    let _e14 = n_2;
    let _e21 = t_1;
    let _e26 = n_2;
    p_9 = vec2<f32>((atan2(_e12.x, (_e14.z + 0.00001f)) - (0.23f * sin((0.155f * _e21)))), _e26.y);
    let _e31 = p_9;
    let _e39 = p_9;
    wind = (sin(((17f * _e31.y) + 0.8f)) + (0.63f * sin((41f * _e39.y))));
    let _e46 = p_9;
    let _e48 = wind;
    p_9 = (_e46 + vec2<f32>((0.022f * _e48), 0f));
    let _e53 = p_9;
    let _e62 = whirl(_e53, vec2<f32>(-0.494f, 0.09f), vec2<f32>(0.206f, 0.073f), 4.38f);
    p_9 = _e62;
    let _e63 = p_9;
    let _e75 = t_1;
    let _e80 = whirl(_e63, vec2<f32>(-0.233f, 0.275f), vec2<f32>(0.156f, 0.076f), (-4.51f + (0.47f * sin((0.25f * _e75)))));
    p_9 = _e80;
    let _e81 = p_9;
    let _e89 = whirl(_e81, vec2<f32>(0.298f, 0.26f), vec2<f32>(0.27f, 0.129f), 5.14f);
    p_9 = _e89;
    let _e90 = p_9;
    let _e99 = whirl(_e90, vec2<f32>(0.62f, 0.167f), vec2<f32>(0.114f, 0.061f), -3.85f);
    p_9 = _e99;
    let _e100 = p_9;
    let _e102 = wind;
    p_9 = (_e100 + vec2<f32>((0.012f * _e102), 0f));
    let _e107 = p_9;
    let _e112 = fbm((_e107 * vec2<f32>(16f, 37f)));
    drift = _e112;
    let _e114 = p_9;
    let _e120 = drift;
    let _e124 = fbm(((_e114 * vec2<f32>(29f, 103f)) + vec2((1.75f * _e120))));
    rift = _e124;
    let _e126 = n_2;
    if (abs(_e126.y) > 0.774f) {
        {
            let _e133 = n_2;
            polar = smoothstep(0.774f, 0.914f, abs(_e133.y));
            let _e139 = t_1;
            let _e142 = n_2;
            let _e144 = n_2;
            let _e149 = rot(((0.047f * _e139) + (3.75f * dot(_e142.xz, _e144.xz))));
            let _e150 = n_2;
            spin = (_e149 * _e150.xz);
            let _e154 = spin;
            let _e157 = fbm((_e154 * 21.6f));
            ice = _e157;
            let _e159 = drift;
            let _e160 = ice;
            let _e161 = polar;
            drift = mix(_e159, _e160, _e161);
            let _e163 = rift;
            let _e164 = spin;
            let _e167 = ice;
            let _e170 = fbm(((_e164 * 63.1f) + vec2(_e167)));
            let _e171 = polar;
            rift = mix(_e163, _e170, _e171);
        }
    }
    let _e173 = p_9;
    let _e176 = drift;
    let _e180 = rift;
    y_1 = ((_e173.y + (0.021f * _e176)) + (0.009f * _e180));
    let _e187 = y_1;
    let _e196 = y_1;
    v_2 = ((0.485f + (0.111f * sin(((14f * _e187) + 0.7f)))) + (0.092f * cos((35f * _e196))));
    let _e202 = v_2;
    let _e204 = y_1;
    let _e209 = valueNoise(vec2<f32>((_e204 * 16f), 8f));
    let _e212 = y_1;
    let _e217 = valueNoise(vec2<f32>((_e212 * 49f), 18f));
    v_2 = (_e202 + ((0.46f * _e209) + (0.23f * _e217)));
    let _e221 = v_2;
    let _e223 = y_1;
    let _e228 = valueNoise(vec2<f32>((_e223 * 159f), 3f));
    let _e231 = y_1;
    let _e236 = valueNoise(vec2<f32>((_e231 * 373f), 4f));
    v_2 = (_e221 + ((0.16f * _e228) + (0.09f * _e236)));
    let _e240 = v_2;
    let _e242 = drift;
    let _e245 = rift;
    v_2 = (_e240 + ((0.17f * _e242) + (0.087f * _e245)));
    let _e259 = v_2;
    jade = mix(vec3<f32>(0.019f, 0.081f, 0.077f), vec3<f32>(0.131f, 0.437f, 0.305f), vec3(smoothstep(0.21f, 0.51f, _e259)));
    let _e274 = v_2;
    snow = mix(vec3<f32>(0.49f, 0.797f, 0.608f), vec3<f32>(1f, 0.843f, 0.523f), vec3(smoothstep(0.58f, 0.8f, _e274)));
    let _e279 = jade;
    let _e280 = snow;
    let _e283 = v_2;
    tint = mix(_e279, _e280, vec3(smoothstep(0.405f, 0.724f, _e283)));
    let _e288 = tint;
    let _e290 = drift;
    let _e293 = rift;
    return (_e288 * exp2(((0.24f * _e290) + (0.33f * _e293))));
}

fn saturn(skyColor: vec3<f32>, eye: vec3<f32>, ray: vec3<f32>, time: f32, px: f32) -> vec3<f32> {
    var skyColor_1: vec3<f32>;
    var eye_1: vec3<f32>;
    var ray_1: vec3<f32>;
    var time_1: f32;
    var px_1: f32;
    var light: vec3<f32>;
    var z: f32;
    var side: vec3<f32>;
    var miss: f32;
    var depth: f32;
    var aa: f32;
    var plane: f32;
    var x_6: vec3<f32>;
    var r_6: f32;
    var w_5: f32;
    var cover: f32;
    var c_2: vec3<f32>;
    var n_3: vec3<f32>;
    var mu: f32;
    var rim: f32;
    var shadow: f32 = 1f;
    var rr: f32;
    var lit: vec3<f32>;
    var dark: vec3<f32>;
    var color: vec3<f32>;
    var day: f32;
    var h: f32;
    var lit_1: f32;
    var dust_1: f32;
    var alpha: f32;
    var hue: vec3<f32>;
    var band: vec3<f32>;

    skyColor_1 = skyColor;
    eye_1 = eye;
    ray_1 = ray;
    time_1 = time;
    px_1 = px;
    light = normalize(vec3<f32>(-0.97f, 0.42f, -0.49f));
    let _e26 = ray_1;
    let _e27 = eye_1;
    z = -(dot(_e26, _e27));
    let _e31 = eye_1;
    let _e32 = z;
    let _e33 = ray_1;
    side = (_e31 + (_e32 * _e33));
    let _e37 = side;
    miss = length(_e37);
    let _e40 = z;
    let _e43 = miss;
    let _e44 = miss;
    depth = (_e40 - sqrt(max(0f, (1f - (_e43 * _e44)))));
    let _e51 = z;
    let _e52 = px_1;
    aa = (_e51 * _e52);
    let _e55 = eye_1;
    let _e58 = ray_1;
    plane = (-(_e55.y) / min(_e58.y, -0.00001f));
    let _e65 = eye_1;
    let _e66 = ray_1;
    let _e67 = plane;
    x_6 = (_e65 + (_e66 * _e67));
    let _e71 = x_6;
    r_6 = length(_e71);
    let _e75 = r_6;
    let _e76 = fwidth(_e75);
    w_5 = max(0.0004f, (_e76 * 0.52f));
    let _e83 = aa;
    let _e86 = aa;
    let _e88 = miss;
    cover = (1f - smoothstep((1f - _e83), (1f + _e86), _e88));
    let _e92 = skyColor_1;
    c_2 = _e92;
    let _e94 = cover;
    if (_e94 > 0f) {
        {
            let _e97 = eye_1;
            let _e98 = depth;
            let _e99 = ray_1;
            n_3 = normalize((_e97 + (_e98 * _e99)));
            let _e104 = n_3;
            let _e105 = light;
            mu = dot(_e104, _e105);
            let _e109 = n_3;
            let _e110 = ray_1;
            let _e113 = sat((1f + dot(_e109, _e110)));
            rim = _e113;
            let _e117 = n_3;
            if (_e117.y < 0f) {
                {
                    let _e121 = n_3;
                    let _e122 = light;
                    let _e123 = n_3;
                    let _e126 = light;
                    rr = length((_e121 - ((_e122 * _e123.y) / vec3(_e126.y))));
                    let _e133 = rr;
                    let _e135 = opticalDepth(_e133, 0.0058f);
                    shadow = exp((-(_e135) * 3.32f));
                }
            }
            let _e140 = shadow;
            let _e143 = mu;
            let _e146 = sat((_e143 + 0.036f));
            let _e153 = mu;
            lit = ((solar * _e140) * ((2.01f * pow(_e146, 0.78f)) + (0.076f * exp((-9.8f * abs(_e153))))));
            let _e176 = n_3;
            dark = (vec3<f32>(0.019f, 0.044f, 0.063f) + (vec3<f32>(0.03116f, 0.059860002f, 0.082f) * exp((-4f * abs(_e176.y)))));
            let _e184 = n_3;
            let _e185 = time_1;
            let _e186 = marble(_e184, _e185);
            let _e187 = lit;
            let _e188 = dark;
            let _e193 = rim;
            let _e195 = rim;
            color = ((_e186 * (_e187 + _e188)) * (1f - ((0.34f * _e193) * _e195)));
            let _e200 = color;
            let _e207 = shadow;
            let _e209 = mu;
            let _e212 = sat((_e209 + 0.23f));
            let _e216 = rim;
            color = (_e200 + ((vec3<f32>(0.58f, 1f, 0.81f) * (0.028f + ((0.85f * _e207) * _e212))) * pow(_e216, 3.36f)));
            let _e221 = c_2;
            let _e222 = color;
            let _e223 = cover;
            c_2 = mix(_e221, _e222, vec3(_e223));
        }
    }
    let _e226 = side;
    let _e227 = light;
    let _e230 = miss;
    let _e235 = sat(((dot(_e226, _e227) / max(0.001f, _e230)) + 0.11f));
    day = _e235;
    let _e237 = miss;
    h = abs((_e237 - 1f));
    let _e242 = c_2;
    let _e243 = day;
    let _e248 = day;
    let _e254 = h;
    c_2 = (_e242 + ((mix(frost, solar, vec3(_e243)) * (0.031f + (1.61f * _e248))) * exp((-137f * _e254))));
    let _e259 = c_2;
    let _e266 = day;
    let _e272 = h;
    c_2 = (_e259 + ((vec3<f32>(0.41f, 0.71f, 0.64f) * (0.007f + (0.133f * _e266))) * exp((-18f * _e272))));
    let _e277 = r_6;
    let _e280 = r_6;
    if ((_e277 > 1.076f) && (_e280 < 2.65f)) {
        {
            let _e286 = x_6;
            let _e287 = light;
            let _e289 = x_6;
            let _e290 = light;
            lit_1 = smoothstep(0.98f, 1.02f, length((_e286 - (_e287 * min(0f, dot(_e289, _e290))))));
            let _e298 = r_6;
            let _e299 = w_5;
            let _e300 = opticalDepth(_e298, _e299);
            dust_1 = _e300;
            let _e303 = dust_1;
            let _e308 = ray_1;
            alpha = (1f - exp(((-(_e303) * 1.18f) / max(0.047f, abs(_e308.y)))));
            let _e316 = plane;
            let _e317 = depth;
            if (_e316 > _e317) {
                {
                    let _e319 = alpha;
                    let _e321 = cover;
                    alpha = (_e319 * (1f - _e321));
                }
            }
            let _e333 = r_6;
            let _e335 = w_5;
            let _e336 = radial(_e333, 12f, _e335);
            let _e338 = r_6;
            let _e340 = w_5;
            let _e341 = radial(_e338, 133f, _e340);
            let _e345 = sat(((0.55f + _e336) + (_e341 * 0.68f)));
            hue = mix(vec3<f32>(0.59f, 0.34f, 0.19f), vec3<f32>(0.87f, 0.94f, 0.84f), vec3(_e345));
            let _e349 = hue;
            let _e352 = dust_1;
            let _e357 = lit_1;
            band = (_e349 * (((solar * (0.134f + (0.68f * sqrt(_e352)))) * _e357) + vec3<f32>(0.01254f, 0.024090001f, 0.033f)));
            let _e371 = c_2;
            let _e372 = band;
            let _e373 = alpha;
            c_2 = mix(_e371, _e372, vec3(_e373));
        }
    }
    let _e376 = c_2;
    return _e376;
}

fn basin(p_10: vec2<f32>, sun: vec2<f32>, slope: f32, width_2: f32) -> vec4<f32> {
    var p_11: vec2<f32>;
    var sun_1: vec2<f32>;
    var slope_1: f32;
    var width_3: f32;
    var cell_2: vec2<i32>;
    var shift: vec2<f32>;
    var radius_2: f32;
    var delta: vec2<f32>;
    var q_2: vec2<f32>;
    var r_7: f32;
    var aa_1: f32;
    var keep: f32;
    var lip: f32;
    var wall: f32;
    var peak: f32;
    var tilt: f32;
    var proj: f32;
    var rimDistance: f32;
    var depth_1: f32;
    var shade: f32;
    var rays: f32;

    p_11 = p_10;
    sun_1 = sun;
    slope_1 = slope;
    width_3 = width_2;
    let _e16 = p_11;
    cell_2 = vec2<i32>(floor(_e16));
    let _e20 = cell_2;
    let _e21 = hashCell(_e20);
    shift = ((vec2<f32>(_e21) * 0.00000000023283064f) - vec2(0.5f));
    let _e31 = cell_2;
    let _e36 = hash((_e31 + vec2<i32>(73i, 81i)));
    radius_2 = (0.042f + (0.209f * _e36));
    let _e40 = p_11;
    let _e47 = radius_2;
    let _e50 = shift;
    delta = ((fract(_e40) - vec2(0.5f)) - ((0.92f - (2.46f * _e47)) * _e50));
    let _e54 = delta;
    let _e55 = radius_2;
    q_2 = (_e54 / vec2(_e55));
    let _e60 = q_2;
    r_7 = max(0.0001f, length(_e60));
    let _e64 = width_3;
    let _e65 = radius_2;
    aa_1 = (_e64 / _e65);
    let _e71 = aa_1;
    keep = (1f - smoothstep(0.12f, 0.76f, _e71));
    let _e75 = r_7;
    let _e78 = keep;
    if ((_e75 > 1.46f) || (_e78 <= 0f)) {
        {
            return vec4(0f);
        }
    }
    let _e84 = r_7;
    let _e89 = sq(((_e84 - 1f) * 9f));
    lip = exp(-(_e89));
    let _e95 = r_7;
    let _e100 = r_7;
    wall = (smoothstep(0.22f, 0.88f, _e95) * (1f - smoothstep(0.91f, 1.04f, _e100)));
    let _e106 = r_7;
    let _e108 = sq((10f * _e106));
    peak = exp(-(_e108));
    let _e113 = wall;
    let _e116 = lip;
    let _e119 = r_7;
    let _e126 = peak;
    tilt = (((0.321f * _e113) + (((0.202f * _e116) * (1f - _e119)) * 13f)) - (0.23f * _e126));
    let _e130 = q_2;
    let _e131 = sun_1;
    proj = dot(_e130, _e131);
    let _e135 = proj;
    let _e136 = proj;
    let _e140 = r_7;
    let _e141 = r_7;
    let _e146 = proj;
    rimDistance = (sqrt(max(0f, (((_e135 * _e136) + 1f) - (_e140 * _e141)))) - _e146);
    let _e151 = r_7;
    let _e152 = r_7;
    let _e155 = sat((1f - (_e151 * _e152)));
    let _e159 = lip;
    depth_1 = ((0.131f * _e155) + (0.024f * (1f - _e159)));
    let _e166 = aa_1;
    let _e171 = aa_1;
    let _e175 = depth_1;
    let _e176 = rimDistance;
    let _e177 = slope_1;
    shade = smoothstep((-0.026f - (_e166 * 0.16f)), (0.026f + (_e171 * 0.16f)), (_e175 - (_e176 * _e177)));
    let _e182 = shade;
    let _e186 = r_7;
    shade = (_e182 * (1f - smoothstep(0.93f, 1.01f, _e186)));
    let _e192 = r_7;
    let _e196 = sq((3.1f * (_e192 - 1f)));
    let _e201 = lip;
    let _e205 = wall;
    rays = (((0.22f * exp(-(_e196))) + (0.086f * _e201)) - (0.23f * _e205));
    let _e209 = q_2;
    let _e210 = tilt;
    let _e211 = r_7;
    let _e213 = (_e209 * (_e210 / _e211));
    let _e214 = shade;
    let _e215 = rays;
    let _e219 = keep;
    return (vec4<f32>(_e213.x, _e213.y, _e214, _e215) * _e219);
}

fn regolith(n_4: vec3<f32>, sun_2: vec3<f32>, width_4: f32) -> vec3<f32> {
    var n_5: vec3<f32>;
    var sun_3: vec3<f32>;
    var width_5: f32;
    var uv: vec2<f32>;
    var p_12: vec2<f32>;
    var lowRock: f32;
    var mid: f32;
    var dust_2: f32;
    var light_1: vec2<f32>;
    var slope_2: f32;
    var q_3: vec2<f32>;
    var freq_2: f32 = 48f;
    var hits: vec4<f32>;
    var basis: mat2x2<f32>;
    var k_1: i32 = 0i;
    var impact: vec4<f32>;
    var grad: vec2<f32>;
    var fine: f32;
    var rubble: vec2<f32>;
    var grains: vec2<f32>;
    var bumps: vec2<f32>;
    var normalXZ: vec2<f32>;
    var normal: vec3<f32>;
    var night: f32;
    var sunlit: f32;
    var albedo: f32;
    var gray: vec3<f32>;
    var fill: vec3<f32>;

    n_5 = n_4;
    sun_3 = sun_2;
    width_5 = width_4;
    let _e14 = n_5;
    uv = _e14.xz;
    let _e17 = uv;
    p_12 = (_e17 * 76f);
    let _e21 = p_12;
    let _e22 = fbm(_e21);
    lowRock = _e22;
    let _e24 = p_12;
    let _e30 = lowRock;
    let _e34 = fbm(((_e24 * vec2<f32>(9.8f, 10.5f)) + vec2((1.81f * _e30))));
    mid = _e34;
    let _e36 = p_12;
    let _e39 = fbm((_e36 * 53.8f));
    dust_2 = _e39;
    let _e41 = sun_3;
    light_1 = normalize(_e41.xz);
    let _e46 = n_5;
    let _e47 = sun_3;
    slope_2 = max(0.054f, (dot(_e46, _e47) + 0.052f));
    let _e53 = uv;
    q_3 = ((_e53 + vec2<f32>(0.027f, 0.0154f)) * 48f);
    let _e61 = q_3;
    let _e63 = mid;
    let _e66 = dust_2;
    q_3 = (_e61 + vec2<f32>((0.014f * _e63), (0.008f * _e66)));
    let _e72 = q_3;
    let _e79 = light_1;
    let _e80 = slope_2;
    let _e82 = width_5;
    let _e84 = basin(((_e72 * 0.491f) + vec2<f32>(0.141f, 0.42f)), _e79, _e80, (23.57f * _e82));
    hits = _e84;
    let _e87 = rot(0f);
    basis = _e87;
    loop {
        let _e91 = k_1;
        if !((_e91 < 7i)) {
            break;
        }
        {
            let _e98 = q_3;
            let _e99 = basis;
            let _e100 = light_1;
            let _e102 = slope_2;
            let _e103 = freq_2;
            let _e104 = width_5;
            let _e106 = basin(_e98, (_e99 * _e100), _e102, (_e103 * _e104));
            impact = _e106;
            let _e108 = basis;
            let _e110 = impact;
            grad = (transpose(_e108) * _e110.xy);
            let _e114 = hits;
            let _e115 = grad;
            let _e116 = impact;
            let _e117 = _e116.zw;
            hits = (_e114 + vec4<f32>(_e115.x, _e115.y, _e117.x, _e117.y));
            let _e125 = rot(1.1253f);
            let _e126 = basis;
            basis = (_e125 * _e126);
            let _e129 = rot(1.1253f);
            let _e130 = q_3;
            q_3 = (((_e129 * _e130) * 1.986f) + vec2<f32>(17.372f, 24.396f));
            let _e138 = freq_2;
            freq_2 = (_e138 * 1.986f);
        }
        continuing {
            let _e95 = k_1;
            k_1 = (_e95 + 1i);
        }
    }
    let _e144 = width_5;
    fine = (1f - smoothstep(0.00022f, 0.00087f, _e144));
    let _e148 = dust_2;
    let _e149 = p_12;
    let _e152 = fbm((_e149 * 81.52f));
    let _e154 = fine;
    rubble = (vec2<f32>(_e148, _e152) * _e154);
    let _e157 = p_12;
    let _e160 = valueNoise((_e157 * 313f));
    let _e161 = p_12;
    let _e164 = valueNoise((_e161 * 432.6f));
    grains = vec2<f32>(_e160, _e164);
    let _e167 = lowRock;
    let _e168 = mid;
    let _e172 = rubble;
    let _e177 = grains;
    let _e179 = fine;
    bumps = (((vec2<f32>(_e167, _e168) * 0.135f) + (_e172 * 0.156f)) + ((0.054f * _e177) * _e179));
    let _e183 = n_5;
    let _e185 = hits;
    let _e188 = bumps;
    normalXZ = ((_e183.xz - _e185.xy) + _e188);
    let _e191 = normalXZ;
    let _e193 = n_5;
    let _e195 = normalXZ;
    normal = normalize(vec3<f32>(_e191.x, _e193.y, _e195.y));
    let _e201 = hits;
    let _e203 = sat(_e201.z);
    night = (1f - _e203);
    let _e206 = normal;
    let _e207 = sun_3;
    let _e209 = sat(dot(_e206, _e207));
    let _e210 = night;
    sunlit = (_e209 * _e210);
    let _e214 = lowRock;
    let _e217 = mid;
    let _e221 = dust_2;
    let _e223 = fine;
    let _e226 = hits;
    albedo = exp2(((((0.727f * _e214) + (0.51f * _e217)) + ((0.36f * _e221) * _e223)) + _e226.w));
    let _e235 = albedo;
    gray = (vec3<f32>(0.67f, 0.706f, 0.796f) * _e235);
    let _e241 = mid;
    let _e243 = sat((0.45f + _e241));
    let _e249 = night;
    fill = ((frost * (0.009f + (0.015f * _e243))) * mix(0.15f, 1f, _e249));
    let _e253 = gray;
    let _e263 = sunlit;
    let _e265 = fill;
    return (_e253 * ((vec3<f32>(1.06f, 0.8957f, 0.69536f) * _e263) + _e265));
}

fn glare(p_13: vec2<f32>) -> vec3<f32> {
    var p_14: vec2<f32>;
    var r_8: f32;
    var star: f32;
    var ray_2: f32;
    var angle: f32;
    var spikes: f32;
    var pattern: f32;
    var corona: f32;

    p_14 = p_13;
    let _e10 = p_14;
    r_8 = length(_e10);
    let _e14 = r_8;
    let _e15 = r_8;
    star = (0.00044f / ((_e14 * _e15) + 0.000021f));
    let _e21 = p_14;
    let _e28 = p_14;
    ray_2 = exp(((-(abs(_e21.y)) * 530f) - (2.9f * abs(_e28.x))));
    let _e35 = p_14;
    let _e37 = p_14;
    angle = atan2(_e35.y, (_e37.x + 0.00001f));
    let _e43 = angle;
    spikes = pow(abs(sin(((_e43 * 3f) + 0.78f))), 137f);
    let _e53 = p_14;
    let _e56 = r_8;
    let _e61 = valueNoise(((_e53 * 65f) / vec2(max(_e56, 0.0001f))));
    pattern = _e61;
    let _e65 = r_8;
    let _e70 = spikes;
    let _e74 = pattern;
    corona = (exp((-14f * _e65)) * ((1.19f + (0.61f * _e70)) + (0.39f * _e74)));
    let _e79 = star;
    let _e81 = ray_2;
    let _e85 = corona;
    let _e91 = r_8;
    return (solar * (((_e79 + (0.137f * _e81)) + (0.632f * _e85)) + (0.094f * exp((-4.54f * _e91)))));
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var t_2: f32;
    var k_2: f32;
    var yaw: f32;
    var tilt_1: f32;
    var eye_2: vec3<f32>;
    var east: vec3<f32>;
    var north: vec3<f32>;
    var uv_1: vec2<f32>;
    var f: f32;
    var center_2: vec2<f32>;
    var p_15: vec2<f32>;
    var rd: vec3<f32>;
    var color_1: vec3<f32>;
    var sunUV: vec2<f32>;
    var sun_4: vec3<f32>;
    var moonUV: vec2<f32>;
    var ray_3: vec3<f32>;
    var angle_1: f32;
    var altitude: f32;
    var ro: vec3<f32>;
    var d: f32;
    var side_1: vec3<f32>;
    var b: f32;
    var aa_2: f32;
    var hit: f32;
    var n_6: vec3<f32>;
    var shift_1: vec2<f32>;
    var arc: vec2<f32>;
    var local: vec3<f32>;
    var width_6: f32;
    var rock: vec3<f32>;

    fragCoord_1 = fragCoord;
    let _e11 = frame;
    t_2 = _e11.screen.z;
    let _e15 = frame;
    k_2 = sin(((_e15.pointer.w - 3.5f) * 0.238f));
    let _e26 = k_2;
    let _e29 = frame;
    yaw = ((0.044f + (0.14f * _e26)) + (_e29.pointer.x * 0.84f));
    let _e38 = k_2;
    let _e41 = frame;
    tilt_1 = ((0.304f - (0.066f * _e38)) + (_e41.pointer.y * 0.51f));
    let _e48 = yaw;
    let _e50 = tilt_1;
    let _e53 = tilt_1;
    let _e55 = yaw;
    let _e57 = tilt_1;
    eye_2 = vec3<f32>((sin(_e48) * cos(_e50)), sin(_e53), (cos(_e55) * cos(_e57)));
    let _e62 = yaw;
    let _e65 = yaw;
    east = vec3<f32>(cos(_e62), 0f, -(sin(_e65)));
    let _e70 = eye_2;
    let _e71 = east;
    north = cross(_e70, _e71);
    let _e74 = fragCoord_1;
    let _e76 = frame;
    let _e78 = _e76.screen.xy;
    let _e86 = frame;
    let _e88 = _e86.screen.xy;
    uv_1 = ((_e74 - (0.5f * vec3<f32>(_e78.x, _e78.y, 1f).xy)) / vec2(vec3<f32>(_e88.x, _e88.y, 1f).y));
    let _e99 = frame;
    f = (1.43f * exp((0.85f * _e99.pointer.z)));
    let _e108 = k_2;
    let _e113 = k_2;
    center_2 = vec2<f32>((0.091f - (0.087f * _e108)), (0.108f + (0.014f * _e113)));
    let _e121 = k_2;
    let _e124 = rot((-0.327f + (0.07f * _e121)));
    let _e125 = uv_1;
    let _e126 = center_2;
    p_15 = (_e124 * (_e125 - _e126));
    let _e130 = p_15;
    let _e132 = east;
    let _e134 = p_15;
    let _e136 = north;
    let _e139 = eye_2;
    let _e140 = f;
    rd = normalize((((_e130.x * _e132) + (_e134.y * _e136)) - (_e139 * _e140)));
    let _e145 = rd;
    let _e146 = sky(_e145);
    let _e147 = eye_2;
    let _e150 = k_2;
    let _e154 = rd;
    let _e155 = t_2;
    let _e157 = f;
    let _e158 = frame;
    let _e160 = _e158.screen.xy;
    let _e168 = saturn(_e146, (_e147 * (4.42f - (0.42f * _e150))), _e154, _e155, (1f / (_e157 * vec3<f32>(_e160.x, _e160.y, 1f).y)));
    color_1 = _e168;
    let _e173 = k_2;
    let _e177 = frame;
    let _e184 = k_2;
    let _e188 = frame;
    sunUV = vec2<f32>(((-0.712f + (0.109f * _e173)) - (0.39f * _e177.pointer.x)), ((0.114f - (0.043f * _e184)) + (0.163f * _e188.pointer.y)));
    let _e195 = sunUV;
    sun_4 = normalize(vec3<f32>(_e195.x, _e195.y, -1.43f));
    let _e205 = k_2;
    let _e208 = rot((0.073f - (0.041f * _e205)));
    let _e209 = uv_1;
    moonUV = (_e208 * _e209);
    let _e212 = moonUV;
    let _e213 = f;
    ray_3 = normalize(vec3<f32>(_e212.x, _e212.y, -(_e213)));
    let _e222 = frame;
    let _e231 = frame;
    angle_1 = ((-0.065f * sin(((_e222.pointer.w - 3.5f) * 0.216f))) + (_e231.pointer.y * 0.041f));
    let _e240 = k_2;
    let _e244 = frame;
    altitude = ((1.011f - (0.003f * _e240)) - (0.005f * _e244.pointer.z));
    let _e251 = altitude;
    ro = vec3<f32>(0f, _e251, 0f);
    let _e255 = ro;
    let _e256 = ray_3;
    d = -(dot(_e255, _e256));
    let _e260 = ro;
    let _e261 = d;
    let _e262 = ray_3;
    side_1 = (_e260 + (_e261 * _e262));
    let _e266 = side_1;
    b = length(_e266);
    let _e269 = d;
    let _e270 = f;
    let _e271 = frame;
    let _e273 = _e271.screen.xy;
    aa_2 = (_e269 / (_e270 * vec3<f32>(_e273.x, _e273.y, 1f).y));
    let _e282 = d;
    let _e285 = b;
    let _e287 = aa_2;
    if ((_e282 > 0f) && (_e285 < (1f + _e287))) {
        {
            let _e291 = d;
            let _e294 = b;
            let _e295 = b;
            hit = (_e291 - sqrt(max(0f, (1f - (_e294 * _e295)))));
            let _e302 = ro;
            let _e303 = ray_3;
            let _e304 = hit;
            n_6 = normalize((_e302 + (_e303 * _e304)));
            let _e309 = angle_1;
            let _e310 = rot(_e309);
            let _e311 = n_6;
            shift_1 = (_e310 * _e311.yz);
            let _e315 = frame;
            let _e321 = k_2;
            let _e324 = rot(((_e315.pointer.x * 0.043f) - (0.006f * _e321)));
            let _e325 = n_6;
            let _e327 = shift_1;
            arc = (_e324 * vec2<f32>(_e325.x, _e327.x));
            let _e332 = arc;
            let _e333 = shift_1;
            local = vec3<f32>(_e332.x, _e332.y, _e333.y);
            let _e339 = hit;
            let _e340 = f;
            let _e341 = frame;
            let _e343 = _e341.screen.xy;
            let _e352 = n_6;
            let _e353 = ray_3;
            width_6 = ((_e339 / (_e340 * vec3<f32>(_e343.x, _e343.y, 1f).y)) * inverseSqrt(max(0.0001f, -(dot(_e352, _e353)))));
            let _e360 = local;
            let _e361 = sun_4;
            let _e362 = width_6;
            let _e363 = regolith(_e360, _e361, _e362);
            rock = _e363;
            let _e365 = color_1;
            let _e366 = rock;
            let _e369 = aa_2;
            let _e372 = aa_2;
            let _e374 = b;
            color_1 = mix(_e365, _e366, vec3((1f - smoothstep((1f - _e369), (1f + _e372), _e374))));
        }
    }
    let _e379 = color_1;
    let _e380 = uv_1;
    let _e381 = sunUV;
    let _e382 = f;
    let _e388 = glare((_e380 - ((_e381 * _e382) / vec2(1.43f))));
    color_1 = (_e379 + _e388);
    let _e390 = color_1;
    let _e394 = uv_1;
    let _e395 = uv_1;
    color_1 = (_e390 * max(0.31f, (1.094f - (0.34f * dot(_e394, _e395)))));
    let _e403 = color_1;
    color_1 = pow((vec3(1f) - exp((-(max(_e403, vec3(0f))) * 1.51f))), vec3(0.47f));
    let _e415 = color_1;
    (*fragColor) = vec4<f32>(_e415.x, _e415.y, _e415.z, 1f);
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
