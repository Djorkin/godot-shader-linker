@tool
class_name ShaderSaver
extends RefCounted

var logger: GSLLogger = GSLLogger.get_logger()

enum SaveMode { NONE, SHADER, MATERIAL }
var save_mode: SaveMode = SaveMode.NONE

var texture_dir: String = "res://GSL_Textures"
var texture_copy_policy: String = "copy_if_outside"

var file_manager: TextureFileManager = TextureFileManager.new()
var binder: TextureBinder = TextureBinder.new()
var watcher: ImportWatcher = ImportWatcher.new()

var waiting_uniform_textures: Dictionary = {}
var waiting_material: ShaderMaterial = null
var waiting_material_path: String = ""
var current_material_name: String = ""


func set_tex_path(path: String) -> void:
	texture_dir = path
	if file_manager != null:
		file_manager.texture_dir = path


func set_texture_copy_policy(value: String) -> void:
	texture_copy_policy = value
	if file_manager != null:
		file_manager.texture_copy_policy = value


func set_save_mode(mode: int) -> void:
	save_mode = mode


func save_shader_file(path: String, builder: ShaderBuilder) -> void:
	var shader: Shader
	if ResourceLoader.exists(path):
		shader = load(path) as Shader
		if shader == null:
			logger.log_error("File exists but is not a Shader: %s" % path)
			return
	else:
		shader = Shader.new()
		shader.take_over_path(path)
	
	shader.code = builder.get_code()
	var err := ResourceSaver.save(shader, path, ResourceSaver.FLAG_REPLACE_SUBRESOURCE_PATHS)
	handle_save_result(err, path, "Shader")


func save_material_file(path: String, builder: ShaderBuilder) -> void:
	var material: ShaderMaterial
	if ResourceLoader.exists(path):
		material = load(path) as ShaderMaterial
		if material == null:
			logger.log_error("File exists but is not a ShaderMaterial: %s" % path)
			return
	else:
		material = create_material(builder)
		material.take_over_path(path)
	
	if material.shader == null:
		material.shader = Shader.new()
	
	material.shader.code = builder.get_code()
	current_material_name = path.get_file().get_basename()
	
	# Пытаемся сразу забиндить все, что уже доступно
	waiting_uniform_textures.clear()
	file_manager.texture_dir = texture_dir
	file_manager.texture_copy_policy = texture_copy_policy
	waiting_uniform_textures = binder.bind_and_collect_waiting(material, builder, current_material_name, file_manager)
	
	var err := ResourceSaver.save(material, path, ResourceSaver.FLAG_REPLACE_SUBRESOURCE_PATHS)
	handle_save_result(err, path, "Material")
	
	# Если есть незагруженные текстуры, подписываемся и дозаписываем позже	
	if not waiting_uniform_textures.is_empty():
		waiting_material = material
		waiting_material_path = path
		watcher.connect_to_fs(Callable(self, "finalize_waiting_if_ready"))
		watcher.request_scan()
	else:
		current_material_name = ""


func create_material(builder: ShaderBuilder) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = builder.get_code()
	material.shader = shader
	return material


func finalize_waiting_if_ready() -> void:
	if waiting_uniform_textures.is_empty():
		cleanup_waiting()
		return
	
	resolve_waiting_textures()
	
	if waiting_uniform_textures.is_empty():
		save_waiting_material()
		cleanup_waiting()


func resolve_waiting_textures() -> void:
	var resolved: Array[String] = []
	
	for uname in waiting_uniform_textures.keys():
		if try_resolve_texture(uname):
			resolved.append(uname)
	
	for uname in resolved:
		waiting_uniform_textures.erase(uname)


func try_resolve_texture(uname: String) -> bool:
	var res_path := str(waiting_uniform_textures.get(uname, ""))
	if res_path.is_empty():
		return false
	if not ResourceLoader.exists(res_path):
		return false
	
	var tex := load(res_path) as Texture2D
	if tex == null:
		return false
	
	if not is_instance_valid(waiting_material):
		return false
	
	waiting_material.set_shader_parameter(uname, tex)
	return true


func save_waiting_material() -> void:
	if waiting_material_path.is_empty():
		return
	
	var err := ResourceSaver.save(waiting_material, waiting_material_path, ResourceSaver.FLAG_REPLACE_SUBRESOURCE_PATHS)
	handle_save_result(err, waiting_material_path, "Material (textures updated)")


func cleanup_waiting() -> void:
	waiting_uniform_textures.clear()
	waiting_material = null
	waiting_material_path = ""
	watcher.disconnect_from_fs()


func handle_save_result(error: Error, path: String, type: String) -> void:
	match error:
		OK:
			logger.log_success("%s saved: %s" % [type, path])
			var fs := EditorInterface.get_resource_filesystem()
			if fs != null:
				fs.scan()
		_:
			logger.log_error("Save error %s (code %d)" % [type, error])
