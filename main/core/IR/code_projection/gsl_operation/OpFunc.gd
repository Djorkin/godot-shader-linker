@tool 
extends GSLOperation
class_name OpFunc



var out_type: String
var name: String 
var args: Array[RefSource]
var body: Array[GSLOperation]
var out: Array[RefSource] 


func _init(
		_out_type: String, 
		_name: String, 
		_args: Array[RefSource] = [], 
		_body: Array[GSLOperation] = [],
		_out: Array[RefSource] = []
		) -> void:
	out_type = _out_type
	name = _name
	args = _args
	body = _body
	out = _out
