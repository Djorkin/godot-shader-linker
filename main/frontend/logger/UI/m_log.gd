@tool
extends PanelContainer

var GSL_logger: GSLLogger = GSLLogger.get_logger()
var max_lines: int = 10000


@onready var log: RichTextLabel = %Log
@onready var clear_button: Button = %ClearButton


func _ready() -> void:
	clear_button.icon = get_theme_icon("Clear", "EditorIcons")
	
	if not clear_button.pressed.is_connected(_on_clear_button_pressed):
		clear_button.pressed.connect(_on_clear_button_pressed)
	
	if not GSL_logger.message_emitted.is_connected(_on_logger_message_emitted):
		GSL_logger.message_emitted.connect(_on_logger_message_emitted)


#region R-dump

var truncated: bool = false


func append_line(text: String) -> void:
	log.append_text(text + "\n")
	
	if max_lines <= 0 or log.get_paragraph_count() <= max_lines:
		return
	
	while log.get_paragraph_count() > max_lines:
		log.remove_paragraph(0)
	
	if not truncated:
		truncated = true
		GSL_logger.log_warning("Log truncated to %s lines" % max_lines)


func clear() -> void:
	log.clear()
	log.text = ""
	truncated = false

#endregion


func _on_clear_button_pressed() -> void:
	clear()


func _on_logger_message_emitted(message: String) -> void:
	append_line(message)
