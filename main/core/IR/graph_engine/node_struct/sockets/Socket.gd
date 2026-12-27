@tool 
@abstract
class_name GSLSocket
extends GSLFragment


var source: GSLFragment
var name: StringName
var type: GSLDefinition.Type
var semantic: GSLDefinition.Semantic


func _init(_type: GSLDefinition.Type, _name: StringName, _semantic := GSLDefinition.Semantic.NONE) -> void:
	type = _type
	name = _name
	semantic = _semantic


func get_name() -> StringName:
	return name


func get_type() -> int:
	return type


func get_semantic() -> int:
	return semantic
