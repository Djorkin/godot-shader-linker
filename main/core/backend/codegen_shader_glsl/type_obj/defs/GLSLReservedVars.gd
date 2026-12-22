@tool
class_name GLSLReservedVars
extends RefCounted


enum Var { 
	WORLD_POS, 
	WORLD_NORMAL, 
	VIEW_POS, 
	VIEW_NORMAL, 
	WORLD_UV, 
	OBJECT_NORMAL, 
	GENERATED, 
	OBJECT 
	}


var VARS := {
	Var.WORLD_POS: GLSLSharedVar.new(GSLDefinition.Type.VEC3, "sv_world_pos",),
	Var.WORLD_NORMAL: GLSLSharedVar.new(GSLDefinition.Type.VEC3,"sv_world_normal"),
	Var.VIEW_POS: GLSLSharedVar.new(GSLDefinition.Type.VEC3, "sv_view_pos"),
	Var.VIEW_NORMAL: GLSLSharedVar.new(GSLDefinition.Type.VEC3, "sv_view_normal"),
	Var.WORLD_UV: GLSLSharedVar.new(GSLDefinition.Type.VEC2, "sv_world_uv"),
	Var.OBJECT_NORMAL: GLSLSharedVar.new(GSLDefinition.Type.VEC3, "sv_object_normal"),
	Var.GENERATED: GLSLSharedVar.new(GSLDefinition.Type.VEC3, "sv_generated"),
	Var.OBJECT: GLSLSharedVar.new(GSLDefinition.Type.VEC3, "sv_object"),
}

#sv_world_pos
#GLSLCodeTemplate.Stage.VERTEX
#"sv_world_pos = obj_to_world_pos_ctx(VERTEX, svCtx);"

#sv_world_normal
#GLSLCodeTemplate.Stage.VERTEX,
#"sv_world_normal = obj_to_world_normal_ctx(NORMAL, svCtx);"

#"sv_view_pos"
#GLSLCodeTemplate.Stage.VERTEX,
#"sv_view_pos = obj_to_view_pos_ctx(VERTEX, svCtx);"

#sv_view_normal
#GLSLCodeTemplate.Stage.VERTEX
#sv_view_normal = obj_to_view_normal_ctx(NORMAL, svCtx);

#"sv_world_uv"
#GLSLCodeTemplate.Stage.VERTEX,
#"sv_world_uv = UV;"

#"sv_object_normal"
#GLSLCodeTemplate.Stage.VERTEX,
#"sv_object_normal = NORMAL;"


#"sv_generated"
#GLSLCodeTemplate.Stage.VERTEX,
#"sv_generated = get_generated(VERTEX * ROT_X(-90.0));"


# "sv_object"
#GLSLCodeTemplate.Stage.VERTEX,
#"sv_object = get_object(VERTEX * ROT_X(-90.0));"
