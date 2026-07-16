@tool
extends RefCounted
class_name GLSLStruct


enum SECTION {
	NONE,
	SHADER_TYPE,
	RENDER_MODES,
	DEFINES,
	INC,
	UNIFORMS,
	GLOBAL,
	GEN,
	VERTEX,
	FRAGMENT,
}

var shader_type := []
var render_modes := []
var defines := []
var includes := []

var globals := []
var uniforms := []

var gen := []

var vertex := []
var fragment := []


func get_program() -> Array[Variant]:
	var program := [shader_type, render_modes, defines, includes, globals, uniforms, gen, vertex, fragment]
	return program
