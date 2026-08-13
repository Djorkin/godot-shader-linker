@tool
class_name ModuleSetting


enum Type { TOGGLE, PATH }

var id: StringName
var type: Type
var label: String
var placeholder: String
var initial_state: Variant

func _init(_id: StringName, _type: Type, _label: String, _initial_state: Variant = null, _placeholder: String = "" ) -> void:
	id = _id
	label = _label
	type = _type
	initial_state = _initial_state
	placeholder = _placeholder


static func setting_toggle(id: StringName, label_text: String, initial_state: bool = false) -> ModuleSetting:
	return ModuleSetting.new(id, ModuleSetting.Type.TOGGLE, label_text, initial_state)

static func setting_path(id: StringName, label_text: String, initial :String = "", placeholder: String = "") -> ModuleSetting:
	return ModuleSetting.new(id, ModuleSetting.Type.PATH, label_text, initial, placeholder)
