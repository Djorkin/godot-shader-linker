@tool 
extends RefCounted
class_name ProgramAssembler


var def_stage := GSLDefStage.new()
var op_stage := GSLOpStage.new()
var dir_stage := GSLDirStage.new()
var ref_stage := GSLRefStage.new()


var stages := {
	GSLDefinition: def_stage,
	GSLDirective: dir_stage,
	GSLOperation: op_stage,
	RefSource: ref_stage,
}



func assemble(fragments_pool: Dictionary) -> GSLGraph:
	for fragment_type in fragments_pool.keys():
		var stage := find_stage_from_parent(fragment_type)
		
		if stage != null:
			stage.capture(fragments_pool[fragment_type])
	
	return GSLGraph.new()


func find_stage_from_parent(fragment_type: Script) -> GSLStage:
	var current := fragment_type
	
	while current != null:
		if stages.has(current):
			return stages[current]
		
		current = current.get_base_script()
	
	return null
