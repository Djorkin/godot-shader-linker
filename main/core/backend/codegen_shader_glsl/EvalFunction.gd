@tool
class_name EvalFunction
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()



#func emit_all(builder: ShaderBuilder, graph: Graph) -> void:
	#if graph == null:
		#return
	#
	#var nodes: Array[NodeShading] = []
	#
	#for node in graph.nodes: 
		#nodes.append(node)
	#
	#var requests := collect_requests(nodes)
	#
	#if requests.is_empty():
		#return
	#
	#for node in nodes:
		#if node == null:
			#continue
	#
		#var inc := node.inc("EVAL_CTX")
		#if inc != "":
			#builder.add_include(inc)
			#return
	#
	## Emit eval functions last, so all GEN functions they call are already defined
	#for request in requests:
		#emit_one(builder, graph, request)
#
#
#func collect_requests(nodes: Array[NodeShading]) -> Array[Dictionary]:
	#var out: Array[Dictionary] = []
	#
	#for node in nodes:
		#if node == null: continue
		#if not node.has_method("get_eval_requests"): continue
		#
		#var reqs = node.get_eval_requests()
		#if typeof(reqs) != TYPE_ARRAY: continue
		#
		#for r in reqs:
			#if typeof(r) != TYPE_DICTIONARY: continue
			#
			#var item := r.duplicate()
			#item["node"] = node
			#out.append(item)
	#
	#return out
#
#
#func emit_one(builder: ShaderBuilder, graph: Graph, request: Dictionary) -> void:
	#var node: NodeShading = request.get("node", null)
	#if node == null:
		#return
	#var idx := int(request.get("input_socket_index", -1))
	#if idx < 0:
		#return
	#var sockets: Array = node.get_input_sockets()
	#if idx >= sockets.size():
		#return
	#if sockets[idx].source == null:
		#return
	#
	#var fn_prefix := String(request.get("function_prefix", "eval"))
	#var fn_name := "%s_%s" % [fn_prefix, String(node.unique_id)]
	#
	## Optional: store detected sources on module meta for modules that build ctx initialization code
	#var srcs := detect_eval_sources(node, idx)
	#apply_eval_meta(node, srcs)
	#
	#var code := build_eval_function_code(graph, node, idx, fn_name, srcs)
	#if code != "":
		#builder.add_code(code, "functions")
#
#
#func apply_eval_meta(node: NodeShading, srcs: Dictionary) -> void:
	#if srcs.get("generated", "") != "":
		#node.set_meta("eval_src_generated", srcs["generated"])
	#if srcs.get("object", "") != "":
		#node.set_meta("eval_src_object", srcs["object"])
	#if srcs.get("camera", "") != "":
		#node.set_meta("eval_src_camera", srcs["camera"])
	#if srcs.get("screen_uv", "") != "":
		#node.set_meta("eval_src_screen_uv", srcs["screen_uv"])
#
#
#func build_eval_function_code(graph: Graph, target_module: NodeShading, input_idx: int, fn_name: String, srcs: Dictionary) -> String:
	## Collect upstream modules subgraph from input source
	#var src_socket = target_module.get_input_sockets()[input_idx].source
	#if src_socket == null:
		#return ""
	#var root_node: NodeShading = src_socket.parent_node
	#if root_node == null:
		#return ""
	#
	#var ordered: Array[BaseNode] = graph.upstream_modules(root_node, true)
	#
	#for node in ordered:
		#if node is not NodeShading:
			#ordered.erase(node)
	#
	## Concatenate fragment code of the subgraph
	#var merged_code := ""
	#for node in ordered:
		#var blocks: Dictionary = node.get_code_blocks()
		#for key in blocks.keys():
			#var block: Dictionary = blocks[key]
			#if typeof(block) == TYPE_DICTIONARY and String(block.get("stage", "")) == "fragment":
				#merged_code += String(block.get("code", "")) + "\n"
	#
	## Identifier remapping to ctx.*
	#var repl := {
		#"UV": "ctx.uv",
		#"v_generated": "ctx.generated",
		#"v_object": "ctx.object",
		#"sv_view_pos": "ctx.camera",
		#"SCREEN_UV": "ctx.screen_uv",
		#"sv_world_pos": "ctx.world_pos",
		#"sv_world_normal": "ctx.world_normal",
	#}
	#for node in ordered:
		#var gen_name := "gen_vec_%s" % node.unique_id
		#repl[gen_name] = "ctx.generated"
	#
	#merged_code = replace_identifiers(merged_code, repl)
	#
	## Determine expression as seen by target module input
	#var args: Array = target_module.get_input_args()
	#if input_idx >= args.size():
		#return ""
	#var expr: String = String(args[input_idx])
	#expr = replace_identifiers(expr, repl)
	#
	#var func_code := """
	#float {fname}(EvalCtx ctx, TransformCtx svCtx) {{
	#{body}
		#return ({ret});
	#}}
	#""".format({
		#"fname": fn_name,
		#"body": merged_code.indent("    "),
		#"ret": expr,
	#}).strip_edges()
	#return func_code
#
#
#func replace_identifiers(code: String, repl: Dictionary) -> String:
	#var out := code
	#for key in repl.keys():
		#var pattern := "\\b" + String(key) + "\\b"
		#var rx := RegEx.new()
		#var ok = rx.compile(pattern)
		#if ok == OK:
			#out = rx.sub(out, String(repl[key]), true)
		#else:
			#out = out.replace(String(key), String(repl[key]))
	#return out
#
#
#func detect_eval_sources(target_node: NodeShading, input_idx: int) -> Dictionary:
	#var result := {
		#"generated": "",
		#"object": "",
		#"camera": "",
		#"screen_uv": "",
	#}
	#var src = target_node.get_input_sockets()[input_idx].source
	#if src == null:
		#return result
	#var visited_nodes := {}
	#detect_sources_from_output(src, result, visited_nodes)
	#return result
#
#
#func detect_sources_from_output(out_socket, result: Dictionary, visited_nodes: Dictionary) -> void:
	#if out_socket == null:
		#return
	#var node: NodeShading = out_socket.parent_node
	#if node == null:
		#return
	#if visited_nodes.has(node.unique_id):
		#return
	#visited_nodes[node.unique_id] = true
	#
	## Texture Coordinate direct outputs
	#if String(node.module_name) == "Texture Coordinate":
		#var oname := String(out_socket.name)
		#match oname:
			#"Generated":
				#if result["generated"] == "":
					#result["generated"] = "v_generated"
			#"Object":
				#if result["object"] == "":
					#result["object"] = "v_object"
			#"Camera":
				#if result["camera"] == "":
					#result["camera"] = "sv_view_pos"
			#"Window":
				#if result["screen_uv"] == "":
					#result["screen_uv"] = "SCREEN_UV"
	#
	## Noise Texture with implicit generated coords
	#if String(node.module_name) == "Noise Texture":
		#var in_socks: Array = node.get_input_sockets()
		#if in_socks.size() > 0:
			#var vec_sock = in_socks[0]
			#if vec_sock.source == null:
				#if result["generated"] == "":
					#result["generated"] = "gen_vec_%s" % node.unique_id
	#
	## Recurse into inputs
	#for socket in node.get_input_sockets():
		#if socket.source != null:
			#detect_sources_from_output(socket.source, result, visited_nodes)
