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
	#ifdef ALPHA_TRANSFER
	    m.alpha  = c.a;
	#endif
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


Material default_surface_material() {
	return material_from_color(vec3(0.0));
}


void write_material(Material mat, out vec3 albedo) {
	albedo = mat.albedo;
}


void write_material(vec3 color, out vec3 albedo) {
	write_material(material_from_color(color), albedo);
}


#define GSL_WRITE_MATERIAL(surface) write_material(surface, ALBEDO)