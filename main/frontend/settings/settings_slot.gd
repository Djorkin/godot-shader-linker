@tool
class_name SettingsSlot
extends GridContainer


signal setting_changed(id: StringName, value: Variant)

const LABEL_MIN_WIDTH := 300.0


enum SettingType {TOGGLE, PATH}


class SettingRow:
	var label: Label
	var input: Control
	var type: SettingType

	func _init(_label: Label, _input: Control, _type: SettingType):
		label = _label
		input = _input
		type = _type


var rows_by_id: Dictionary[StringName, SettingRow] = {}


func begin_section(title: String) -> void:
	var header := Label.new()
	header.custom_minimum_size.x = LABEL_MIN_WIDTH
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.text = title
	
	var filler := Control.new()
	filler.mouse_filter = Control.MOUSE_FILTER_IGNORE
	filler.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	add_child(header)
	add_child(filler)


func has_setting(id: StringName) -> bool:
	return rows_by_id.has(id)


func remove_setting(id: StringName) -> void:
	if not rows_by_id.has(id):
		return
	
	var row := rows_by_id[id]
	
	if is_instance_valid(row.label):
		row.label.queue_free()
	
	if is_instance_valid(row.input):
		row.input.queue_free()
	
	rows_by_id.erase(id)


func create_label(text: String) -> Label:
	var label := Label.new()
	label.custom_minimum_size.x = LABEL_MIN_WIDTH
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = text
	return label


func add_row(id: StringName, row: SettingRow) -> void:
	add_child(row.label)
	add_child(row.input)
	rows_by_id[id] = row


func register_toggle(id: StringName, label_text: String, initial: bool = false) -> void:
	if has_setting(id):
		return
	
	var label := create_label(label_text)
	
	var checkbox := CheckBox.new()
	checkbox.button_pressed = initial
	checkbox.toggled.connect(_on_toggle_changed.bind(id))

	add_row(id, SettingRow.new(label, checkbox, SettingType.TOGGLE))


func register_path(id: StringName, label_text: String, placeholder := "", initial := "") -> void:
	if has_setting(id):
		return
	
	var label := create_label(label_text)
	
	var edit := LineEdit.new()
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.placeholder_text = placeholder
	edit.text = initial
	edit.emoji_menu_enabled = false
	edit.text_changed.connect(_on_path_changed.bind(id))
	
	add_row(id, SettingRow.new(label, edit, SettingType.PATH))


func set_value(id: StringName, value: Variant) -> void:
	if not rows_by_id.has(id):
		return
	
	var row := rows_by_id[id]
	
	match row.type:
	
		SettingType.TOGGLE:
			(row.input as CheckBox).button_pressed = bool(value)
	
		SettingType.PATH:
			(row.input as LineEdit).text = str(value)


func clear_all() -> void:
	for row in rows_by_id.values():
		if is_instance_valid(row.label):
			row.label.queue_free()
	
		if is_instance_valid(row.input):
			row.input.queue_free()
	
	rows_by_id.clear()


func _on_toggle_changed(value: bool, id: StringName) -> void:
	setting_changed.emit(id, value)


func _on_path_changed(value: String, id: StringName) -> void:
	setting_changed.emit(id, value)
