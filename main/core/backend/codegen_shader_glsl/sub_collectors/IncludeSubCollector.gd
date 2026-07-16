@tool
extends GSLSubCollector
class_name IncludeSubCollector

var logger := GslLogger.get_logger()


func collect(node: NodeShading) -> void:
	for inc_path in node.get_requested_includes():
		add_include(inc_path)


func add_include(inc_path: GLSLInc) -> void:
	var abs_path = ProjectSettings.globalize_path(inc_path.path).to_lower()
	var inc := GLSLInc.new(abs_path)
	
	if code_desc.is_unique_entity(inc):
		code_desc.add(inc, GLSLStruct.SECTION.INC)
