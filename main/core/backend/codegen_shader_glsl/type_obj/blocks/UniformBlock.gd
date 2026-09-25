@tool
extends GSLBlock
class_name UniformBlock



func capture(pool: Array[Vertex]) -> void:
	for frag in pool:
		if frag is not GLSLUniform:
			continue
		
		add_declaration(frag)

