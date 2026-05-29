@tool
extends RefCounted
class_name GLSLInstanceUniforms


enum InstanceUniform { BBOX_MIN, BBOX_MAX }


var UNIFORMS := {
	InstanceUniform.BBOX_MIN: GLSLInstanceUniform.new(Socket.Type.VEC3, "bbox_min", 0),
	InstanceUniform.BBOX_MAX: GLSLInstanceUniform.new(Socket.Type.VEC3, "bbox_max", 1),
}


func get_uniform(uni_id: InstanceUniform) -> GLSLInstanceUniform:
	return UNIFORMS.get(uni_id, null)
