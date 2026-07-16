@tool
class_name OpAssign
extends GSLOperation


var rv: ProgramEntity
var lv: ProgramEntity


func _init(_lv: ProgramEntity, _rv: ProgramEntity) -> void:
	lv = _lv
	rv = _rv
