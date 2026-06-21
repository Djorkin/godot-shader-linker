@tool
extends GSLSubCollector
class_name EvalSubCollector

var eval_builder: EvalFunctionBuilder = null

var emitted_requests := {}  
var eval_blocks: Array[GLSLCodeTemplate] = []
var args_builder: TemplateArgsBuilder = null

func set_ctx(_ctx: ShaderContext) -> void:
	ctx = _ctx
	args_builder = TemplateArgsBuilder.new(ctx)
	eval_builder = EvalFunctionBuilder.new(ctx)


func collect(node: NodeShading) -> void:
	for request in node.get_requested_evals():
		if not ctx.is_bind_active(node, request.bind): 
			continue
		var input_index = request.bind.input_socket_index
		
		var cache_key = "%s:%d" % [node.unique_id, input_index]
		
		if emitted_requests.has(cache_key):
			continue
		emitted_requests[cache_key] = true
		
		var block = eval_builder.build(node, request)
		
		if block != null:
			eval_blocks.append(block)


func apply(builder: ShaderBuilder) -> void:
	for block in eval_blocks:
		builder.add_code(block)
