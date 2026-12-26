@tool
extends RefCounted
class_name ProgramAssembler


func assemble(graph: GSLSocketGraph) -> GSLProgram:
	var program := GSLProgram.new()
	var modules := graph.execution_order()
	
	for module: GSLModule in modules:
		module.setup_evaluation()
		
		for socket in module.node_interface.get_sockets():
			program.bindings[socket] = socket.source
			
			if socket is OutputSocket and graph.is_output_active(socket):
				program.active_outputs[socket as OutputSocket] = true
	
	for target in graph.source_by_target:
		program.active_inputs[target] = true
		var source := graph.source_by_target[target]
		
		if source.type == target.type:
			program.bindings[target] = source.source
		else:
			var conversion := OpConvert.new(source.source, source.type, target.type, source.semantic)
			conversion.set_owner_node_id(target.owner_node_id)
			conversion.set_id(target.get_id() + "/convert")
			program.bindings[target] = conversion
	
	for module: GSLModule in modules:
		program.roots.append_array(program.linearize(module.module_evaluation))
	
	return program
