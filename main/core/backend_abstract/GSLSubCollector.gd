@tool
@abstract
class_name GSLSubCollector
extends RefCounted

var ctx: ShaderContext = null


func set_ctx(_ctx: ShaderContext)-> void:
	ctx = _ctx

## [b]Type contract[/b][br]
## Each implementation is responsible for defining its own expected argument types.[br]
## GDScript does not support generics, therefore the base class cannot enforce a strict type contract.[br]
## [br]
## [b]Example:[/b]
## [codeblock]
## func collect(node: NodeShading) -> void:
##     ...
## [/codeblock]
@abstract
func collect(node) -> void


## [b]Type contract[/b][br]
## Each implementation is responsible for defining its own expected argument types.[br]
## GDScript does not support generics, therefore the base class cannot enforce a strict type contract.[br]
## [br]
## [b]Example:[/b]
## [codeblock]
## func apply(builder: ShaderBuilder) -> void:
##     ...
## [/codeblock]
@abstract
func apply(builder) -> void
