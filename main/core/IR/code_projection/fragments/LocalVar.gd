@tool
extends GSLDefinition
class_name GSLVar



func _init( _type: GSLDefinition.Type, _name: StringName,) -> void:
	name = _name
	type = _type


func convert_into_declaration() -> String:
	return ("%s out_%s_%s" % [SocketCompatibility.TYPE_TO_GLSL.get(type, ""), str(name), owner_node_id] )


func convert_into_evaluation() -> String:
	return ("out_%s_%s" % [str(name), owner_node_id])
