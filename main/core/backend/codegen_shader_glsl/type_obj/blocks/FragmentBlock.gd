@tool
extends GSLBlock
class_name FragmentBlock



var fragment_func: GLSLFunc = GLSLFunc.new("void", "fragment", [], [])

var unique := {}


func capture(pool: Array[Vertex]) -> void:
	for frag in pool:
		if frag is not GSLOperation:
			continue
		
		fragment_func.body.append(frag)
		frag.recurse(capture_local)
	
	add_evaluation(fragment_func)


func capture_local(frag: GSLFragment) -> void:
	if frag is GSLVar: 
		var key: String = "%s:%s" % [frag.name, frag.owner_node_id]
		
		if unique.has(key):
			return
		
		unique[key] = true
		fragment_func.add_declaration(frag)
