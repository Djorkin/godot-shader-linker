@tool
class_name ActionSlot
extends VBoxContainer

signal action_requested(id: StringName, data: Variant)

var button_style_normal: StyleBox = null


class ActionRow:
	var container: Control
	var button: Button
	var id: StringName
	var data: Variant

	func _init(_container: Control, _button: Button, _id: StringName, _data: Variant) -> void:
		container = _container
		button = _button
		id = _id
		data = _data


var rows_by_id: Dictionary[StringName, ActionRow] = {}


func begin_section(title: String) -> void:
	var label := Label.new()
	label.text = title
	add_child(label)


func has_action(id: StringName) -> bool:
	return rows_by_id.has(id)


func remove_action(id: StringName) -> void:
	if not rows_by_id.has(id):
		return
	var row := rows_by_id[id]
	if is_instance_valid(row.container):
		row.container.queue_free()
	rows_by_id.erase(id)


func register_button(id: StringName, text: String, data: Variant = null) -> void:
	if has_action(id):
		return

	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 12)
	margin.add_theme_constant_override(&"margin_right", 12)
	margin.add_theme_constant_override(&"margin_top", 1)
	margin.add_theme_constant_override(&"margin_bottom", 1)

	var btn := Button.new()
	btn.text = text
	button_style_normal = load_style()
	if button_style_normal != null:
		btn.add_theme_stylebox_override(&"normal", button_style_normal)
	btn.pressed.connect(_on_button_pressed.bind(id))

	margin.add_child(btn)
	add_child(margin)

	rows_by_id[id] = ActionRow.new(margin, btn, id, data)


func load_style() -> StyleBox:
	var rel := script_relative_path("button_normal.tres")
	if not rel.is_empty() and ResourceLoader.exists(rel):
		return ResourceLoader.load(rel)
	push_error("Style not found: " + rel)
	return null


func script_relative_path(rel: String) -> String:
	var scr := get_script()
	if scr == null:
		return ""
	var base := String(scr.resource_path).get_base_dir()
	if base.is_empty():
		return ""
	return base.path_join(rel)


func set_button_text(id: StringName, text: String) -> void:
	if not rows_by_id.has(id):
		return
	var row := rows_by_id[id]
	if is_instance_valid(row.button):
		row.button.text = text


func set_data(id: StringName, data: Variant) -> void:
	if not rows_by_id.has(id):
		return
	rows_by_id[id].data = data


func clear_all() -> void:
	for id in rows_by_id.keys():
		remove_action(id)
	rows_by_id.clear()


func _on_button_pressed(id: StringName) -> void:
	if not rows_by_id.has(id):
		return
	var row := rows_by_id[id]
	action_requested.emit(id, row.data)
