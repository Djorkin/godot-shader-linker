@tool
@abstract
class_name CodeStruct
extends RefCounted


var header: Array[String] = []
var section_by_block: Dictionary[GSLBlock, Array] = {}


func set_section(block: GSLBlock, section: Array[String]) -> void:
	section_by_block[block] = section


func get_code() -> Array[String]:
	var code: Array[String] = []
	
	code.append_array(header)
	
	for sec in section_by_block.values():
		code.append_array(sec)
	
	return code


func get_blocks() -> Array[GSLBlock]:
	return section_by_block.keys()
