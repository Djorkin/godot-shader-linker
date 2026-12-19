@tool
extends GSLBlock
class_name FragmentBlock

var fragment_func: GLSLFunc = GLSLFunc.new(GSLDefinition.Type.VOID, "fragment", [], [])
var unique := {}


func capture(pool: Array[GSLFragment]) -> void:
	
	for frag in pool:
		
		if frag is GLSLFunc and frag.name == "fragment":
			fragment_func.body.append_array(frag.body)
			frag.recurse(capture_local)
	
	add_evaluation(fragment_func)


func capture_local(frag: GSLFragment) -> void:
	if frag is GSLLocalVar: 
		var key: String = "%s:%s" % [frag.name, frag.owner_node_id]
		
		if unique.has(key):
			return
		
		unique[key] = true
		fragment_func.add_declaration(frag)
