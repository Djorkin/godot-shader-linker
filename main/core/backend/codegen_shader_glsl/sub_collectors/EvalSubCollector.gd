@tool
extends SubCollector
class_name EvalSubCollector

var eval_builder: EvalFunctionBuilder = null
var graph_context: GraphContext = null

var emitted: Dictionary = {}
var eval_blocks: Array[GLSLCodeTemplate] = []


func set_graph_context(_graph_context: GraphContext) -> void:
	graph_context = _graph_context
	eval_builder = EvalFunctionBuilder.new(_graph_context)


func collect(node: NodeShading) -> void:
	for request in node.get_requested_evals():
		add_eval(node, request)


func add_eval(node: NodeShading, request: GLSLEvalRequest) -> void:
	var input_index = request.bind.input_socket_index
	var cache_key = "%s:%d" % [node.unique_id, input_index]
	if emitted.has(cache_key):
		return
	emitted[cache_key] = true
	
	var block = eval_builder.build(node, request)
	if block != null:
		eval_blocks.append(block)


func apply(builder: ShaderBuilder) -> void:
	for block in eval_blocks:
		builder.add_code(block)


func reset() -> void:
	graph_context = null
	emitted.clear()
	eval_blocks.clear()
