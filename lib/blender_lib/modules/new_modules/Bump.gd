@tool
extends BlenderModule
class_name BlenderBump


func parameters() -> Array[GSLParameter]:
	return [param_(&"invert", false)]


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.FLOAT, &"Strength", 1.0),
		input_(Type.FLOAT, &"Distance", 0.001),
		input_(Type.FLOAT, &"Filter_Width", 0.1),
		input_(Type.FLOAT, &"Height", 1.0),
		input_(Type.VEC3, &"Normal", Vector3.ZERO, GSLDefinition.Semantic.NORMAL),
		output_(Type.VEC3, &"Normal", GSLDefinition.Semantic.NORMAL)
	)


func setup_sources() -> void:
	super()
	in_socket_(&"Normal").when_unlinked_(builtin_(&"NORMAL"))
	(in_socket_(&"Strength").source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [0, 1, 0.01])
	(in_socket_(&"Distance").source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [0, 1000, 0.001])
	(in_socket_(&"Filter_Width").source as GLSLUniform).hint_(GLSLUniform.Hint.RANGE, [0, 10, 0.001])


func offset_source(key: String, source: GSLFragment, axis: String, width: GSLFragment) -> GSLFragment:
	if key not in ["UV", "SCREEN_UV", "VERTEX", "sv_world_uv", "sv_generated", "sv_object", "sv_world_pos", "sv_view_pos"]:
		return source
	
	var delta := RefCall.new(GSLTxtIn.new(axis), [source])
	var offset := OpBinary.new(delta, OpBinary.Operator.MULTIPLY, width)
	
	return OpBinary.new(source, OpBinary.Operator.ADD, offset)


func evaluation() -> GSLEvaluation:
	var normal := out_socket_(&"Normal")
	var height := subgraph_func_(in_socket_(&"Height"))
	var width := local_var_(Type.FLOAT, &"bump_width")
	
	return on_output_([normal],
		glsl_fragment_(assign_(normal, in_socket_(&"Normal"))),
		on_input_([in_socket_(&"Height")],
			define_("INCLUDE_WRAPPER"), inc_("EVAL"), inc_("BUMP"), height,
			glsl_fragment_(
				assign_(width, call_(txtin_("max"), [in_socket_(&"Filter_Width"), txtin_("0.001")])),
				assign_(normal, call_(txtin_("node_bump"), [
					in_socket_(&"Strength"), mul_(in_socket_(&"Distance"), txtin_("PI")),
					width, height.call_with_(), normal,
					call_(txtin_("vec2"), [
						height.call_with_(offset_source.bind("dFdx", width)),
						height.call_with_(offset_source.bind("dFdy", width))
					]),
					uniform_(Type.BOOL, &"invert", get_param(&"invert")),
					builtin_(&"FRONT_FACING"), builtin_(&"VERTEX"), builtin_(&"VIEWPORT_SIZE")
				]))
			)
		)
	)
