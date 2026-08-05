@tool
class_name OpAssign
extends GSLOperation


var rv: ModuleFragment
var lv: ModuleFragment


func _init(_lv: ModuleFragment, _rv: ModuleFragment) -> void:
	lv = _lv
	rv = _rv


func get_children() -> Array[ModuleFragment]:
	return [lv, rv]