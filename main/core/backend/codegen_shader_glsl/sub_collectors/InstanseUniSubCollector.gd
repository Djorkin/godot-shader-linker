@tool
extends GSLSubCollector
class_name InstanceUniformGSLSubCollector 


var instance_uniforms: GLSLInstanceUniforms = GLSLInstanceUniforms.new()
var unique_instance_uniforms := {}

func set_ctx(ctx: ShaderContext) -> void:
	ctx = ctx


func collect(node: BaseNode) -> void:
	for request in node.get_requested_instance_uniforms():
		if not ctx.is_bind_active(node, request.bind): continue
		
		var uniform := instance_uniforms.get_uniform(request.uniform_id)
		add_instance_uniform(uniform)


func apply(builder: GSLBuilder) -> void:
	var uniform_list: Array[GLSLInstanceUniform] = []
	
	for uni in unique_instance_uniforms.values():
		uniform_list.append(uni)
	
	if uniform_list.is_empty():
		return
	
	builder.add_instance_uniforms(uniform_list)


func add_instance_uniform(uniform: GLSLInstanceUniform) -> void:
	if uniform == null:
		return
	
	if unique_instance_uniforms.has(uniform.name):
		return
	
	unique_instance_uniforms[uniform.name] = uniform

