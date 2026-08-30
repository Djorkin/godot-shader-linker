@tool 
extends GSLSubCollector
class_name FragmentSubCollector



var fragments_pool := {} # Dictionary[Script, Array[GSLFragment]]

func collect(node) -> void:
	for socket in node.get_input_sockets():
		collect_socket_uniform(socket, node)
	
	for frag in node.fragments:
		var script: Variant = frag.get_script()
		
		if not fragments_pool.has(script):
			fragments_pool[script] = []
		
		if frag is GSLOperation:
			frag.recurse(set_mark.bind(node))
			fragments_pool[script].append(frag)
			continue
		
		set_mark(frag, node)
		fragments_pool[script].append(frag)


func collect_socket_uniform(socket: InputSocket, node: GLSLModule) -> void:
	var uniform := GLSLUniform.new(socket.type, socket.socket_name, socket.default).hint_(socket.uniform_hint, socket.uniform_hint_params)
	node.fragments.append(uniform)


func set_mark(frag: GSLFragment, node: GLSLModule) -> void:
	frag.mark.node_id = node.get_id()
