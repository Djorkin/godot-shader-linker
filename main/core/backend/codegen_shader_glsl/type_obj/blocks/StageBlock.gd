@tool
extends GSLBlock
class_name StageBlock

var stage_func: GLSLFunc
var unique := {}


func _init(stage: StringName) -> void:
	stage_func = GLSLFunc.new(GSLDefinition.Type.VOID, stage)


func capture(pool: Array[GSLFragment]) -> void:
	
	for frag in pool:
		
		if frag is GLSLFunc and frag.name == stage_func.name:
			stage_func.body.frags.append_array(frag.body.frags)
			frag.recurse(capture_local)
	
	if stage_func.name == &"fragment" or not stage_func.body.frags.is_empty():
		add_evaluation(stage_func)


func capture_local(frag: GSLFragment) -> void:
	if frag is GSLLocalVar: 
		var key: String = "%s:%s" % [frag.name, frag.owner_node_id]
		
		if unique.has(key):
			return
		
		unique[key] = true
		stage_func.add_declaration(frag)
