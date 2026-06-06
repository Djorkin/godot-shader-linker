@tool
extends GSLSubCollector
class_name DefineGSLSubCollector


var unique_defines: Dictionary = {}
var define_block: Array[String] = []


func collect(node: NodeShading) -> void:
	for request in node.get_requested_defines():
		if not ctx.is_bind_active(node, request.bind): continue
		
		add_define(request.define)


func add_define(def: String) -> void:
	if not def:
		return
	
	var key := def.strip_edges()
	if key == "":
		return
	
	if unique_defines.has(key):
		return
	
	unique_defines[key] = true
	define_block.append(key)


func apply(builder: ShaderBuilder) -> void:
	builder.add_defines(define_block)

