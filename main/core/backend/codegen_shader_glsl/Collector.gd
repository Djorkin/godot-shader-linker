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
	
	# Переведены
	set_sub_collector(RenderModeSubCollector.new())
	set_sub_collector(DefineSubCollector.new())
	set_sub_collector(IncludeSubCollector.new())
	set_sub_collector(SharedSubCollector.new())
	set_sub_collector(InstanceUniformSubCollector.new())
	set_sub_collector(UniformSubCollector.new())
	set_sub_collector(LocalVarsSubCollector.new())
	set_sub_collector(OperationSubCollector.new())
	
	
	for sub in sub_collectors:
		sub.set_ctx(ctx)
		sub.set_description(shader_desc)
	
	log_build_summary(shader_type, execution_order)


func collect() -> void: 
	for node in execution_order:
		for sub_collector in sub_collectors:
			sub_collector.collect(node)


func apply(builder: ShaderBuilder) -> void: 
	builder.shader_type(shader_type)
	
	for sub_collector in sub_collectors:
		if sub_collector.has_method("apply"): # Поддержка старого кода
			sub_collector.apply(builder)
		#var emitter = GLSLEmitter.new(builder, sub_collector)



#region log

func log_node_report(node: NodeShading) -> void:
	#var render_modes := node.get_requested_render_modes()
	#var defines := node.get_requested_defines()
	#var includes := node.get_requested_includes()
	#var shared_vars := node.get_requested_shared_vars()
	#var instance_uniforms := node.get_requested_instance_uniforms()
	#var uniforms := node.get_requested_uniforms()
	#var templates := node.get_requested_templates()
	
	#logger.log_debug("\t Node report: %s" % node.node_name)
	#logger.log_debug("\t sockets: in = %d, out = %d" % [node.get_input_sockets().size(),node.get_output_sockets().size()])
	#logger.log_debug("\t\t render_modes (%d): %s" % [render_modes.size(), str(render_modes)])
	#logger.log_debug("\t\t defines (%d): %s" % [defines.size(), str(defines)])
	#logger.log_debug("\t\t includes (%d): %s" % [includes.size(), get_short_paths(includes)])
	#logger.log_debug("\t\t shared_vars (%d): %s" % [shared_vars.size(), str(shared_vars)])
	#logger.log_debug("\t\t instance_uniforms (%d): %s" % [instance_uniforms.size(), str(instance_uniforms)])
	#logger.log_debug("\t\t uniforms (%d): %s" % [uniforms.size(), get_uniform_names(uniforms)])
	#logger.log_debug("\t\t templates (%d)" % templates.size())
	pass


func log_build_summary(shader_type: String, execution_order: Array[NodeShading]) -> void:
	var node_names: Array[String] = []
	#for node in execution_order:
		#node_names.append(node.node_name)
	#
	#logger.log_info("\t Shader Summary:")
	#logger.log_info("\t\t shader_type: %s" % shader_type)
	#logger.log_info("\t\t nodes: %d" % execution_order.size())
	#logger.log_info("\t\t execution_order: %s" % ", ".join(node_names))
	#logger.log_info("\t\t render_modes: %d" % sub_render_mode_collector.get_block().size())
	#logger.log_info("\t\t defines: %d" % sub_def_collector.get_block().size())
	#logger.log_info("\t\t includes: %d" % sub_inc_collector.get_block().size())
	#logger.log_info("\t\t shared_vars: %d" % sub_shared_collector.unique_shared_vars.size())
	#logger.log_info("\t\t instance_uniforms: %d" % sub_inst_uni_collector.unique_instance_uniforms.size())
	#logger.log_info("\t\t uniforms: %d" % sub_uniform_collector.uniform_block.size())
	#logger.log_info("\t\t code_blocks: %d" % sub_code_blocks_collector.code_blocks.size())



func get_uniform_names(uniforms: Array[GLSLUniform]) -> String:
	var names: Array[String] = []
	
	for uniform in uniforms:
		if uniform == null: 
			continue
		names.append(uniform.name)
	
	return str(names)


func get_short_paths(paths: Array[String]) -> String:
	var short_paths: Array[String] = []
	
	for path in paths:
		if path == "": 
			continue
		short_paths.append(path.get_file())
	
	return str(short_paths)

#endregion
