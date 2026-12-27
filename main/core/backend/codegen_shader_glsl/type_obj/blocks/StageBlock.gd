@tool
extends FunctionBlock
class_name StageBlock

var stage_func: GLSLFunc


func _init(stage: StringName) -> void:
	stage_func = GLSLFunc.new(GSLDefinition.Type.VOID, stage)


func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		
		if frag is GLSLFunc and frag.name == stage_func.name:
			var body := program.linearize(frag.body)
			stage_func.body.frags.append_array(body)
	
	if stage_func.name == &"fragment" or not stage_func.body.frags.is_empty():
		add_evaluation(stage_func)
