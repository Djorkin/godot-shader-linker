@tool
extends SubCollector
class_name DefineSubCollector


var graph_context: GraphContext = null
var unique_defines: Dictionary = {}
var define_block: Array[String] = []


func set_graph_context(_graph_context: GraphContext) -> void:
	graph_context = _graph_context


func get_block() -> Array[String]:
	return define_block


func collect(node: NodeShading) -> void:
	for request in node.get_requested_defines():
		if not graph_context.is_bind_active(node, request.bind): continue
	
		add_define(request.define)


func add_define(def: String) -> void:
	if not def:
		return
	
	var key := def.strip_edges()
	if key == "":
		return
	
	if unique_defines.has(key):
		return
	
	unique_defines[key] = true
	define_block.append(key)


func apply(builder: ShaderBuilder) -> void:
	builder.add_defines(define_block)


func reset() -> void:
	unique_defines.clear()
	define_block.clear()
	graph_context = null
