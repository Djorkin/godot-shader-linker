@tool
extends GLSLModule


func setup() -> void:
	set_node_name("Texture Coordinate")
	
	create_socket(OutputSocket.new("Generated", GSLSocket.Type.VEC3)) # 0
	create_socket(OutputSocket.new("Normal", GSLSocket.Type.VEC3)) # 1
	create_socket(OutputSocket.new("UV", GSLSocket.Type.VEC3)) # 2
	create_socket(OutputSocket.new("Object", GSLSocket.Type.VEC3)) # 3
	create_socket(OutputSocket.new("Camera", GSLSocket.Type.VEC3)) # 4
	create_socket(OutputSocket.new("Window", GSLSocket.Type.VEC3)) # 5
	create_socket(OutputSocket.new("Reflection", GSLSocket.Type.VEC3)) # 6
	
	request_inc("COORDS")
	request_inc("TEX_COORD")
	request_define(GLSLDefineRequest.new("NEED_AABB").bind_to_socket(SocketBind.ANY_SOCKET, true, 0))
	
	request_instance_uniform(
		GLSLInstanceUniformRequest.new(GLSLInstanceUniforms.InstanceUniform.BBOX_MIN).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
	)
	request_instance_uniform(
		GLSLInstanceUniformRequest.new(GLSLInstanceUniforms.InstanceUniform.BBOX_MAX).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
	)
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.GENERATED).bind_to_socket(SocketBind.ANY_SOCKET, true, 0))
	request_shared_var(
		GLSLSharedVarRequest.new(
			-1,
			GLSLSharedVar.new("sv_normal", GSLSocket.Type.VEC3, GLSLCodeTemplate.Stage.VERTEX))
			.bind_to_socket(SocketBind.ANY_SOCKET, true, 1)
		)
	
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.OBJECT).bind_to_socket(SocketBind.ANY_SOCKET, true, 3))
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.VIEW_POS).bind_to_socket(SocketBind.ANY_SOCKET, true, 4))
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.WORLD_POS).bind_to_socket(SocketBind.ANY_SOCKET, true, 6))
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.WORLD_NORMAL).bind_to_socket(SocketBind.ANY_SOCKET, true, 6))
	
	# Generated is provided by shared var (sv_generated).
	var code_normal := """
// {node}
vec3 {local_var} = normalize(NORMAL * ROT_X(-90.0));
"""
	request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.VERTEX,code_normal).bind_to_socket(SocketBind.ANY_SOCKET, true, 1))
	
	var code_uv := """
// {node}
vec3 {local_var} = get_uv(UV);
"""
	request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, code_uv).bind_to_socket(SocketBind.ANY_SOCKET, true, 2))
	
	# Object is provided by shared var (sv_object).
	var code_object := """
// {node}
vec3 {local_var} = {sv_view_pos} * ROT_Y(180.0);
"""
	request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, code_object).bind_to_socket(SocketBind.ANY_SOCKET, true, 4))
	
	var code_window := """
// {node}
vec3 {local_var} = get_window(SCREEN_UV);
"""
	request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, code_window).bind_to_socket(SocketBind.ANY_SOCKET, true, 5))
	
	var code_reflection := """
// {node}
vec3 {local_var} = get_reflection(VIEW_MATRIX, {sv_world_pos}, {sv_world_normal});
"""
	request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, code_reflection).bind_to_socket(SocketBind.ANY_SOCKET, true, 6))
