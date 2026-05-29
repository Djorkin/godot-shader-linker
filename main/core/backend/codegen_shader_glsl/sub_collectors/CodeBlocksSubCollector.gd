@tool
extends SubCollector
class_name CodeBlocksSubCollector


var added_function_hashes := {}  
var code_blocks: Array[GLSLCodeTemplate] = []
var graph_context: GraphContext = null
var args_builder: TemplateArgsBuilder = null

# Инъекция GraphContext из Collector
func set_graph_context(_graph_context: GraphContext) -> void:
	graph_context = _graph_context
	args_builder = TemplateArgsBuilder.new(_graph_context, "output")


func collect(node: NodeShading):
	for template in node.get_requested_templates():
		if not graph_context.is_bind_active(node, template.bind): continue
	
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


func reset() -> void:
	graph_context = null
	code_blocks.clear()
	added_function_hashes.clear()
