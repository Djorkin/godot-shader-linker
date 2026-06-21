@tool
extends GSLSubCollector
class_name DefineSubCollector



func collect(node: NodeShading) -> void:
	for def in node.get_requested_def():
		if code_desc.is_unique_entity(def):
			code_desc.add_global_entity(def)

