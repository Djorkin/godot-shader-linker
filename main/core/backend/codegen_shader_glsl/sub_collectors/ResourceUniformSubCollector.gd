@tool
extends SubCollector
class_name ResourceUniformSubCollector


var resource_uniform_block: Array[GLSLResourceUniform] = []
var unique_resource_uniforms := {}


func collect(node) -> void:
	for uniform in node.get_requested_resource_uniforms():
		if uniform == null: continue
		
		add_resource_uniform(node, uniform)


func add_resource_uniform(node: NodeShading, uniform: GLSLResourceUniform) -> void:
	if uniform == null:
		return
	
	var uniform_key := normalize_uniform_name(uniform.name)
	var prefixed_uniform := GLSLResourceUniform.new(
		uniform.type,
		get_uniform_name(node, uniform_key),
		uniform.source_path,
		uniform.source_object,
		uniform.wait_for_import,
		uniform.hint,
		uniform.hint_params,
		uniform.default_value
	)
	
	var key := get_uniform_key(prefixed_uniform)
	if unique_resource_uniforms.has(key):
		return
	
	unique_resource_uniforms[key] = prefixed_uniform
	resource_uniform_block.append(prefixed_uniform)


func apply(builder: ShaderBuilder) -> void:
	builder.add_resource_uniforms(resource_uniform_block)


func reset() -> void:
	unique_resource_uniforms.clear()
	resource_uniform_block.clear()


func get_uniform_key(uniform: GLSLResourceUniform) -> String:
	var path_key := String(uniform.source_path).strip_edges()
	if path_key != "":
		return "%s|path|%s" % [uniform.name, path_key]
	
	if uniform.source_object != null:
		return "%s|obj|%s" % [uniform.name, str(uniform.source_object.get_instance_id())]
	
	return "%s|empty" % uniform.name


func normalize_uniform_name(uniform_name: String) -> String:
	return uniform_name.to_lower().replace(" ", "_")


func get_uniform_name(node: BaseNode, key: String) -> String:
	return "u_%s_%s" % [node.unique_id.replace("-", "_"), key]
