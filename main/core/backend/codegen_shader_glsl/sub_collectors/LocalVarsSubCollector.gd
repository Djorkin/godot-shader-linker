@tool
extends GSLSubCollector
class_name LocalVarsSubCollector




func collect(node: NodeShading) -> void:
	for socket in node.get_output_sockets():
		var local_var := GLSLLocalVar.new(socket.type, socket.socket_name)
		
		local_var.mark.bind_id_node(node)
		local_var.mark.key = local_var.name
		local_var.mark.set_dir(RefSource.Direction.OUTPUT)
		
		code_desc.add(local_var, GLSLStruct.SECTION.GLOBAL) # ??? 
