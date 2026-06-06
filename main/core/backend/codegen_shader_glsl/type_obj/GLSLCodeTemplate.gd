@tool
extends RefCounted
class_name GLSLCodeTemplate

enum Stage {FUNCTIONS, VERTEX, FRAGMENT}


const STAGE_TO_STR := {
	Stage.FUNCTIONS: "functions",
	Stage.VERTEX: "vertex",
	Stage.FRAGMENT: "fragment"
}

var stage: int
var template: String
var bind: SocketBind


func _init(_stage: Stage = Stage.FRAGMENT, _template: String = "") -> void:
	stage = _stage
	template = _template


func get_stage_name() -> String:
	return Stage.get(stage, "")


func bind_to_socket(
		input_socket_index: int = SocketBind.ANY_SOCKET,
		is_input_active: bool = true,
		output_socket_index: int = SocketBind.ANY_SOCKET,
		is_output_active: bool = true
		) -> GLSLCodeTemplate:
	
	bind = SocketBind.new()
	
	bind.input_socket_index = input_socket_index
	bind.input_active = is_input_active
	
	bind.output_socket_index = output_socket_index
	bind.output_active = is_output_active
	
	return self
