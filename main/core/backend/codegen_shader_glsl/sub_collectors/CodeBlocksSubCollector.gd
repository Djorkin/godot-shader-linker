@tool
extends GSLSubCollector
class_name CodeBlocksSubCollector


var added_block_hashes := {}  
var code_blocks: Array[GLSLCodeTemplate] = []
var args_builder: TemplateArgsBuilder = null

func set_ctx(_ctx: ShaderContext) -> void:
	ctx = _ctx
	args_builder = TemplateArgsBuilder.new(ctx)


func collect(node: NodeShading):
	for template in node.get_requested_templates():
		if not ctx.is_bind_active(node, template.bind): 
			continue
		
		var args: Dictionary = args_builder.build_template_args(node, template)
		var code: String = template.template.format(args).strip_edges()
		
		code_blocks.append(GLSLCodeTemplate.new(template.stage, code))


func apply(builder: ShaderBuilder) -> void:
	for block in code_blocks:
		var code = block.template
		var key = "%s:%s" % [block.stage, code.hash()]
		
		if added_block_hashes.has(key): 
			continue
		added_block_hashes[key] = true
		
		builder.add_code(block)
