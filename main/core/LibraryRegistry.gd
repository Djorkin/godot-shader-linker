@tool
class_name LibraryRegistry
extends RefCounted

var logger: GSLLogger = GSLLogger.get_logger()

var nodes: Dictionary[String, GDScript] = {}
var includes: Dictionary[String, String] = {}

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


func register_node(lib_id: String, node_id: String, script: GDScript, aliases: Array[String] = []) -> void:
	if lib_id.is_empty() or node_id.is_empty() or script == null:
		return
	
	nodes[lib_id + ":" + node_id] = script
	# Blender пока передаёт имя класса.
	for alias in aliases:
		if alias.is_empty() or ":" in alias:
			continue
		
		if nodes.has(alias) and nodes[alias] != script:
			logger.log_error("Ambiguous node alias: %s" % alias)
			continue
		
		nodes[alias] = script


func get_node_script(key: String) -> GDScript:
	var script: GDScript = nodes.get(key.strip_edges())
	
	if script == null:
		logger.log_error("Node not found: %s" % key)
	
	return script


func register_include(lib_id: String, key: String, path: String) -> void:
	if lib_id.is_empty() or key.is_empty() or path.is_empty():
		return
	
	includes[lib_id + ":" + key] = path
	
	if not includes.has(key):
		includes[key] = path
	
	elif includes[key] != path:
		logger.log_warning("Ambiguous include, use lib_id:key for %s" % key)
		includes[key] = ""


func get_include(key: String) -> String:
	var path: String = includes.get(key, "")
	
	if path.is_empty():
		logger.log_error("Include not found: %s" % key)
	
	return path
