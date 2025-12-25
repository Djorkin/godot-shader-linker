@tool
class_name EvalFunction
extends RefCounted

const PATHS = preload("res://addons/godot_shader_linker_(gsl)/Nodes/Moduls/Moduls_Base/path.gd")

var logger: GslLogger = GslLogger.get_logger()
var graph_reflection: GraphReflection = GraphReflection.new()

func collect_requests(modules: Array[BaseModule]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for module in modules:
		if module == null:
			continue
		if not module.has_method("get_eval_requests"):
			continue
		var reqs = module.get_eval_requests()
		if typeof(reqs) != TYPE_ARRAY:
			continue
		for r in reqs:
			if typeof(r) != TYPE_DICTIONARY:
				continue
			var item := r.duplicate()
			item["module"] = module
			out.append(item)
	return out

func emit_all(builder: ShaderBuilder, modules: Array[BaseModule]) -> void:
	var requests := collect_requests(modules)
	if requests.is_empty():
		return

	# Ensure EvalCtx struct exists (shared include)
	builder.add_include(PATHS.INC["EVAL_CTX"])

	# Emit eval functions last, so all GEN functions they call are already defined
	for request in requests:
		emit_one(builder, modules, request)

func emit_one(builder: ShaderBuilder, modules: Array[BaseModule], request: Dictionary) -> void:
	var module: BaseModule = request.get("module", null)
	if module == null:
		return
	var idx := int(request.get("input_socket_index", -1))
	if idx < 0:
		return
	var sockets: Array = module.get_input_sockets()
	if idx >= sockets.size():
		return
	if sockets[idx].source == null:
		return

	var fn_prefix := String(request.get("function_prefix", "eval"))
	var fn_name := "%s_%s" % [fn_prefix, String(module.unique_id)]

	# Optional: store detected sources on module meta for modules that build ctx initialization code
	var srcs := detect_eval_sources(module, idx)
	apply_eval_meta(module, srcs)

	var code := build_eval_function_code(modules, module, idx, fn_name, srcs)
	if code != "":
		builder.add_code(code, "functions")

func apply_eval_meta(module: BaseModule, srcs: Dictionary) -> void:
	if srcs.get("generated", "") != "":
		module.set_meta("eval_src_generated", srcs["generated"])
	if srcs.get("object", "") != "":
		module.set_meta("eval_src_object", srcs["object"])
	if srcs.get("camera", "") != "":
		module.set_meta("eval_src_camera", srcs["camera"])
	if srcs.get("screen_uv", "") != "":
		module.set_meta("eval_src_screen_uv", srcs["screen_uv"])

func build_eval_function_code(all_modules: Array[BaseModule], target_module: BaseModule, input_idx: int, fn_name: String, srcs: Dictionary) -> String:
	# Collect upstream modules subgraph from input source
	var src_socket = target_module.get_input_sockets()[input_idx].source
	if src_socket == null:
		return ""
	var root_mod: BaseModule = src_socket.parent_module
	if root_mod == null:
		return ""

	var subgraph: Array = []
	var visited := {}
	collect_upstream_modules(root_mod, visited, subgraph)

	# Filter global topological order to preserve correct sequence
	var topo: Array = graph_reflection.get_execution_order(all_modules)
	var need := {}
	for module in subgraph:
		need[module] = true
	var ordered: Array[BaseModule] = []
	for module in topo:
		if need.has(module):
			ordered.append(module)

	# Concatenate fragment code of the subgraph
	var merged_code := ""
	for module in ordered:
		var blocks: Dictionary = module.get_code_blocks()
		for key in blocks.keys():
			var block: Dictionary = blocks[key]
			if typeof(block) == TYPE_DICTIONARY and String(block.get("stage", "")) == "fragment":
				merged_code += String(block.get("code", "")) + "\n"

	# Identifier remapping to ctx.*
	var repl := {
		"UV": "ctx.uv",
		"v_generated": "ctx.generated",
		"v_object": "ctx.object",
		"sv_view_pos": "ctx.camera",
		"SCREEN_UV": "ctx.screen_uv",
		"sv_world_pos": "ctx.world_pos",
		"sv_world_normal": "ctx.world_normal",
	}
	for module in ordered:
		var gen_name := "gen_vec_%s" % module.unique_id
		repl[gen_name] = "ctx.generated"

	merged_code = replace_identifiers(merged_code, repl)

	# Determine expression as seen by target module input
	var args: Array = target_module.get_input_args()
	if input_idx >= args.size():
		return ""
	var expr: String = String(args[input_idx])
	expr = replace_identifiers(expr, repl)

	var func_code := """
	float {fname}(EvalCtx ctx, TransformCtx svCtx) {{
	{body}
		return ({ret});
	}}
	""".format({
		"fname": fn_name,
		"body": merged_code.indent("    "),
		"ret": expr,
	}).strip_edges()
	return func_code

func collect_upstream_modules(module: BaseModule, visited: Dictionary, acc: Array) -> void:
	if module == null:
		return
	if visited.has(module):
		return
	visited[module] = true
	for s in module.get_input_sockets():
		if s.source != null and s.source.parent_module != null:
			collect_upstream_modules(s.source.parent_module, visited, acc)
	acc.append(module)

func replace_identifiers(code: String, repl: Dictionary) -> String:
	var out := code
	for key in repl.keys():
		var pattern := "\\b" + String(key) + "\\b"
		var rx := RegEx.new()
		var ok = rx.compile(pattern)
		if ok == OK:
			out = rx.sub(out, String(repl[key]), true)
		else:
			out = out.replace(String(key), String(repl[key]))
	return out

func detect_eval_sources(target_module: BaseModule, input_idx: int) -> Dictionary:
	var result := {
		"generated": "",
		"object": "",
		"camera": "",
		"screen_uv": "",
	}
	var src = target_module.get_input_sockets()[input_idx].source
	if src == null:
		return result
	var visited_mods := {}
	detect_sources_from_output(src, result, visited_mods)
	return result

func detect_sources_from_output(out_socket, result: Dictionary, visited_mods: Dictionary) -> void:
	if out_socket == null:
		return
	var mod: BaseModule = out_socket.parent_module
	if mod == null:
		return
	if visited_mods.has(mod.unique_id):
		return
	visited_mods[mod.unique_id] = true

	# Texture Coordinate direct outputs
	if String(mod.module_name) == "Texture Coordinate":
		var oname := String(out_socket.name)
		match oname:
			"Generated":
				if result["generated"] == "":
					result["generated"] = "v_generated"
			"Object":
				if result["object"] == "":
					result["object"] = "v_object"
			"Camera":
				if result["camera"] == "":
					result["camera"] = "sv_view_pos"
			"Window":
				if result["screen_uv"] == "":
					result["screen_uv"] = "SCREEN_UV"

	# Noise Texture with implicit generated coords
	if String(mod.module_name) == "Noise Texture":
		var in_socks: Array = mod.get_input_sockets()
		if in_socks.size() > 0:
			var vec_sock = in_socks[0]
			if vec_sock.source == null:
				if result["generated"] == "":
					result["generated"] = "gen_vec_%s" % mod.unique_id

	# Recurse into inputs
	for s in mod.get_input_sockets():
		if s.source != null:
			detect_sources_from_output(s.source, result, visited_mods)


