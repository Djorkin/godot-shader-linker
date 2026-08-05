@tool
class_name GLSLStruct
extends RefCounted

enum SECTION {SHADER_TYPE, RENDER_MODES, DEFINES, INCLUDES, UNIFORMS, VARYING, GEN, VERTEX, FRAGMENT, MAIN}

var shader_type: ModuleFragment
var render_modes: Array[ModuleFragment] = []
var defines: Array[ModuleFragment] = []
var includes: Array[ModuleFragment] = []
var uniforms: Array[ModuleFragment] = []
var varying: Array[ModuleFragment] = []
var gen: Array[ModuleFragment] = []

var vertex_func: OpFunc = OpFunc.new("void", "vertex", [], [])
var fragment_func: OpFunc = OpFunc.new("void", "fragment", [], [])

var main: Array[OpFunc] = [vertex_func, fragment_func]


func get_program() -> Array[Variant]:
	var program := [
		shader_type, 
		render_modes, 
		defines, 
		includes, 
		uniforms, 
		varying, 
		gen, 
		main]
	return program



func get_section(section: int):
	match section:
		SECTION.SHADER_TYPE:
			return shader_type
		
		SECTION.RENDER_MODES:
			return render_modes
		
		SECTION.DEFINES:
			return defines
		
		SECTION.INCLUDES:
			return includes
		
		SECTION.UNIFORMS:
			return uniforms
		
		SECTION.VARYING:
			return varying
		
		SECTION.GEN:
			return gen
		
		SECTION.VERTEX:
			return vertex_func
		
		SECTION.FRAGMENT:
			return fragment_func
		
		SECTION.MAIN:
			return main
	
	return null


func add_fragment(section: int, fragment: ModuleFragment):
	match section:
		SECTION.INCLUDES:
			includes.append(fragment)
		
		SECTION.UNIFORMS:
			uniforms.append(fragment)
		
		SECTION.GEN:
			gen.append(fragment)
		
		SECTION.VERTEX:
			vertex_func.body.append(fragment)
		
		SECTION.FRAGMENT:
			fragment_func.body.append(fragment)
