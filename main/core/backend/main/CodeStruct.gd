@tool
@abstract
class_name CodeStruct
extends RefCounted


var header: Array[String] = []
var section_by_block : Dictionary = {} 


func set_section(block_type: Script, section: Array[String]) -> void: 
	section_by_block[block_type] = section


func get_code() -> Array[String]:
	var code: Array[String] = []
	
	code.append_array(header)
	
	for sec in section_by_block.values():
		code.append_array(sec)
	
	return code


func get_blocks() -> Array[GSLBlock]:
	var blocks: Array[GSLBlock] = []
	
	for block_type in section_by_block.keys():
		blocks.append(block_type.new())
	
	return blocks
