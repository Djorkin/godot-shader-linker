@tool
class_name GLSLSharedVars
extends RefCounted

#enum Var { WORLD_POS, WORLD_NORMAL, VIEW_POS, VIEW_NORMAL, WORLD_UV, OBJECT_NORMAL, GENERATED, OBJECT }
#
#var VARS := {
	#Var.WORLD_POS: GLSLSharedVar.new(
		#"sv_world_pos",
		#Socket.Type.VEC3,
		#GLSLCodeTemplate.Stage.VERTEX,
		#"sv_world_pos = obj_to_world_pos_ctx(VERTEX, svCtx);",
		#true),
#
	#Var.WORLD_NORMAL: GLSLSharedVar.new(
		#"sv_world_normal",
		#Socket.Type.VEC3, 
		#GLSLCodeTemplate.Stage.VERTEX,
		#"sv_world_normal = obj_to_world_normal_ctx(NORMAL, svCtx);", 
		#true),
#
	#Var.VIEW_POS: GLSLSharedVar.new(
		#"sv_view_pos", 
		#Socket.Type.VEC3, 
		#GLSLCodeTemplate.Stage.VERTEX,
		#"sv_view_pos = obj_to_view_pos_ctx(VERTEX, svCtx);", 
		#true),
#
	#Var.VIEW_NORMAL: GLSLSharedVar.new(
		#"sv_view_normal", 
		#Socket.Type.VEC3, 
		#GLSLCodeTemplate.Stage.VERTEX,
		#"sv_view_normal = obj_to_view_normal_ctx(NORMAL, svCtx);", 
		#true),
#
	#Var.WORLD_UV: GLSLSharedVar.new(
		#"sv_world_uv", 
		#Socket.Type.VEC2, 
		#GLSLCodeTemplate.Stage.VERTEX,
		#"sv_world_uv = UV;", 
		#false),
#
	#Var.OBJECT_NORMAL: GLSLSharedVar.new(
		#"sv_object_normal", 
		#Socket.Type.VEC3, 
		#GLSLCodeTemplate.Stage.VERTEX,
		#"sv_object_normal = NORMAL;", 
		#false),
#
	#Var.GENERATED: GLSLSharedVar.new(
		#"sv_generated",
		#Socket.Type.VEC3,
		#GLSLCodeTemplate.Stage.VERTEX,
		#"sv_generated = get_generated(VERTEX * ROT_X(-90.0));",
		#false),
#
	#Var.OBJECT: GLSLSharedVar.new(
		#"sv_object",
		#Socket.Type.VEC3,
		#GLSLCodeTemplate.Stage.VERTEX,
		#"sv_object = get_object(VERTEX * ROT_X(-90.0));",
		#false),
#}
#
#
#func get_var(id: int) -> GLSLSharedVar:
	#return VARS.get(id, null)
#
#
#func get_glsl_name(id: int) -> String:
	#var shared_var: GLSLSharedVar = get_var(id)
	#if shared_var == null:
		#return ""
	#return shared_var.glsl_name
