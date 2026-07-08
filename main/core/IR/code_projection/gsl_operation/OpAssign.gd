@tool
class_name OpAssign
extends GSLOperation


var rv: GSLOperation
var lv: RefSource


func _init(_ref: RefSource, _expr: GSLOperation) -> void:
	lv = _ref
	rv = _expr
