@tool
class_name SocketCompatibility
extends RefCounted


const CONVERSIONS_GLSL: Dictionary = {
	GSLDefinition.Type.FLOAT: {
		GSLDefinition.Type.FLOAT: "{v}",
		GSLDefinition.Type.VEC2: "vec2({v})",
		GSLDefinition.Type.VEC3: "vec3({v})",
		GSLDefinition.Type.VEC4: "vec4({v}, {v}, {v}, 1.0)",
		GSLDefinition.Type.SHADER: "material_from_color(vec4({v}, {v}, {v}, 1.0))",
	},
	GSLDefinition.Type.VEC2: {
		GSLDefinition.Type.VEC2: "{v}",
		GSLDefinition.Type.VEC3: "vec3({v}.x, {v}.y, 0.0)",
		GSLDefinition.Type.VEC4: "vec4({v}.x, {v}.y, 0.0, 1.0)",
		GSLDefinition.Type.FLOAT: "{v}.x",
		GSLDefinition.Type.SHADER: "material_from_color(vec4({v}, 0.0, 1.0))",
	},
	GSLDefinition.Type.VEC3: {
		GSLDefinition.Type.VEC3: "{v}",
		GSLDefinition.Type.VEC4: "vec4({v}, 1.0)",
		GSLDefinition.Type.FLOAT: "({v}).x",
		GSLDefinition.Type.SHADER: "material_from_color(vec4({v}, 1.0))",
	},
	GSLDefinition.Type.VEC4: {
		GSLDefinition.Type.VEC4: "{v}",
		GSLDefinition.Type.VEC3: "({v}).xyz",
		GSLDefinition.Type.FLOAT: "({v}).x",
		GSLDefinition.Type.SHADER: "material_from_color({v})",
	},
	GSLDefinition.Type.SAMPLER_2D: {
		GSLDefinition.Type.SAMPLER_2D: "{v}",
	},
	GSLDefinition.Type.SHADER: {
		GSLDefinition.Type.SHADER: "{v}",
	},
}


const TYPE_TO_GLSL := {
	GSLDefinition.Type.VOID: "void",
	GSLDefinition.Type.BOOL: "bool",
	GSLDefinition.Type.BVEC2: "bvec2",
	GSLDefinition.Type.BVEC3: "bvec3",
	GSLDefinition.Type.BVEC4: "bvec4",
	GSLDefinition.Type.INT: "int",
	GSLDefinition.Type.IVEC2: "ivec2",
	GSLDefinition.Type.IVEC3: "ivec3",
	GSLDefinition.Type.IVEC4: "ivec4",
	GSLDefinition.Type.UINT: "uint",
	GSLDefinition.Type.UVEC2: "uvec2",
	GSLDefinition.Type.UVEC3: "uvec3",
	GSLDefinition.Type.UVEC4: "uvec4",
	GSLDefinition.Type.FLOAT: "float",
	GSLDefinition.Type.VEC2: "vec2",
	GSLDefinition.Type.VEC3: "vec3",
	GSLDefinition.Type.VEC4: "vec4",
	GSLDefinition.Type.MAT2: "mat2",
	GSLDefinition.Type.MAT3: "mat3",
	GSLDefinition.Type.MAT4: "mat4",
	GSLDefinition.Type.SAMPLER_2D: "sampler2D",
	GSLDefinition.Type.ISAMPLER_2D: "isampler2D",
	GSLDefinition.Type.USAMPLER_2D: "usampler2D",
	GSLDefinition.Type.SAMPLER_2D_ARRAY: "sampler2DArray",
	GSLDefinition.Type.ISAMPLER_2D_ARRAY: "isampler2DArray",
	GSLDefinition.Type.USAMPLER_2D_ARRAY: "usampler2DArray",
	GSLDefinition.Type.SAMPLER_3D: "sampler3D",
	GSLDefinition.Type.ISAMPLER_3D: "isampler3D",
	GSLDefinition.Type.USAMPLER_3D: "usampler3D",
	GSLDefinition.Type.SAMPLER_CUBE: "samplerCube",
	GSLDefinition.Type.SAMPLER_CUBE_ARRAY: "samplerCubeArray",
	GSLDefinition.Type.SAMPLER_EXTERNAL_OES: "samplerExternalOES"
}


static func is_compatible(from_type: GSLDefinition.Type, to_type: GSLDefinition.Type) -> bool:
	return CONVERSIONS_GLSL.has(from_type) and CONVERSIONS_GLSL[from_type].has(to_type)


static func convert_glsl(glsl_code: String, from_type: GSLDefinition.Type, to_type: GSLDefinition.Type, from_semantic := GSLDefinition.Semantic.NONE) -> String:
	if from_type == to_type:
		return glsl_code
	
	if to_type == GSLDefinition.Type.FLOAT:
		return convert_to_float(glsl_code, from_type, from_semantic)
	
	if not is_compatible(from_type, to_type):
		GSLLogger.get_logger().log_error("SocketCompatibility.convert_glsl(): incompatible conversion %s -> %s" % [
			TYPE_TO_GLSL.get(from_type, str(from_type)),
			TYPE_TO_GLSL.get(to_type, str(to_type))
		])
		
		return "/* incompatible conversion */"
	
	return CONVERSIONS_GLSL[from_type][to_type].format({"v": glsl_code})


static func convert_to_float(glsl_code: String, from_type: GSLDefinition.Type, from_semantic: GSLDefinition.Semantic) -> String:
	match from_type:
		GSLDefinition.Type.VEC2:
			return "((%s).x + (%s).y) / 2.0" % [glsl_code, glsl_code]
		GSLDefinition.Type.VEC3:
			return convert_vec3_to_float(glsl_code, from_semantic)
		GSLDefinition.Type.VEC4:
			return convert_vec4_to_float(glsl_code, from_semantic)
		_:
			return glsl_code


static func convert_vec3_to_float(glsl_code: String, from_semantic: GSLDefinition.Semantic) -> String:
	match from_semantic:
		GSLDefinition.Semantic.COLOR:
			return "dot((%s), vec3(0.2126, 0.7152, 0.0722))" % glsl_code
		_:
			return "((%s).x + (%s).y + (%s).z) / 3.0" % [glsl_code, glsl_code, glsl_code]


static func convert_vec4_to_float(glsl_code: String, from_semantic: GSLDefinition.Semantic) -> String:
	match from_semantic:
		GSLDefinition.Semantic.COLOR:
			return "dot((%s).rgb, vec3(0.2126, 0.7152, 0.0722))" % glsl_code
		_:
			return "((%s).x + (%s).y + (%s).z + (%s).w) / 4.0" % [glsl_code, glsl_code, glsl_code, glsl_code]
