@tool
@abstract
class_name GSLFragment
extends Vertex

var owner_node_id: String = ""

func set_owner_node_id(node_id: String) -> void:
	owner_node_id = node_id


func get_children() -> Array[GSLFragment]:
	# Переопределяемый метод для получения дочерних фрагментов
	return []


func with_children(children: Array[GSLFragment]) -> GSLFragment:
	# Переопределяемый метод для создания нового фрагмента с новыми дочерними элементами
	return self


func recurse(refunc: Callable) -> void:
	refunc.call(self)
	
	for child in get_children():
		child.recurse(refunc)


func convert_into_declaration() -> String:
	# Переопределяемый метод для конвертации фрагмента в кодовую строку
	return "null %s %s" % [get_script().get_global_name(), get_id()]


func convert_into_evaluation() -> String:
	# Переопределяемый метод для конвертации фрагмента в кодовую строку
	return "null %s %s" % [get_script().get_global_name(), get_id()]


func get_dependencies() -> Array[GSLFragment]:
	return []


func normalize_key(name: String) -> String:
	return name.to_lower().replace(" ", "_")


func copy_identity_to(frag: GSLFragment) -> GSLFragment:
	frag.set_id(get_id())
	frag.set_owner_node_id(owner_node_id)
	return frag