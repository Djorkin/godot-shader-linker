@tool
@abstract
class_name GSLSubCollector
extends RefCounted


## [b]Type contract[/b][br]
## Each implementation is responsible for defining its own expected argument types.[br]
## GDScript does not support generics, therefore the base class cannot enforce a strict type contract.[br]
## [br]
## [b]Example:[/b]
## [codeblock]
## func collect(node: GLSLModule) -> void:
##     ...
## [/codeblock]
@abstract
func collect(node) -> void
