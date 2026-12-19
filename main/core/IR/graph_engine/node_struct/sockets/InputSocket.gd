@tool
class_name InputSocket
extends GSLSocket


func when_unlinked_(frag: GSLFragment) -> GSLFragment:
	return GSLRef.new(frag)
