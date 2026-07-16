@tool
class_name GLSLProgram
extends RefCounted

var struct := GLSLStruct.new()


func set_mode_spatial() -> void:
	struct.shader_type = ["spatial"]

func add(code: String, section: int) -> void:
	match section:
		#GLSLStruct.SECTION.SHADER_TYPE:
			#struct.shader_type.append(code)
		GLSLStruct.SECTION.RENDER_MODES:
			struct.render_modes.append(code)
		GLSLStruct.SECTION.DEFINES:
			struct.defines.append(code)
		GLSLStruct.SECTION.INC:
			struct.includes.append(code)
		GLSLStruct.SECTION.UNIFORMS:
			struct.uniforms.append(code)
		GLSLStruct.SECTION.GLOBAL:
			struct.globals.append(code)
		GLSLStruct.SECTION.GEN:
			struct.gen.append(code)
		GLSLStruct.SECTION.VERTEX:
			struct.vertex.append(code)
		GLSLStruct.SECTION.FRAGMENT:
			struct.fragment.append(code)
		_:
			pass
