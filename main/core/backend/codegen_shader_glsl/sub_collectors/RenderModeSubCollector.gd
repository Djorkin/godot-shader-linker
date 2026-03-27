@tool
extends SubCollector
class_name RenderModeSubCollector

var logger := GslLogger.get_logger()

var unique_render_modes: Dictionary = {}
var render_mode_block: Array[String] = []


func get_block() -> Array[String]:
	return render_mode_block


func collect(node: NodeShading) -> void:
	for mode in node.get_requested_render_modes():
		add_render_mode(mode)


func add_render_mode(mode: String) -> void:
	if not mode:
		return
	
	var key := mode.strip_edges().to_lower()
	if key == "":
		return
	if unique_render_modes.has(key):
		return
	
	unique_render_modes[key] = true
	render_mode_block.append(mode.strip_edges())


func apply(builder: ShaderBuilder) -> void:
	logger.log_debug("render_mode_block: %s" % [str(render_mode_block)])
	builder.add_render_modes(render_mode_block)


func reset() -> void:
	unique_render_modes.clear()
	render_mode_block.clear()
