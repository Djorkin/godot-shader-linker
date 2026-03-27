@tool
extends RefCounted
class_name GLSLCodeTemplate


enum Stage {FUNCTIONS, VERTEX, FRAGMENT}

const STAGE_TO_STR := {
	Stage.FUNCTIONS: "functions",
	Stage.VERTEX: "vertex",
	Stage.FRAGMENT: "fragment"}


var stage: int
var template: String
var output_socket_index: int
var input_socket_index: int
var active: bool

func _init(_stage: Stage = Stage.FRAGMENT, 
	_output_socket_index: int = -1,
	_input_socket_index = -1, 
	_active : bool = true, 
	_template: String = "") -> void:
	
	stage = _stage
	template = _template
	output_socket_index = _output_socket_index
	input_socket_index = _input_socket_index
	active = _active


func get_stage_name() -> String:
	return Stage.get(stage,"")
