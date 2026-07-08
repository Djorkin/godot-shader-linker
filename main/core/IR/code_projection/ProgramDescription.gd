@tool
@abstract
class_name ProgramDescription
extends RefCounted

const GLOBAL: int = 0

var all_program: Array = []
var global: Array[NodeEntity] = [] 

var unique := {}


@abstract
func collect_all() -> void


func collect_part(part: Array) -> void:
	all_program.append(part)


func is_unique_entity(entity: NodeEntity) -> bool:
	if entity == null:
		return false
	
	var key = entity.get_hash_key()
	
	if key == null:
		return true
	
	if unique.has(key):
		return false
	
	unique[key] = true
	return true


func add_stage_entity(node_entity: NodeEntity, stage: int = 0) -> void:
	match stage:
		GLOBAL:
			global.append(node_entity)
		_:
			return
