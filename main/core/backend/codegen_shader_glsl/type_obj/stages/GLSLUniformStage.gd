@tool
class_name GLSLUniformStage
extends GSLStage




func add(uniform: GLSLUniform) -> void:
	var op := OpAssign.new(uniform, GLSLConstant.new(uniform.get_default_value_string()))
	fragments.append(op)
