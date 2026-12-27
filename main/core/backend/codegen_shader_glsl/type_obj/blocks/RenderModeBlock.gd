@tool
extends GSLBlock
class_name RenderModeBlock


func capture(pool: Array[GSLFragment]) -> void:
	var modes: Array[GLSLRenderMode.Mode] = []
	for fragment in pool:
		if fragment is not GLSLRenderMode:
			continue
		
		for mode in fragment.modes:
			if mode not in modes:
				modes.append(mode)
	
	if not modes.is_empty():
		add_declaration(GLSLRenderMode.new(modes))
