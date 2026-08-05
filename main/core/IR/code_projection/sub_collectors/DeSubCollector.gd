@tool
extends GSLSubCollector
class_name DeclarationSubCollector


var recurser := OpRecurser.new()

func collect(node: GLSLModule) -> void:
	pass


func set_mark(entity: GSLProgramEntity, node: GLSLModule) -> void: 
	entity.mark.bind_id_node(node)
