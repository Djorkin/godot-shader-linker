@tool
class_name SignalUtils
extends RefCounted


static func signal_connect_safe(_signal: Signal, callback: Callable, flags: int = 0) -> void:
	if not _signal.is_connected(callback):
		_signal.connect(callback, flags)


static func signal_disconnect_safe(_signal: Signal, callback: Callable) -> void:
	if _signal.is_connected(callback):
		_signal.disconnect(callback)


static func object_signal_connect_safe(obj: Object, signal_name: StringName, callback: Callable, flags: int = 0) -> void:
	if obj == null:
		return
	if not obj.is_connected(signal_name, callback):
		obj.connect(signal_name, callback, flags)


static func object_signal_disconnect_safe(obj: Object, signal_name: StringName, callback: Callable) -> void:
	if obj == null:
		return
	if obj.is_connected(signal_name, callback):
		obj.disconnect(signal_name, callback)
