@tool
class_name TextureBinder
extends RefCounted


var logger: GSLLogger = GSLLogger.get_logger()
var adapter := ResourceUniformAdapter.new()

func bind_and_collect_waiting(material: ShaderMaterial, builder: ShaderBuilder, material_name: String, file_manager: TextureFileManager) -> Dictionary:
	var waiting := {}
	
	if builder == null:
		logger.log_warning("No builder; nothing to bind")
		return waiting
	
	for uniform in builder.resource_uniforms:
		if uniform == null: 
			continue
		
		var uname := uniform.get_code_name()
		if uniform.source_object != null:
			var adapted := adapter.adapt(uniform.source_object)
			if adapted != null and adapted is Texture2D:
				material.set_shader_parameter(uname, adapted)
				continue
			if uniform.source_path.is_empty():
				continue
		
		if uniform.source_path.is_empty(): 
			continue
		
		var res_path := uniform.source_path
		if file_manager != null:
			res_path = file_manager.ensure_texture_path(uniform.source_path, material_name)
		
		if try_bind_texture_from_path(material, uname, res_path):
			continue
		
		# Ждать импорт имеет смысл только для ресурсов проекта (res://).
		if uniform.wait_for_import and res_path.begins_with("res://"):
			waiting[uname] = res_path
	
	return waiting


func try_bind_texture_from_path(material: ShaderMaterial, uname: String, res_path: String) -> bool:
	if not ResourceLoader.exists(res_path):
		return false
	
	var tex := load(res_path) as Texture2D
	if tex == null:
		logger.log_warning("Failed to load Texture2D: %s" % res_path)
		return false
	
	material.set_shader_parameter(uname, tex)
	return true
