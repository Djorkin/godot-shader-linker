@tool 
extends GSLSubCollector
class_name FragmentSubCollector


var global_fragmets: Array[ModuleFragment] = []

func collect(node) -> void:
	for socket in node.get_input_sockets():
		collect_socket_uniform(socket, node)
	
	for frag in node.fragments:
		if frag is GSLOperation:
			frag.recurse(set_mark.bind(node))
			global_fragmets.append(frag)
			continue
		
		set_mark(frag, node)
		global_fragmets.append(frag)


func collect_socket_uniform(socket: InputSocket, node: GLSLModule) -> void:
	var uniform := GLSLUniform.new(socket.type, socket.socket_name, socket.default).hint_(socket.uniform_hint, socket.uniform_hint_params)
	var op := OpAssign.new(uniform, GLSLConstant.new(uniform.get_default_value_string()))
	op.stage = GLSLStruct.STAGE.UNIFORMS
	node.fragments.append(op)


func set_mark(frag: ModuleFragment, node: GLSLModule) -> void:
	frag.mark.node_id = node.get_node_id()
