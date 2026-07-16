@tool 
extends GSLOperation
class_name OpFunc



var out_type: String
var name: String 
var args: Array[ProgramEntity]
var body: Array[GSLOperation]
var out: Array[ProgramEntity] 


func _init(
		_out_type: String, 
		_name: String, 
		_args: Array[ProgramEntity] = [], 
		_body: Array[GSLOperation] = [],
		_out: Array[ProgramEntity] = []
		) -> void:
	out_type = _out_type
	name = _name
	args = _args
	body = _body
	out = _out
