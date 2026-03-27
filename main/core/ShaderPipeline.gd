@tool
class_name ShaderPipeline
extends RefCounted

signal builder_ready(builder : ShaderBuilder)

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
	builder.uniform_resources = graph.uniform_resource_paths.duplicate(true)
	var root := select_active_root(graph)
	var active_graph := graph.upstream_subgraph(root, true)
	collector.configure(builder, active_graph)
	return builder

# Пока что, использование селектора не будет реализовано в полной мере. 
# Следовательно важно, что бы root был 1 иначе null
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
