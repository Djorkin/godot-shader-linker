@tool
extends GLSLModule


func setup() -> void:
	set_node_name("Principled BSDF")
	
	create_socket(
		InputSocket.new("Base_Color", GSLSocket.Type.VEC4, Vector4(0.8, 0.8, 0.8, 1.0))
			.with_uniform_hint(GLSLUniform.Hint.SOURCE_COLOR)) # 0
	create_socket(
		InputSocket.new("Metallic", GSLSocket.Type.FLOAT, 0.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 1
	create_socket(
		InputSocket.new("Roughness", GSLSocket.Type.FLOAT, 0.5)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 2
	create_socket(
		InputSocket.new("IOR", GSLSocket.Type.FLOAT, 1.45)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [1.0, 100.0])) # 3
	create_socket(
		InputSocket.new("Alpha", GSLSocket.Type.FLOAT, 1.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 4
	
	create_socket(InputSocket.new("Normal", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0))) # 5
	create_socket(InputSocket.new("Weight", GSLSocket.Type.FLOAT, 1.0)) # 6
	create_socket(InputSocket.new("Diffuse_Roughness", GSLSocket.Type.FLOAT, 0.0)) # 7
	create_socket(InputSocket.new("Subsurface_Weight", GSLSocket.Type.FLOAT, 0.0)) # 8
	create_socket(InputSocket.new("Subsurface_Radius", GSLSocket.Type.VEC3, Vector3(1.0, 0.2, 0.1))) # 9
	create_socket(InputSocket.new("Subsurface_Scale", GSLSocket.Type.FLOAT, 0.05)) # 10
	create_socket(InputSocket.new("Subsurface_IOR", GSLSocket.Type.FLOAT, 1.4)) # 11
	create_socket(InputSocket.new("Subsurface_Anisotropy", GSLSocket.Type.FLOAT, 0.0)) # 12
	
	create_socket(
		InputSocket.new("Specular_IOR_Level", GSLSocket.Type.FLOAT, 0.5)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 13
	create_socket(
		InputSocket.new("Specular_Tint", GSLSocket.Type.VEC4, Vector4(1.0, 1.0, 1.0, 1.0))
			.with_uniform_hint(GLSLUniform.Hint.SOURCE_COLOR)) # 14
	
	create_socket(InputSocket.new("Anisotropic", GSLSocket.Type.FLOAT, 0.0)) # 15
	create_socket(InputSocket.new("Anisotropic_Rotation", GSLSocket.Type.FLOAT, 0.0)) # 16
	create_socket(InputSocket.new("Tangent", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0))) # 17
	
	create_socket(
		InputSocket.new("Transmission_Weight", GSLSocket.Type.FLOAT, 0.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 18
	create_socket(
		InputSocket.new("Coat_Weight", GSLSocket.Type.FLOAT, 0.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 19
	create_socket(
		InputSocket.new("Coat_Roughness", GSLSocket.Type.FLOAT, 0.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 20
	create_socket(
		InputSocket.new("Coat_IOR", GSLSocket.Type.FLOAT, 1.45)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [1.0, 4.0])) # 21
	create_socket(
		InputSocket.new("Coat_Tint", GSLSocket.Type.VEC4, Vector4(1.0, 1.0, 1.0, 1.0))
			.with_uniform_hint(GLSLUniform.Hint.SOURCE_COLOR)) # 22
	
	create_socket(InputSocket.new("Coat_Normal", GSLSocket.Type.VEC3, Vector3(0.0, 0.0, 0.0))) # 23
	
	create_socket(
		InputSocket.new("Sheen_Weight", GSLSocket.Type.FLOAT, 0.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 24
	create_socket(
		InputSocket.new("Sheen_Roughness", GSLSocket.Type.FLOAT, 0.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1])) # 25
	create_socket(
		InputSocket.new("Sheen_Tint", GSLSocket.Type.VEC4, Vector4(1.0, 1.0, 1.0, 1.0))
			.with_uniform_hint(GLSLUniform.Hint.SOURCE_COLOR)) # 26
	create_socket(
		InputSocket.new("Emission", GSLSocket.Type.VEC4, Vector4(0.0, 0.0, 0.0, 1.0))
			.with_uniform_hint(GLSLUniform.Hint.SOURCE_COLOR)) # 27
	create_socket(
		InputSocket.new("Emission_Strength", GSLSocket.Type.FLOAT, 0.0)
			.with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 100])) # 28
	
	create_socket(InputSocket.new("Thin_Film_Thickness", GSLSocket.Type.FLOAT, 0.0)) # 29
	create_socket(InputSocket.new("Thin_Film_IOR", GSLSocket.Type.FLOAT, 1.33)) # 30
	
	create_socket(OutputSocket.new("BSDF", GSLSocket.Type.SHADER)) # 0
	
	request_inc("PHYSICAL")
	request_inc("MATH")
	request_inc("MATERIAL")
	request_inc("BSDF_PRINCIPLED")
	
	request_define(
		GLSLDefineRequest.new("TRANSMISSION")
			.bind_to_socket(18, true, SocketBind.ANY_SOCKET)
			.when_condition(SocketCondition.greater_than(18, 0.0))
	)
	
	request_define(
		GLSLDefineRequest.new("ALPHA_TRANSFER")
			.bind_to_socket(18, true, SocketBind.ANY_SOCKET)
			.when_condition(SocketCondition.greater_than(18, 0.0))
	)
	
	request_define(
		GLSLDefineRequest.new("ALPHA_TRANSFER")
			.bind_to_socket(4, true, SocketBind.ANY_SOCKET)
			.when_condition(SocketCondition.not_equal(4, 1.0).with_epsilon(0.0001))
	)
	
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
"""
// {node}: {uid}
Material {local_var} = bsdf_mini(
	{base_color},
	{metallic},
	{roughness},
	{ior},
	{alpha},
	{normal},
	normalize(VIEW),
	1.0,
	{specular_ior_level},
	{specular_tint},
	{transmission_weight},
	{coat_weight},
	{coat_roughness},
	{coat_ior},
	{coat_tint},
	NORMAL,
	{sheen_weight},
	{sheen_roughness},
	{sheen_tint},
	{emission},
	{emission_strength},
	true,
	SCREEN_UV
);
"""
		).bind_to_socket(5, true, 0)
	)
	
	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
"""
// {node}: {uid}
Material {local_var} = bsdf_mini(
	{base_color},
	{metallic},
	{roughness},
	{ior},
	{alpha},
	NORMAL,
	normalize(VIEW),
	1.0,
	{specular_ior_level},
	{specular_tint},
	{transmission_weight},
	{coat_weight},
	{coat_roughness},
	{coat_ior},
	{coat_tint},
	NORMAL,
	{sheen_weight},
	{sheen_roughness},
	{sheen_tint},
	{emission},
	{emission_strength},
	true,
	SCREEN_UV
);
""").bind_to_socket(5, false, 0))
