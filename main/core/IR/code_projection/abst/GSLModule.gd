@tool
@abstract
class_name GSLModule
extends GSLNode


var fragments: Array[GSLFragment] = []


func assign_(a: GSLFragment, b: GSLFragment) -> OpAssign:
	var assign_op := OpAssign.new(a, b)
	return assign_op 


func call_(name: StringName) -> OpCall:
	var call_op := OpCall.new(name)
	return call_op


func in_socket_(name: StringName) -> RefSource: 
	var ref := RefSource.new(name, RefSource.Direction.INPUT)
	return ref


func out_socket_(name: StringName) -> RefSource: 
	var ref := RefSource.new(name, RefSource.Direction.OUTPUT)
	return ref


func register_fragment_(frag: GSLFragment) -> void:
	fragments.append(frag)


func param_(name: String) -> RefSource: 
	var ref := RefSource.new(name)
	return ref
