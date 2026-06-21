@tool
@abstract
class_name GSLSubCollector
extends RefCounted

var ctx: ShaderContext = null
var code_desc: ProgramDescription

func set_ctx(_ctx: ShaderContext)-> void:
	ctx = _ctx

func set_description(_code_desc: ProgramDescription)-> void:
	code_desc = _code_desc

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
