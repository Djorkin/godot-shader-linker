@tool
@abstract
class_name CodeStruct
extends RefCounted

var section_by_block : Dictionary = {} 


func set_section(block_type: Script, section: Array[String]) -> void: 
    section_by_block[block_type] = section


func get_code() -> Array[String]:
    var code := []
    for sec in section_by_block.values():
        code.append_array(sec)
    return code
