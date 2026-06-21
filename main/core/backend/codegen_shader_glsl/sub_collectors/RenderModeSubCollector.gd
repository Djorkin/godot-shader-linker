@tool
extends GSLSubCollector
class_name RenderModeSubCollector

var logger := GslLogger.get_logger()


func collect(node: NodeShading) -> void:
	for mode in node.get_requested_render_modes():
		add_render_mode(mode)


func add_render_mode(mode: GLSLRenderMode) -> void:
	mode.name.strip_edges().to_lower()
	
	if code_desc.is_unique_entity(mode):
		code_desc.add_global_entity(mode)
