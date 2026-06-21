@tool
@abstract
class_name ProgramDescription
extends RefCounted


var global: Array[NodeEntity] = [] 

var unique := {}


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


func add_global_entity(entity: NodeEntity) -> void:
	global.append(entity)
