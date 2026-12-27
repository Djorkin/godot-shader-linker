@tool
extends GSLBlock
class_name DefineBlock

var unique: Dictionary[String, bool] = {}


func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		if frag is not GLSLDefine or unique.has(frag.name):
			continue
		
		unique[frag.name] = true
		add_declaration(frag)
