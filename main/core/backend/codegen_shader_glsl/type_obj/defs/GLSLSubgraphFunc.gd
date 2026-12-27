@tool
extends GLSLFunc
class_name GLSLSubgraphFunc

var input: InputSocket
var transforms: Array[Callable] = []


func _init(socket: InputSocket) -> void:
	super(socket.type, "eval_%s_%s" % [String(socket.name).to_snake_case(), socket.owner_node_id])
	input = socket


func call_with_(transform: Callable = Callable()) -> RefCall:
	var values: Array[GSLFragment] = []
	# RefCall shares this array. Its arguments become known when the body is built.
	transforms.append(fill_arguments.bind(values, transform))
	return RefCall.new(self, values)


func fill_arguments(sources: Dictionary, values: Array[GSLFragment], transform: Callable) -> void:
	values.clear()
	for key in sources:
		var source: GSLFragment = sources[key]
		values.append(transform.call(key, source) if transform.is_valid() else source)


func build_body(program: GSLProgram, stages: Array[GLSLFunc]) -> void:
	body.frags.clear()
	args.clear()
	substitutions.clear()
	
	for stage in stages:
		body.frags.append_array(program.linearize(stage.body))
	
	body.frags.append(OpReturn.new(input))
	var sources := {}
	var capture := capture_argument.bind(sources)
	
	for statement in body.frags:
		program.walk_operands(statement, capture)
	
	for transform in transforms:
		transform.call(sources)


func capture_argument(source: GSLFragment, sources: Dictionary) -> void:
	var definition: GSLDefinition
	if source is GLSLShared:
		definition = source.variable
	elif source is GLSLBuiltin:
		definition = source
	else:
		return
	
	var key := definition.get_code_name()
	
	if not sources.has(key):
		var arg := DefArgument.new(definition.type, "arg_" + key.to_lower())
		sources[key] = source
		args.append(arg)
		substitutions[source] = arg
	else:
		substitutions[source] = substitutions[sources[key]]
