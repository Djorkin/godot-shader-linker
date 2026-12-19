@tool
extends GLSLModule
class_name BlenderMaterialOutput

const I_SURFACE: StringName = &"Surface"
const I_VOLUME: StringName = &"Volume"
const I_DISPLACEMENT: StringName = &"Displacement"
const I_THICKNESS: StringName = &"Thickness"


func interface() -> GSLNodeInterface:
	return interface_(create_in_socket(local_var_(GSLDefinition.Type.SHADER, I_SURFACE)))
	#create_in_socket((GSLDefinition.Type.VOLUME, O_VOLUME)) 
	#create_in_socket((GSLDefinition.Type.VEC3, O_DISPLACEMENT)) 
	#create_in_socket((GSLDefinition.Type.FLOAT, O_THICKNESS)) 


func evaluation() -> GSLEvaluation:
	
	var surface := in_socket_(I_SURFACE).when_unlinked_(call_("default_surface_material"))
	
	return eval_(
		inc_("MATERIAL"), 
		render_mode_(GLSLRenderMode.Mode.DEPTH_DRAW_ALWAYS),
		render_mode_(GLSLRenderMode.Mode.BLEND_MIX),
		render_mode_(GLSLRenderMode.Mode.DEPTH_PREPASS_ALPHA),
		glsl_fragment_(call_("GSL_WRITE_MATERIAL", [in_socket_(I_SURFACE)]))
		)
