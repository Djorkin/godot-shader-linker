#@tool
#@abstract
#class_name GSLCollector
#extends RefCounted
#
#var logger := GslLogger.get_logger()
#
#var sub_collectors: Array[GSLSubCollector] = []
#
#
#func set_sub_collector(sub: GSLSubCollector) -> void:
	#sub_collectors.append(sub)
#
#func get_sub_collectors() -> Array[GSLSubCollector]:
	#return sub_collectors
#
#@abstract
#func setup(graph: GSLSocketGraph) -> void
#
#@abstract
#func collect() -> void
