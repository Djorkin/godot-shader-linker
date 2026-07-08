@tool
extends RefCounted
class_name Linker

var recurser := OpRecurser.new()
var logger := GslLogger.get_logger()

var refs: Array[RefSource] = []
var defs: Array[GSLDefinition] = []


func link(ctx: ShaderContext, desc: ProgramDescription) -> ProgramDescription:
	desc.collect_all()
	
	for parts in desc.all_program:
		for entity in parts:
			recurser.recurse_call(entity, get_refs_list)
	
	link_refs()
	
	return desc


func get_refs_list(entity: NodeEntity) -> void:
	if entity is RefSource:
		logger.log_("%s -> %s: %s" % [entity.get_script().get_global_name(), entity.mark.key, entity.mark.node_id])
		refs.append(entity)
	
	if entity is GSLDefinition:
		logger.log_("%s -> %s: %s" % [entity.get_script().get_global_name(), entity.mark.key, entity.mark.node_id])
		defs.append(entity)


func link_refs() -> void:
	var def_map: Dictionary[String, GSLDefinition] = {}
	
	for def in defs:
		var key = def.mark.dir + "::" + def.mark.key + "::" + def.mark.node_id 
		def_map[key] = def
	
	for ref in refs:
		var key = ref.mark.dir + "::" + ref.mark.key + "::" + ref.mark.node_id 
		
		var matched_def = def_map.get(key)
		
		if matched_def != null:
			ref.set_source(matched_def)
			#logger.log_("source %s, match %s: %s" % [ref.source.get_instance_id(), ref.get_script().get_global_name(), matched_def.get_script().get_global_name()])


func log_entity(entity: NodeEntity) -> void:
	logger.log_("%s" % [entity.get_script().get_global_name()])
