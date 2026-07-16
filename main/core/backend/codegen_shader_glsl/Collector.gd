@tool
class_name ShaderCollector
extends GSLCollector

var logger := GslLogger.get_logger()
var execution_order: Array[NodeShading] = []
var shader_type: String = "spatial"



func setup(graph: Graph, ctx: ShaderContext, shader_desc: ShaderDescription) -> void:
	ctx.set_graph(graph)
	execution_order = ctx.get_shading_nodes_from_execution_order()
	
	
	# Пока не трогаем
	#set_sub_collector(ResourceUniformSubCollector.new())
	#set_sub_collector(CodeBlocksSubCollector.new())
	#set_sub_collector(EvalSubCollector.new())
	
	# Не переведены
	#set_sub_collector(RenderModeSubCollector.new())
	#set_sub_collector(InstanceUniformSubCollector.new())
	#set_sub_collector(SharedSubCollector.new())
	#set_sub_collector(DefineSubCollector.new())
	# Переведены
	
	set_sub_collector(UniformSubCollector.new())
	set_sub_collector(LocalVarsSubCollector.new())
	set_sub_collector(IncludeSubCollector.new())
	set_sub_collector(OperationSubCollector.new())
	
	
	
	for sub in sub_collectors:
		sub.set_ctx(ctx)
		sub.set_description(shader_desc)


func collect() -> void: 
	for node in execution_order:
		for sub_collector in sub_collectors:
			sub_collector.collect(node)


func apply(builder: ShaderBuilder) -> void: 
	builder.shader_type(shader_type) # Поддержка старого кода
	
	for sub_collector in sub_collectors:
		if sub_collector.has_method("apply"): # Поддержка старого кода
			sub_collector.apply(builder)
		#var emitter = GLSLGenerator.new(builder, sub_collector)
