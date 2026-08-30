@tool
@abstract
class_name GSLStage
extends RefCounted


var stage_pool := {}


@abstract
func capture(capture_type) -> void


@abstract
func add(fragment) -> void
	# В наследниках прописываются правила дедупликации


func get_stage_pool() -> Dictionary:
	return stage_pool


func create_block(subset_by_type: Array[GSLFragment]) -> FragmentBlock:
	var block := FragmentBlock.new(subset_by_type)
	return block
