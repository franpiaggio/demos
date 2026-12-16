struct Frame {
    screen: vec4<f32>,
    pointer: vec4<f32>,
}

struct FragmentOutput {
    @location(0) finalColor: vec4<f32>,
}

const sun: vec3<f32> = vec3<f32>(-0.464f, 0.253f, -0.849f);
const skyBlue: vec3<f32> = vec3<f32>(0.041f, 0.346f, 1f);
const beacon: vec3<f32> = vec3<f32>(1f, 0.417f, 0.099f);

@group(0) @binding(0) 
var<uniform> frame: Frame;
var<private> finalColor: vec4<f32>;
var<private> gl_FragCoord_1: vec4<f32>;

fn sat(a: f32) -> f32 {
    var a_1: f32;

    a_1 = a;
    let _e11 = a_1;
    return clamp(_e11, 0f, 1f);
}

fn sq(x: f32) -> f32 {
    var x_1: f32;

    x_1 = x;
    let _e11 = x_1;
    let _e12 = x_1;
    return (_e11 * _e12);
}

fn turn(p: vec2<f32>, a_2: f32) -> vec2<f32> {
    var p_1: vec2<f32>;
    var a_3: f32;

    p_1 = p;
    a_3 = a_2;
    let _e13 = p_1;
    let _e15 = a_3;
    let _e18 = p_1;
    let _e20 = a_3;
    let _e24 = p_1;
    let _e26 = a_3;
    let _e29 = p_1;
    let _e31 = a_3;
    return vec2<f32>(((_e13.x * cos(_e15)) - (_e18.y * sin(_e20))), ((_e24.x * sin(_e26)) + (_e29.y * cos(_e31))));
}

fn gridKey(p_2: vec2<i32>) -> u32 {
    var p_3: vec2<i32>;

    p_3 = p_2;
    let _e11 = p_3;
    let _e16 = p_3;
    return ((u32(_e11.x) * 11717419u) + (u32(_e16.y) * 20799961u));
}

fn seed(a_4: u32) -> f32 {
    var a_5: u32;
    var k: u32;

    a_5 = a_4;
    let _e11 = a_5;
    let _e12 = a_5;
    k = ((_e11 ^ (_e12 >> 16u)) * 2146121005u);
    let _e19 = k;
    let _e20 = k;
    k = ((_e19 ^ (_e20 >> 15u)) * 2221713035u);
    let _e26 = k;
    let _e27 = k;
    return (f32((_e26 ^ (_e27 >> 16u))) * 0.00000000023283064f);
}

fn terrain(p_4: vec3<f32>) -> f32 {
    var p_5: vec3<f32>;
    var ip: vec3<i32>;
    var k_1: u32;
    var l: u32;
    var u: vec3<f32>;
    var f: vec3<f32>;
    var a_6: vec4<f32>;
    var b: vec4<f32>;
    var q: vec4<f32>;
    var w: vec2<f32>;

    p_5 = p_4;
    let _e11 = p_5;
    ip = vec3<i32>(floor(_e11));
    let _e15 = ip;
    let _e17 = gridKey(_e15.xy);
    let _e19 = ip;
    k_1 = (_e17 + (919433u * u32(_e19.z)));
    let _e25 = k_1;
    l = (_e25 + 919433u);
    let _e29 = p_5;
    u = fract(_e29);
    let _e32 = u;
    let _e33 = u;
    let _e38 = u;
    f = ((_e32 * _e33) * (vec3(3f) - (2f * _e38)));
    let _e43 = k_1;
    let _e44 = seed(_e43);
    let _e45 = k_1;
    let _e48 = seed((_e45 + 11717419u));
    let _e49 = k_1;
    let _e52 = seed((_e49 + 20799961u));
    let _e53 = k_1;
    let _e56 = seed((_e53 + 32517380u));
    a_6 = vec4<f32>(_e44, _e48, _e52, _e56);
    let _e59 = l;
    let _e60 = seed(_e59);
    let _e61 = l;
    let _e64 = seed((_e61 + 11717419u));
    let _e65 = l;
    let _e68 = seed((_e65 + 20799961u));
    let _e69 = l;
    let _e72 = seed((_e69 + 32517380u));
    b = vec4<f32>(_e60, _e64, _e68, _e72);
    let _e75 = a_6;
    let _e76 = b;
    let _e77 = f;
    q = mix(_e75, _e76, vec4(_e77.z));
    let _e82 = q;
    let _e84 = q;
    let _e86 = f;
    w = mix(_e82.xz, _e84.yw, vec2(_e86.x));
    let _e91 = w;
    let _e93 = w;
    let _e95 = f;
    return (mix(_e91.x, _e93.y, _e95.y) - 0.5f);
}

fn fbm(p_6: vec3<f32>, octaves: i32) -> f32 {
    var p_7: vec3<f32>;
    var octaves_1: i32;
    var v: vec3<f32>;
    var h: f32 = 0f;
    var amp: f32 = 1f;
    var i: i32 = 0i;

    p_7 = p_6;
    octaves_1 = octaves;
    let _e13 = p_7;
    v = _e13;
    loop {
        let _e21 = i;
        let _e22 = octaves_1;
        if !((_e21 < _e22)) {
            break;
        }
        {
            let _e28 = h;
            let _e29 = amp;
            let _e30 = v;
            let _e31 = terrain(_e30);
            h = (_e28 + (_e29 * _e31));
            let _e35 = v;
            v = ((2.07f * _e35.zxy) + vec3<f32>(3.96f, -9.62f, 0.327f));
            let _e44 = amp;
            amp = (_e44 * 0.548f);
        }
        continuing {
            let _e25 = i;
            i = (_e25 + 1i);
        }
    }
    let _e47 = h;
    return _e47;
}

fn starfield(p_8: vec2<f32>, rad: f32, amount: f32) -> vec3<f32> {
    var p_9: vec2<f32>;
    var rad_1: f32;
    var amount_1: f32;
    var h_1: u32;
    var k_2: f32;
    var center: vec2<f32>;
    var d: vec2<f32>;
    var r: f32;
    var tint: vec3<f32>;

    p_9 = p_8;
    rad_1 = rad;
    amount_1 = amount;
    let _e15 = p_9;
    let _e18 = gridKey(vec2<i32>(floor(_e15)));
    h_1 = _e18;
    let _e20 = h_1;
    let _e21 = seed(_e20);
    k_2 = _e21;
    let _e23 = k_2;
    let _e24 = amount_1;
    if (_e23 > _e24) {
        {
            return vec3(0f);
        }
    }
    let _e31 = h_1;
    let _e34 = seed((_e31 + 5u));
    let _e35 = h_1;
    let _e38 = seed((_e35 + 1u));
    center = (vec2(0.15f) + (0.7f * vec2<f32>(_e34, _e38)));
    let _e43 = p_9;
    let _e45 = center;
    d = (fract(_e43) - _e45);
    let _e48 = d;
    let _e49 = d;
    let _e51 = rad_1;
    let _e52 = sq(_e51);
    r = (dot(_e48, _e49) / _e52);
    let _e63 = h_1;
    let _e66 = seed((_e63 + 7u));
    tint = mix(vec3<f32>(1f, 0.64f, 0.34f), vec3<f32>(0.26f, 0.62f, 1f), vec3(_e66));
    let _e70 = tint;
    let _e71 = k_2;
    let _e72 = amount_1;
    let _e74 = sq((_e71 / _e72));
    let _e76 = r;
    let _e82 = r;
    return ((_e70 * _e74) * (exp(-(_e76)) + (0.056f * exp((-0.081f * _e82)))));
}

fn space(ray: vec3<f32>) -> vec3<f32> {
    var ray_1: vec3<f32>;
    var uv: vec2<f32>;
    var dust: f32;
    var band: f32;
    var sky: vec3<f32> = vec3<f32>(0.00038f, 0.00055f, 0.0018f);

    ray_1 = ray;
    let _e11 = ray_1;
    let _e14 = ray_1;
    uv = (_e11.xy / vec2((1.03f - _e14.z)));
    let _e20 = ray_1;
    let _e24 = fbm((_e20 * 7.3f), 5i);
    dust = _e24;
    let _e26 = ray_1;
    let _e29 = ray_1;
    let _e34 = ray_1;
    let _e39 = dust;
    band = abs((((_e26.x + (0.32f * _e29.z)) + (0.37f * _e34.y)) + (0.31f * _e39)));
    let _e49 = sky;
    let _e55 = dust;
    let _e58 = band;
    sky = (_e49 + (vec3<f32>(0.0023f, 0.0062f, 0.0124f) * exp(((3.5f * _e55) - (7.9f * _e58)))));
    let _e64 = sky;
    let _e66 = uv;
    let _e71 = starfield((_e66 * 247f), 0.077f, 0.106f);
    sky = (_e64 + (0.18f * _e71));
    let _e74 = sky;
    let _e76 = uv;
    let _e81 = starfield((_e76 * 77f), 0.043f, 0.105f);
    sky = (_e74 + (0.84f * _e81));
    let _e84 = sky;
    let _e86 = uv;
    let _e91 = starfield((_e86 * 32f), 0.022f, 0.031f);
    sky = (_e84 + (2.36f * _e91));
    let _e94 = sky;
    return _e94;
}

fn network(p_10: vec2<f32>, px: f32) -> vec2<f32> {
    var p_11: vec2<f32>;
    var px_1: f32;
    var base: vec2<i32>;
    var f_1: vec2<f32>;
    var d1_: f32 = 9f;
    var d2_: f32 = 9f;
    var d3_: f32 = 9f;
    var y: i32 = -1i;
    var x_2: i32;
    var i_1: vec2<i32>;
    var k_3: u32;
    var node: vec2<f32>;
    var d_1: f32;
    var road: f32;
    var city: f32;
    var highway: f32;
    var hub: f32;

    p_11 = p_10;
    px_1 = px;
    let _e13 = p_11;
    base = vec2<i32>(floor(_e13));
    let _e17 = p_11;
    f_1 = fract(_e17);
    loop {
        let _e29 = y;
        if !((_e29 <= 1i)) {
            break;
        }
        {
            x_2 = -1i;
            loop {
                let _e39 = x_2;
                if !((_e39 <= 1i)) {
                    break;
                }
                {
                    let _e46 = x_2;
                    let _e47 = y;
                    i_1 = vec2<i32>(_e46, _e47);
                    let _e50 = base;
                    let _e51 = i_1;
                    let _e53 = gridKey((_e50 + _e51));
                    k_3 = _e53;
                    let _e55 = i_1;
                    let _e61 = k_3;
                    let _e62 = seed(_e61);
                    let _e63 = k_3;
                    let _e66 = seed((_e63 + 3u));
                    node = ((vec2<f32>(_e55) + vec2(0.09f)) + (0.82f * vec2<f32>(_e62, _e66)));
                    let _e71 = node;
                    let _e72 = f_1;
                    let _e74 = node;
                    let _e75 = f_1;
                    d_1 = dot((_e71 - _e72), (_e74 - _e75));
                    let _e79 = d3_;
                    let _e80 = d2_;
                    let _e81 = d_1;
                    d3_ = min(_e79, max(_e80, _e81));
                    let _e84 = d2_;
                    let _e85 = d1_;
                    let _e86 = d_1;
                    d2_ = min(_e84, max(_e85, _e86));
                    let _e89 = d1_;
                    let _e90 = d_1;
                    d1_ = min(_e89, _e90);
                }
                continuing {
                    let _e43 = x_2;
                    x_2 = (_e43 + 1i);
                }
            }
        }
        continuing {
            let _e33 = y;
            y = (_e33 + 1i);
        }
    }
    let _e92 = d2_;
    let _e94 = d1_;
    road = (sqrt(_e92) - sqrt(_e94));
    let _e98 = d3_;
    let _e100 = d1_;
    city = (sqrt(_e98) - sqrt(_e100));
    let _e104 = road;
    let _e106 = px_1;
    let _e109 = sq((_e104 / (0.021f + _e106)));
    let _e115 = px_1;
    highway = ((exp(-(_e109)) * 0.027f) / (0.021f + _e115));
    let _e119 = city;
    let _e121 = px_1;
    let _e124 = sq((_e119 / (0.067f + _e121)));
    let _e130 = px_1;
    hub = ((exp(-(_e124)) * 0.081f) / (0.067f + _e130));
    let _e134 = highway;
    let _e136 = road;
    let _e143 = hub;
    let _e145 = city;
    return vec2<f32>((_e134 + (0.093f * exp((-(_e136) * 8f)))), (_e143 + (0.082f * exp((-(_e145) * 5.3f)))));
}

fn settlements(p_12: vec3<f32>, height: f32, px_2: f32) -> vec3<f32> {
    var p_13: vec3<f32>;
    var height_1: f32;
    var px_3: f32;
    var ll: vec2<f32>;
    var bend: vec2<f32>;
    var q_1: vec2<f32>;
    var routes: vec2<f32>;
    var local: vec2<f32>;
    var coast: f32;
    var valley: f32;
    var density: f32;
    var warmth: f32;
    var blocks: f32;
    var sparks: f32;
    var roads: f32;
    var towns: f32;
    var sprawl: f32;
    var lights: f32;
    var night: f32;
    var city_1: vec3<f32>;
    var glow: vec3<f32>;
    var seam: f32;

    p_13 = p_12;
    height_1 = height;
    px_3 = px_2;
    let _e15 = p_13;
    let _e17 = p_13;
    let _e20 = p_13;
    ll = vec2<f32>(atan2(_e15.x, _e17.z), asin(clamp(_e20.y, -1f, 1f)));
    let _e30 = p_13;
    let _e33 = fbm((11f * _e30), 4i);
    let _e35 = p_13;
    let _e41 = fbm(((9.6f * _e35) + vec3(7.51f)), 4i);
    bend = vec2<f32>(_e33, _e41);
    let _e44 = ll;
    let _e46 = bend;
    q_1 = (_e44 + (0.018f * _e46));
    let _e50 = q_1;
    let _e53 = px_3;
    let _e56 = network((_e50 * 7.8f), (_e53 * 7.8f));
    routes = _e56;
    let _e58 = q_1;
    let _e61 = px_3;
    let _e64 = network((_e58 * 19.2f), (_e61 * 19.2f));
    local = _e64;
    let _e68 = height_1;
    coast = exp((-8.2f * abs((_e68 - 0.035f))));
    let _e76 = p_13;
    let _e82 = fbm(((10f * _e76) + vec3(14.35f)), 5i);
    valley = _e82;
    let _e87 = valley;
    let _e89 = coast;
    let _e93 = bend;
    density = smoothstep(-0.03f, 0.43f, ((_e87 + (0.29f * _e89)) + (0.09f * _e93.x)));
    let _e102 = p_13;
    let _e104 = terrain((63f * _e102));
    let _e107 = sat((0.34f + (1.26f * _e104)));
    warmth = _e107;
    let _e110 = p_13;
    let _e113 = fbm((128f * _e110), 3i);
    blocks = _e113;
    let _e119 = blocks;
    sparks = (0.079f + (5.5f * smoothstep(0.113f, 0.62f, _e119)));
    let _e125 = routes;
    let _e129 = local;
    roads = ((1.26f * _e125.x) + (0.39f * _e129.x));
    let _e135 = routes;
    let _e139 = local;
    towns = ((6f * _e135.y) + (1.57f * _e139.y));
    let _e145 = density;
    let _e146 = sq(_e145);
    let _e149 = coast;
    let _e151 = coast;
    sprawl = ((0.293f * _e146) + ((0.222f * _e149) * _e151));
    let _e155 = towns;
    let _e156 = roads;
    let _e159 = sparks;
    let _e164 = sprawl;
    let _e165 = sparks;
    let _e168 = density;
    lights = ((((_e155 + _e156) * (0.53f + (_e159 * 0.71f))) + (_e164 * _e165)) * _e168);
    let _e174 = height_1;
    let _e179 = height_1;
    night = (smoothstep(-0.022f, 0.031f, _e174) * (1f - smoothstep(0.55f, 0.84f, _e179)));
    let _e192 = warmth;
    city_1 = mix(vec3<f32>(1f, 0.238f, 0.034f), vec3<f32>(1f, 0.72f, 0.31f), vec3(_e192));
    let _e200 = towns;
    let _e204 = sprawl;
    glow = (vec3<f32>(1f, 0.28f, 0.019f) * ((_e200 * 0.142f) + (0.117f * _e204)));
    let _e212 = ll;
    seam = (1f - smoothstep(2.85f, 3.14f, abs(_e212.x)));
    let _e218 = city_1;
    let _e219 = lights;
    let _e221 = glow;
    let _e222 = density;
    let _e225 = night;
    let _e227 = seam;
    return ((((_e218 * _e219) + (_e221 * _e222)) * _e225) * _e227);
}

fn stripe(r_1: f32, pos: f32, width: f32, aa: f32) -> f32 {
    var r_2: f32;
    var pos_1: f32;
    var width_1: f32;
    var aa_1: f32;

    r_2 = r_1;
    pos_1 = pos;
    width_1 = width;
    aa_1 = aa;
    let _e17 = width_1;
    let _e18 = aa_1;
    let _e20 = sat((_e17 / _e18));
    let _e22 = width_1;
    let _e23 = aa_1;
    let _e25 = width_1;
    let _e26 = aa_1;
    let _e28 = r_2;
    let _e29 = pos_1;
    return (_e20 * (1f - smoothstep((_e22 - _e23), (_e25 + _e26), abs((_e28 - _e29)))));
}

fn shadow(n: vec3<f32>) -> f32 {
    var n_1: vec3<f32>;
    var r_3: f32;
    var s: f32;

    n_1 = n;
    let _e11 = n_1;
    let _e12 = n_1;
    r_3 = length((_e11 - ((sun * _e12.y) / vec3(0.253f))));
    let _e25 = r_3;
    let _e29 = stripe(_e25, 1.267f, 0.008f, 0.012f);
    s = (0.57f * _e29);
    let _e32 = s;
    let _e34 = r_3;
    let _e38 = stripe(_e34, 1.483f, 0.041f, 0.012f);
    s = (_e32 + (0.82f * _e38));
    let _e41 = s;
    let _e43 = r_3;
    let _e47 = stripe(_e43, 1.604f, 0.009f, 0.012f);
    s = (_e41 + (0.58f * _e47));
    let _e50 = s;
    let _e52 = r_3;
    let _e56 = stripe(_e52, 1.906f, 0.049f, 0.012f);
    s = (_e50 + (0.78f * _e56));
    let _e59 = s;
    let _e61 = r_3;
    let _e65 = stripe(_e61, 2.231f, 0.009f, 0.012f);
    s = (_e59 + (0.61f * _e65));
    let _e69 = s;
    let _e72 = n_1;
    return (1f - (_e69 * (1f - step(0f, _e72.y))));
}

fn lightning(p_14: vec3<f32>, t: f32) -> f32 {
    var p_15: vec3<f32>;
    var t_1: f32;
    var f_2: vec3<f32>;
    var i_2: vec3<i32>;
    var k_4: u32;
    var d_2: vec3<f32>;
    var zone: f32;
    var ph: f32;
    var flicker: f32;

    p_15 = p_14;
    t_1 = t;
    let _e13 = p_15;
    f_2 = (_e13 * 6.8f);
    let _e17 = f_2;
    i_2 = vec3<i32>(floor(_e17));
    let _e21 = i_2;
    let _e23 = gridKey(_e21.xy);
    let _e25 = i_2;
    k_4 = (_e23 + (1747u * u32(_e25.z)));
    let _e31 = f_2;
    d_2 = (fract(_e31) - vec3(0.5f));
    let _e39 = d_2;
    let _e40 = d_2;
    zone = exp((-18f * dot(_e39, _e40)));
    let _e45 = t_1;
    let _e48 = k_4;
    let _e49 = seed(_e48);
    ph = fract(((_e45 * 0.184f) + _e49));
    let _e53 = ph;
    let _e58 = sq(((_e53 - 0.23f) * 59f));
    let _e62 = ph;
    let _e67 = sq(((_e62 - 0.273f) * 49f));
    flicker = (exp(-(_e58)) + (0.63f * exp(-(_e67))));
    let _e73 = zone;
    let _e74 = flicker;
    return (_e73 * _e74);
}

fn globe(n_2: vec3<f32>, rd: vec3<f32>, t_2: f32, px_4: f32) -> vec3<f32> {
    var n_3: vec3<f32>;
    var rd_1: vec3<f32>;
    var t_3: f32;
    var px_5: f32;
    var spin: vec2<f32>;
    var p_16: vec3<f32>;
    var mu: f32;
    var direct: f32;
    var face: f32;
    var land: f32;
    var ocean: vec3<f32> = vec3<f32>(0.001f, 0.0045f, 0.017f);
    var continent: vec3<f32>;
    var soil: vec3<f32>;
    var c: vec3<f32>;
    var cityView: f32;
    var flowDir: vec2<f32>;
    var high: vec3<f32>;
    var slide: vec2<f32>;
    var w_1: vec3<f32>;
    var flow: f32;
    var vapor: f32;
    var cloudy: f32;
    var diffuse: f32;
    var cloud: vec3<f32>;
    var rim: f32;
    var haze: vec3<f32>;

    n_3 = n_2;
    rd_1 = rd;
    t_3 = t_2;
    px_5 = px_4;
    let _e17 = n_3;
    let _e21 = t_3;
    let _e23 = turn(_e17.xz, (-0.038f * _e21));
    spin = _e23;
    let _e25 = spin;
    let _e27 = n_3;
    let _e29 = spin;
    p_16 = vec3<f32>(_e25.x, _e27.y, _e29.y);
    let _e33 = n_3;
    mu = dot(sun, _e33);
    let _e36 = mu;
    let _e37 = sat(_e36);
    let _e38 = n_3;
    let _e39 = shadow(_e38);
    direct = (_e37 * _e39);
    let _e42 = n_3;
    let _e43 = rd_1;
    let _e46 = sat(-(dot(_e42, _e43)));
    face = _e46;
    let _e48 = p_16;
    let _e55 = fbm(((_e48 * 4.19f) + vec3(8.9f)), 7i);
    land = (_e55 + 0.06f);
    let _e69 = land;
    continent = (vec3<f32>(0.0049f, 0.0083f, 0.011f) * exp((1.35f * _e69)));
    let _e74 = ocean;
    let _e75 = continent;
    let _e79 = land;
    soil = mix(_e74, _e75, vec3(smoothstep(-0.019f, 0.016f, _e79)));
    let _e84 = soil;
    let _e86 = direct;
    c = (_e84 * (1f + (_e86 * 16f)));
    let _e96 = mu;
    let _e101 = face;
    cityView = ((1f - smoothstep(-0.38f, 0.04f, _e96)) * smoothstep(0.058f, 0.47f, _e101));
    let _e105 = land;
    let _e109 = cityView;
    if ((_e105 > -0.022f) && (_e109 > 0f)) {
        {
            let _e113 = c;
            let _e114 = p_16;
            let _e115 = land;
            let _e116 = px_5;
            let _e117 = face;
            let _e121 = settlements(_e114, _e115, (_e116 / max(_e117, 0.2f)));
            let _e122 = cityView;
            c = (_e113 + (_e121 * _e122));
        }
    }
    let _e125 = rd_1;
    let _e129 = t_3;
    let _e131 = turn(_e125.xz, (-0.038f * _e129));
    flowDir = _e131;
    let _e133 = p_16;
    let _e134 = face;
    let _e135 = face;
    let _e140 = face;
    let _e142 = flowDir;
    let _e144 = rd_1;
    let _e146 = flowDir;
    high = (_e133 - ((sqrt(((_e134 * _e135) + 0.026f)) - _e140) * vec3<f32>(_e142.x, _e144.y, _e146.y)));
    let _e152 = high;
    let _e155 = t_3;
    let _e159 = high;
    let _e165 = turn(_e152.xz, ((0.007f * _e155) + (0.058f * sin((11f * _e159.y)))));
    slide = _e165;
    let _e167 = slide;
    let _e170 = high;
    let _e173 = slide;
    w_1 = vec3<f32>(_e167.x, (1.35f * _e170.y), _e173.y);
    let _e177 = w_1;
    let _e181 = fbm((_e177 * 7.8f), 5i);
    flow = _e181;
    let _e183 = w_1;
    let _e186 = flow;
    let _e192 = fbm(((_e183 * 18f) + vec3((_e186 * 2.32f))), 5i);
    vapor = _e192;
    let _e196 = flow;
    let _e198 = vapor;
    cloudy = smoothstep(0.038f, 0.58f, (_e196 + (0.58f * _e198)));
    let _e203 = w_1;
    let _e204 = t_3;
    let _e205 = lightning(_e203, _e204);
    diffuse = _e205;
    let _e212 = vapor;
    cloud = (vec3<f32>(0.018f, 0.046f, 0.093f) * (1f + _e212));
    let _e216 = cloud;
    let _e221 = direct;
    let _e225 = vapor;
    cloud = (_e216 + ((vec3<f32>(1f, 0.827f, 0.69f) * _e221) * (2.06f + (1.6f * _e225))));
    let _e230 = cloud;
    let _e235 = diffuse;
    let _e239 = vapor;
    cloud = (_e230 + ((vec3<f32>(0.52f, 0.61f, 1f) * _e235) * (4.3f + (2.3f * _e239))));
    let _e244 = c;
    let _e245 = cloud;
    let _e247 = cloudy;
    c = mix(_e244, _e245, vec3((0.87f * _e247)));
    let _e252 = face;
    rim = pow((1f - _e252), 3.9f);
    let _e259 = mu;
    let _e262 = sat((_e259 + 0.16f));
    let _e266 = rim;
    haze = ((skyBlue * (0.033f + (1.05f * _e262))) * _e266);
    let _e269 = c;
    let _e270 = haze;
    return (_e269 + _e270);
}

fn station(c_1: vec3<f32>, r_4: f32, a_7: f32, px_6: f32, da: f32, center_1: f32, width_2: f32, rate: f32, light: f32) -> vec3<f32> {
    var c_2: vec3<f32>;
    var r_5: f32;
    var a_8: f32;
    var px_7: f32;
    var da_1: f32;
    var center_2: f32;
    var width_3: f32;
    var rate_1: f32;
    var light_1: f32;
    var x_3: f32;
    var d_3: f32;
    var aa_2: f32;
    var phase: f32;
    var bay: f32;
    var index: u32;
    var arc: f32;
    var panel: f32;
    var duty: f32;
    var bayAa: f32;
    var panelAa: f32;
    var segment: f32;
    var ribs: f32;
    var spots: f32;
    var shade: f32;
    var seam_1: f32;
    var fin: f32;
    var deck: f32;
    var track: f32;
    var collector: f32;
    var strobe: f32;
    var mast: f32;
    var bus: f32;
    var steel: vec3<f32>;
    var rail: vec3<f32>;
    var halo: vec3<f32>;
    var col: vec3<f32>;

    c_2 = c_1;
    r_5 = r_4;
    a_8 = a_7;
    px_7 = px_6;
    da_1 = da;
    center_2 = center_1;
    width_3 = width_2;
    rate_1 = rate;
    light_1 = light;
    let _e27 = r_5;
    let _e28 = center_2;
    let _e30 = width_3;
    x_3 = ((_e27 - _e28) / _e30);
    let _e33 = x_3;
    d_3 = abs(_e33);
    let _e36 = px_7;
    let _e37 = width_3;
    aa_2 = (_e36 / _e37);
    let _e40 = d_3;
    let _e42 = aa_2;
    if (_e40 > (3.8f + _e42)) {
        {
            let _e45 = c_2;
            return _e45;
        }
    }
    let _e46 = a_8;
    let _e47 = rate_1;
    let _e48 = frame;
    phase = (_e46 + (_e47 * _e48.screen.z));
    let _e54 = phase;
    bay = (_e54 * 44f);
    let _e58 = phase;
    index = u32(floor((fract(_e58) * 44f)));
    let _e65 = bay;
    arc = abs((fract(_e65) - 0.5f));
    let _e71 = phase;
    panel = abs((fract((_e71 * 396f)) - 0.5f));
    let _e79 = index;
    let _e80 = seed(_e79);
    duty = _e80;
    let _e84 = da_1;
    bayAa = min(0.15f, (44f * _e84));
    let _e90 = da_1;
    panelAa = min(0.41f, (396f * _e90));
    let _e97 = duty;
    let _e100 = bayAa;
    let _e104 = duty;
    let _e107 = bayAa;
    let _e109 = arc;
    segment = (1f - smoothstep(((0.36f + (0.1f * _e97)) - _e100), ((0.39f + (0.1f * _e104)) + _e107), _e109));
    let _e115 = panelAa;
    let _e118 = panelAa;
    let _e120 = panel;
    ribs = (1f - smoothstep((0.39f - _e115), (0.48f + _e118), _e120));
    let _e127 = panelAa;
    let _e129 = panel;
    let _e132 = sq((1f - smoothstep(0f, (0.121f + _e127), _e129)));
    let _e136 = panelAa;
    spots = ((_e132 * 0.121f) / (0.121f + _e136));
    let _e142 = light_1;
    shade = (0.16f + (0.84f * _e142));
    let _e146 = d_3;
    let _e149 = aa_2;
    let _e150 = stripe(_e146, 0.923f, 0.064f, _e149);
    seam_1 = _e150;
    let _e152 = d_3;
    let _e155 = aa_2;
    let _e156 = stripe(_e152, 0f, 1.12f, _e155);
    fin = _e156;
    let _e158 = d_3;
    let _e162 = duty;
    let _e165 = aa_2;
    let _e166 = stripe(_e158, 0f, (0.84f + (0.3f * _e162)), _e165);
    let _e167 = segment;
    deck = (_e166 * _e167);
    let _e170 = d_3;
    let _e173 = aa_2;
    let _e174 = stripe(_e170, 0.33f, 0.104f, _e173);
    track = _e174;
    let _e176 = d_3;
    let _e179 = aa_2;
    let _e180 = stripe(_e176, 1.44f, 0.24f, _e179);
    let _e182 = bayAa;
    let _e185 = bayAa;
    let _e187 = arc;
    let _e190 = segment;
    collector = ((_e180 * smoothstep((0.12f - _e182), (0.18f + _e185), _e187)) * _e190);
    let _e196 = phase;
    let _e200 = frame;
    strobe = (1f - smoothstep(0.001f, 0.048f, abs((fract(((_e196 * 15f) + (0.34f * _e200.screen.z))) - 0.5f))));
    let _e212 = deck;
    let _e216 = bayAa;
    let _e218 = arc;
    let _e225 = bayAa;
    mast = (((_e212 * (1f - smoothstep(0f, (0.038f + _e216), _e218))) * 0.038f) / (0.038f + _e225));
    let _e229 = d_3;
    let _e232 = aa_2;
    let _e233 = stripe(_e229, 0f, 0.06f, _e232);
    bus = _e233;
    let _e241 = ribs;
    let _e246 = light_1;
    let _e250 = duty;
    steel = (((vec3<f32>(0.055f, 0.067f, 0.093f) * (0.28f + (0.42f * _e241))) * (0.096f + _e246)) * (0.17f + _e250));
    let _e256 = duty;
    let _e258 = segment;
    let _e262 = seam_1;
    let _e264 = shade;
    rail = (((beacon * (0.48f + ((1.53f * _e256) * _e258))) * _e262) * _e264);
    let _e267 = rail;
    let _e270 = spots;
    let _e274 = track;
    let _e276 = segment;
    rail = (_e267 + (((beacon * (0.21f + (2.91f * _e270))) * _e274) * _e276));
    let _e279 = rail;
    let _e286 = strobe;
    let _e290 = spots;
    let _e292 = deck;
    rail = (_e279 + (((vec3<f32>(0.24f, 0.66f, 1f) * (0.11f + (4.37f * _e286))) * _e290) * _e292));
    let _e295 = rail;
    let _e300 = mast;
    let _e304 = duty;
    rail = (_e295 + ((vec3<f32>(0.39f, 0.65f, 1f) * _e300) * (0.02f + (2.23f * _e304))));
    let _e309 = rail;
    let _e312 = strobe;
    let _e316 = bus;
    rail = (_e309 + ((beacon * (0.24f + (3.47f * _e312))) * _e316));
    let _e321 = strobe;
    let _e325 = duty;
    let _e327 = segment;
    let _e333 = d_3;
    let _e335 = d_3;
    halo = ((beacon * ((0.026f + (0.132f * _e321)) + ((0.053f * _e325) * _e327))) * exp(((-0.43f * _e333) * _e335)));
    let _e340 = c_2;
    let _e341 = steel;
    let _e344 = fin;
    col = mix(_e340, (_e341 * 0.33f), vec3((_e344 * 0.69f)));
    let _e350 = col;
    let _e351 = steel;
    let _e352 = deck;
    col = mix(_e350, _e351, vec3(_e352));
    let _e355 = col;
    let _e360 = light_1;
    let _e362 = duty;
    let _e365 = ribs;
    let _e368 = collector;
    col = mix(_e355, (((vec3<f32>(0.21f, 0.153f, 0.086f) * _e360) * _e362) * (0.23f + _e365)), vec3(_e368));
    let _e371 = col;
    let _e372 = rail;
    let _e374 = halo;
    return ((_e371 + _e372) + _e374);
}

fn orbitals(c_3: vec3<f32>, p_17: vec3<f32>, px_8: f32, da_2: f32) -> vec3<f32> {
    var c_4: vec3<f32>;
    var p_18: vec3<f32>;
    var px_9: f32;
    var da_3: f32;
    var r_6: f32;
    var a_9: f32;
    var cone: f32;
    var light_2: f32;
    var col_1: vec3<f32>;

    c_4 = c_3;
    p_18 = p_17;
    px_9 = px_8;
    da_3 = da_2;
    let _e17 = p_18;
    r_6 = length(_e17);
    let _e20 = p_18;
    let _e22 = p_18;
    a_9 = (atan2(_e20.x, _e22.z) / 6.2831855f);
    let _e28 = p_18;
    let _e30 = p_18;
    cone = length((_e28 - (sun * min(0f, dot(_e30, sun)))));
    let _e39 = cone;
    light_2 = smoothstep(0.979f, 1.021f, _e39);
    let _e42 = c_4;
    let _e43 = r_6;
    let _e44 = a_9;
    let _e45 = px_9;
    let _e46 = da_3;
    let _e50 = light_2;
    let _e51 = station(_e42, _e43, _e44, _e45, _e46, 1.267f, 0.008f, 0.017f, _e50);
    col_1 = _e51;
    let _e53 = col_1;
    let _e54 = r_6;
    let _e55 = a_9;
    let _e56 = px_9;
    let _e57 = da_3;
    let _e61 = light_2;
    let _e62 = station(_e53, _e54, _e55, _e56, _e57, 1.483f, 0.041f, 0.011f, _e61);
    col_1 = _e62;
    let _e63 = col_1;
    let _e64 = r_6;
    let _e65 = a_9;
    let _e66 = px_9;
    let _e67 = da_3;
    let _e71 = light_2;
    let _e72 = station(_e63, _e64, _e65, _e66, _e67, 1.604f, 0.009f, 0.009f, _e71);
    col_1 = _e72;
    let _e73 = col_1;
    let _e74 = r_6;
    let _e75 = a_9;
    let _e76 = px_9;
    let _e77 = da_3;
    let _e81 = light_2;
    let _e82 = station(_e73, _e74, _e75, _e76, _e77, 1.906f, 0.049f, 0.007f, _e81);
    col_1 = _e82;
    let _e83 = col_1;
    let _e84 = r_6;
    let _e85 = a_9;
    let _e86 = px_9;
    let _e87 = da_3;
    let _e91 = light_2;
    let _e92 = station(_e83, _e84, _e85, _e86, _e87, 2.231f, 0.009f, 0.005f, _e91);
    col_1 = _e92;
    let _e93 = col_1;
    return _e93;
}

fn mainImage(fragColor: ptr<function, vec4<f32>>, fragCoord: vec2<f32>) {
    var fragCoord_1: vec2<f32>;
    var t_4: f32;
    var aspect: f32;
    var uv_1: vec2<f32>;
    var camera: vec3<f32>;
    var phase_1: f32;
    var yaw: f32;
    var elev: f32;
    var dist: f32;
    var focal: f32;
    var eye: vec3<f32>;
    var right: vec3<f32>;
    var up: vec3<f32>;
    var offset: vec2<f32>;
    var q_2: vec2<f32>;
    var ro: vec3<f32>;
    var rd_2: vec3<f32>;
    var along: f32;
    var foot: vec3<f32>;
    var hit: f32;
    var px_10: f32;
    var nearHit: f32;
    var plane: f32;
    var pos_2: vec3<f32>;
    var r_7: f32;
    var w_2: f32;
    var da_4: f32;
    var cover: f32;
    var c_5: vec3<f32> = vec3(0f);
    var n_4: vec3<f32>;
    var rim_1: f32;
    var h_2: f32;
    var visibility: f32;

    fragCoord_1 = fragCoord;
    let _e12 = frame;
    t_4 = _e12.screen.z;
    let _e16 = frame;
    let _e18 = _e16.screen.xy;
    let _e24 = frame;
    let _e26 = _e24.screen.xy;
    aspect = (vec3<f32>(_e18.x, _e18.y, 1f).x / vec3<f32>(_e26.x, _e26.y, 1f).y);
    let _e34 = fragCoord_1;
    let _e36 = frame;
    let _e38 = _e36.screen.xy;
    let _e46 = frame;
    let _e48 = _e46.screen.xy;
    uv_1 = ((_e34 - (0.5f * vec3<f32>(_e38.x, _e38.y, 1f).xy)) / vec2(vec3<f32>(_e48.x, _e48.y, 1f).y));
    let _e57 = frame;
    camera = _e57.pointer.xyz;
    let _e61 = camera;
    let _e64 = camera;
    let _e67 = camera;
    if (max(abs(_e61.x), max(abs(_e64.y), abs(_e67.z))) > 0.95f) {
        {
            camera = vec3(0f);
        }
    }
    let _e77 = frame;
    phase_1 = sin((0.27f * (_e77.pointer.w - 3.5f)));
    let _e88 = phase_1;
    let _e91 = camera;
    yaw = ((-0.019f + (0.37f * _e88)) + _e91.x);
    let _e98 = phase_1;
    let _e101 = camera;
    elev = max(0.086f, ((0.493f + (0.263f * _e98)) + _e101.y));
    let _e108 = phase_1;
    dist = (3.83f + (0.76f * _e108));
    let _e115 = aspect;
    let _e119 = camera;
    focal = ((1.37f * min(1f, (0.95f * _e115))) * exp(_e119.z));
    let _e124 = yaw;
    let _e126 = elev;
    let _e129 = elev;
    let _e131 = yaw;
    let _e133 = elev;
    eye = vec3<f32>((sin(_e124) * cos(_e126)), sin(_e129), (cos(_e131) * cos(_e133)));
    let _e138 = yaw;
    let _e141 = yaw;
    right = vec3<f32>(cos(_e138), 0f, -(sin(_e141)));
    let _e146 = eye;
    let _e147 = right;
    up = cross(_e146, _e147);
    let _e152 = phase_1;
    let _e154 = aspect;
    let _e159 = phase_1;
    offset = vec2<f32>(((-0.098f * _e152) * min(_e154, 1f)), (0.043f * _e159));
    let _e163 = uv_1;
    let _e164 = offset;
    let _e167 = phase_1;
    let _e171 = turn((_e163 - _e164), (0.234f + (_e167 * 0.62f)));
    q_2 = _e171;
    let _e173 = dist;
    let _e174 = eye;
    ro = (_e173 * _e174);
    let _e177 = q_2;
    let _e179 = right;
    let _e181 = q_2;
    let _e183 = up;
    let _e186 = focal;
    let _e187 = eye;
    rd_2 = normalize((((_e177.x * _e179) + (_e181.y * _e183)) - (_e186 * _e187)));
    let _e192 = ro;
    let _e193 = rd_2;
    along = -(dot(_e192, _e193));
    let _e197 = ro;
    let _e198 = along;
    let _e199 = rd_2;
    foot = (_e197 + (_e198 * _e199));
    let _e203 = foot;
    hit = length(_e203);
    let _e206 = along;
    let _e207 = focal;
    let _e208 = frame;
    let _e210 = _e208.screen.xy;
    px_10 = (_e206 / (_e207 * vec3<f32>(_e210.x, _e210.y, 1f).y));
    let _e219 = along;
    let _e222 = hit;
    let _e223 = hit;
    nearHit = (_e219 - sqrt(max(0f, (1f - (_e222 * _e223)))));
    let _e230 = ro;
    let _e235 = rd_2;
    plane = (-(_e230.y) / min(-0.00001f, _e235.y));
    let _e240 = ro;
    let _e241 = plane;
    let _e242 = rd_2;
    pos_2 = (_e240 + (_e241 * _e242));
    let _e246 = pos_2;
    r_7 = length(_e246);
    let _e251 = r_7;
    let _e252 = fwidth(_e251);
    w_2 = max(0.0001f, (0.53f * _e252));
    let _e257 = pos_2;
    let _e259 = fwidth(_e257.xz);
    let _e264 = r_7;
    da_4 = ((0.54f * length(_e259)) / max(1f, (6.283185f * _e264)));
    let _e271 = px_10;
    let _e274 = px_10;
    let _e276 = hit;
    cover = (1f - smoothstep((1f - _e271), (1f + _e274), _e276));
    let _e283 = cover;
    if (_e283 < 1f) {
        {
            let _e286 = rd_2;
            let _e287 = space(_e286);
            c_5 = _e287;
        }
    }
    let _e288 = cover;
    if (_e288 > 0f) {
        {
            let _e291 = ro;
            let _e292 = nearHit;
            let _e293 = rd_2;
            n_4 = normalize((_e291 + (_e292 * _e293)));
            let _e298 = c_5;
            let _e299 = n_4;
            let _e300 = rd_2;
            let _e301 = t_4;
            let _e302 = px_10;
            let _e303 = globe(_e299, _e300, _e301, _e302);
            let _e304 = cover;
            c_5 = mix(_e298, _e303, vec3(_e304));
        }
    }
    let _e307 = foot;
    let _e309 = hit;
    let _e315 = sat(((dot(sun, _e307) / max(_e309, 0.001f)) + 0.37f));
    rim_1 = _e315;
    let _e317 = hit;
    h_2 = abs((_e317 - 1f));
    let _e322 = c_5;
    let _e325 = h_2;
    let _e331 = rim_1;
    c_5 = (_e322 + ((skyBlue * exp((-128f * _e325))) * (0.137f + (2.9f * _e331))));
    let _e336 = c_5;
    let _e339 = h_2;
    let _e345 = rim_1;
    let _e347 = rim_1;
    c_5 = (_e336 + ((skyBlue * exp((-25f * _e339))) * (0.009f + ((0.31f * _e345) * _e347))));
    let _e352 = c_5;
    let _e357 = rim_1;
    let _e358 = sq(_e357);
    let _e359 = sq(_e358);
    let _e363 = h_2;
    c_5 = (_e352 + (((vec3<f32>(0.96f, 0.77f, 0.5f) * _e359) * exp((-191f * _e363))) * 0.84f));
    let _e370 = c_5;
    let _e380 = h_2;
    c_5 = (_e370 + (vec3<f32>(0.000205f, 0.0017299999f, 0.005f) * exp((-(_e380) * 3.5f))));
    let _e387 = r_7;
    let _e390 = r_7;
    if ((_e387 > 1.05f) && (_e390 < 2.6f)) {
        {
            let _e395 = cover;
            visibility = (1f - _e395);
            let _e398 = plane;
            let _e399 = nearHit;
            if (_e398 < _e399) {
                {
                    visibility = 1f;
                }
            }
            let _e402 = c_5;
            let _e403 = c_5;
            let _e404 = pos_2;
            let _e405 = w_2;
            let _e406 = da_4;
            let _e407 = orbitals(_e403, _e404, _e405, _e406);
            let _e408 = visibility;
            c_5 = mix(_e402, _e407, vec3(_e408));
        }
    }
    let _e411 = c_5;
    let _e415 = uv_1;
    let _e416 = uv_1;
    c_5 = (_e411 * max(0.274f, (1.05f - (0.27f * dot(_e415, _e416)))));
    let _e424 = c_5;
    let _e432 = pow((vec3(1f) - exp((-(_e424) * 1.53f))), vec3(0.467f));
    (*fragColor) = vec4<f32>(_e432.x, _e432.y, _e432.z, 1f);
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
