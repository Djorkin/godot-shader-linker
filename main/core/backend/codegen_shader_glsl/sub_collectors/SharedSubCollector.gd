@tool
extends SubCollector
class_name SharedSubCollector


var SV_inst: SharedVaryings = SharedVaryings.new()

var unique_shared_vars: Dictionary = {}

#func configure_shared_varyings(builder: ShaderBuilder, graph: Graph, nodes: Array[NodeShading]) -> void:
	#var requested_vars: Array = []
	#for node in nodes:
		#var arr = node.get_required_shared_varyings()
		#if arr.size() > 0:
			#requested_vars.append_array(arr)
		#
		#var rules: Dictionary = node.get_specific_rules()
		#var varyings_by_output: Dictionary = rules.get("shared_varyings_by_output", {})
		#for output_name in varyings_by_output:
			#var output_index: int = get_output_socket_index(node, String(output_name))
			#if output_index == -1:
				#continue
			#if not is_output_active(graph, node, output_index):
				#continue
			#var per_output: Array = varyings_by_output[output_name]
			#if per_output.size() > 0:
				#requested_vars.append_array(per_output)
	#
	## Локальная дедупликация ключей для общих переменных
	#var unique: Dictionary = {}
	#for _var in requested_vars:
		#unique[_var] = true
	#var unique_list: Array = unique.keys()
	#
	#if unique_list.size() > 0:
		#SV_inst.request(unique_list)
		#
		#var global_code = SV_inst.build_global_declarations()
		#if global_code != "":
			#builder.add_code(global_code, "global")
		#
		#var vertex_code = SV_inst.build_vertex_code()
		#if vertex_code != "":
			#builder.add_code(vertex_code, "vertex")
		#
		#var fragment_code = SV_inst.build_fragment_code()
		#if fragment_code != "":
			#builder.add_code(fragment_code, "fragment")


func collect(node : NodeShading) -> void:
	for _var in node.get_requested_shared_vars():
		add_shared_vars(_var)


func add_shared_vars(_var: int) -> void:
	if _var < 0:
		return
	
	if unique_shared_vars.has(_var):
		return
	
	unique_shared_vars[_var] = true


func apply(builder: ShaderBuilder) -> void:
	if unique_shared_vars.keys().size() > 0:
		SV_inst.request(unique_shared_vars.keys())
	
		var global_code = SV_inst.build_global_declarations()
		if global_code != "":
			builder.add_shared_varyings(global_code)
		
		var vertex_code = SV_inst.build_vertex_code()
		if vertex_code != "":
			builder.add_vertex_code(vertex_code)
		
		var fragment_code = SV_inst.build_fragment_code()
		if fragment_code != "":
			builder.add_fragment_code(fragment_code)



func reset() -> void:
	unique_shared_vars.clear()
	SV_inst.reset()
