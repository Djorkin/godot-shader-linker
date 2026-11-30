@tool
extends GLSLModule


enum Mode { RGB, HSV, HSL }
var mode: int = Mode.RGB


func setup() -> void:
	set_node_name("Combine Color")
	
	create_socket(InputSocket.new("R", GSLSocket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("G", GSLSocket.Type.FLOAT, 0.0))
	create_socket(InputSocket.new("B", GSLSocket.Type.FLOAT, 0.0))
	create_socket(OutputSocket.new("Color", GSLSocket.Type.VEC4)) # 0
	
	request_inc("COLOR_CONVERSIONS")
	
	var template_rgb := """
	// {node}: {uid}
	vec4 {local_var} = vec4({r}, {g}, {b}, 1.0);
	"""
	
	var template_hsv := """
	// {node}: {uid}
	vec4 {local_var} = vec4(hsv_to_rgb(vec3({r}, {g}, {b})), 1.0);
	"""
	
	var template_hsl := """
	// {node}: {uid}
	vec4 {local_var} = vec4(hsl_to_rgb(vec3({r}, {g}, {b})), 1.0);
	"""
	
	match int(mode):
		Mode.RGB:
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
					template_rgb
				).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
			)
		Mode.HSV:
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
					template_hsv
				).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
			)
		Mode.HSL:
			request_template(
				GLSLCodeTemplate.new(
					GLSLCodeTemplate.Stage.FRAGMENT,
					template_hsl
				).bind_to_socket(SocketBind.ANY_SOCKET, true, 0)
			)


func set_uniform_override(name: String, value) -> void:
	if name == "mode":
		mode = int(value)
	
	super.set_uniform_override(name, value)
