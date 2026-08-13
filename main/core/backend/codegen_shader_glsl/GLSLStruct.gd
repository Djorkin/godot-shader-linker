@tool
class_name GLSLStruct
extends RefCounted

enum STAGE {SHADER_TYPE, RENDER_MODES, DEFINES, INCLUDES, UNIFORMS, VARYING, GEN, VERTEX, FRAGMENT}

var stages = {
	STAGE.SHADER_TYPE : GLSLShaderTypeStage.new(),
	STAGE.RENDER_MODES : GLSLRenderModesStage.new(),
	STAGE.DEFINES : GLSLDefinesStage.new(),
	STAGE.UNIFORMS : GLSLUniformStage.new(),
	STAGE.INCLUDES : GLSLIncludeStage.new(),
	STAGE.VARYING : GLSLVaryingStage.new(),
	STAGE.GEN : GLSLGenStage.new(),
	STAGE.VERTEX : GLSLVertexStage.new(),
	STAGE.FRAGMENT : GLSLFragmentStage.new()
}


func get_program() -> Array[Variant]:
	var program := []
	for stage in stages:
		program.append(stage.get_program())
	return program
