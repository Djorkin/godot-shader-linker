@tool
extends GLSLModule
class_name BlenderMaterialOutput

const I_SURFACE: StringName = &"Surface"
const I_VOLUME: StringName = &"Volume"
const I_DISPLACEMENT: StringName = &"Displacement"
const I_THICKNESS: StringName = &"Thickness"


func interface() -> GSLNodeInterface:
	return interface_(input_(GSLDefinition.Type.SHADER, I_SURFACE))


func evaluation() -> GSLEvaluation:
	
	var surface := in_socket_(I_SURFACE).when_unlinked_(call_("default_surface_material"))
	
	return eval_(
		inc_("MATERIAL"), 
		render_mode_(GLSLRenderMode.Mode.DEPTH_DRAW_ALWAYS),
		render_mode_(GLSLRenderMode.Mode.BLEND_MIX),
		render_mode_(GLSLRenderMode.Mode.DEPTH_PREPASS_ALPHA),
		glsl_fragment_(call_("GSL_WRITE_MATERIAL", [surface]))
		)
