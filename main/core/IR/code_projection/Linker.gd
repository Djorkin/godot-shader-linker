@tool
extends RefCounted
class_name Linker

var recurser := OpRecurser.new()


func link(ctx: ShaderContext, desc: ProgramDescription) -> ProgramDescription:
	var entity_index := build_entity_index(desc)
	
	link_refs(ctx, desc, entity_index)
	
	return desc


func build_entity_index(desc: ProgramDescription) -> Dictionary:
	var index := {}
	
	for entity in desc.global:
		recurser.recurse_read(entity,
			func(e: NodeEntity):
				if e.mark != null:
					index[e.get_mark_key()] = e
		)
	
	return index


func link_refs(ctx: ShaderContext, desc: ProgramDescription, entity_index: Dictionary) -> void:
	for entity in desc.global:
		recurser.recurse_read(entity,
			func(e: NodeEntity):
				if e is RefSource:
					link_ref(ctx, e, desc, entity_index)
		)


func link_ref(ctx: ShaderContext, ref: RefSource, desc: ProgramDescription, entity_index: Dictionary) -> void:
	if ref is RefSocket:
		link_socket_ref(ctx, ref, desc)
		return
	
	var key := ref.get_mark_key()
	
	if entity_index.has(key):
		ref.set_source(entity_index[key])


func link_socket_ref(ctx: ShaderContext, ref: RefSocket, desc: ProgramDescription) -> void:
	if ref.direction != RefSocket.Direction.INPUT:
		return
	
	var graph := ctx.graph
	var node := graph.get_node(ref.mark.node_id)
	var link := graph.get_input_source_link(node, ref.socket_index)
	
	if link.is_empty():
		return
	
	var source_node := graph.get_node(link.node_id)
	
	ref.set_source(find_output_ref(desc, source_node.unique_id, link.socket_index))


func find_output_ref(desc: ProgramDescription, node_id: String, socket_index: int) -> RefSocket:
	var result: RefSocket = null
	
	for entity in desc.global:
		recurser.recurse_read(entity,
			func(e: NodeEntity):
				if result != null:
					return
				
				if e is RefSocket:
					if e.direction == RefSocket.Direction.OUTPUT:
						if e.mark.node_id == node_id:
							if e.socket_index == socket_index:
								result = e
		)
		
		if result != null:
			return result
	
	return null
