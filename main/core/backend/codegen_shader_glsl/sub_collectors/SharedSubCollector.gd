@tool
extends GSLSubCollector
class_name SharedSubCollector


var shared_vars: GLSLSharedVars = GLSLSharedVars.new()


func collect(node: NodeShading) -> void:
	for request in node.get_requested_shared_vars():
		add_shared_var(request, node)


func add_shared_var(request: GLSLSharedVarRequest, node) -> void:
	var _var: GLSLSharedVar = request.shared_var
	
	if _var == null and request.s_var >= 0:
		_var = shared_vars.get_var(request.s_var)
	
	if code_desc.is_unique_entity(_var):
		code_desc.add_global_entity(_var)
	
	ctx.register_retarget(node, request, _var)
