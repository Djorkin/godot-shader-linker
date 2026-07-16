@tool
class_name ShaderPipeline
extends GSLPipeline


var lib := LibraryRegistry.new()


func _init() -> void:
	lib.load_libraries()


func build_from_data(data: Dictionary) -> GSLBuilder:
	var collector := ShaderCollector.new()
	var builder := ShaderBuilder.new()
	var assembler := GraphAssembler.new()
	var ctx := ShaderContext.new()
	var shader_desc := ShaderDescription.new()
	var linker := Linker.new()
	var generator := GLSLGenerator.new()
	
	
	var graph: Graph = assembler.assemble(data, lib)
	var root: BaseNode = graph.select_active_root()
	var active_subgraph: Graph = graph.upstream_subgraph(root)
	
	collector.setup(active_subgraph, ctx, shader_desc)
	collector.collect()
	#collector.apply(builder)
	
	shader_desc = linker.link(ctx, shader_desc)
	var program: GLSLProgram = generator.generate(shader_desc)
	
	
	builder.code = builder.build_glsl(program)
	
	return builder
