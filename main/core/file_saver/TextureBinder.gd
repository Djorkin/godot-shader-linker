@tool
class_name TextureBinder
extends RefCounted

# Отвечает только за биндинг текстур в ShaderMaterial

var logger: GslLogger = GslLogger.get_logger()


func bind_and_collect_waiting(
	material: ShaderMaterial,
	builder: ShaderBuilder,
	material_name: String,
	file_manager: TextureFileManager
) -> Dictionary:
	var waiting: Dictionary = {}

	if builder == null:
		logger.log_warning("No builder; nothing to bind")
		return waiting

	bind_path_textures(material, builder, material_name, file_manager, waiting)
	bind_object_textures(material, builder)

	return waiting


func bind_path_textures(
	material: ShaderMaterial,
	builder: ShaderBuilder,
	material_name: String,
	file_manager: TextureFileManager,
	waiting: Dictionary
) -> void:
	if builder.uniform_resources == null:
		return

	for uname in builder.uniform_resources.keys():
		var raw_path := str(builder.uniform_resources[uname])
		var res_path := raw_path
		if file_manager != null:
			res_path = file_manager.ensure_texture_path(raw_path, material_name)

		if try_bind_texture_from_path(material, uname, res_path):
			continue
		# Ждать импорт имеет смысл только для ресурсов проекта (res://).
		if res_path.begins_with("res://"):
			waiting[uname] = res_path
		else:
			logger.log_warning("Texture is not eligible for import-wait: %s" % res_path)


func try_bind_texture_from_path(material: ShaderMaterial, uname: String, res_path: String) -> bool:
	if not ResourceLoader.exists(res_path):
		return false

	var tex := load(res_path) as Texture2D
	if tex == null:
		logger.log_warning("Failed to load Texture2D: %s" % res_path)
		return false

	material.set_shader_parameter(uname, tex)
	return true


func bind_object_textures(material: ShaderMaterial, builder: ShaderBuilder) -> void:
	if builder.uniform_object_resources == null:
		return

	for oname in builder.uniform_object_resources.keys():
		var res: Resource = builder.uniform_object_resources[oname]
		if res != null and res is Texture2D:
			material.set_shader_parameter(oname, res)
