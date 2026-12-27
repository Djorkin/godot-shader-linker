@tool
extends GLSLUniform
class_name GLSLResourceUniform

var source_path: String
var source_object: Resource
var wait_for_import: bool


func _init(_type: Type, _name: StringName, _source_path: String = "", _source_object: Resource = null, _wait_for_import: bool = true, _hint: Hint = Hint.NONE) -> void:
	super(_type, _name)
	source_path = _source_path
	source_object = _source_object
	wait_for_import = _wait_for_import
	hint_(_hint)
