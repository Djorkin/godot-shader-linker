@tool
extends GSLBlock
class_name IncBlock


var unique := {}


func capture(pool: Array[Vertex]) -> void:
	for frag in pool:
		if frag is not GLSLInc:
			continue
		
		var key: StringName = frag.value
		
		if unique.has(key):
			continue
		
		unique[key] = true
		add_declaration(frag)
