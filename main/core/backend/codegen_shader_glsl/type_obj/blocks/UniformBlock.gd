@tool
extends GSLBlock
class_name UniformBlock



func capture(pool: Array[GSLFragment]) -> void:
	for frag in pool:
		if frag is not GLSLUniform:
			continue
		
		add_declaration(frag)
