struct EvalCtx {
	vec2 uv;
	vec3 generated;
	vec3 object;
	vec3 camera;
	vec2 screen_uv;
	vec3 world_pos;
	vec3 world_normal;
};

#ifndef GSL_SCREEN_TEXTURE_DEFINED
#define GSL_SCREEN_TEXTURE_DEFINED
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;
#endif

#ifdef INCLUDE_WRAPPER

float derivative_scale_get(vec2 viewport_size)
{
    vec2 internal_res = vec2(textureSize(SCREEN_TEXTURE, 0));
    vec2 scale = internal_res / viewport_size;
    
    return max(scale.x, scale.y);
}

#endif
