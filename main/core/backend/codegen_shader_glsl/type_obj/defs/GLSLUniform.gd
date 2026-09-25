@tool
extends GSLDefinition
class_name GLSLUniform

# https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html


enum Hint {
	NONE,
	SOURCE_COLOR,
	ENUM,
	RANGE,
	NORMAL,
	DEFAULT_WHITE,
	DEFAULT_BLACK,
	DEFAULT_TRANSPARENT,
	ANISOTROPY,
	ROUGHNESS,
	FILTER,
	REPEAT,
	SCREEN_TEXTURE,
	DEPTH_TEXTURE,
	NORMAL_ROUGHNESS_TEXTURE
}


const HINT_COMPATIBILITY := {
	Hint.SOURCE_COLOR: [Type.VEC3, Type.VEC4, Type.SAMPLER_2D],
	Hint.ENUM: [Type.INT],
	Hint.RANGE: [Type.INT, Type.FLOAT],
	Hint.NORMAL: [Type.SAMPLER_2D, Type.SAMPLER_2D_ARRAY],
	Hint.DEFAULT_WHITE: [
		Type.SAMPLER_2D,
		Type.SAMPLER_2D_ARRAY,
		Type.SAMPLER_3D,
		Type.SAMPLER_CUBE,
		Type.SAMPLER_CUBE_ARRAY
	],
	Hint.DEFAULT_BLACK: [
		Type.SAMPLER_2D,
		Type.SAMPLER_2D_ARRAY,
		Type.SAMPLER_3D,
		Type.SAMPLER_CUBE,
		Type.SAMPLER_CUBE_ARRAY
	],
	Hint.DEFAULT_TRANSPARENT: [
		Type.SAMPLER_2D,
		Type.SAMPLER_2D_ARRAY,
		Type.SAMPLER_3D,
		Type.SAMPLER_CUBE,
		Type.SAMPLER_CUBE_ARRAY
	],
	Hint.ANISOTROPY: [Type.SAMPLER_2D, Type.SAMPLER_2D_ARRAY],
	Hint.ROUGHNESS: [Type.SAMPLER_2D],
	Hint.FILTER: [Type.SAMPLER_2D],
	Hint.REPEAT: [Type.SAMPLER_2D],
	Hint.SCREEN_TEXTURE: [Type.SAMPLER_2D],
	Hint.DEPTH_TEXTURE: [Type.SAMPLER_2D],
	Hint.NORMAL_ROUGHNESS_TEXTURE: [Type.SAMPLER_2D]
}

var default_value
var hint: Hint
var hint_params


func _init(_type: Type, _name: StringName, _default_value = null) -> void:
	super()
	type = _type
	name = _name
	default_value = _default_value


func hint_(_hint: Hint, _params = null) -> GLSLUniform:
	hint = _hint
	hint_params = _params
	return self


func get_type_name() -> String:
	return SocketCompatibility.TYPE_TO_GLSL.get(type, "")


func get_hint_string() -> String:
	match hint:
		Hint.NONE:
			return ""
		
		Hint.SOURCE_COLOR:
			return "source_color"
		
		Hint.ENUM:
			if hint_params == null:
				return "hint_enum"
			return "hint_enum(%s)" % format_hint_params(hint_params)
		
		Hint.RANGE:
			if hint_params == null:
				return "hint_range"
			return "hint_range(%s)" % format_hint_params(hint_params)
		
		Hint.NORMAL:
			return "hint_normal"
		
		Hint.DEFAULT_WHITE:
			return "hint_default_white"
		
		Hint.DEFAULT_BLACK:
			return "hint_default_black"
		
		Hint.DEFAULT_TRANSPARENT:
			return "hint_default_transparent"
		
		Hint.ANISOTROPY:
			return "hint_anisotropy"
		
		Hint.ROUGHNESS:
			if hint_params == null:
				return "hint_roughness"
			return "hint_roughness(%s)" % format_hint_params(hint_params)
		
		Hint.FILTER:
			if hint_params == null:
				return "filter"
			return "filter_%s" % format_hint_suffix(hint_params)
		
		Hint.REPEAT:
			if hint_params == null:
				return "repeat"
			return "repeat_%s" % format_hint_suffix(hint_params)
		
		Hint.SCREEN_TEXTURE:
			return "hint_screen_texture"
		
		Hint.DEPTH_TEXTURE:
			return "hint_depth_texture"
		
		Hint.NORMAL_ROUGHNESS_TEXTURE:
			return "hint_normal_roughness_texture"
		_:
			return ""


func get_default_value_string() -> String:
	if default_value == null:
		return ""
	
	match type:
		Type.BOOL:
			return "true" if bool(default_value) else "false"
		
		Type.INT:
			return str(int(default_value))
		
		Type.FLOAT:
			var f := float(default_value)
			return "%s" % f
		
		Type.VEC2:
			var v: Vector2 = default_value
			return "vec2(%s, %s)" % [v.x, v.y]
		
		Type.VEC3:
			var v: Vector3 = default_value
			return "vec3(%s, %s, %s)" % [v.x, v.y, v.z]
		
		Type.VEC4:
			if default_value is Vector4:
				var v: Vector4 = default_value
				return "vec4(%s, %s, %s, %s)" % [v.x, v.y, v.z, v.w]
			return "vec4(0.0, 0.0, 0.0, 1.0)"
		
		_:
			return ""


func is_hint_compatible() -> bool:
	if hint == Hint.NONE:
		return true
	
	if not HINT_COMPATIBILITY.has(hint):
		return true
	
	var allowed_types: Array = HINT_COMPATIBILITY[hint]
	
	if allowed_types.is_empty():
		return true
	
	return allowed_types.has(type)



func format_hint_params(params) -> String:
	if params == null:
		return ""
	
	if params is Array:
		var parts: Array[String] = []
	
		for value in params:
			if value is String:
				parts.append('"%s"' % value)
			else:
				parts.append(str(value))
		
		return ", ".join(parts)
	
	return str(params)


func format_hint_suffix(params) -> String:
	if params == null:
		return ""
	
	if params is Array:
		var parts: Array[String] = []
		
		for value in params:
			parts.append(str(value).strip_edges())
		
		return "_".join(parts)
	
	return str(params).strip_edges()


func convert_into_declaration() -> String:
	var code := "%s %s %s_%s" % ["uniform", get_type_name(), name, owner_node_id]
	
	var hint_str := get_hint_string()
	if hint_str != "":
		code += " : %s" % hint_str
	
	var default_value_str := get_default_value_string()
	if default_value_str != "":
		code += " = %s" % default_value_str
	
	code += ";"
	return code


func convert_into_evaluation() -> String:
	var code := "%s_%s" % [name, owner_node_id]
	
	return code
