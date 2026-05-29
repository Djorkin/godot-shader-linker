@tool
extends SubCollector
class_name SharedSubCollector


var shared_vars: GLSLSharedVars = GLSLSharedVars.new()
var unique_shared_vars := {}
var retarget_map := {}
var graph_context: GraphContext = null


func set_graph_context(_graph_context: GraphContext) -> void:
	graph_context = _graph_context


func collect(node: NodeShading) -> void:
	for request in node.get_requested_shared_vars():
		if not graph_context.is_bind_active(node, request.bind): continue
		
		var _var: GLSLSharedVar = request.shared_var
		if _var == null and request.s_var >= 0:
			_var = shared_vars.get_var(request.s_var)
		add_shared_var(_var)
		graph_context.register_retarget(node, request, _var)


func add_shared_var(_var: GLSLSharedVar) -> void:
	if _var == null:
		return
	
	if unique_shared_vars.has(_var.glsl_name):
		return
	
	unique_shared_vars[_var.glsl_name] = _var


func apply(builder: ShaderBuilder) -> void:
	var shared_var_list: Array[GLSLSharedVar] = []
	
	for shared_var in unique_shared_vars.values():
		shared_var_list.append(shared_var)
	
	if shared_var_list.is_empty():
		return
	
	builder.add_shared_varyings(shared_var_list)
	
	var needs_ctx := false
	for _var in shared_var_list:
		if _var.needs_ctx:
			needs_ctx = true
			break
	
	if needs_ctx:
		builder.add_code(GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.VERTEX,
			"TransformCtx svCtx = make_ctx(MODEL_MATRIX, MODEL_NORMAL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);"
		))
		builder.add_code(GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
			"TransformCtx svCtx = make_ctx(MODEL_MATRIX, MODEL_NORMAL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);"
		))
	
	for _var in shared_var_list:
		if String(_var.stage_code).strip_edges() == "": continue
		
		builder.add_code(GLSLCodeTemplate.new(_var.stage, _var.stage_code))


func reset() -> void:
	unique_shared_vars.clear()
	retarget_map.clear()
	graph_context = null


