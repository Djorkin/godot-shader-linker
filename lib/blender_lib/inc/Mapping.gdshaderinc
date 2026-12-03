/*
 * Portions adapted from Blender’s Mapping node:
 *  - source/blender/gpu/shaders/material/gpu_shader_material_mapping.glsl
 *    https://github.com/blender/blender/blob/main/source/blender/gpu/shaders/material/gpu_shader_material_mapping.glsl
 * Copyright (c) Blender Authors, licensed under GPL-2.0-or-later.
 */

vec3 rodri_rotate(vec3 v, vec3 axis, float angle) {
    axis = normalize(axis);
    float c = cos(angle);
    float s = sin(angle);
    return v * c + cross(axis, v) * s + axis * dot(axis, v) * (1.0 - c);
}

vec3 apply_mapping_vector(vec3 vector, vec3 rotation, vec3 scale) {
    vec3 coord = vector * scale;
    coord = rodri_rotate(coord, vec3(1.0, 0.0, 0.0), rotation.x);
    coord = rodri_rotate(coord, vec3(0.0, 1.0, 0.0), rotation.y);
    return rodri_rotate(coord, vec3(0.0, 0.0, 1.0), rotation.z);
}

vec3 apply_mapping_point(vec3 vector, vec3 location, vec3 rotation, vec3 scale) {
    return apply_mapping_vector(vector, rotation, scale) + location;
}

vec3 apply_mapping_texture(vec3 vector, vec3 location, vec3 rotation, vec3 scale) {
    vec3 coord = vector - location;
    coord = rodri_rotate(coord, vec3(0.0, 0.0, 1.0), -rotation.z);
    coord = rodri_rotate(coord, vec3(0.0, 1.0, 0.0), -rotation.y);
    coord = rodri_rotate(coord, vec3(1.0, 0.0, 0.0), -rotation.x);
    return coord / scale;
}

vec3 apply_mapping_normal(vec3 vector, vec3 rotation, vec3 scale) {
    mat3 rx = mat3(
        vec3(1.0, 0.0, 0.0),
        vec3(0.0, cos(rotation.x), -sin(rotation.x)),
        vec3(0.0, sin(rotation.x), cos(rotation.x))
    );
    mat3 ry = mat3(
        vec3(cos(rotation.y), 0.0, sin(rotation.y)),
        vec3(0.0, 1.0, 0.0),
        vec3(-sin(rotation.y), 0.0, cos(rotation.y))
    );
    mat3 rz = mat3(
        vec3(cos(rotation.z), -sin(rotation.z), 0.0),
        vec3(sin(rotation.z), cos(rotation.z), 0.0),
        vec3(0.0, 0.0, 1.0)
    );

    mat3 R = rx * ry * rz;
    mat3 S_inv = mat3(
        vec3(1.0 / scale.x, 0.0, 0.0),
        vec3(0.0, 1.0 / scale.y, 0.0),
        vec3(0.0, 0.0, 1.0 / scale.z)
    );

    return normalize(inverse(R) * S_inv * vector);
}

vec3 apply_mapping(int mapping_type, vec3 vector, vec3 location, vec3 rotation, vec3 scale) {
    if (mapping_type == 0) {
        return apply_mapping_point(vector, location, rotation, scale);
    }
    if (mapping_type == 1) {
        return apply_mapping_texture(vector, location, rotation, scale);
    }
    if (mapping_type == 2) {
        return apply_mapping_vector(vector, rotation, scale);
    }
    if (mapping_type == 3) {
        return apply_mapping_normal(vector, rotation, scale);
    }
    return vector;
}


#define MAPPING_TYPE_POINT(vector, location, rotation, scale) apply_mapping_point(vector, location, rotation, scale)
#define MAPPING_TYPE_TEXTURE(vector, location, rotation, scale) apply_mapping_texture(vector, location, rotation, scale)
#define MAPPING_TYPE_VECTOR(vector, rotation, scale) apply_mapping_vector(vector, rotation, scale)
#define MAPPING_TYPE_NORMAL(vector, rotation, scale) apply_mapping_normal(vector, rotation, scale)