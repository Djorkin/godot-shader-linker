@tool
class_name GLSLGenStage
extends GSLStage


func add(func_: GLSLFunc) -> void:
	fragments.append(func_)


func dependencies() -> Array[GDScript]:
	return [
		GLSLRenderModesStage,
		GLSLIncludeStage,
		GLSLDefinesStage,
		GLSLUniformStage,
		GLSLVaryingStage,
	]
