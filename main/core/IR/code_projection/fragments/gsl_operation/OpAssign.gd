@tool
class_name OpAssign
extends GSLOperation


var rv: GSLFragment
var lv: GSLFragment


func _init(_lv: GSLFragment, _rv: GSLFragment) -> void:
	super()
	lv = _lv
	rv = _rv


func get_children() -> Array[GSLFragment]:
	return [lv, rv]


func build_edges(graph: GenericGraph) -> void:
	graph.add_edge(Edge.new(rv.get_id(), get_id()))
	graph.add_edge(Edge.new(get_id(), lv.get_id()))


func convert_into_evaluation() -> String:
	var lhs := lv.convert_into_evaluation()
	var rhs := rv.convert_into_evaluation()
	return "%s = %s" % [lhs, rhs]


func get_dependencies() -> Array[GSLFragment]:
	return [rv]


func set_child(index: int, child: GSLFragment) -> void:
	if index == 0:
		lv = child
	elif index == 1:
		rv = child
	else:
		push_error("Invalid index")
