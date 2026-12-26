@tool
extends GSLBlock
class_name StageBlock

var stage_func: GLSLFunc
var unique := {}


func _init(stage: StringName) -> void:
	stage_func = GLSLFunc.new(GSLDefinition.Type.VOID, stage)


func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		
		if frag is GLSLFunc and frag.name == stage_func.name:
			var body := program.linearize(frag.body)
			stage_func.body.frags.append_array(body)
			
			for f in body:
				program.walk_operands(f, capture_local)
	
	if stage_func.name == &"fragment" or not stage_func.body.frags.is_empty():
		add_evaluation(stage_func)


func capture_local(frag: GSLFragment) -> void:
	if frag is GSLLocalVar:
		var key: String = "%s:%s" % [frag.name, frag.owner_node_id]
		if not unique.has(key):
			unique[key] = true
			stage_func.add_declaration(frag)


func format_evaluation(frag: GSLFragment) -> String:
	return function_code(frag as GLSLFunc)


func function_code(function: GLSLFunc) -> String:
	var parameters := PackedStringArray()
	var lines := PackedStringArray()
	
	for arg in function.args:
		parameters.append(program.resolve(arg).convert_into_declaration())
	
	for declaration in function.declarations:
		lines.append(program.resolve(declaration).convert_into_declaration())
	
	for f in program.linearize(function.body):
		lines.append(expression(f))
	
	return function.format_definition(parameters, lines)
