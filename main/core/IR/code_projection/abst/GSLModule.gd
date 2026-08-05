@tool
@abstract
class_name GSLModule
extends GSLGraphNode


var fragments: Array[ModuleFragment] = []


func assign_(a: ModuleFragment, b: ModuleFragment) -> OpAssign:
	var assign_op := OpAssign.new(a, b)
	return assign_op 


func call_(name: String) -> OpCall:
	var call_op := OpCall.new(name)
	return call_op


func func_(out_type: String, name: String, args: Array[ModuleFragment] = [], body: Array[ModuleFragment] = [], ret: ModuleFragment = null) -> OpFunc:
	var func_op := OpFunc.new(out_type, name, args, body, ret)
	return func_op


func in_socket_(name: String) -> RefSource: 
	var ref := RefSource.new(name, RefSource.Direction.INPUT)
	return ref


func out_socket_(name: String) -> RefSource: 
	var ref := RefSource.new(name, RefSource.Direction.OUTPUT)
	return ref


func register_fragment_(frag: ModuleFragment) -> void:
	fragments.append(frag)


func param_(name: String) -> RefSource: 
	var ref := RefSource.new(name)
	return ref