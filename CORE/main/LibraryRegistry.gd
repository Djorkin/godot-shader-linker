@tool
class_name LibraryRegistry
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()
var factories_by_type: Dictionary = {}
var nodes_by_ref: Dictionary = {}
var includes_by_key: Dictionary = {}
var includes_by_scoped_key: Dictionary = {}

func register_type(type_name: String, cls: Variant) -> void:
	var key := type_name.strip_edges()
	if key == "" or cls == null:
		return
	factories_by_type[key] = cls


func node_ref_key(lib_id: String, node_id: String, version: String) -> String:
	return "%s:%s@%s" % [lib_id.strip_edges(), node_id.strip_edges(), version.strip_edges()]


func register_node(lib_id: String, node_id: String, version: String, cls: Variant, legacy_type_names: Array[String] = []) -> void:
	var lib := lib_id.strip_edges()
	var node := node_id.strip_edges()
	var ver := version.strip_edges()
	if lib == "" or node == "" or ver == "" or cls == null:
		return
	var key := node_ref_key(lib, node, ver)
	nodes_by_ref[key] = cls
	logger.log_info("LibraryRegistry: node registered lib=%s node=%s ver=%s class=%s legacy=%s" % [
		lib, node, ver, String(cls), str(legacy_type_names)])
	for legacy in legacy_type_names:
		register_type(String(legacy), cls)


func has_node(lib_id: String, node_id: String, version: String) -> bool:
	return nodes_by_ref.has(node_ref_key(lib_id, node_id, version))


func create_node(lib_id: String, node_id: String, version: String) -> BaseModule:
	var key := node_ref_key(lib_id, node_id, version)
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
		var key := String(item.get("key", ""))
		var path := String(item.get("path", ""))
		register_include(lib_id, key, path)


func get_include(include_key: String) -> String:
	var key := include_key.strip_edges()
	return String(includes_by_key.get(key, ""))

func has_type(type_name: String) -> bool:
	return factories_by_type.has(type_name)

func create(type_name: String) -> BaseModule:
	var cls: Variant = factories_by_type.get(type_name, null)
	if cls == null:
		logger.log_error("LibraryRegistry: type not found: %s" % type_name)
		return null
	var module: BaseModule = cls.new()
	return module
