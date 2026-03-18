@tool
@abstract
class_name NodeShading
extends BaseNode

var uniform_overrides: Dictionary = {}


func get_render_modes() -> Array[String]:
	return []


func get_compile_defines() -> Array[String]:
	var arr: Array[String] = []
	return arr


func get_include_files() -> Array[String]:
	return []


func inc(key: String) -> String:
	if registry == null:
		return ""
	return registry.get_include(key)


func get_uniform_definitions() -> Dictionary:
	return {}


func get_code_blocks() -> Dictionary:
	return {}


func generate_code_block(stage: String, template: String, args: Dictionary) -> String:
	return template.format(args).strip_edges()




func get_uniform_override(name: String):
	return uniform_overrides.get(name, null)


func set_uniform_override(name: String, value) -> void:
	uniform_overrides[name] = value


func get_required_shared_varyings() -> Array[int]:
	return []


func get_required_instance_uniforms() -> Array[int]:
	return []


func get_eval_requests() -> Array[Dictionary]:
	return []
