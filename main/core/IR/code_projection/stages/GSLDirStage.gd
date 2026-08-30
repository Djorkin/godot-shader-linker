@tool
extends GSLStage
class_name GSLDirStage


var unique := {} 


func capture(capture_type: Array) -> void:
	for capture_frag in capture_type:
		add(capture_frag)


func add(fragment: GSLDirective) -> void:
	if not unique.has(fragment.value):
		unique[fragment.value] = true
		
		var script: Variant = fragment.get_script()
		
		if not stage_pool.has(script):
			stage_pool[script] = []
		
		stage_pool[script].append(fragment)
