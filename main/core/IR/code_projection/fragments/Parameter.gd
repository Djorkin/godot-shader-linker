@tool
extends GSLDefinition
class_name GSLParameter


func _init(key: StringName, default_value: Variant) -> void:
	name = key
	value = default_value
	match typeof(value):
		TYPE_INT:
			type = Type.INT
		TYPE_BOOL:
			type = Type.BOOL
		TYPE_FLOAT:
			type = Type.FLOAT
		_:
			GSLLogger.get_logger().log_error("Unsupported parameter type for %s" % name)


func replace_value(requested: Variant) -> void:
	if typeof(requested) == typeof(value):
		value = requested
	elif type == Type.INT and requested is float and requested == int(requested):
		value = int(requested)
	elif type == Type.FLOAT and requested is int:
		value = float(requested)
