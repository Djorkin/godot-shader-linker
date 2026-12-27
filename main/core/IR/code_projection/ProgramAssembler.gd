@tool
extends RefCounted
class_name ProgramAssembler


func assemble(graph: GSLSocketGraph) -> GSLProgram:
	var program := GSLProgram.new()
	var modules := graph.execution_order()
	
	setup_modules(modules, graph, program)
	bind_inputs(graph, program)
	collect_evaluations(modules, program)
	
	return program


func setup_modules(modules: Array[GSLNode], graph: GSLSocketGraph, program: GSLProgram) -> void:
	for module: GSLModule in modules:
		module.setup_evaluation()
		
		for socket in module.node_interface.get_sockets():
			program.bindings[socket] = socket.source
			
			if socket is OutputSocket and graph.is_output_active(socket):
				program.active_outputs[socket as OutputSocket] = true


func bind_inputs(graph: GSLSocketGraph, program: GSLProgram) -> void:
	for target in graph.source_by_target:
		program.active_inputs[target] = true
		var source := graph.source_by_target[target]
		program.bindings[target] = input_source(source, target)


func input_source(source: OutputSocket, target: InputSocket) -> GSLFragment:
	if source.type == target.type:
		return source.source
	
	var conversion := OpConvert.new(source.source, source.type, target.type, source.semantic)
	conversion.set_owner_node_id(target.owner_node_id)
	conversion.set_id(target.get_id() + "/convert")
	return conversion


func collect_evaluations(modules: Array[GSLNode], program: GSLProgram) -> void:
	for module: GSLModule in modules:
		program.roots.append_array(program.linearize(module.module_evaluation))
