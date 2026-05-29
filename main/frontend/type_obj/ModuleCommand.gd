@tool
extends RefCounted
class_name ModuleCommand

var id: StringName
var data: Variant = null
var source: StringName = &""
var target: StringName = &""


func _init(_id: StringName = &"", _data: Variant = null, _source: StringName = &"", _target: StringName = &"") -> void:
	id = _id
	data = _data
	source = _source
	target = _target
