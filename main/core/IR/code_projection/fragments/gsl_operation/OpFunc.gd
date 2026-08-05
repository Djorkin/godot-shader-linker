@tool 
extends GSLOperation
class_name OpFunc



var out_type: String
var name: String 
var args: Array[ModuleFragment]
var body: Array[ModuleFragment]
var ret: ModuleFragment


func _init(
		_out_type: String, 
		_name: String, 
		_args: Array[ModuleFragment] = [], 
		_body: Array[ModuleFragment] = [],
		_ret: ModuleFragment = null
		) -> void:
	out_type = _out_type
	name = _name
	args = _args
	body = _body
	ret = _ret


func get_children() -> Array[ModuleFragment]:
	var result := []
	
	result.append_array(args)
	
	if ret:
		result.append(ret)
	
	result.append_array(body)
	
	return result