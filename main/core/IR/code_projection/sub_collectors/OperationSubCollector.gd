@tool
extends GSLSubCollector
class_name OperationSubCollector


var recurser := OpRecurser.new()

func collect(node: GSLModule) -> void:
	for request in node.get_requested_operation():
		recurser.recurse_call(request.operation, set_mark.bind(node))
		code_desc.add(request.operation, request.stage)


func set_mark(entity: GSLProgramEntity, node: GSLModule) -> void: 
	entity.mark.bind_id_node(node)


