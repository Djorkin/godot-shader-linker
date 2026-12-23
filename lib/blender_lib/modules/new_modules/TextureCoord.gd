@tool
extends BlenderModule
class_name BlenderTextureCoord


const O_GENERATED: StringName = &"Generated"
const O_NORMAL: StringName = &"Normal"
const O_UV: StringName = &"UV"
const O_OBJECT: StringName = &"Object"
const O_CAMERA: StringName = &"Camera"
const O_WINDOW: StringName = &"Window"
const O_REFLECTION: StringName = &"Reflection"


func interface() -> GSLNodeInterface:
	return interface_(
		output_(Type.VEC3, O_GENERATED),
		output_(Type.VEC3, O_NORMAL),
		output_(Type.VEC3, O_UV),
		output_(Type.VEC3, O_OBJECT),
		output_(Type.VEC3, O_CAMERA),
		output_(Type.VEC3, O_WINDOW),
		output_(Type.VEC3, O_REFLECTION),
	)


func setup_sources() -> void:
	super()
	out_socket_(O_GENERATED).source = generated_()
	out_socket_(O_NORMAL).source = tex_normal_()
	out_socket_(O_OBJECT).source = object_()


func evaluation() -> GSLEvaluation:
	return eval_(
		on_output_([O_UV, O_CAMERA, O_WINDOW, O_REFLECTION], tex_coord_()),
		
		shared_output_(O_GENERATED),
		shared_output_(O_NORMAL),
		fragment_output_(O_UV, call_("get_uv", [txt_("UV")])),
		shared_output_(O_OBJECT),
		fragment_output_(O_CAMERA, call_("get_camera", [view_pos_()])),
		fragment_output_(O_WINDOW, call_("get_window", [txt_("SCREEN_UV")])),
		fragment_output_(O_REFLECTION, call_("get_reflection", [txt_("VIEW_MATRIX"), world_pos_(), world_normal_()]))
	)
