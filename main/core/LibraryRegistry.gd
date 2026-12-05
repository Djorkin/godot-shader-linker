@tool
class_name LibraryRegistry
extends RefCounted

var logger: GSLLogger = GSLLogger.get_logger()
var factories_by_type: Dictionary = {}
var nodes_by_ref: Dictionary = {}
var includes_by_key: Dictionary = {}
var includes_by_scoped_key: Dictionary = {}

var loaded: bool = false


func load_libraries(base_dir: String = "res://addons/godot_shader_linker_(gsl)/lib") -> void:
	if loaded:
		return
	register_all_libs(base_dir)
	loaded = true


func register_all_libs(base_dir: String) -> void:
	var dir := DirAccess.open(base_dir)
	
	if dir == null:
		logger.log_warning("LibraryRegistry: cannot open lib dir: %s" % base_dir)
		return
	
	dir.list_dir_begin()
	
	while true:
		var name := dir.get_next()
		if name == "":
			break
		
		if name.begins_with("."): 
			continue
		if not dir.current_is_dir(): 
			continue
		
		var init_path := base_dir.rstrip("/") + "/" + name + "/init.gd"
		
		if ResourceLoader.exists(init_path):
			register_lib_init(init_path)
	
	dir.list_dir_end()


func register_lib_init(init_path: String) -> void:
	var init_script = load(init_path)
	
	if init_script == null:
		logger.log_warning("LibraryRegistry: failed to load init: %s" % init_path)
		return
	
	if init_script.has_method("register_includes"):
		init_script.call("register_includes", self)
	
	if init_script.has_method("register"):
		init_script.call("register", self)


func register_type(type_name: String, cls: Variant) -> void:
	var key := type_name.strip_edges()
	
	if key == "" or cls == null:
		return
	
	factories_by_type[key] = cls


func node_ref_key(lib_id: String, node_id: String) -> String:
	var lib := lib_id.strip_edges()
	var node := node_id.strip_edges()
	
	return "%s:%s" % [lib, node]


func register_node(lib_id: String, node_id: String, cls: Variant, legacy_type_names: Array[String] = []) -> void:
	var lib := lib_id.strip_edges()
	var node := node_id.strip_edges()
	
	if lib == "" or node == "" or cls == null:
		return
	
	var key := node_ref_key(lib, node)
	nodes_by_ref[key] = cls
	
	logger.log_success("Registered node: %s" % key)
	
	# Register legacy type names for backward compatibility (TODO: Remove this when all legacy nodes are updated)
	for legacy in legacy_type_names:
		register_type(String(legacy), cls)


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
	var inc: String = includes_by_key.get(key, "")
	if inc == "":
		logger.log_error("include not found: %s" % [key])
	
	return inc


func has_node(lib_id: String, node_id: String) -> bool:
	return nodes_by_ref.has(node_ref_key(lib_id, node_id))


func create_node(lib_id: String, node_id: String, params: Dictionary = {}) -> GSLNode:
	var key := node_ref_key(lib_id, node_id)
	var cls: Variant = nodes_by_ref.get(key, null)
	
	if cls == null:
		logger.log_error("LibraryRegistry: node not found: %s" % key)
		return null
	
	return instantiate_node(cls, params)

# TODO: Complete the new transport contract on the Blender side.
# The Blender exporter still sends the legacy "class" field instead of
# the "lib_id" and "node_id" fields required by the new registry
func create_legacy_node(type_name: String, params: Dictionary = {}) -> GSLNode:
	var key := type_name.strip_edges()
	var cls: Variant = factories_by_type.get(key, null)
	
	if cls == null:
		logger.log_error("legacy node not found: %s" % key)
		return null
	
	return instantiate_node(cls, params)


func instantiate_node(node_script: Variant, params: Dictionary) -> GSLNode:
	var node: GSLNode = node_script.new()
	var node_selector := node.select()
	
	if node_selector == null:
		return node
	
	var variant_script := node_selector.resolve(params)
	if variant_script == null:
		logger.log_error("LibraryRegistry: no variant for selector %s" % node_selector.key)
		return null
	
	if variant_script != node_script:
		node = variant_script.new()
	
	node.node_selector = node_selector
	
	return node
