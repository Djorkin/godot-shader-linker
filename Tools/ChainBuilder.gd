@tool
class_name ChainBuilder

var linker_inst: Linker = Linker.new()
var collector_inst: Collector = Collector.new()
var builder_inst: ShaderBuilder = ShaderBuilder.new()
var logger: GslLogger = GslLogger.get_logger()
var nodes: Dictionary = {} # uid -> BaseModule


func clear() -> void:
	builder_inst = ShaderBuilder.new()
	nodes.clear()


func add_module(module: BaseModule, params: Dictionary = {}) -> String:
	if module == null:
		logger.log_error("add_module: module is null")
		return ""
	var uid := String(module.unique_id)
	apply_params(module, params)
	nodes[uid] = module
	return uid

func apply_params(module: BaseModule, params: Dictionary) -> void:
	for pname in params.keys():
		if module.has_method("set_%s" % pname):
			module.call("set_%s" % pname, params[pname])
		elif pname in module.get_uniform_definitions():
			module.set_uniform_override(pname, params[pname])
		else:
			logger.log_warning("ChainBuilder: parameter '%s' not found in module %s" % [pname, module.module_name])


func set_param(node_id: String, name, value) -> void:
	var module: BaseModule = nodes.get(node_id, null)
	if module == null:
		logger.log_error("set_param: node not found %s" % node_id)
		return
	var pname := ""
	match typeof(name):
		TYPE_INT:
			if module.has_method("param_name"):
				pname = String(module.param_name(int(name)))
			else:
				logger.log_error("set_param: module %s doesn't support enum parameters" % node_id)
				return
		_:
			pname = String(name)

	# Контрактный путь: либо метод set_<name>, либо uniform override
	if module.has_method("set_%s" % pname):
		module.call("set_%s" % pname, value)
		return

	var udefs = module.get_uniform_definitions()
	if udefs.has(pname):
		module.set_uniform_override(pname, value)
		return
	var lname = pname.to_lower()
	if udefs.has(lname):
		module.set_uniform_override(lname, value)
		return
	logger.log_warning("set_param: parameter '%s' not found on %s" % [pname, module.module_name])


# Линковка по enum сокетам (enum — это int)
func link(from_id: String, from_socket: int, to_id: String, to_socket: int) -> void:
	var from_module: BaseModule = nodes.get(from_id, null)
	var to_module: BaseModule = nodes.get(to_id, null)
	if from_module == null or to_module == null:
		logger.log_error("link: node not found (%s -> %s)" % [from_id, to_id])
		return
	linker_inst.link_modules(from_module, from_socket, to_module, to_socket)


func build(shader_type: String = "spatial") -> ShaderBuilder:
	builder_inst = ShaderBuilder.new()
	collector_inst.registered_modules.clear()
	for mod in nodes.values():
		collector_inst.register_module(mod)
	collector_inst.configure(builder_inst, shader_type)
	return builder_inst


func get_module(id: String) -> BaseModule:
	return nodes.get(id, null)


func get_active_modules() -> Array[BaseModule]:
	var out: Array[BaseModule] = []
	for v in nodes.values():
		if v is BaseModule:
			out.append(v)
	return out


# helpers
func has_property(obj: Object, name: String) -> bool:
	for p in obj.get_property_list():
		if p.name == name:
			return true
	return false
