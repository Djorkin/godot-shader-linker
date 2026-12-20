@tool
class_name OpConvert
extends GSLOperation

var operand: GSLFragment
var from_type: GSLDefinition.Type
var to_type: GSLDefinition.Type
var semantic: GSLDefinition.Semantic


func _init(
	_operand: GSLFragment,
	_from_type: GSLDefinition.Type,
	_to_type: GSLDefinition.Type,
	_semantic: GSLDefinition.Semantic = GSLDefinition.Semantic.NONE
) -> void:
	operand = _operand
	from_type = _from_type
	to_type = _to_type
	semantic = _semantic


func get_children() -> Array[GSLFragment]:
	return [operand]


func convert_into_evaluation() -> String:
	return SocketCompatibility.convert_glsl(operand.convert_into_evaluation(), from_type, to_type, semantic)


func get_dependencies() -> Array[GSLFragment]:
	return get_children()


func with_children(children: Array[GSLFragment]) -> GSLOperation:
	return copy_identity_to(OpConvert.new(children[0], from_type, to_type, semantic))
