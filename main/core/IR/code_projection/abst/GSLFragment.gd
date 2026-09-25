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


## Hook called during recursive traversal of fragment trees
func recurse(refunc: Callable) -> void:
	refunc.call(self)


func convert_into_declaration() -> String:
	# Переопределяемый метод для конвертации фрагмента в кодовую строку
	return "null %s %s" % [get_script().get_global_name(), get_id()]


func convert_into_evaluation() -> String:
	# Переопределяемый метод для конвертации фрагмента в кодовую строку
	return "null %s %s" % [get_script().get_global_name(), get_id()]


func get_dependencies() -> Array[GSLFragment]:
	return []
