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
		on_output_([out_socket_(O_UV), out_socket_(O_CAMERA), out_socket_(O_WINDOW), out_socket_(O_REFLECTION)], tex_coord_()),
		
		shared_output_(O_GENERATED),
		shared_output_(O_NORMAL),
		fragment_output_(O_UV, call_(txtin_("get_uv"), [builtin_(&"UV")])),
		shared_output_(O_OBJECT),
		fragment_output_(O_CAMERA, call_(txtin_("get_camera"), [view_pos_()])),
		fragment_output_(O_WINDOW, call_(txtin_("get_window"), [builtin_(&"SCREEN_UV")])),
		fragment_output_(O_REFLECTION, call_(txtin_("get_reflection"), [builtin_(&"VIEW_MATRIX"), world_pos_(), world_normal_()]))
	)
