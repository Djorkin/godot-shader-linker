@tool 
extends GSLOperation
class_name OpFunc



var out_type: String
var name: String 
var args: Array[GSLFragment]
var body: Array[GSLFragment]


func _init(
		_out_type: String, 
		_name: String, 
		_args: Array[GSLFragment] = [], 
		_body: Array[GSLFragment] = [],
		) -> void:
	out_type = _out_type
	name = _name
	args = _args
	body = _body


func get_children() -> Array[GSLFragment]:
	var result := []
	
	result.append_array(args)
	
	result.append_array(body)
	
	return result