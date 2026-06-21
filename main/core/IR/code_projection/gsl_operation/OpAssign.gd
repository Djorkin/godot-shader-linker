@tool
class_name OpAssign
extends GSLOperation


var rv: RefSource
var lv: GSLOperation


func _init(_ref: RefSource, _expr: GSLOperation) -> void:
	rv = _ref
	lv = _expr

