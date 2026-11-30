@tool
extends OpFunc
class_name GLSLFunc

var declarations: Array[GSLFragment] = []


const TYPE_VOID: String = "void"
const TYPE_FLOAT: String = "float"
const TYPE_VEC2: String = "vec2"
const TYPE_VEC3: String = "vec3"
const TYPE_VEC4: String = "vec4"

var return_type: String


func _init(_type: String = TYPE_VOID, _name: String = "", _args: Array[GSLFragment] = [], _body: Array[GSLFragment] = []) -> void:
	super(_name, _args, _body)
	return_type = _type


func add_declaration(fragment: GSLFragment) -> void:
	declarations.append(fragment)


func with_children(children: Array[GSLFragment]) -> GSLOperation:
	var copy := GLSLFunc.new(return_type, name, children.slice(0, args.size()), children.slice(args.size()))
	copy.declarations = declarations.duplicate()
	return copy_identity_to(copy)


func convert_into_evaluation() -> String:
	var lines: Array[String] = []
	
	for declaration in declarations:
		lines.append("    " + declaration.convert_into_declaration() + ";")
	
	for fragment in body:
		lines.append("    " + fragment.convert_into_evaluation() + ";")
	
	return """%s %s(%s) {
%s
}""" % [
		return_type,
		name,
		", ".join(args),
		"\n".join(lines)
	]
