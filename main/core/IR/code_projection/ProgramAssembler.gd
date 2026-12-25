@tool 
extends RefCounted
class_name ProgramAssembler

var logger: GSLLogger = GSLLogger.get_logger()


func assemble(gir: GSLSocketGraph) -> Array[GSLFragment]:
	var pir := collect_evaluation(gir)
	apply_gir_dependency(gir)
	
	return reveal(pir, gir)


func collect_evaluation(graph: GSLSocketGraph) -> Array[GSLFragment]:
	var pir: Array[GSLFragment] = []
	
	for module: GSLModule in graph.execution_order():
		module.setup_evaluation()
		collect_fragments(module.module_evaluation, graph, pir)
	
	return pir


func collect_fragments(evaluation: GSLEvaluation, graph: GSLSocketGraph, pir: Array[GSLFragment]) -> void:
	var active := evaluation.bound_outputs.is_empty()
	
	for socket in evaluation.bound_outputs:
		if graph.is_output_active(socket):
			active = true
			break
	
	if not active:
		return
	
	for frag in evaluation.frags:
		if frag is GSLEvaluation:
			collect_fragments(frag, graph, pir)
		else:
			pir.append(frag)


func apply_gir_dependency(graph: GSLSocketGraph) -> void:
	for target in graph.source_by_target:
		var source := graph.source_by_target[target]
		
		if source.type == target.type:
			target.source = source.source
			continue
		
		var conversion := OpConvert.new(source.source, source.type, target.type, source.semantic)
		graph.get_node(target.owner_node_id).stamp(conversion)
		target.source = conversion


func reveal(pool: Array[GSLFragment], graph: GSLSocketGraph) -> Array[GSLFragment]:
	var reveal_pool: Array[GSLFragment] = []
	
	for frag in pool:
		reveal_pool.append(resolve(frag, graph))
	
	return reveal_pool


func resolve(frag: GSLFragment, graph: GSLSocketGraph = null) -> GSLFragment:
	if frag is GSLSocket:
		return resolve(frag.source, graph)
	
	var children: Array[GSLFragment] = []
	
	if frag is GSLEvaluation:
		collect_fragments(frag, graph, children)
	else:
		children = frag.get_children().duplicate()
	
	for i in children.size():
		children[i] = resolve(children[i], graph)
	
	return frag.with_children(children)
