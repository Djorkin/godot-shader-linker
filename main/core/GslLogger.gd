@tool
class_name GSLLogger
extends RefCounted

var debug_logging: bool = false
var dump_enabled: bool = false

static var logger: GSLLogger

static func get_logger() -> GSLLogger:
	if logger == null:
		logger = GSLLogger.new()
	return logger

var dump_file := GSLLogFile.new()


enum LogState {
	SUCCESS,
	INFO,
	WARNING,
	ERROR,
	DEBUG
}

signal message_emitted(message: String)

func log_(message: String, level: LogState = LogState.INFO) -> void:
	var prefix := ""
	var color := Color.WHITE
	match level:
		LogState.SUCCESS: 
			prefix = "[SUCCESS]"
			color = Color(0.104, 0.879, 0.34, 1.0)
		LogState.WARNING: 
			prefix = "[WARNING]"
			color = Color(103.926, 99.482, 0.0, 1.0)
		LogState.ERROR: 
			prefix = "[ERROR]"
			color = Color(93.127, 0.163, 0.056, 1.0)
		LogState.DEBUG: 
			color = Color(0.41, 0.413, 0.409, 1.0)
		_: 
			color = Color.WHITE
	var formatted := "[color=#%s]%s %s[/color]" % [color.to_html(), prefix, message]
	message_emitted.emit(formatted)

func log_info(message: String) -> void:
	log_(message, LogState.INFO)

func log_warning(message: String) -> void:
	log_(message, LogState.WARNING)

func log_error(message: String) -> void:
	log_(message, LogState.ERROR)

func log_debug(message: String) -> void:
	if not debug_logging:
		return
	log_(message, LogState.DEBUG)

func log_success(message: String) -> void:
	log_(message, LogState.SUCCESS)


static func pretty_debug(value, indent: int = 0) -> String:
	var prefix := "\t".repeat(indent)
	
	match typeof(value):
		
		TYPE_DICTIONARY:
			if value.is_empty():
				return "{}"
			
			var lines: Array[String] = [""]
			var keys: Array = value.keys()
			keys.sort()
			
			for key in keys:
				var formatted_key = str(key)
				var formatted_value = pretty_debug(value[key], indent + 1)
				lines.append(prefix + "\t%s: %s" % [formatted_key, formatted_value])
			
			#lines.append(prefix + "}")
			return "\n".join(lines)
		
		TYPE_ARRAY:
			if value.is_empty():
				return "[]"
			
			var lines: Array[String] = [""]
			
			for item in value:
				lines.append(prefix + "\t" + pretty_debug(item, indent + 1))
			
			#lines.append(prefix + "]")
			return "\n".join(lines)
		
		_:
			return str(value)
