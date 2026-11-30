@tool
extends GLSLModule


enum Mode { RGB, HSV, HSL }
var mode: int = Mode.RGB


func setup() -> void:
	set_node_name("Separate Color")
	
	create_socket(InputSocket.new("Color", GSLSocket.Type.VEC4, Vector4(0.0, 0.0, 0.0, 1.0)))
	create_socket(OutputSocket.new("R", GSLSocket.Type.FLOAT)) # 0
	create_socket(OutputSocket.new("G", GSLSocket.Type.FLOAT)) # 1
	create_socket(OutputSocket.new("B", GSLSocket.Type.FLOAT)) # 2
	
	request_inc("COLOR_CONVERSIONS")
	
	var template_rgb_r := """
	// {node}: {uid}
	float {local_var} = ({color}).r;
	"""
	
	var template_rgb_g := """
	// {node}: {uid}
	float {local_var} = ({color}).g;
	"""
	
	var template_rgb_b := """
	// {node}: {uid}
	float {local_var} = ({color}).b;
	"""
	
	var template_hsv_r := """
	// {node}: {uid}
	float {local_var} = rgb_to_hsv(({color}).rgb).x;
	"""
	
	var template_hsv_g := """
	// {node}: {uid}
	float {local_var} = rgb_to_hsv(({color}).rgb).y;
	"""
	
	var template_hsv_b := """
	// {node}: {uid}
	float {local_var} = rgb_to_hsv(({color}).rgb).z;
	"""
	
	var template_hsl_r := """
	// {node}: {uid}
	float {local_var} = rgb_to_hsl(({color}).rgb).x;
	"""
	
	var template_hsl_g := """
	// {node}: {uid}
	float {local_var} = rgb_to_hsl(({color}).rgb).y;
	"""
	
	var template_hsl_b := """
	// {node}: {uid}
	float {local_var} = rgb_to_hsl(({color}).rgb).z;
	"""
	
	match int(mode):
		Mode.RGB:
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_rgb_r).bind_to_socket(SocketBind.ANY_SOCKET, true, 0))
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_rgb_g).bind_to_socket(SocketBind.ANY_SOCKET, true, 1))
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_rgb_b).bind_to_socket(SocketBind.ANY_SOCKET, true, 2))
		Mode.HSV:
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_hsv_r).bind_to_socket(SocketBind.ANY_SOCKET, true, 0))
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_hsv_g).bind_to_socket(SocketBind.ANY_SOCKET, true, 1))
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_hsv_b).bind_to_socket(SocketBind.ANY_SOCKET, true, 2))
		Mode.HSL:
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_hsl_r).bind_to_socket(SocketBind.ANY_SOCKET, true, 0))
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_hsl_g).bind_to_socket(SocketBind.ANY_SOCKET, true, 1))
			request_template(GLSLCodeTemplate.new(GLSLCodeTemplate.Stage.FRAGMENT, template_hsl_b).bind_to_socket(SocketBind.ANY_SOCKET, true, 2))


func set_uniform_override(name: String, value) -> void:
	if name == "mode":
		mode = int(value)

	super.set_uniform_override(name, value)
