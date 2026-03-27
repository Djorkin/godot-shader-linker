@tool
@abstract
class_name SubCollector
extends RefCounted


@abstract
func collect(node) -> void

@abstract
func apply(builder) -> void

@abstract
func reset() -> void
