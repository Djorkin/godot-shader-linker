@tool
@abstract
class_name ProgramDescription
extends RefCounted

var program_structure = null

var unique := {}

func is_unique_entity(entity: ProgramEntity) -> bool:
	if entity == null:
		return false
	
	var key = entity.get_hash_key()
	
	if key == null:
		return true
	
	if unique.has(key):
		return false
	
	unique[key] = true
	return true
