@tool
class_name Edge
extends RefCounted

var source_id: String
var target_id: String
var id: String = "" # на текущий момент не обязательный параметр



func _init(_source_id: String = "", _target_id: String = "") -> void:
	source_id = _source_id
	target_id = _target_id
	id = generate_uuid()


func get_id() -> String:
	return id

# С очень маленькой вероятностью может создать коллизию
# TODO: Перейти на более детерминированный подход
func generate_uuid() -> String:
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	return "%08x" % rng.randi()
