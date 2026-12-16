@tool
class_name InputSocket
extends GSLSocket



func when_unlinked_(frag: GSLFragment) -> GSLFragment:
	return RefUnlinked.new(self, frag)
