@tool
class_name InstanceUniforms
extends RefCounted

func apply(builder: ShaderBuilder, nodes: Array[NodeShading]) -> void:
	var need_bbox := false
	for node in nodes:
		if node == null:
			continue
		var arr = node.get_required_instance_uniforms()
		if typeof(arr) != TYPE_ARRAY:
			continue
		for v in arr:
			if int(v) == ShaderSpec.InstanceUniform.BBOX:
				need_bbox = true
				break
		if need_bbox:
			break

	if need_bbox:
		var code := """
instance uniform vec3 bbox_min : instance_index(0);
instance uniform vec3 bbox_max : instance_index(1);
""".strip_edges()
		builder.add_code(code, "global")


