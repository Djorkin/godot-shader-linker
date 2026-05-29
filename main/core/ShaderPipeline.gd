@tool
class_name ShaderPipeline
extends RefCounted

signal builder_ready(builder: ShaderBuilder)

var LR_inst: LibraryRegistry


func _init(reg: LibraryRegistry) -> void:
	LR_inst = reg


func data_transfer(data: Dictionary) -> void:
	var builder: ShaderBuilder = build_from_data(data)
	if builder:
		builder_ready.emit(builder)


func build_from_data(data: Dictionary) -> ShaderBuilder:
	# backend
	var collector: Collector = Collector.new()
	var builder: ShaderBuilder = ShaderBuilder.new()
	# IR
	var assembler: GraphAssembler = GraphAssembler.new()
	var graph: Graph = assembler.assemble(data, LR_inst)
	# backend
	var root := select_active_root(graph)
	var active_subgraph := graph.upstream_subgraph(root, true)
	collector.configure(builder, active_subgraph)
	
	return builder


# Пока что, селектор в ручном вызове реализован
func select_active_root(graph: Graph, root_node_id: String = "") -> BaseNode:
	var root_nodes: Array[BaseNode] = graph.get_root_nodes()
	
	if root_nodes.is_empty():
		return null
	
	if root_node_id != "":
		var explicit_root: BaseNode = graph.get_node(root_node_id)
	
		if explicit_root == null:
			return null
		
		if not explicit_root.is_root_node():
			return null
		
		return explicit_root
	
	if root_nodes.size() == 1:
		return root_nodes[0]
	
	return null
