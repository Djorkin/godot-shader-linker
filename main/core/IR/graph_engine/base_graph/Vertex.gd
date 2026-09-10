@tool
class_name Vertex
extends RefCounted

var id: String = ""


func _init() -> void:
	id = generate_uuid()


func get_id() -> String:
	return id


# С очень маленькой вероятностью может создать коллизию
# TODO: Перейти на более детерминированный подход
func generate_uuid() -> String:
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	return "%08x" % rng.randi()
