@tool
extends GSLSubCollector
class_name EvalGSLSubCollector

var eval_builder: EvalFunctionBuilder = null

var emitted: Dictionary = {}
var eval_blocks: Array[GLSLCodeTemplate] = []


func set_ctx(_ctx: ShaderContext) -> void:
	ctx = _ctx
	eval_builder = EvalFunctionBuilder.new(ctx)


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
