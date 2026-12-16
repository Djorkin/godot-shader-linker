@tool
extends DefFunc
class_name GLSLFunc

var declarations: Array[GSLFragment] = []
var return_type: GSLDefinition.Type


func _init(_type: GSLDefinition.Type = GSLDefinition.Type.VOID, _name: String = "", _args: Array[GSLFragment] = [], _body: Array[GSLFragment] = []) -> void:
	super(_name, _args, _body)
	return_type = _type


func add_declaration(fragment: GSLFragment) -> void:
	declarations.append(fragment)


func with_children(children: Array[GSLFragment]) -> GSLDefinition:
	var copy := GLSLFunc.new(return_type, name, children.slice(0, args.size()), children.slice(args.size()))
	copy.declarations = declarations.duplicate()
	return copy_identity_to(copy)


func convert_into_evaluation() -> String:
	var parameters := PackedStringArray()
	var lines: Array[String] = []
	
	var return_type_str: String = SocketCompatibility.TYPE_TO_GLSL.get(return_type, "void")
	
	for arg in args:
		parameters.append(arg.convert_into_declaration())
	
	for declaration in declarations:
		lines.append("	" + declaration.convert_into_declaration() + ";")
	
	for fragment in body:
		lines.append("	" + fragment.convert_into_evaluation() + ";")
	
	return """%s %s(%s) {
%s
}""" % [
		return_type_str,
		name,
		", ".join(parameters),
		"\n".join(lines)
	]
