@tool
extends GLSLModule


func setup() -> void:
	set_node_name("Bump")
	
	create_socket(InputSocket.new("Strength", GSLSocket.Type.FLOAT, 1.0).with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1 , 0.01]))
	create_socket(InputSocket.new("Distance", GSLSocket.Type.FLOAT, 0.001).with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 1000 , 0.001]))
	create_socket(InputSocket.new("Filter_width", GSLSocket.Type.FLOAT, 0.1).with_uniform_hint(GLSLUniform.Hint.RANGE, [0, 10, 0.001]))
	create_socket(InputSocket.new("Height", GSLSocket.Type.FLOAT, 1.0))
	create_socket(InputSocket.new("Normal", GSLSocket.Type.VEC3, Vector3.ZERO))
	
	create_socket(OutputSocket.new("Normal", GSLSocket.Type.VEC3))
	
	request_inc("COORDS")
	request_inc("EVAL")
	request_inc("BUMP")
	request_inc("TEX_COORD")
	
	request_uniform(GLSLUniform.new(GSLSocket.Type.BOOL, "invert", false))
	
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.WORLD_POS))
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.GENERATED))
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.OBJECT))
	request_shared_var(GLSLSharedVarRequest.new(GLSLSharedVars.Var.WORLD_NORMAL).bind_to_socket(4, false, SocketBind.ANY_SOCKET))
	
	request_eval(
		GLSLEvalRequest.new(
			GLSLEvalStruct.new(
				GSLSocket.Type.FLOAT,
				[GLSLEvalStruct.Dependency.GENERATED, GLSLEvalStruct.Dependency.OBJECT, GLSLEvalStruct.Dependency.WORLD_POS],
				"eval_height")
				).bind_to_socket(3, true, 0))
	
	var ctx_gen := """
// {node}: {uid} eval-ctx init
float fw_{uid} = max({filter_width}, 0.001);

EvalCtx ctxx0_{uid};
	ctxx0_{uid}.uv = UV;
	ctxx0_{uid}.world_pos = {sv_world_pos};
	ctxx0_{uid}.generated = {sv_generated};
	ctxx0_{uid}.object = {sv_object};

EvalCtx ctxx_{uid} = ctxx0_{uid};
	ctxx_{uid}.uv += dFdx(UV) * fw_{uid};
	ctxx_{uid}.generated += dFdx({sv_generated}) * fw_{uid};
	ctxx_{uid}.object += dFdx({sv_object}) * fw_{uid};

EvalCtx ctxy_{uid} = ctxx0_{uid};
	ctxy_{uid}.uv += dFdy(UV) * fw_{uid};
	ctxy_{uid}.generated += dFdy({sv_generated}) * fw_{uid};
	ctxy_{uid}.object += dFdy({sv_object}) * fw_{uid};

float h_{uid} = {fname}(ctxx0_{uid}, svCtx);
vec2 hxy_{uid} = vec2({fname}(ctxx_{uid}, svCtx), {fname}(ctxy_{uid}, svCtx));
"""
	
	request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, ctx_gen).bind_to_socket(3, true, 0))
	
	var bump_func_unlinked_normal := """
// {node}: {uid}
vec3 tmpN_{uid} = node_bump(
	{strength},
	{distance} * PI,
	fw_{uid},
	h_{uid},
	{sv_world_normal},
	hxy_{uid},
	({invert} ? -1.0 : 1.0),
	FRONT_FACING,
	{sv_world_pos},
	VIEWPORT_SIZE
);
vec3 {local_var} = world_to_view_normal_ctx(tmpN_{uid}, svCtx);
"""
	
	var bump_func_linked_normal := """
// {node}: {uid}
vec3 Nw_{uid} = view_to_world_normal_ctx({normal}, svCtx);
vec3 tmpN_{uid} = node_bump(
	{strength},
	{distance} * PI,
	fw_{uid},
	h_{uid},
	Nw_{uid},
	hxy_{uid},
	({invert} ? -1.0 : 1.0),
	FRONT_FACING,
	{sv_world_pos},
	VIEWPORT_SIZE
);
vec3 {local_var} = world_to_view_normal_ctx(tmpN_{uid}, svCtx);
"""
	
	request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, bump_func_unlinked_normal).bind_to_socket(4, false, 0))
	request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, bump_func_linked_normal).bind_to_socket(4, true, 0))
