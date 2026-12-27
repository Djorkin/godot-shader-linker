@tool
extends BlenderModule
class_name BlenderMaterialOutput

const I_SURFACE: StringName = &"Surface"
const I_VOLUME: StringName = &"Volume"
const I_DISPLACEMENT: StringName = &"Displacement"
const I_THICKNESS: StringName = &"Thickness"


func interface() -> GSLNodeInterface:
	return interface_(input_(GSLDefinition.Type.SHADER, I_SURFACE))


func setup_sources() -> void:
	super()
	in_socket_(I_SURFACE).when_unlinked_(call_(txtin_("default_surface_material")))


func evaluation() -> GSLEvaluation:
	return eval_(
		inc_("MATERIAL"), 
		render_mode_(GLSLRenderMode.Mode.DEPTH_DRAW_ALWAYS),
		render_mode_(GLSLRenderMode.Mode.BLEND_MIX),
		render_mode_(GLSLRenderMode.Mode.DEPTH_PREPASS_ALPHA),
		glsl_fragment_(call_(txtin_("GSL_WRITE_MATERIAL"), [in_socket_(I_SURFACE)]))
		)
