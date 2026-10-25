@tool
class_name Importer 


var logger: GSLLogger = GSLLogger.get_logger()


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
	return sanitize_data(data)

