@tool
@abstract
class_name NodeShading
extends BaseNode


var requested_render_modes: Array[String] = []
var requested_defines: Array[String] = []
var requested_incs: Array[String] = []
var requested_instance_uniforms: Array[int] = []
var requested_vars: Array[int] = []
var requested_uniforms: Array[GLSLUniform] = []
var uniform_overrides: Dictionary = {}
var requested_templates: Array[GLSLCodeTemplate] = []
var requested_evals: Array[Dictionary] = []


#region geters
func get_requested_render_modes() -> Array[String]:
	return requested_render_modes

func get_requested_defines() -> Array[String]:
	return requested_defines

func get_requested_includes() -> Array[String]:
	return requested_incs

func get_requested_uniforms() -> Array[GLSLUniform]:
	return requested_uniforms

func get_requested_shared_vars() -> Array[int]:
	return requested_vars

func get_requested_instance_uniforms() -> Array[int]:
	return requested_instance_uniforms

func get_requested_evals() -> Array[Dictionary]:
	return requested_evals

func get_requested_templates() -> Array[GLSLCodeTemplate]:
	return requested_templates

func get_uniform_override(name: String) -> Variant:
	return uniform_overrides.get(name, null)
#endregion 


#region requests
func request_define(def: String) -> void:
	requested_defines.append(def)

func request_inc(key: String) -> void:
	var inc = lookup_request_inc(key)
	if inc != "":
		requested_incs.append(inc)

func request_render_mode(mode: String) -> void:
	requested_render_modes.append(mode)

func request_uniform(uniform: GLSLUniform) -> void:
	requested_uniforms.append(uniform)

func request_var(id: int) -> void:
	requested_vars.append(id)

func request_instance_uniform(id: int) -> void:
	requested_instance_uniforms.append(id)

func request_eval(eval_data: Dictionary) -> void:
	requested_evals.append(eval_data)

func request_template(template: GLSLCodeTemplate) -> void:
	requested_templates.append(template)
#endregion 


func set_uniform_override(name: String, value) -> void:
	uniform_overrides[name] = value

func lookup_request_inc(key: String) -> String:
	return registry.get_include(key)
