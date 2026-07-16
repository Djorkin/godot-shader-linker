@tool
class_name OpRecurser
extends RefCounted


func recurse_call(entity: ProgramEntity, refunc: Callable) -> void: 
	refunc.call(entity)
	
	if entity is OpAssign:
		recurse_call(entity.rv, refunc)
		recurse_call(entity.lv, refunc)
	
	if entity is OpCall:
		for arg in entity.args:
			if arg is ProgramEntity:
				recurse_call(arg, refunc)
	
	if entity is OpFunc:
		for arg in entity.args:
			recurse_call(arg, refunc)
		
		for out in entity.out:
			recurse_call(out, refunc)
		
		for op in entity.body:
			recurse_call(op, refunc)
