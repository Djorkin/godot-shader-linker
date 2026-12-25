@tool
extends GSLFragment
class_name RefCall


var target: GSLFragment
var args: Array[GSLFragment]


func _init(_target: GSLFragment, _args: Array[GSLFragment] = []) -> void:
	target = _target
	args = _args


func get_children() -> Array[GSLFragment]:
	var children: Array[GSLFragment] = [target]
	children.append_array(args)
	return children


func with_children(children: Array[GSLFragment]) -> RefCall:
	return copy_identity_to(RefCall.new(children[0], children.slice(1)))


func convert_into_evaluation() -> String:
	var function: GSLFragment = target.source if target is GSLRef else target
	var name: String = function.get_name() if function is DefFunc else function.convert_into_evaluation()
	var arguments: Array[String] = []
	
	for arg in args:
		arguments.append(arg.convert_into_evaluation())
	
	return "%s(%s)" % [name, ", ".join(arguments)]
