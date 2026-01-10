@tool
class_name LibraryRegistry
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()
var factories_by_type: Dictionary = {}
var nodes_by_ref: Dictionary = {}
var includes_by_key: Dictionary = {}
var includes_by_scoped_key: Dictionary = {}
var base_path : String = "res://addons/godot_shader_linker_(gsl)/lib/"

func register_type(type_name: String, cls: Variant) -> void:
	var key := type_name.strip_edges()
	if key == "" or cls == null:
		return
	factories_by_type[key] = cls


func _node_ref_key(lib_id: String, node_id: String, version: String) -> String:
	return "%s:%s@%s" % [lib_id.strip_edges(), node_id.strip_edges(), version.strip_edges()]


func register_node(lib_id: String, node_id: String, version: String, cls: Variant, legacy_type_names: Array[String] = []) -> void:
	var lib := lib_id.strip_edges()
	var node := node_id.strip_edges()
	var ver := version.strip_edges()
	if lib == "" or node == "" or ver == "" or cls == null:
		return
	var key := _node_ref_key(lib, node, ver)
	nodes_by_ref[key] = cls
	for legacy in legacy_type_names:
		register_type(String(legacy), cls)


func has_node(lib_id: String, node_id: String, version: String) -> bool:
	return nodes_by_ref.has(_node_ref_key(lib_id, node_id, version))


func create_node(lib_id: String, node_id: String, version: String) -> BaseModule:
	var key := _node_ref_key(lib_id, node_id, version)
	var cls: Variant = nodes_by_ref.get(key, null)
	if cls == null:
		logger.log_error("LibraryRegistry: node not found: %s" % key)
		return null
	var module: BaseModule = cls.new()
	return module


func register_include(lib_id: String, include_key: String, path: String) -> void:
	var lib := lib_id.strip_edges()
	var key := include_key.strip_edges()
	var path_str := path.strip_edges()
	if lib == "" or key == "" or path_str == "":
		return
	var scoped := "%s:%s" % [lib, key]
	includes_by_scoped_key[scoped] = path_str
	if includes_by_key.has(key) and String(includes_by_key[key]) != path_str:
		logger.log_warning("LibraryRegistry: include key collision: %s" % key)
		return
	includes_by_key[key] = path_str


func register_includes(lib_id: String, items: Array) -> void:
	if typeof(items) != TYPE_ARRAY:
		return
	for item in items:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var k := String(item.get("key", ""))
		var p := String(item.get("path", ""))
		register_include(lib_id, k, p)


func get_include(include_key: String) -> String:
	var k := include_key.strip_edges()
	return String(includes_by_key.get(k, ""))

func has_type(type_name: String) -> bool:
	return factories_by_type.has(type_name)

func create(type_name: String) -> BaseModule:
	var cls: Variant = factories_by_type.get(type_name, null)
	if cls == null:
		logger.log_error("LibraryRegistry: type not found: %s" % type_name)
		return null
	var module: BaseModule = cls.new()
	return module


func register_from(init_path: String) -> void:
	var script: Script = load(init_path)
	if script == null:
		logger.log_warning("LibraryRegistry: init not found: %s" % init_path)
		return
	if not script.has_method("register"):
		logger.log_warning("LibraryRegistry: init has no register() method: %s" % init_path)
		return
	# Static register(registry: LibraryRegistry)
	script.call("register", self)
	if script.has_method("register_includes"):
		script.call("register_includes", self)


func register_all() -> void:
	var dir := DirAccess.open(base_path)
	if dir == null:
		logger.log_warning("LibraryRegistry: base_path not found: %s" % base_path)
		return
	var err := dir.list_dir_begin()
	if err != OK:
		logger.log_warning("LibraryRegistry: failed to list dir: %s (err %d)" % [base_path, err])
		return
	while true:
		var name := dir.get_next()
		if name == "":
			break
		if name.begins_with("."):
			continue
		if dir.current_is_dir():
			var init_path := base_path + name + "/init.gd"
			register_from(init_path)
	dir.list_dir_end()

func ensure_default_types() -> void:
	if not factories_by_type.is_empty():
		return

	register_all()
	return


