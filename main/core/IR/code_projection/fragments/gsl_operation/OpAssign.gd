@tool
class_name OpAssign
extends GSLOperation


var rv: GSLFragment
var lv: GSLFragment


func _init(_lv: GSLFragment, _rv: GSLFragment) -> void:
	lv = _lv
	rv = _rv


func get_children() -> Array[GSLFragment]:
	return [lv, rv]