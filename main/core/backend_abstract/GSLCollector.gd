@tool
@abstract
class_name GSLCollector
extends RefCounted

var sub_collectors: Array[GSLSubCollector] = []


func set_sub_collector(sub: GSLSubCollector):
	sub_collectors.append(sub)

func get_sub_collectors() -> Array[GSLSubCollector]:
	return sub_collectors

@abstract
func setup(graph: Graph, graph_link: ShaderContext) -> void

@abstract
func collect() -> void

## [b]Type contract[/b][br]
## Implementations define their own accepted builder type.[br]
##
## [b]Example:[/b]
## [codeblock]
## func apply(builder: ShaderBuilder) -> void:
##     ...
## [/codeblock]
@abstract
func apply(builder) -> void
