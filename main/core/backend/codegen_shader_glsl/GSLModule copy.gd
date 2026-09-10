#@tool
#@abstract
#class_name GSLModuleOLD
#extends GSLProgramEntity
#
#
#
#var requested_def: Array[GLSLDefine] = []
#
#var requested_render_modes: Array[GLSLRenderMode] = []
#var requested_incs: Array[GLSLInc] = []
#var requested_resource_uniforms: Array[GLSLResourceUniform] = []
#
#var requested_shared_vars: Array[GLSLSharedVarRequest] = []
#var requested_instance_uniforms: Array[GLSLInstanceUniformRequest] = []
#var requested_uniforms: Array[GLSLUniform] = []
#
#var uniform_overrides: Dictionary = {}
#var requested_templates: Array[GLSLCodeTemplate] = []
#var requested_evals: Array[GLSLEvalRequest] = []
#
#
#
##region geters
#
#func get_requested_render_modes() -> Array[GLSLRenderMode]:
	#return requested_render_modes
#
#func get_requested_def() -> Array[GLSLDefine]:
	#return requested_def
#
#func get_requested_includes() -> Array[GLSLInc]:
	#return requested_incs
#
#func get_requested_instance_uniforms() -> Array[GLSLInstanceUniformRequest]:
	#return requested_instance_uniforms
#
#func get_requested_uniforms() -> Array[GLSLUniform]:
	#return requested_uniforms
#
#func get_uniform_override(name: String) -> Variant:
	#return uniform_overrides.get(name, null)
#
#func get_requested_shared_vars() -> Array[GLSLSharedVarRequest]:
	#return requested_shared_vars
#
#func get_requested_templates() -> Array[GLSLCodeTemplate]:
	#return requested_templates
#
#func get_requested_resource_uniforms() -> Array[GLSLResourceUniform]:
	#return requested_resource_uniforms
#
#func get_requested_evals() -> Array[GLSLEvalRequest]:
	#return requested_evals
#
#
##endregion 
#
#
##region requests
#
#func request_inc(inc: GLSLInc) -> void:
	#inc.path = lookup_request_inc(inc.path)
	#if inc.path != "":
		#requested_incs.append(inc)
#
#func request_render_mode(mode: GLSLRenderMode) -> void:
	#requested_render_modes.append(mode)
#
#func request_uniform(uniform: GLSLUniform) -> void:
	#requested_uniforms.append(uniform)
#
#func request_shared_var(request: GLSLSharedVarRequest) -> void:
	#requested_shared_vars.append(request)
#
#func request_instance_uniform(request: GLSLInstanceUniformRequest) -> void:
	#requested_instance_uniforms.append(request)
#
#func request_eval(request: GLSLEvalRequest) -> void:
	#requested_evals.append(request)
#
#func request_template(template: GLSLCodeTemplate) -> void:
	#requested_templates.append(template)
#
#func request_resource_uniform(uniform: GLSLResourceUniform) -> void:
	#requested_resource_uniforms.append(uniform)
#
#
#
##endregion
#
#
#func set_uniform_override(name: String, value) -> void:
	#uniform_overrides[name] = value
#
#func lookup_request_inc(key: String) -> String:
	#return registry.get_include(key)
#
#func rebuild():
	#requested_render_modes.clear()
	#requested_incs.clear()
	#requested_instance_uniforms.clear()
	#requested_shared_vars.clear()
	#requested_uniforms.clear()
	#requested_resource_uniforms.clear()
	#requested_templates.clear()
	#requested_evals.clear()
	#super.rebuild()
