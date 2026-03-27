@tool
extends SubCollector
class_name IncludeSubCollector

var logger := GslLogger.get_logger()

var unique_includes: Dictionary = {}
var include_block: Array[String] = []


func get_block() -> Array[String]:
	return include_block


func collect(node: NodeShading) -> void:
	for inc_path in node.get_requested_includes():
		add_include(inc_path)


func add_include(inc_path: String) -> void:
	var abs_path = ProjectSettings.globalize_path(inc_path).to_lower()
	
	if unique_includes.has(abs_path):
		return
	unique_includes[abs_path] = true
	
	include_block.append(inc_path)


func apply(builder: ShaderBuilder) -> void:
	logger.log_debug("include_block: %s" % [str(include_block)])
	builder.add_includes(include_block)


func reset() -> void:
	unique_includes.clear()
	include_block.clear()
