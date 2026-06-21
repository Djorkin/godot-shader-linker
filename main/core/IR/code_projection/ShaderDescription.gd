@tool
class_name ShaderDescription
extends ProgramDescription

enum Stage {GLOBAL, GEN, VERTEX, FRAGMENT}



var fragment_body: Array[GSLOperation] = []
var vertex_body: Array[GSLOperation] = []


var gen_body: Array[GSLOperation] = []
var fragment_func := OpFunc.new("void", "fragment", [], fragment_body)
var vertex_func := OpFunc.new("void", "vertex", [], vertex_body)


func add_stage_entity(node_entity: NodeEntity, stage: int) -> void:
	match stage:
		Stage.GLOBAL:
			global.append(node_entity)
		Stage.GEN:
			gen_body.append(node_entity)
		Stage.FRAGMENT:
			fragment_body.append(node_entity)
		Stage.VERTEX:
			vertex_body.append(node_entity)
		_:
			return
