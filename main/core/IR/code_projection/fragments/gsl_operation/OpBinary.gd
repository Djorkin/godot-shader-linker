@tool
extends GSLOperation
class_name OpBinary

enum Operator {
	ADD,
	SUBTRACT,
	MULTIPLY,
	DIVIDE,
	EQUAL,
	NOT_EQUAL,
	GREATER,
	LESS,
	GREATER_EQUAL,
	LESS_EQUAL,
	AND,
	OR,
}

const SYMBOLS := {
	Operator.ADD: "+",
	Operator.SUBTRACT: "-",
	Operator.MULTIPLY: "*",
	Operator.DIVIDE: "/",
	Operator.EQUAL: "==",
	Operator.NOT_EQUAL: "!=",
	Operator.GREATER: ">",
	Operator.LESS: "<",
	Operator.GREATER_EQUAL: ">=",
	Operator.LESS_EQUAL: "<=",
	Operator.AND: "&&",
	Operator.OR: "||",
}

var left: GSLFragment
var right: GSLFragment
var operator: Operator


func _init(_left: GSLFragment, _operator: Operator, _right: GSLFragment) -> void:
	left = _left
	operator = _operator
	right = _right


func get_operands() -> Array[GSLFragment]:
	return [left, right]


func convert_into_evaluation(operands: PackedStringArray) -> String:
	return "(%s %s %s)" % [operands[0], SYMBOLS[operator], operands[1]]
