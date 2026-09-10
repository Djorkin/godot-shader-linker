#@tool
#extends GSLGenerator
#class_name GLSLGenerator
#
#var recurser := OpRecurser.new()
#var logger := GslLogger.get_logger()
#
#
#func generate(shader_desc: ShaderDescription) -> GLSLProgram:
	#var program := GLSLProgram.new()
	#
	#for parts in shader_desc.struct.get_program():
		#for entity in parts:
			#recurser.recurse_call(entity, debug)
			#program.add(generate_entity(entity), entity.stage)
	#
	#return program
#
#
#func debug(entity) -> void:
	#print( "entity: ", entity.get_script().get_global_name())
#
#
#func generate_entity(entity: GSLFragment) -> String:
	#if entity is GSLDefinition:
		#var cb = GLSLTypeTable.definition_emitters.get(entity.get_script())
		#
		#if cb != null:
			#return cb.call(entity)
		#
		#return "null"
	#
	#if entity is GSLRef:
		#var source_script: Script = entity.source.get_script()
		#if source_script == null:
			#return "null"
		#
		#var cb = GLSLTypeTable.reference_emitters.get(source_script)
		##var type: String = SocketCompatibility.TYPE_TO_GLSL.get(entity.source.type)
		#
		#if cb != null:
			#return cb.call(entity.mark.node_id, entity.mark.key)
		#
		#return "null"
	#
	#
	## 
	#
	#if entity is OpCall:
		#var args: Array[String] = []
		#
		#for arg in entity.args:
			#args.append(generate_entity(arg))
		#
		#return convert_call(entity.function_name, args)
	#
	#if entity is OpAssign:
		#return convert_assign(generate_entity(entity.lv), generate_entity(entity.rv))
	#
	#if entity is OpFunc:
		#var args: Array[String] = []
		#
		#for arg in entity.args:
			#args.append(generate_entity(arg))
		#
		#var body: Array[String] = []
		#
		#for e in entity.body:
			#body.append(generate_entity(e))
		#
		#return convert_func(entity.out_type, entity.name, args, body)
	#
	#return "null"
#
#
#func convert_assign(lv: String, rv: String) -> String:
	#return "%s = %s;" % [lv, rv]
#
#
#func convert_call(name: String, args: Array[String]) -> String:
	#return "%s(%s)" % [name, ", ".join(args)]
#
#
#func convert_func(type: String, name: String, args: Array[String], body: Array[String]) -> String:
	#return """
#%s %s(%s) {
#%s
#}
#""" % [
		#type,
		#name,
		#", ".join(args),
		#"\n".join(body)
	#]
#
#
##func apply(builder: ShaderBuilder) -> void:
	##var shared_var_list: Array[GLSLSharedVar] = []
	##
	##for shared_var in unique_shared_vars.values():
		##shared_var_list.append(shared_var)
	##
	##if shared_var_list.is_empty():
		##return
	##
	##builder.add_shared_varyings(shared_var_list)
	##
	##var needs_ctx := false
	##
	##for _var in shared_var_list:
		##if _var.needs_ctx:
			##needs_ctx = true
			##break
	##
	##if needs_ctx:
		##builder.add_code(GLSLCodeTemplate.new(
			##GLSLCodeTemplate.Stage.VERTEX,
			##"TransformCtx svCtx = make_ctx(MODEL_MATRIX, MODEL_NORMAL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);"
		##))
		##builder.add_code(GLSLCodeTemplate.new(
			##GLSLCodeTemplate.Stage.FRAGMENT,
			##"TransformCtx svCtx = make_ctx(MODEL_MATRIX, MODEL_NORMAL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);"
		##))
	##
	##for _var in shared_var_list:
		##if String(_var.stage_code).strip_edges() == "": 
			##continue
		##
		##builder.add_code(GLSLCodeTemplate.new(_var.stage, _var.stage_code))
