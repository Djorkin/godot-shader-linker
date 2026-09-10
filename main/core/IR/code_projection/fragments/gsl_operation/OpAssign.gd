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
