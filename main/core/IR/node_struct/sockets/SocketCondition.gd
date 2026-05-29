@tool
class_name SocketCondition
extends RefCounted

enum Op { EQ, NE, GT, LT, GTE, LTE }

var input_socket_index: int = -1
var operation: Op
var expected_value
var epsilon: float = 0.00001

func _init(_input_socket_index: int, _operation: Op, _expected_value, _epsilon: float = 0.00001) -> void:
	input_socket_index = _input_socket_index
	operation = _operation
	expected_value = _expected_value
	epsilon = _epsilon


func evaluate(value: Variant) -> bool:
	if value is float and expected_value is float:
		var value_f := float(value)
		var expected_f := float(expected_value)
		
		match operation:
			Op.EQ: return absf(value_f - expected_f) <= epsilon
			Op.NE: return absf(value_f - expected_f) > epsilon
			Op.GT: return value_f > expected_f
			Op.LT: return value_f < expected_f
			Op.GTE: return value_f >= expected_f
			Op.LTE: return value_f <= expected_f

	match operation:
		Op.EQ: return value == expected_value
		Op.NE: return value != expected_value
		Op.GT: return value > expected_value
		Op.LT: return value < expected_value
		Op.GTE: return value >= expected_value
		Op.LTE: return value <= expected_value
	return false


static func equal(idx: int, value) -> SocketCondition:
	return SocketCondition.new(idx, Op.EQ, value)

static func not_equal(idx: int, value) -> SocketCondition:
	return SocketCondition.new(idx, Op.NE, value)

static func greater_than(idx: int, value) -> SocketCondition:
	return SocketCondition.new(idx, Op.GT, value)

static func less_than(idx: int, value) -> SocketCondition:
	return SocketCondition.new(idx, Op.LT, value)

static func greater_or_equal(idx: int, value) -> SocketCondition:
	return SocketCondition.new(idx, Op.GTE, value)

static func less_or_equal(idx: int, value) -> SocketCondition:
	return SocketCondition.new(idx, Op.LTE, value)


func with_epsilon(_epsilon: float) -> SocketCondition:
	epsilon = _epsilon
	return self
