@tool
class_name OpAssign
extends GSLOperation


var rv: GSLFragment
var lv: GSLFragment


func _init(_lv: GSLFragment, _rv: GSLFragment) -> void:
	lv = _lv
	rv = _rv


func get_operands() -> Array[GSLFragment]:
	return [lv, rv]


func convert_into_evaluation(operands: PackedStringArray) -> String:
	return "%s = %s" % [operands[0], operands[1]]
