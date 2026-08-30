@tool
class_name GLSLResourceUniform
extends GLSLUniform

var source_path: String
var source_object: Resource 
var wait_for_import: bool 

#func _init(
	#_type: Socket.Type,
	#_name: String,
	#_source_path: String = "",
	#_source_object: Resource = null,
	#_wait_for_import: bool = false,
	#_hint: Hint = Hint.NONE,
	#_hint_params = null,
	#_default_value = null
#) -> void:
	#super(_type, _name, _default_value, _hint, _hint_params)
	#source_path = _source_path
	#source_object = _source_object
	#wait_for_import = _wait_for_import
