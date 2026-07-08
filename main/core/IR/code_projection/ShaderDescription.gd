@tool
class_name ShaderDescription
extends ProgramDescription


const GEN: int = 1
const VERTEX: int = 2
const FRAGMENT: int = 3


var fragment_body: Array[GSLOperation] = []
var vertex_body: Array[GSLOperation] = []


var gen_body: Array[GSLOperation] = []
var fragment_func := OpFunc.new("void", "fragment", [], fragment_body)
var vertex_func := OpFunc.new("void", "vertex", [], vertex_body)


func add_stage_entity(node_entity: NodeEntity, stage: int = 0) -> void:
	match stage:
		GLOBAL:
			global.append(node_entity)
		GEN:
			gen_body.append(node_entity)
		FRAGMENT:
			fragment_body.append(node_entity)
		VERTEX:
			vertex_body.append(node_entity)
		_:
			return


func collect_all() -> void:
	collect_part(global)
	collect_part(gen_body)
	collect_part([vertex_func])
	collect_part([fragment_func])
