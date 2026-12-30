@group(0) @binding(0) var stage: texture_2d<f32>;
@group(0) @binding(1) var scene: texture_2d<f32>;
@group(0) @binding(2) var<uniform> divider: f32;

@fragment fn compare(@builtin(position) p: vec4f) -> @location(0) vec4f {
    let point = vec2i(p.xy);
    if p.x < divider { return textureLoad(stage, point, 0); }
    return textureLoad(scene, point, 0);
}
