@tool
extends SubCollector
class_name InstanceUniformSubCollector 

var need_bbox := false


func apply(builder) -> void:
	if need_bbox:
		var code := """
instance uniform vec3 bbox_min : instance_index(0);
instance uniform vec3 bbox_max : instance_index(1);
""".strip_edges()
		builder.add_shared_varyings(code)


func collect(node: NodeShading) -> void:
	for iu in node.get_requested_instance_uniforms():
		if int(iu) == ShaderSpec.InstanceUniform.BBOX:
			need_bbox = true
			break


func reset() -> void:
	need_bbox = false
