@tool
extends GSLBlock
class_name IncBlock


var registry: LibraryRegistry
var unique := {}


func _init(lib: LibraryRegistry) -> void:
	registry = lib


func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		if frag is not GLSLInc:
			continue
		
		var path: String = frag.value
		if not path.begins_with("res://"):
			path = registry.get_include(path)
		
		if path.is_empty() or unique.has(path):
			continue
		
		unique[path] = true
		add_declaration(frag.copy_identity_to(GLSLInc.new(path)))
