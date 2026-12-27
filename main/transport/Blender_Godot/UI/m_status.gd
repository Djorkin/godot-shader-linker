@tool
extends MarginContainer


@onready var color_rect: TextureRect = %ColorRect
@onready var info: Label = %Info
@onready var button: Button = %Button

var shader : Shader = null

signal refresh_status


func _ready() -> void:
	setup_shader()


func _exit_tree() -> void:
	if color_rect:
		color_rect.material = null


func _on_button_pressed() -> void:
	refresh_status.emit()


func update_status(status: ServerStatusListener.Status) -> void:
	info.text = get_status_message(status)
	color_rect.material.set_shader_parameter("dot_color", get_status_color(status))


func get_status_color(status: ServerStatusListener.Status) -> Color:
	match status:
		ServerStatusListener.Status.CONNECTED:
			return Color.GREEN
		ServerStatusListener.Status.CHECKING_PORT:
			return Color.YELLOW
		ServerStatusListener.Status.DISCONNECTED:
			return Color.GRAY
		ServerStatusListener.Status.ERROR:
			return Color.RED
		_:
			return Color.GRAY


func get_status_message(status: ServerStatusListener.Status) -> String:
	match status:
		ServerStatusListener.Status.CONNECTED:
			return "Connected to Blender"
		ServerStatusListener.Status.CHECKING_PORT:
			return "Checking Blender"
		ServerStatusListener.Status.DISCONNECTED:
			return "Disconnected from Blender"
		ServerStatusListener.Status.ERROR:
			return "Invalid GSL server response"
		_:
			return "Unknown status"


func setup_shader() -> void:
	shader = load_shader()
	button.icon = get_theme_icon("Reload", "EditorIcons")
	var mat := color_rect.material as ShaderMaterial
	if mat == null:
		mat = ShaderMaterial.new()
		color_rect.material = mat
	if shader != null:
		mat.shader = shader
	mat.set_shader_parameter("dot_color", Color.GRAY)
	mat.set_shader_parameter("radius", 0.1)
	mat.set_shader_parameter("edge_smooth", 0.1)


func load_shader() -> Shader:
	var rel := script_relative_path("status_dot.gdshader")
	if not rel.is_empty() and ResourceLoader.exists(rel):
		return ResourceLoader.load(rel)
	push_error("Shader not found: " + rel)
	return null


func script_relative_path(rel: String) -> String:
	var scr := get_script()
	if scr == null:
		return ""
	var base := String(scr.resource_path).get_base_dir()
	if base.is_empty():
		return ""
	return base.path_join(rel)
