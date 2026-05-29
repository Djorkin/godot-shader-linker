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


func bind_to_socket(output_socket_index: int, input_socket_index: int, active: bool = true) -> GLSLCodeTemplate:
	bind = SocketBind.new(output_socket_index, input_socket_index, active)
	return self
