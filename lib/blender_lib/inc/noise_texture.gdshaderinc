/*
 * Portions adapted from Blender noise texture shader:
 *  - source/blender/gpu/shaders/material/gpu_shader_material_tex_noise.glsl
 *    https://raw.githubusercontent.com/blender/blender/main/source/blender/gpu/shaders/material/gpu_shader_material_tex_noise.glsl
 * Copyright (c) Blender Authors, licensed under GPL-2.0-or-later.
 */


#ifdef INCLUDE_WRAPPER

	float _rand_float_offset(float seed){
		return 100.0 + hash_float_to_float(seed) * 100.0;
	}
	vec2 _rand_vec2_offset(float seed){
		return vec2(100.0 + hash_vec2_to_float(vec2(seed,0.0)) * 100.0,
					100.0 + hash_vec2_to_float(vec2(seed,1.0)) * 100.0);
	}
	vec3 _rand_vec3_offset(float seed){
		return vec3(100.0 + hash_vec2_to_float(vec2(seed,0.0)) * 100.0,
					100.0 + hash_vec2_to_float(vec2(seed,1.0)) * 100.0,
					100.0 + hash_vec2_to_float(vec2(seed,2.0)) * 100.0);
	}
	vec4 _rand_vec4_offset(float seed){
		return vec4(100.0 + hash_vec2_to_float(vec2(seed,0.0)) * 100.0,
					100.0 + hash_vec2_to_float(vec2(seed,1.0)) * 100.0,
					100.0 + hash_vec2_to_float(vec2(seed,2.0)) * 100.0,
					100.0 + hash_vec2_to_float(vec2(seed,3.0)) * 100.0);
	}



	float noise_distort(float p, float strength) {
		if (strength == 0.0) return p;
		return p + snoise(p + _rand_float_offset(0.0)) * strength;
	}

	vec2 noise_distort(vec2 p, float strength) {
		if (strength == 0.0) return p;
		return p + vec2(
			snoise(p + _rand_vec2_offset(0.0)),
			snoise(p + _rand_vec2_offset(1.0))
		) * strength;
	}

	vec3 noise_distort(vec3 p, float strength) {
		if (strength == 0.0) return p;
		return p + vec3(
			snoise(p + _rand_vec3_offset(0.0)),
			snoise(p + _rand_vec3_offset(1.0)),
			snoise(p + _rand_vec3_offset(2.0))
		) * strength;
	}

	vec4 noise_distort(vec4 p, float strength) {
		if (strength == 0.0) return p;
		return p + vec4(
			snoise(p + _rand_vec4_offset(0.0)),
			snoise(p + _rand_vec4_offset(1.0)),
			snoise(p + _rand_vec4_offset(2.0)),
			snoise(p + _rand_vec4_offset(3.0))
		) * strength;
	}
#endif
