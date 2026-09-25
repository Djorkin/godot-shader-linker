@tool
extends OpFunc
class_name GLSLFunc

var declarations: Array[GSLFragment] = []

var type: String


func _init(_type: String = "void", _name: String = "", _args: Array[GSLFragment] = [], _body: Array[GSLFragment] = []) -> void:
	super()
	type = _type
	name = _name
	args = _args
	body = _body


func add_declaration(fragment: GSLFragment) -> void:
	declarations.append(fragment)

func convert_into_evaluation() -> String:
	var lines: Array[String] = []
	
	for declaration in declarations:
		lines.append("    " + declaration.convert_into_declaration() + ";")
	
	for fragment in body:
		lines.append("    " + fragment.convert_into_evaluation() + ";")
	
	return """%s %s(%s) {
%s
}""" % [
		type,
		name,
		", ".join(args),
		"\n".join(lines)
	]