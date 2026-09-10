@tool
class_name GLSLSharedVar
extends GSLDefinition


#var glsl_name: String
#var type: Socket.Type
#var stage_code: String
#var needs_ctx: bool
#
#func _init( 
	#_glsl_name: String, 
	#_type: Socket.Type, 
	#_stage: GLSLStruct.STAGE, 
	#_stage_code: String = "", 
	#_needs_ctx: bool = false
	#) -> void:
	#
	#type = _type
	#glsl_name = _glsl_name
	#stage_code = _stage_code
	#needs_ctx = _needs_ctx
#
#
#
#func get_hash_key() -> Variant:
	#return [glsl_name]
