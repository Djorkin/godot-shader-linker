struct Material {
	vec3 albedo;
	float metallic;
	float roughness;
	float alpha;
	float specular_level;
	vec3 normal;
	vec3 specular;
	vec3 emission;
	float coat_weight;
	float coat_roughness;
};

Material material_from_color(vec4 c) {
	Material m;
	m.albedo = c.rgb;
	m.alpha           = c.a;
	m.specular        = vec3(0.0);
	m.metallic        = 0.0;
	m.roughness       = 0.5;
	m.specular_level  = 0.0;
	m.normal          = vec3(0.0);
	m.emission        = vec3(0.0);
	m.coat_weight     = 0.0;
	m.coat_roughness  = 0.0;
	return m;
}


Material material_from_color(vec3 c) {
	return material_from_color(vec4(c, 1.0));
}

Material material_from_color(vec2 c) {
	return material_from_color(vec4(c, 0.0, 1.0));
}

Material material_from_color(float c) {
	return material_from_color(vec4(c, c, c, 1.0));
}


void write_material(Material mat, out vec3 albedo, out float metallic, out float roughness,
		out float specular, inout vec3 normal, out vec3 emission, out float coat, out float coat_roughness
		#ifdef ALPHA_TRANSFER
		, out float alpha
		#endif
		) {
	albedo = mat.albedo;
	metallic = mat.metallic;
	roughness = mat.roughness;
	specular = mat.specular_level;
	if (dot(mat.normal, mat.normal) > 0.0) {
		normal = mat.normal;
	}
	emission = mat.emission;
	coat = mat.coat_weight;
	coat_roughness = mat.coat_roughness;
	#ifdef ALPHA_TRANSFER
		alpha = mat.alpha;
	#endif
}


Material default_surface_material() {
	return material_from_color(vec3(0.0));
}

#ifdef ALPHA_TRANSFER
	#define GSL_WRITE_MATERIAL(surface) write_material(surface, ALBEDO, METALLIC, ROUGHNESS, SPECULAR, NORMAL, EMISSION, CLEARCOAT, CLEARCOAT_ROUGHNESS, ALPHA)
#else
	#define GSL_WRITE_MATERIAL(surface) write_material(surface, ALBEDO, METALLIC, ROUGHNESS, SPECULAR, NORMAL, EMISSION, CLEARCOAT, CLEARCOAT_ROUGHNESS)
#endif
