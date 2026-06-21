@tool
extends GSLSubCollector
class_name OperationSubCollector


var recurser := OpRecurser.new()

func collect(node: NodeShading) -> void:
	for request in node.get_requested_operation():
		print(request)
		recurser.recurse_read(request.operation,
			func(e: NodeEntity):
				e.set_mark(NodeMark.new(node.unique_id, e.get_entity_key())))
		
		code_desc.add_stage_entity(request.operation, request.stage)
