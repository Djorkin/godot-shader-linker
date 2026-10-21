@tool
extends GLSLModule
class_name GodotPBROutput

const I_SURFACE: StringName = &"Surface"
const I_VOLUME: StringName = &"Volume"
const I_DISPLACEMENT: StringName = &"Displacement"
const I_THICKNESS: StringName = &"Thickness"


func node_interface():
	create_in_socket(local_var_(GSLDefinition.Type.SHADER, I_SURFACE))
	#create_in_socket((GSLDefinition.Type.VOLUME, O_VOLUME)) 
	#create_in_socket((GSLDefinition.Type.VEC3, O_DISPLACEMENT)) 
	#create_in_socket((GSLDefinition.Type.FLOAT, O_THICKNESS)) 


func eval_graph():
	inc_("MATERIAL")
	inc_("MATERIAL_OUT")
	
	render_mode_("depth_draw_always")
	render_mode_("blend_mix")
	render_mode_("depth_prepass_alpha")
	
	glsl_fragment_(OpAssign.new())

