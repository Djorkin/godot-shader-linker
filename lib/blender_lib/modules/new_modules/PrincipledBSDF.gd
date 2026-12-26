@tool
extends BlenderModule
class_name BlenderPrincipledBSDF


func interface() -> GSLNodeInterface:
	const COLOR := GSLDefinition.Semantic.COLOR
	const WHITE := Vector4(1.0, 1.0, 1.0, 1.0)
	return interface_(
		input_(Type.VEC4, &"Base_Color", Vector4(0.8, 0.8, 0.8, 1.0), COLOR),
		input_(Type.FLOAT, &"Metallic", 0.0),
		input_(Type.FLOAT, &"Roughness", 0.5),
		input_(Type.FLOAT, &"IOR", 1.5),
		input_(Type.FLOAT, &"Alpha", 1.0),
		input_(Type.BOOL, &"Thin_Wall", false), # Blender 5.3, not being processed
		input_(Type.VEC3, &"Normal", Vector3.ZERO, GSLDefinition.Semantic.NORMAL),
		input_(Type.FLOAT, &"Weight", 0.0),
		input_(Type.FLOAT, &"Diffuse_Roughness", 0.0),
		input_(Type.FLOAT, &"Subsurface_Weight", 0.0),
		input_(Type.VEC3, &"Subsurface_Radius", Vector3(1.0, 0.2, 0.1)),
		input_(Type.FLOAT, &"Subsurface_Scale", 0.005),
		input_(Type.FLOAT, &"Subsurface_IOR", 1.4),
		input_(Type.FLOAT, &"Subsurface_Anisotropy", 0.0),
		input_(Type.FLOAT, &"Specular_IOR_Level", 0.5),
		input_(Type.VEC4, &"Specular_Tint", WHITE, COLOR),
		input_(Type.FLOAT, &"Anisotropic", 0.0),
		input_(Type.FLOAT, &"Anisotropic_Rotation", 0.0),
		input_(Type.VEC3, &"Tangent", Vector3.ZERO),
		input_(Type.FLOAT, &"Transmission_Weight", 0.0),
		input_(Type.FLOAT, &"Transmission_Dispersion_Scale", 0.0), # Blender 5.3, not being processed
		input_(Type.FLOAT, &"Transmission_Dispersion_Abbe_Number", 20.0), # Blender 5.3, not being processed
		input_(Type.FLOAT, &"Coat_Weight", 0.0),
		input_(Type.FLOAT, &"Coat_Roughness", 0.03),
		input_(Type.FLOAT, &"Coat_IOR", 1.5),
		input_(Type.VEC4, &"Coat_Tint", WHITE, COLOR),
		input_(Type.VEC3, &"Coat_Normal", Vector3.ZERO, GSLDefinition.Semantic.NORMAL),
		input_(Type.FLOAT, &"Sheen_Weight", 0.0),
		input_(Type.FLOAT, &"Sheen_Roughness", 0.5),
		input_(Type.VEC4, &"Sheen_Tint", WHITE, COLOR),
		input_(Type.VEC4, &"Emission_Color", Vector4(0.0, 0.0, 0.0, 1.0), COLOR),
		input_(Type.FLOAT, &"Emission_Strength", 0.0),
		input_(Type.FLOAT, &"Thin_Film_Thickness", 0.0),
		input_(Type.FLOAT, &"Thin_Film_IOR", 1.33),
		output_(Type.SHADER, &"BSDF")
	)


func setup_sources() -> void:
	super()
	in_socket_(&"Normal").when_unlinked_(builtin_(&"NORMAL"))
	in_socket_(&"Coat_Normal").when_unlinked_(builtin_(&"NORMAL"))
	
	for socket in node_interface.get_input_sockets():
		if socket.semantic == GSLDefinition.Semantic.COLOR:
			(socket.source as GLSLUniform).hint_(GLSLUniform.Hint.SOURCE_COLOR)
		match socket.name:
			&"Metallic", &"Roughness", &"Alpha", &"Specular_IOR_Level", &"Transmission_Weight", \
			&"Coat_Weight", &"Coat_Roughness", &"Sheen_Weight", &"Sheen_Roughness":
				(socket.source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [0, 1])
			&"IOR":
				(socket.source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [1, 100])
			&"Coat_IOR":
				(socket.source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [1, 4])
			&"Emission_Strength":
				(socket.source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [0, 100])
	
	out_socket_(&"BSDF").source = call_(txtin_("bsdf_mini"), [
		in_socket_(&"Base_Color"), 
		in_socket_(&"Metallic"), 
		in_socket_(&"Roughness"),
		in_socket_(&"IOR"), 
		in_socket_(&"Alpha"), 
		in_socket_(&"Normal"),
		call_(txtin_("normalize"), [builtin_(&"VIEW")]), txtin_("1.0"),
		in_socket_(&"Specular_IOR_Level"), 
		in_socket_(&"Specular_Tint"),
		in_socket_(&"Transmission_Weight"), 
		in_socket_(&"Coat_Weight"),
		in_socket_(&"Coat_Roughness"), 
		in_socket_(&"Coat_IOR"), 
		in_socket_(&"Coat_Tint"),
		in_socket_(&"Coat_Normal"), 
		in_socket_(&"Sheen_Weight"), 
		in_socket_(&"Sheen_Roughness"),
		in_socket_(&"Sheen_Tint"), 
		in_socket_(&"Emission_Color"),
		in_socket_(&"Emission_Strength"),
		txtin_("true"), 
		builtin_(&"SCREEN_UV")
	])


func evaluation() -> GSLEvaluation:
	var transmission := in_socket_(&"Transmission_Weight")
	var alpha := in_socket_(&"Alpha")
	var transfer := eval_(define_("TRANSMISSION"), define_("ALPHA_TRANSFER"))
	var opacity := define_("ALPHA_TRANSFER")
	
	return on_output_([out_socket_(&"BSDF")],
		define_("INCLUDE_WRAPPER"),
		transfer if transmission.value > 0.0 else on_input_([transmission], transfer),
		opacity if absf(alpha.value - 1.0) > 0.0001 else on_input_([alpha], opacity),
		inc_("PHYSICAL"), 
		inc_("MATH"), 
		inc_("MATERIAL"), 
		inc_("BSDF_PRINCIPLED")
	)
