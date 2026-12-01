@tool
extends GSLStage
class_name GSLRefStage

var link_table: Dictionary[InputSocket, GSLDefinition] = {}


func _init(_link_table: Dictionary[InputSocket, GSLDefinition] = {}) -> void:
	link_table = _link_table


func transform(pool: Array[Vertex]) -> Array[Vertex]:
	var resolved_pool: Array[Vertex] = []
	
	for frag in pool:
		resolved_pool.append(resolve(frag))
	
	debug(pool, resolved_pool)
	return resolved_pool


func resolve(frag: GSLFragment) -> GSLFragment:
	if frag is OpWhenUnlinked:
		var input := frag.input_ref.source as InputSocket
		
		if link_table.has(input):
			return link_table[input]
		
		return resolve(frag.fallback)
	
	if frag is GSLRef:
		return reveal_reference(frag)
	
	if frag is GSLSocket:
		return reveal_socket(frag)
	
	if frag is GSLOperation:
		return resolve_operation(frag)
	
	return frag


func resolve_operation(operation: GSLOperation) -> GSLOperation:
	var children: Array[GSLFragment] = []
	
	for child in operation.get_children():
		children.append(resolve(child))
	
	return operation.with_children(children)


func reveal_reference(ref: GSLRef) -> GSLFragment:
	var source := ref.source
	
	while source is GSLRef:
		source = source.source
	
	if source is GSLSocket:
		source = reveal_socket(source)
	
	return source


func reveal_socket(socket: GSLSocket) -> GSLFragment:
	if socket is InputSocket:
		return link_table.get(socket, socket.source)
	
	return socket.source
