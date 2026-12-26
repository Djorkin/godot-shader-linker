@tool 
class_name GSLGenerator
extends RefCounted


var logger := GSLLogger.get_logger()


func generate(blocks: Array[GSLBlock], struct: CodeStruct) -> GLSLStruct:
	for block in blocks:
		var section: Array[String] = struct.section_by_block[block]
		
		for frag in block.get_declarations():
			section.append(frag.convert_into_declaration())
		
		for frag in block.get_evaluations():
			section.append(block.format_evaluation(frag))
		
		section.append("\n")
	
	return struct


#func apply(builder: ShaderBuilder) -> void:
	#var shared_var_list: Array[GLSLSharedVar] = []
	#
	#for shared_var in unique_shared_vars.values():
		#shared_var_list.append(shared_var)
	#
	#if shared_var_list.is_empty():
		#return
	#
	#builder.add_shared_varyings(shared_var_list)
	#
	#var needs_ctx := false
	#
	#for _var in shared_var_list:
		#if _var.needs_ctx:
			#needs_ctx = true
			#break
	#
	#if needs_ctx:
		#builder.add_code(GLSLCodeTemplate.new(
			#GLSLCodeTemplate.Stage.VERTEX,
			#"TransformCtx svCtx = make_ctx(MODEL_MATRIX, MODEL_NORMAL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);"
		#))
		#builder.add_code(GLSLCodeTemplate.new(
			#GLSLCodeTemplate.Stage.FRAGMENT,
			#"TransformCtx svCtx = make_ctx(MODEL_MATRIX, MODEL_NORMAL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, PROJECTION_MATRIX, INV_PROJECTION_MATRIX);"
		#))
	#
	#for _var in shared_var_list:
		#if String(_var.stage_code).strip_edges() == "": 
			#continue
		#
		#builder.add_code(GLSLCodeTemplate.new(_var.stage, _var.stage_code))
