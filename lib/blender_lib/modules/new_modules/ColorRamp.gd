@tool
extends BlenderModule
class_name BlenderColorRamp

var gradient := Gradient.new()


func setup_parameters(params: Dictionary) -> void:
	super(params)
	var offsets := PackedFloat32Array()
	var colors := PackedColorArray()
	for stop in params.get("stops", []):
		if stop is not Array or stop.size() < 2 or stop[1] is not Array or stop[1].size() < 4:
			continue
		var rgba: Array = stop[1]
		offsets.append(stop[0])
		colors.append(Color(rgba[0], rgba[1], rgba[2], rgba[3]))
	
	if not offsets.is_empty():
		gradient.offsets = offsets
		gradient.colors = colors
	
	var constant: bool = str(params.get("mode", "")).to_upper() == "CONSTANT" or params.get("opt_mode", 1) == 0
	gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT if constant else Gradient.GRADIENT_INTERPOLATE_LINEAR


func interface() -> GSLNodeInterface:
	return interface_(
		input_(Type.FLOAT, &"Fac", 0.5),
		output_(Type.VEC4, &"Color", GSLDefinition.Semantic.COLOR),
		output_(Type.FLOAT, &"Alpha")
	)


func evaluation() -> GSLEvaluation:
	var color := out_socket_(&"Color")
	var alpha := out_socket_(&"Alpha")
	var lookup := "valtorgb_lut_nearest" if gradient.interpolation_mode == Gradient.GRADIENT_INTERPOLATE_CONSTANT else "valtorgb_lut"
	var colormap := resource_uniform_(Type.SAMPLER_2D, &"colormap", "", gradient).hint_(GLSLUniform.Hint.DEFAULT_WHITE)
	
	return eval_(on_output_([color, alpha],
		inc_("COLOR_RAMP"),
		glsl_fragment_(call_(txtin_(lookup), [in_socket_(&"Fac"), colormap, color, alpha]))
	))
