@tool
extends Node
class_name ServerStatusListener


const SERVER_URL : String = "http://127.0.0.1:5050"


enum Status {
	CONNECTED,
	DISCONNECTED,
	CHECKING_PORT,
	ERROR,
}

var logger: GSLLogger = GSLLogger.get_logger()
var current_status: Status = Status.DISCONNECTED
var pending: HTTPRequest
var importing := false

signal server_status_changed(status: Status)
signal material_data_received(raw_data: Dictionary)


func _ready() -> void:
	var timer := Timer.new()
	add_child(timer)
	timer.timeout.connect(check_server)
	timer.start(3.0)
	check_server(true)


func set_status(status: Status) -> void:
	if current_status == status:
		return
	
	current_status = status
	server_status_changed.emit(current_status)


func check_server(manual := false) -> void:
	if pending:
		return
	if manual:
		set_status(Status.CHECKING_PORT)
	send_request("/status")


func request_material() -> void:
	if importing:
		logger.log_warning("Material request already in progress")
		return
	
	if pending:
		pending.cancel_request()
		pending.queue_free()
	send_request("/link")


func send_request(path: String) -> void:
	importing = path == "/link"
	pending = HTTPRequest.new()
	add_child(pending)
	pending.timeout = 10.0 if importing else 2.0
	pending.request_completed.connect(_on_request_completed.bind(pending))
	
	var err := pending.request(SERVER_URL + path)
	if err != OK:
		_on_request_completed(HTTPRequest.RESULT_CANT_CONNECT, 0, [], PackedByteArray(), pending)


func _on_request_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, http: HTTPRequest) -> void:
	if http != pending:
		return
	var material := importing
	importing = false
	pending.queue_free()
	pending = null
	
	if result != HTTPRequest.RESULT_SUCCESS:
		if material or current_status == Status.CONNECTED:
			logger.log_warning("Blender server unavailable (HTTP request result %d)" % result)
		set_status(Status.DISCONNECTED)
		return
	
	var json := JSON.new()
	var data = json.data if json.parse(body.get_string_from_utf8()) == OK else null
	
	if not material:
		if code == 200 and data is Dictionary and data.get("service") == "GSL" and data.get("status") == "ready":
			set_status(Status.CONNECTED)
		else:
			if current_status != Status.ERROR:
				logger.log_error("Invalid GSL /status response (HTTP %d). Check the Blender exporter version and port 5050." % code)
			set_status(Status.ERROR)
		return
	
	if data is Dictionary and data.has("error"):
		logger.log_error("Blender export failed: %s" % data["error"])
		return
	
	if code != 200 or not data is Dictionary or not data.get("nodes") is Array or not data.get("links") is Array:
		logger.log_error("Invalid Blender material response (HTTP %d)" % code)
		return
	
	set_status(Status.CONNECTED)
	logger.log_info("Blender server → nodes=%d, links=%d" % [data["nodes"].size(), data["links"].size()])
	material_data_received.emit(data)
