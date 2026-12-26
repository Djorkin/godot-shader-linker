@tool
extends DefFunc
class_name GLSLFunc

var declarations: Array[GSLFragment] = []
var substitutions: Dictionary[GSLFragment, DefArgument] = {}
var return_type: GSLDefinition.Type


func _init(_type: GSLDefinition.Type = GSLDefinition.Type.VOID, _name: String = "", _args: Array[GSLFragment] = [], _body: GSLEvaluation = null) -> void:
	super(_name, _args, _body)
	return_type = _type


func add_declaration(fragment: GSLFragment) -> void:
	declarations.append(fragment)


func format_definition(parameters: PackedStringArray, lines: PackedStringArray) -> String:
	var type_name: String = SocketCompatibility.TYPE_TO_GLSL.get(return_type, "void")
	var body_code := "" if lines.is_empty() else "\t" + ";\n\t".join(lines) + ";"
	return """%s %s(%s) {
%s
}""" % [type_name, name, ", ".join(parameters), body_code]
