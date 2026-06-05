@tool
extends GSLSubCollector
class_name CodeBlocksGSLSubCollector


var added_function_hashes := {}  
var code_blocks: Array[GLSLCodeTemplate] = []
var args_builder: TemplateArgsBuilder = null

# Инъекция ShaderContext из Collector
func set_ctx(_ctx: ShaderContext) -> void:
	ctx = _ctx
	args_builder = TemplateArgsBuilder.new(ctx, "output")


func collect(node: NodeShading):
	for template in node.get_requested_templates():
		if not ctx.is_bind_active(node, template.bind): continue
		
		var args := args_builder.build_template_args(node, template)
		var code := template.template.format(args).strip_edges()
		
		code_blocks.append(GLSLCodeTemplate.new(template.stage, code))


func apply(builder: ShaderBuilder) -> void:
	for block in code_blocks:
		var code = block.template
		var key = "%s:%s" % [block.stage, code.hash()]
		
		if added_function_hashes.has(key): continue
		added_function_hashes[key] = true
		
		builder.add_code(block)

