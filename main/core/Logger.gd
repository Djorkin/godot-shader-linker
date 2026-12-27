@tool
class_name GSLLogger
extends RefCounted

var debug_logging: bool = false
var dump_enabled: bool = false

static var logger: GSLLogger

const DUMP_NAME := "gsl_dump.log"
var dump_file := GSLLogFile.new()

var class_by_path: Dictionary[String, String] = {}


enum LogState {
	SUCCESS,
	INFO,
	WARNING,
	ERROR,
	DEBUG
}

signal message_emitted(message: String)

const SEPARATOR := "-------------------------------------------------"


static func get_logger() -> GSLLogger:
	if logger == null:
		logger = GSLLogger.new()
		logger.load_settings()
	return logger


func load_settings() -> void:
	debug_logging = bool(ProjectSettings.get_setting("gsl/debug_logging", debug_logging))
	dump_enabled = bool(ProjectSettings.get_setting("gsl/dump_enabled", dump_enabled))
	dump_file.set_dir(str(ProjectSettings.get_setting("gsl/dump_dir_path", dump_file.dir_path)))


func frame(message: String, line: String) -> String:
	if not message.contains("\n"):
		return line
	
	return "%s\n%s\n%s" % [SEPARATOR, line, SEPARATOR]


func log_(message: String, state: LogState = LogState.INFO) -> void:
	if state != LogState.DEBUG or debug_logging:
		message_emitted.emit(txtin_bbcode(message, state))
	
	dump_(message, state)

func log_info(message: String) -> void:
	log_(message, LogState.INFO)

func log_warning(message: String) -> void:
	log_(message, LogState.WARNING)

func log_error(message: String) -> void:
	log_(message, LogState.ERROR)

func log_debug(message: String) -> void:
	log_(message, LogState.DEBUG)

func log_success(message: String) -> void:
	log_(message, LogState.SUCCESS)


func dump_(message: String, state: LogState = LogState.INFO) -> void:
	if not dump_enabled:
		return
	
	dump_file.append_line(DUMP_NAME, txtin_plain(message, state, caller_tag()))

func dump_info(message: String) -> void:
	dump_(message, LogState.INFO)

func dump_warning(message: String) -> void:
	dump_(message, LogState.WARNING)

func dump_error(message: String) -> void:
	dump_(message, LogState.ERROR)

func dump_debug(message: String) -> void:
	dump_(message, LogState.DEBUG)

func dump_success(message: String) -> void:
	dump_(message, LogState.SUCCESS)


func txtin_plain(message: String, state: LogState, tag: String) -> String:
	var body := message.replace("\n", "\n\t")
	
	return frame(message, "[%s][%s] %s" % [tag, LogState.keys()[state], body])


func txtin_bbcode(message: String, state: LogState) -> String:
	var color := Color.WHITE
	match state:
		LogState.SUCCESS: color = Color(0.10, 0.88, 0.34)
		LogState.WARNING: color = Color(1.0, 0.85, 0.0)
		LogState.ERROR: color = Color(0.93, 0.16, 0.06)
		LogState.DEBUG: color = Color(0.41, 0.41, 0.41)
	
	var line := frame(message, "[%s] %s" % [LogState.keys()[state], message])
	return "[color=#%s]%s[/color]" % [color.to_html(), line]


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



#region R-dump

func caller_tag() -> String:
	var own_path: String = get_script().resource_path
	
	for bt: ScriptBacktrace in Engine.capture_script_backtraces():
		for i in bt.get_frame_count():
			var path := bt.get_frame_file(i)
			if path == own_path:
				continue
			
			return "%s.%s" % [class_of(path), bt.get_frame_function(i)]
	
	return "?"


func class_of(path: String) -> String:
	if not class_by_path.has(path):
		var script := load(path) as Script
		var global_name: StringName = script.get_global_name() if script else &""
		class_by_path[path] = String(global_name) if global_name != &"" else path.get_file().get_basename()
	
	return class_by_path[path]


func begin_dump(title: String) -> void:
	if not dump_enabled:
		return
	
	var path := dump_file.get_file_path(DUMP_NAME)
	var header := "# %s · %s\n" % [title, Time.get_datetime_string_from_system(false, true)]
	var err := dump_file.write(DUMP_NAME, header)
	
	if err != OK:
		message_emitted.emit(txtin_bbcode("Dump: cannot write %s (%s)" % [path, error_string(err)], LogState.ERROR))
		return
	
	message_emitted.emit(txtin_bbcode("Dump: " + ProjectSettings.globalize_path(path), LogState.INFO))

#endregion
