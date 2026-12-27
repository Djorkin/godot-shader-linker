@tool
extends GSLDirective
class_name GLSLRenderMode


enum Mode {
	DEPTH_DRAW_ALWAYS,
	BLEND_MIX,
	DEPTH_PREPASS_ALPHA,
}

var modes: Array[Mode]


func _init(_modes: Array[Mode]) -> void:
	modes = _modes


func convert_into_declaration() -> String:
	var names := PackedStringArray()
	for mode in modes:
		names.append(String(Mode.find_key(mode)).to_lower())
	
	return "render_mode %s;" % ", ".join(names)
