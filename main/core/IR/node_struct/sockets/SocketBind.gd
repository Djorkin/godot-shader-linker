@tool
extends RefCounted
class_name SocketBind

const ANY_SOCKET := -1

var input_socket_index: int = ANY_SOCKET
var output_socket_index: int = ANY_SOCKET
var input_active: bool = true
var output_active: bool = true
