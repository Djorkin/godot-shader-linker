@tool 
class_name GSLGenerator
extends RefCounted


var logger := GSLLogger.get_logger()


func generate(blocks: Array[GSLBlock], struct: CodeStruct) -> GLSLStruct:
	for block in blocks:
		var section: Array[String] = struct.section_by_block[block]
		
		for frag in block.get_declarations():
			section.append(frag.convert_into_declaration())
		
		for frag in block.get_evaluations():
			section.append(block.format_evaluation(frag))
		
		section.append("\n")
	
	return struct
