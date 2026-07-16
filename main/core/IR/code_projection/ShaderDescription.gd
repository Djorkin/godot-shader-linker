@tool
class_name ShaderDescription
extends ProgramDescription


var struct := GLSLStruct.new()

var fragment_body: Array[GSLOperation] = []
var vertex_body: Array[GSLOperation] = []

var gen_body: Array[GSLOperation] = []

var fragment_func: GSLOperation = OpFunc.new("void", "fragment", [], fragment_body)
var vertex_func: GSLOperation = OpFunc.new("void", "vertex", [], vertex_body)



func add(entity: ProgramEntity, section: int = 0) -> void:
	if entity != null:
		entity.stage = section
	
	match section:
		#GLSLTypeTable.SECTION.SHADER_TYPE:
			#struct.shader_type.append(code)
		GLSLStruct.SECTION.RENDER_MODES:
			struct.render_modes.append(entity)
		GLSLStruct.SECTION.DEFINES:
			struct.defines.append(entity)
		GLSLStruct.SECTION.INC:
			struct.includes.append(entity)
		GLSLStruct.SECTION.UNIFORMS:
			struct.uniforms.append(entity)
		GLSLStruct.SECTION.GLOBAL:
			struct.globals.append(entity)
		GLSLStruct.SECTION.GEN:
			struct.gen.append(entity)
		GLSLStruct.SECTION.VERTEX:
			vertex_body.append(entity)
			vertex_func.stage = section
			struct.vertex.append(vertex_func)
		GLSLStruct.SECTION.FRAGMENT:
			fragment_body.append(entity)
			fragment_func.stage = section
			struct.fragment.append(fragment_func)
		GLSLStruct.SECTION.NONE:
			pass
		_:
			pass
