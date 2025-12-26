@tool
class_name NodeRegistry
extends RefCounted

var logger: GslLogger = GslLogger.get_logger()
var factories_by_type: Dictionary = {}

func register_type(type_name: String, cls: Variant) -> void:
	var key := type_name.strip_edges()
	if key == "" or cls == null:
		return
	factories_by_type[key] = cls

func has_type(type_name: String) -> bool:
	return factories_by_type.has(type_name)

func create(type_name: String) -> BaseModule:
	var cls: Variant = factories_by_type.get(type_name, null)
	if cls == null:
		logger.log_error("NodeRegistry: type not found: %s" % type_name)
		return null
	var module: BaseModule = cls.new()
	return module

func ensure_default_types() -> void:
	if not factories_by_type.is_empty():
		return
	# Temporary static registration (later replaced by dynamic registry / node libraries)
	register_type("TexCoordModule", TextureCoordModule)
	register_type("MappingModule", MappingModule)
	register_type("TexImageModule", TextureImageModule)
	register_type("BumpModule", BumpModule)
	register_type("BsdfPrincipledModule", PrincipledBSDFModule)
	register_type("OutputMaterialModule", OutputModule)
	register_type("NormalMapModule", NormalMapModule)
	register_type("TexNoiseModule", NoiseTextureModule)
	register_type("MixModule", MixModule)
	register_type("MathModule", MathModule)
	register_type("VectorMathModule", VectorMathModule)
	register_type("MapRangeModule", MapRangeModule)
	register_type("TexWhiteNoiseModule", TexWhiteNoiseModule)
	register_type("CombineColorModule", CombineColorModule)
	register_type("SeparateColorModule", SeparateColorModule)
	register_type("CombineXYZModule", CombineXYZModule)
	register_type("SeparateXYZModule", SeparateXYZModule)
	register_type("ColorRampModule", ColorRampModule)


