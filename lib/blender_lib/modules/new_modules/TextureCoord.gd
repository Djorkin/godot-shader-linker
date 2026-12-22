@tool
extends GLSLModule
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


func evaluation() -> GSLEvaluation:
	out_socket_(O_GENERATED).source = varying_(Type.VEC3, &"sv_generated")
	out_socket_(O_NORMAL).source = varying_(Type.VEC3, &"sv_normal")
	out_socket_(O_OBJECT).source = varying_(Type.VEC3, &"sv_object")
	
	var view_pos := varying_(Type.VEC3, &"sv_view_pos")
	var world_pos := varying_(Type.VEC3, &"sv_world_pos")
	var world_normal := varying_(Type.VEC3, &"sv_world_normal")
	
	return eval_(
		on_output_([O_GENERATED, O_NORMAL, O_UV, O_OBJECT, O_CAMERA, O_WINDOW, O_REFLECTION],
			define_("INCLUDE_WRAPPER"),
			inc_("COORDS"),
			inc_("TEX_COORD")
		),
		
		on_output_(O_GENERATED,
			shared_(&"GENERATED",
				define_("NEED_AABB"),
				instance_uniform_(Type.VEC3, &"bbox_min", 0),
				instance_uniform_(Type.VEC3, &"bbox_max", 1),
				glsl_vertex_(
					assign_(out_socket_(O_GENERATED), call_("get_generated", [BI.VERTEX]))
				)
			)
		),
		
		on_output_(O_NORMAL,
			shared_(&"NORMAL",
				glsl_vertex_(assign_(out_socket_(O_NORMAL), call_("get_tex_normal", [BI.NORMAL])))
			)
		),
		
		on_output_(O_UV,glsl_fragment_(assign_(out_socket_(O_UV), call_("get_uv", [BI.UV])))),
		
		on_output_(O_OBJECT,
			shared_(&"OBJECT",
				glsl_vertex_(
					assign_(out_socket_(O_OBJECT), call_("get_object", [BI.VERTEX]))
				)
			)
		),
		
		on_output_(O_CAMERA,
			shared_(&"VIEW_POS",
				glsl_vertex_(
					assign_(view_pos, call_("obj_to_view_pos", [BI.VERTEX, BI.MODEL_MATRIX, BI.VIEW_MATRIX]))
				)
			),
			glsl_fragment_(assign_(out_socket_(O_CAMERA), call_("get_camera", [view_pos])))
		),
		
		on_output_(O_WINDOW, glsl_fragment_(assign_(out_socket_(O_WINDOW), call_("get_window", [BI.SCREEN_UV])))),
		
		on_output_(O_REFLECTION,
			shared_(&"WORLD_POS",
				glsl_vertex_(
					assign_(world_pos, call_("obj_to_world_pos", [BI.VERTEX, BI.MODEL_MATRIX]))
				)
			),
			shared_(&"WORLD_NORMAL",
				glsl_vertex_(
					assign_(world_normal, call_("obj_to_world_normal_mn", [BI.NORMAL, BI.MODEL_NORMAL_MATRIX]))
				)
			),
			glsl_fragment_(
				assign_(out_socket_(O_REFLECTION), call_("get_reflection", [BI.VIEW_MATRIX, world_pos, world_normal]))
			)
		)
	)
