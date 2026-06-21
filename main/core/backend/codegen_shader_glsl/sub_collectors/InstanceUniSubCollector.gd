@tool
extends GSLSubCollector
class_name InstanceUniformSubCollector 


var instance_uniforms := GLSLInstanceUniforms.new()


func collect(node: NodeShading) -> void:
	for request in node.get_requested_instance_uniforms():
		var uniform := instance_uniforms.get_uniform(request.uniform_id)
		
		if code_desc.is_unique_entity(uniform):
			code_desc.add_global_entity(uniform)
