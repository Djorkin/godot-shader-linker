@tool
class_name GLSLProgram
extends RefCounted

var shader_type := "spatial"
var render_modes: Array[String] = []
var defines: Array[String] = []
var includes: Array[String] = []

var globals: Array[String] = []
var uniforms: Array[String] = []

var gen: Array[String] = []

var vertex: Array[String] = []
var fragment: Array[String] = []
