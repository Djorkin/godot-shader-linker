@tool
#class_name Collector
#extends GSLCollector
#
#
#var execution_order: Array = []
#var sub := FragmentSubCollector.new()
#
#func setup(graph: GSLSocketGraph) -> void:
	#execution_order = graph.execution_order()
	#
	#set_sub_collector(sub)
#
#
#func collect() -> void: 
	#for node in execution_order:
		#for sub in get_sub_collectors():
			#sub.collect(node)
		#
		#
		##Отладка
		#for fragments in sub.fragments_pool.values():
			#for frag in fragments:
				#logger.log_info(
					#"Collected fragment: %s (%s)" % [
						#frag.get_script().get_global_name(),
						#str(frag.mark.node_id)
					#]
				#)
