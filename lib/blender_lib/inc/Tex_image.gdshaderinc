/* 
 * Portions adapted from Blender's Image Texture shader:
 *  - source/blender/gpu/shaders/material/gpu_shader_material_tex_image.glsl
 *    https://raw.githubusercontent.com/blender/blender/main/source/blender/gpu/shaders/material/gpu_shader_material_tex_image.glsl
 * Copyright (c) Blender Authors, licensed under GPL-2.0-or-later.
 */

vec4 sample_clip(sampler2D tex, vec2 uv) {
    vec4 color = texture(tex, uv);
    return any(notEqual(uv, clamp(uv, vec2(0.0), vec2(1.0)))) ? vec4(0.0) : color;
}

vec4 sample_mirror(sampler2D tex, vec2 uv) {
    vec2 mirrored = 1.0 - abs(mod(uv, 2.0) - 1.0);
    return textureGrad(tex, mirrored, dFdx(uv), dFdy(uv));
}

vec4 sample_seam(sampler2D tex, vec2 uv) {
    vec2 dx = dFdx(uv);
    vec2 dy = dFdy(uv);
    dx.x -= round(dx.x);
    dy.x -= round(dy.x);
    return textureGrad(tex, uv, dx, dy);
}

vec2 sphere_map(vec3 coord) {
    vec3 p = coord * 2.0 - 1.0;
    float len = length(p);
    if (len == 0.0) return vec2(0.0);
    float u = length(p.xy) > 0.0 ? (1.0 - atan(p.x, p.y) / PI) * 0.5 : 0.0;
    return vec2(u, acos(clamp(p.z / len, -1.0, 1.0)) / PI);
}

vec2 tube_map(vec3 coord) {
    vec2 p = coord.xy * 2.0 - 1.0;
    float u = length(p) > 0.0 ? (1.0 - atan(p.x, p.y) / PI) * 0.5 : 0.0;
    return vec2(u, 1.0 - coord.z);
}

vec2 box_uv_x(vec3 p, vec3 n) {
    return vec2(n.x > 0.0 ? p.y : 1.0 - p.y, 1.0 - p.z);
}

vec2 box_uv_y(vec3 p, vec3 n) {
    return vec2(n.y < 0.0 ? p.x : 1.0 - p.x, 1.0 - p.z);
}

vec2 box_uv_z(vec3 p, vec3 n) {
    return vec2(n.z < 0.0 ? p.y : 1.0 - p.y, 1.0 - p.x);
}

vec4 blend_box(vec3 N, float box_blend, vec4 col_x, vec4 col_y, vec4 col_z) {
    vec3 abs_n = abs(N);
    abs_n /= dot(abs_n, vec3(1.0));
    
    float limit = 0.5 + 0.5 * box_blend;
    
    vec3 weight = abs_n / max(abs_n.xyx + abs_n.yzz, vec3(1e-8));
    weight = clamp((weight - 0.5 * (1.0 - box_blend)) / max(box_blend, 1e-8), 0.0, 1.0);
    
    if (abs_n.z < (1.0 - limit) * (abs_n.y + abs_n.x)) {
        weight.z = 0.0;
        weight.y = 1.0 - weight.x;
    } else if (abs_n.x < (1.0 - limit) * (abs_n.y + abs_n.z)) {
        weight.x = 0.0;
        weight.z = 1.0 - weight.y;
    } else if (abs_n.y < (1.0 - limit) * (abs_n.x + abs_n.z)) {
        weight.y = 0.0;
        weight.x = 1.0 - weight.z;
    } else {
        weight = ((2.0 - limit) * abs_n + (limit - 1.0)) / max(box_blend, 1e-8);
    }
    
    return weight.x * col_x + weight.y * col_y + weight.z * col_z;
}
