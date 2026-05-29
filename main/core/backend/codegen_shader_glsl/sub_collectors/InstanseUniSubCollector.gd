@tool
extends SubCollector
class_name InstanceUniformSubCollector 

var graph_context: GraphContext = null
var instance_uniforms: GLSLInstanceUniforms = GLSLInstanceUniforms.new()
var unique_instance_uniforms := {}

func set_graph_context(_graph_context: GraphContext) -> void:
	graph_context = _graph_context


func apply(builder: ShaderBuilder) -> void:
	var uniform_list: Array[GLSLInstanceUniform] = []
	
	for uni in unique_instance_uniforms.values():
		uniform_list.append(uni)
	
	if uniform_list.is_empty():
		return
	
	builder.add_instance_uniforms(uniform_list)


func collect(node: NodeShading) -> void:
	for request in node.get_requested_instance_uniforms():
		if not graph_context.is_bind_active(node, request.bind): continue
		
		var uniform := instance_uniforms.get_uniform(request.uniform_id)
		add_instance_uniform(uniform)


func add_instance_uniform(uniform: GLSLInstanceUniform) -> void:
	if uniform == null:
		return
	
	if unique_instance_uniforms.has(uniform.name):
		return
	
	unique_instance_uniforms[uniform.name] = uniform


func reset() -> void:
	unique_instance_uniforms.clear()
	graph_context = null



