@tool
class_name SocketCompatibility
extends RefCounted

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
	Socket.Type.FLOAT: {
		Socket.Type.FLOAT: "{v}",
		Socket.Type.VEC2: "vec2({v})",
		Socket.Type.VEC3: "vec3({v})",
		Socket.Type.VEC4: "vec4({v}, {v}, {v}, 1.0)",
		Socket.Type.SHADER: "material_from_color(vec4({v}, {v}, {v}, 1.0))",
	},
	Socket.Type.VEC2: {
		Socket.Type.VEC2: "{v}",
		Socket.Type.VEC3: "vec3({v}.x, {v}.y, 0.0)",
		Socket.Type.VEC4: "vec4({v}.x, {v}.y, 0.0, 1.0)",
		Socket.Type.FLOAT: "{v}.x",
		Socket.Type.SHADER: "material_from_color(vec4({v}, 0.0, 1.0))",
	},
	Socket.Type.VEC3: {
		Socket.Type.VEC3: "{v}",
		Socket.Type.VEC4: "vec4({v}, 1.0)",
		Socket.Type.FLOAT: "({v}).x",
		Socket.Type.SHADER: "material_from_color(vec4({v}, 1.0))",
	},
	Socket.Type.VEC4: {
		Socket.Type.VEC4: "{v}",
		Socket.Type.VEC3: "({v}).xyz",
		Socket.Type.FLOAT: "({v}).x",
		Socket.Type.SHADER: "material_from_color({v})",
	},
	Socket.Type.SAMPLER_2D: {
		Socket.Type.SAMPLER_2D: "{v}",
	},
	Socket.Type.SHADER: {
		Socket.Type.SHADER: "{v}",
	},
}


const TYPE_TO_GLSL := {
	Socket.Type.BOOL: "bool",
	Socket.Type.BVEC2: "bvec2",
	Socket.Type.BVEC3: "bvec3",
	Socket.Type.BVEC4: "bvec4",
	Socket.Type.INT: "int",
	Socket.Type.IVEC2: "ivec2",
	Socket.Type.IVEC3: "ivec3",
	Socket.Type.IVEC4: "ivec4",
	Socket.Type.UINT: "uint",
	Socket.Type.UVEC2: "uvec2",
	Socket.Type.UVEC3: "uvec3",
	Socket.Type.UVEC4: "uvec4",
	Socket.Type.FLOAT: "float",
	Socket.Type.VEC2: "vec2",
	Socket.Type.VEC3: "vec3",
	Socket.Type.VEC4: "vec4",
	Socket.Type.MAT2: "mat2",
	Socket.Type.MAT3: "mat3",
	Socket.Type.MAT4: "mat4",
	Socket.Type.SAMPLER_2D: "sampler2D",
	Socket.Type.ISAMPLER_2D: "isampler2D",
	Socket.Type.USAMPLER_2D: "usampler2D",
	Socket.Type.SAMPLER_2D_ARRAY: "sampler2DArray",
	Socket.Type.ISAMPLER_2D_ARRAY: "isampler2DArray",
	Socket.Type.USAMPLER_2D_ARRAY: "usampler2DArray",
	Socket.Type.SAMPLER_3D: "sampler3D",
	Socket.Type.ISAMPLER_3D: "isampler3D",
	Socket.Type.USAMPLER_3D: "usampler3D",
	Socket.Type.SAMPLER_CUBE: "samplerCube",
	Socket.Type.SAMPLER_CUBE_ARRAY: "samplerCubeArray",
	Socket.Type.SAMPLER_EXTERNAL_OES: "samplerExternalOES"
}


static func is_compatible(from_type: Socket.Type, to_type: Socket.Type) -> bool:
	return CONVERSIONS_GLSL.has(from_type) and CONVERSIONS_GLSL[from_type].has(to_type)


static func convert_glsl(glsl_code: String, from_type: Socket.Type, to_type: Socket.Type, from_semantic := Socket.Semantic.NONE) -> String:
	if from_type == to_type:
		return glsl_code
	
	if to_type == Socket.Type.FLOAT:
		return convert_to_float(glsl_code, from_type, from_semantic)
	
	if not is_compatible(from_type, to_type):
		push_error("SocketCompatibility.convert_glsl(): incompatible conversion %s -> %s" % [
			TYPE_TO_GLSL.get(from_type, str(from_type)),
			TYPE_TO_GLSL.get(to_type, str(to_type))
		])
		
		return "/* incompatible conversion */"
	
	return CONVERSIONS_GLSL[from_type][to_type].format({"v": glsl_code})


static func convert_to_float(glsl_code: String, from_type: Socket.Type, from_semantic: Socket.Semantic) -> String:
	match from_type:
		Socket.Type.VEC2:
			return "((%s).x + (%s).y) / 2.0" % [glsl_code, glsl_code]
		Socket.Type.VEC3:
			return convert_vec3_to_float(glsl_code, from_semantic)
		Socket.Type.VEC4:
			return convert_vec4_to_float(glsl_code, from_semantic)
		_:
			return glsl_code


static func convert_vec3_to_float(glsl_code: String, from_semantic: Socket.Semantic) -> String:
	match from_semantic:
		Socket.Semantic.COLOR:
			return "dot((%s), vec3(0.2126, 0.7152, 0.0722))" % glsl_code
		_:
			return "((%s).x + (%s).y + (%s).z) / 3.0" % [glsl_code, glsl_code, glsl_code]


static func convert_vec4_to_float(glsl_code: String, from_semantic: Socket.Semantic) -> String:
	match from_semantic:
		Socket.Semantic.COLOR:
			return "dot((%s).rgb, vec3(0.2126, 0.7152, 0.0722))" % glsl_code
		_:
			return "((%s).x + (%s).y + (%s).z + (%s).w) / 4.0" % [glsl_code, glsl_code, glsl_code, glsl_code]
