@tool
class_name SocketCompatibility
extends RefCounted


enum SocketType {
	INT, 
	FLOAT, 
	VEC2, 
	VEC3, 
	VEC4, 
	SAMPLER2D, 
	SHADER
	}


const TYPE_NAMES := {
	SocketType.INT: "int",
	SocketType.FLOAT: "float",
	SocketType.VEC2: "vec2",
	SocketType.VEC3: "vec3",
	SocketType.VEC4: "vec4",
	SocketType.SAMPLER2D: "sampler2D",
	SocketType.SHADER: "shader"
}


enum SocketSemantic{
	NONE,
	COLOR, 
	NORMAL
}


# GLSL conversion
#
# v  = standard conversion from CONVERSIONS_GLSL
# s  = special-semantic conversion handled in convert_glsl()
# -  = incompatible
#
# from \ to | FLOAT | VEC2 | VEC3 | VEC4 | SAMPLER2D | SHADER
# FLOAT     |   =   |  v   |  v   |  v   |     -     |   v
# VEC2      |   s   |  =   |  v   |  v   |     -     |   v
# VEC3      |   s   |  -   |  =   |  v   |     -     |   v
# VEC4      |   s   |  -   |  v   |  =   |     -     |   v
# SAMPLER2D |   -   |  -   |  -   |  -   |     =     |   -
# SHADER    |   -   |  -   |  -   |  -   |     -     |   =

const CONVERSIONS_GLSL: Dictionary = {
	SocketType.FLOAT: {
		SocketType.FLOAT: "{v}",
		SocketType.VEC2: "vec2({v})",
		SocketType.VEC3: "vec3({v})",
		SocketType.VEC4: "vec4({v}, {v}, {v}, 1.0)",
		SocketType.SHADER: "material_from_color(vec4({v}, {v}, {v}, 1.0))",
	},
	SocketType.VEC2: {
		SocketType.VEC2: "{v}",
		SocketType.VEC3: "vec3({v}.x, {v}.y, 0.0)",
		SocketType.VEC4: "vec4({v}.x, {v}.y, 0.0, 1.0)",
		SocketType.FLOAT: "{v}.x",
		SocketType.SHADER: "material_from_color(vec4({v}, 0.0, 1.0))",
	},
	SocketType.VEC3: {
		SocketType.VEC3: "{v}",
		SocketType.VEC4: "vec4({v}, 1.0)",
		SocketType.FLOAT: "({v}).x",
		SocketType.SHADER: "material_from_color(vec4({v}, 1.0))",
	},
	SocketType.VEC4: {
		SocketType.VEC4: "{v}",
		SocketType.VEC3: "({v}).xyz",
		SocketType.FLOAT: "({v}).x",
		SocketType.SHADER: "material_from_color({v})",
	},
	SocketType.SAMPLER2D: {
		SocketType.SAMPLER2D: "{v}",
	},
	SocketType.SHADER: {
		SocketType.SHADER: "{v}",
	},
}


static func is_compatible(from_type: SocketType, to_type: SocketType) -> bool:
	return CONVERSIONS_GLSL.has(from_type) and CONVERSIONS_GLSL[from_type].has(to_type)


static func convert_glsl(glsl_code: String, from_type: SocketType, to_type: SocketType, from_semantic := SocketSemantic.NONE) -> String:
	if from_type == to_type:
		return glsl_code
	
	if to_type == SocketType.FLOAT:
		return convert_to_float(glsl_code, from_type, from_semantic)
	
	if not is_compatible(from_type, to_type):
		push_error("SocketCompatibility.convert_glsl(): incompatible conversion %s -> %s" % [
			TYPE_NAMES.get(from_type, str(from_type)),
			TYPE_NAMES.get(to_type, str(to_type))
		])
		
		return "/* incompatible conversion */"
	
	return CONVERSIONS_GLSL[from_type][to_type].format({"v": glsl_code})


static func convert_to_float(glsl_code: String, from_type: SocketType, from_semantic: SocketSemantic) -> String:
	match from_type:
		SocketType.VEC2:
			return "((%s).x + (%s).y) / 2.0" % [glsl_code, glsl_code]
		SocketType.VEC3:
			return convert_vec3_to_float(glsl_code, from_semantic)
		SocketType.VEC4:
			return convert_vec4_to_float(glsl_code, from_semantic)
		_:
			return glsl_code


static func convert_vec3_to_float(glsl_code: String, from_semantic: SocketSemantic) -> String:
	match from_semantic:
		SocketSemantic.COLOR:
			return "dot((%s), vec3(0.2126, 0.7152, 0.0722))" % glsl_code
		_:
			return "((%s).x + (%s).y + (%s).z) / 3.0" % [glsl_code, glsl_code, glsl_code]


static func convert_vec4_to_float(glsl_code: String, from_semantic: SocketSemantic) -> String:
	match from_semantic:
		SocketSemantic.COLOR:
			return "dot((%s).rgb, vec3(0.2126, 0.7152, 0.0722))" % glsl_code
		_:
			return "((%s).x + (%s).y + (%s).z + (%s).w) / 4.0" % [glsl_code, glsl_code, glsl_code, glsl_code]
