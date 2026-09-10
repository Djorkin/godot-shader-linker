@tool
class_name Importer 


var json_dir_path := "user://gsl_logs"
var json_debug_enabled: bool = false
var logger: GslLogger = GslLogger.get_logger()


func sanitize_data(data: Dictionary) -> Dictionary:
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	if not data.has("nodes") or typeof(data["nodes"]) != TYPE_ARRAY:
		return {}
	if not data.has("links") or typeof(data["links"]) != TYPE_ARRAY:
		return {}
	
	var out := data.duplicate(true)
	
	# Sanitize node params values
	for i in range(out["nodes"].size()):
		var node_dict = out["nodes"][i]
		if typeof(node_dict) != TYPE_DICTIONARY:
			continue
		if not node_dict.has("params") or typeof(node_dict["params"]) != TYPE_DICTIONARY:
			continue
		var params: Dictionary = node_dict["params"]
		for k in params.keys():
			params[k] = sanitize_param_value(params[k])
		node_dict["params"] = params
		out["nodes"][i] = node_dict
	
	return out

func sanitize_param_value(val):
	match typeof(val):
		TYPE_ARRAY:
			if val.size() == 3 and array_is_numeric(val):
				return Vector3(val[0], val[1], val[2])
			elif val.size() == 4 and array_is_numeric(val):
				return Vector4(val[0], val[1], val[2], val[3])
			return val
		TYPE_FLOAT:
			if int(val) == val:
				return int(val)
			return val
		_:
			return val

func array_is_numeric(arr: Array) -> bool:
	for e in arr:
		if typeof(e) not in [TYPE_FLOAT, TYPE_INT]:
			return false
	return true


func data_transfer(data: Dictionary) -> Dictionary:
	var cleaned_data : Dictionary = sanitize_data(data)
	
	if json_debug_enabled:
		save_json(cleaned_data, json_dir_path)
	
	return cleaned_data


#region JSON debug

func set_json_dir_path(path: String) -> void:
	var cleaned := path.strip_edges()
	if cleaned.is_empty():
		logger.log_debug("JSON debug path is empty. Keeping previous: " + json_dir_path)
		return
	if not (cleaned.begins_with("user://") or cleaned.begins_with("res://")):
		logger.log_warning("JSON debug path must start with user:// or res:// (got: %s)" % cleaned)
		return
	if cleaned.ends_with("/"):
		cleaned = cleaned.left(cleaned.length() - 1)
	json_dir_path = cleaned
	logger.log_success("JSON debug path set to: " + json_dir_path)


func set_json_debug_enabled(enabled: bool) -> void:
	json_debug_enabled = enabled
	logger.log_debug("JSON debug enabled: " + str(json_debug_enabled))

func save_json(data: Dictionary, dir_path: String) -> void:
	var material_name := "material"
	if data.has("material") and typeof(data["material"]) == TYPE_STRING:
		material_name = data["material"]
	# Sanitize file name
	var file_name := material_name.to_lower().replace(" ", "_") + ".json"
	var full_path := dir_path + "/" + file_name
	
	# Ensure directory exists (create if needed)
	var abs_dir := ProjectSettings.globalize_path(dir_path)
	if not DirAccess.dir_exists_absolute(abs_dir):
		var err := DirAccess.make_dir_recursive_absolute(abs_dir)
		if err != OK:
			logger.log_error("Failed to create json_exp folder (code %d)" % err)
			return
	
	if FileAccess.file_exists(full_path):
		var rem_err := DirAccess.remove_absolute(full_path)
		if rem_err != OK:
			logger.log_warning("Failed to remove old JSON: %s" % full_path)
	
	var json_text: String
	if data.has("material") and data.has("nodes") and data.has("links"):
		var nodes_str := JSON.stringify(data["nodes"], "\t")
		var links_str := JSON.stringify(data["links"], "\t")
		json_text = "{\n\t\"material\": \"%s\",\n\t\"nodes\": %s,\n\t\"links\": %s\n}" % [data["material"], nodes_str, links_str]
	else:
		json_text = JSON.stringify(data, "\t")
	
	var file := FileAccess.open(full_path, FileAccess.WRITE)
	if file:
		file.store_string(json_text)
		file.close()
		logger.log_success("JSON saved: " + full_path)
	else:
		logger.log_error("Failed to open file for writing: %s" % full_path)

#endregion JSON debug
