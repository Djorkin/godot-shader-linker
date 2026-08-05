@tool 
extends GSLSubCollector
class_name FragmentSubCollector


var frag_pull: Array[ModuleFragment] = []

func collect(node) -> void:
	for socket in node.get_input_sockets():
		collect_socket_uniform(socket, node)
	
	for frag in node.fragments:
		if frag is GSLOperation:
			frag.recurse(set_mark.bind(node))
			frag_pull.append(frag)
			continue
		
		set_mark(frag, node)
		frag_pull.append(frag)


func collect_socket_uniform(socket: InputSocket, node: GLSLModule) -> void:
	if not should_create_uniform_from_socket(socket):
		return
	
	var uniform := GLSLUniform.new(socket.type, socket.socket_name, socket.default).hint_(socket.uniform_hint, socket.uniform_hint_params)
	var op: OpAssign = OpAssign.new(uniform, GLSLConstant.new(uniform.get_default_value_string()))
	op.stage = GLSLStruct.SECTION.UNIFORMS
	node.fragments.append(op)


func should_create_uniform_from_socket(socket: InputSocket) -> bool:
	match socket.type:
		Socket.Type.SHADER:
			return false
		_:
			return true


func set_mark(frag: ModuleFragment, node: GLSLModule) -> void:
	frag.mark.node_id = node.get_node_id()
	if frag is RefSource or frag is GSLDefinition:
		frag.mark.key = frag.name
