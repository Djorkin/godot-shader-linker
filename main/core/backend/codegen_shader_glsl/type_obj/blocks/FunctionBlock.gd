@tool
extends GSLBlock
class_name FunctionBlock

var pending: Dictionary[StringName, GLSLFunc] = {}


func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		if frag is not GLSLFunc or frag.name in [&"vertex", &"fragment"]:
			continue
		
		if pending.has(frag.name):
			var previous := pending[frag.name]
			
			if previous != frag and function_code(previous) != function_code(frag):
				GSLLogger.get_logger().log_error("Conflicting function definitions for %s" % frag.name)
			continue
		
		pending[frag.name] = frag
	
	for function in pending.values():
		capture_function(function)


func capture_function(frag: GSLFragment) -> void:
	if frag is not GLSLFunc or not pending.has(frag.name):
		return
	
	var function := pending[frag.name]
	pending.erase(frag.name)
	
	for statement in program.linearize(function.body):
		program.walk_operands(statement, capture_function)
	
	add_evaluation(function)


func format_evaluation(frag: GSLFragment) -> String:
	return function_code(frag as GLSLFunc)


func function_code(function: GLSLFunc) -> String:
	var parameters := PackedStringArray()
	var lines := PackedStringArray()
	var declarations: Dictionary[String, bool] = {}
	var body := program.linearize(function.body)
	
	for arg in function.args:
		parameters.append(program.resolve(arg).convert_into_declaration())
	
	for declaration in function.declarations:
		declarations[program.resolve(declaration).convert_into_declaration()] = true
	
	var collect := capture_local.bind(declarations)
	
	for statement in body:
		program.walk_operands(statement, collect)
	
	for declaration in declarations:
		lines.append(declaration)
	
	for statement in body:
		lines.append(expression(statement, function.substitutions))
	
	return function.format_definition(parameters, lines)


func capture_local(frag: GSLFragment, declarations: Dictionary[String, bool]) -> void:
	if frag is GSLLocalVar:
		declarations[frag.convert_into_declaration()] = true
