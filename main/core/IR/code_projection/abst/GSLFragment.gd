@tool
@abstract
class_name GSLFragment
extends Vertex

var owner_node_id: String = ""


func set_owner_node_id(node_id: String) -> void:
	owner_node_id = node_id

func build_edges(graph: GenericGraph) -> void:
	# Переопределяемый метод для построения рёбер в локальном графе
	pass

## Hook called during recursive traversal of fragment trees. (e.g., GSLOperation)
func recurse(refunc: Callable) -> void:
	refunc.call(self)
