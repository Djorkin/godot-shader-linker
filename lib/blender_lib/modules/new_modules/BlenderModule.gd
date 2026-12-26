@tool
@abstract
extends GLSLModule
class_name BlenderModule

const BUILTINS := {
	&"UV": Type.VEC2,
	&"SCREEN_UV": Type.VEC2,
	&"VIEWPORT_SIZE": Type.VEC2,
	&"VERTEX": Type.VEC3,
	&"NORMAL": Type.VEC3,
	&"TANGENT": Type.VEC3,
	&"VIEW": Type.VEC3,
	&"FRONT_FACING": Type.BOOL,
	&"MODEL_MATRIX": Type.MAT4,
	&"MODEL_NORMAL_MATRIX": Type.MAT3,
	&"VIEW_MATRIX": Type.MAT4,
}


func builtin_(key: StringName) -> GLSLBuiltin:
	return GLSLBuiltin.new(BUILTINS[key], key)


func coords_() -> GSLEvaluation:
	return eval_(define_("INCLUDE_WRAPPER"), inc_("COORDS"))


func tex_coord_() -> GSLEvaluation:
	return eval_(coords_(), inc_("TEX_COORD"))


func world_pos_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC3, &"sv_world_pos"),
		call_(txtin_("obj_to_world_pos"), [builtin_(&"VERTEX"), builtin_(&"MODEL_MATRIX")]), coords_())


func world_normal_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC3, &"sv_world_normal"),
		call_(txtin_("obj_to_world_normal_mn"), [builtin_(&"NORMAL"), builtin_(&"MODEL_NORMAL_MATRIX")]), coords_())


func view_pos_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC3, &"sv_view_pos"),
		call_(txtin_("obj_to_view_pos"), [builtin_(&"VERTEX"), builtin_(&"MODEL_MATRIX"), builtin_(&"VIEW_MATRIX")]), coords_())


func view_normal_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC3, &"sv_view_normal"),
		call_(txtin_("obj_to_view_normal_mn"), [builtin_(&"NORMAL"), builtin_(&"MODEL_NORMAL_MATRIX"), builtin_(&"VIEW_MATRIX")]), coords_())


func world_uv_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC2, &"sv_world_uv"), builtin_(&"UV"))


func object_normal_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC3, &"sv_object_normal"), builtin_(&"NORMAL"))


func generated_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC3, &"sv_generated"),
		call_(txtin_("get_generated"), [builtin_(&"VERTEX")]),
		eval_(
			tex_coord_(),
			define_("NEED_AABB"),
			instance_uniform_(Type.VEC3, &"bbox_min", 0),
			instance_uniform_(Type.VEC3, &"bbox_max", 1)
		)
	)


func tex_normal_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC3, &"sv_normal"),
		call_(txtin_("get_tex_normal"), [builtin_(&"NORMAL")]), tex_coord_())


func object_() -> GLSLShared:
	return shared_vertex_(varying_(Type.VEC3, &"sv_object"),
		call_(txtin_("get_object"), [builtin_(&"VERTEX")]), tex_coord_())
