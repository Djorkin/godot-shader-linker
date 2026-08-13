@tool
class_name Collector
extends GSLCollector


var execution_order: Array = []
var sub := FragmentSubCollector.new()

func setup(graph: GSLGraph) -> void:
	execution_order = graph.execution_order()
	
	set_sub_collector(sub)
	
	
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
	#set_sub_collector(UniformSubCollector.new())
	#set_sub_collector(LocalVarsSubCollector.new())
	#set_sub_collector(IncludeSubCollector.new())
	#set_sub_collector(OperationSubCollector.new())


func collect() -> void: 
	for node in execution_order:
		for sub in get_sub_collectors():
			sub.collect(node)
	for frag in sub.global_fragmets:
		logger.log_info("Collected fragment: %s (%s) %s" % [frag.get_script().get_global_name(), frag.mark.node_id, str(frag.stage)])

#func apply(builder: ShaderBuilder) -> void: 
	#builder.shader_type(shader_type) # Поддержка старого кода
	#
	#for sub_collector in sub_collectors:
		#if sub_collector.has_method("apply"): # Поддержка старого кода
			#sub_collector.apply(builder)
		##var emitter = GLSLGenerator.new(builder, sub_collector)
