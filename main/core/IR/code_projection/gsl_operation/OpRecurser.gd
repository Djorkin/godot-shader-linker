@tool
class_name OpRecurser
extends RefCounted


func recurse_read(entity: NodeEntity, callback: Callable) -> void: 
	callback.call(entity)
	
	match entity:
		OpAssign:
			recurse_read(entity.rv, callback)
			recurse_read(entity.lv, callback)
		
		OpCall:
			for arg in entity.args:
				if arg is NodeEntity:
					recurse_read(arg, callback)
		
		OpFunc:
			for arg in entity.args:
				recurse_read(arg, callback)
			
			for out in entity.out:
				recurse_read(out, callback)
			
			for op in entity.body:
				recurse_read(op, callback)


func recurse_rewrite(entity: NodeEntity, callback: Callable) -> NodeEntity:
	match entity:
		OpAssign:
			entity.rv = recurse_rewrite(entity.rv, callback)
			entity.lv = recurse_rewrite(entity.lv, callback)
		
		OpCall:
			var new_args := []
			
			for arg in entity.args:
				if arg is NodeEntity:
					arg = recurse_rewrite(arg, callback)
				
				if arg != null:
					new_args.append(arg)
			
			entity.args = new_args
		
		OpFunc:
			var new_body := []
			
			for op in entity.body:
				op = recurse_rewrite(op, callback)
				
				if op != null:
					new_body.append(op)
			
			entity.body = new_body
	
	return callback.call(entity)


func reduce(entity: NodeEntity, callback: Callable):
	var children: Array = []
	
	match entity:
		OpAssign:
			children.append(reduce(entity.rv, callback))
			children.append(reduce(entity.lv, callback))
		
		OpCall:
			for arg in entity.args:
				if arg is NodeEntity:
					children.append(reduce(arg, callback))
				else:
					children.append(arg)
		
		OpFunc:
			for arg in entity.args:
				children.append(reduce(arg, callback))
			
			for out in entity.out:
				children.append(reduce(out, callback))
			
			for op in entity.body:
				children.append(reduce(op, callback))
	
	return callback.call(entity, children)
