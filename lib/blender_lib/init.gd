@tool
extends Resource

const LIB_ID := "gsl.blender"
const VERSION := "1.0"

static func register(registry: LibraryRegistry) -> void:
	registry.register_node(LIB_ID, "texture_coord", VERSION, TextureCoordModule, ["TexCoordModule"])
	registry.register_node(LIB_ID, "mapping", VERSION, MappingModule, ["MappingModule"])
	registry.register_node(LIB_ID, "tex_image", VERSION, TextureImageModule, ["TexImageModule"])
	registry.register_node(LIB_ID, "bump", VERSION, BumpModule, ["BumpModule"])
	registry.register_node(LIB_ID, "principled_bsdf", VERSION, PrincipledBSDFModule, ["BsdfPrincipledModule"])
	registry.register_node(LIB_ID, "normal_map", VERSION, NormalMapModule, ["NormalMapModule"])
	registry.register_node(LIB_ID, "noise_texture", VERSION, NoiseTextureModule, ["TexNoiseModule"])
	registry.register_node(LIB_ID, "mix", VERSION, MixModule, ["MixModule"])
	registry.register_node(LIB_ID, "math", VERSION, MathModule, ["MathModule"])
	registry.register_node(LIB_ID, "vector_math", VERSION, VectorMathModule, ["VectorMathModule"])
	registry.register_node(LIB_ID, "map_range", VERSION, MapRangeModule, ["MapRangeModule"])
	registry.register_node(LIB_ID, "tex_white_noise", VERSION, TexWhiteNoiseModule, ["TexWhiteNoiseModule"])
	registry.register_node(LIB_ID, "combine_color", VERSION, CombineColorModule, ["CombineColorModule"])
	registry.register_node(LIB_ID, "separate_color", VERSION, SeparateColorModule, ["SeparateColorModule"])
	registry.register_node(LIB_ID, "combine_xyz", VERSION, CombineXYZModule, ["CombineXYZModule"])
	registry.register_node(LIB_ID, "separate_xyz", VERSION, SeparateXYZModule, ["SeparateXYZModule"])
	registry.register_node(LIB_ID, "color_ramp", VERSION, ColorRampModule, ["ColorRampModule"])

static func register_includes(registry: LibraryRegistry) -> void:
	registry.register_includes(LIB_ID, [
		{"key": "TEX_COORD", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Tex_Cord.gdshaderinc"},
		{"key": "MAPPING", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Mapping.gdshaderinc"},
		{"key": "MATERIAL_OUT", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Material_Output.gdshaderinc"},
		{"key": "BSDF_PRINCIPLED", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/BSDF_principled.gdshaderinc"},
		{"key": "TEX_IMAGE", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Tex_image.gdshaderinc"},
		{"key": "BUMP", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Bump.gdshaderinc"},
		{"key": "NORMAL_MAP", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Normal_map.gdshaderinc"},
		{"key": "BLENDER_HASH", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/blender_hash.gdshaderinc"},
		{"key": "NOISE_BASE", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/noise_base.gdshaderinc"},
		{"key": "FRACTAL_NOISE", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/fractal_noise.gdshaderinc"},
		{"key": "NOISE_TEXTURE", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/noise_texture.gdshaderinc"},
		{"key": "COLOR_CONVERSIONS", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/color_conversions.gdshaderinc"},
		{"key": "MIX_MODES", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/mix_modes.gdshaderinc"},
		{"key": "MIX_FUNCTIONS", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/mix_functions.gdshaderinc"},
		{"key": "COLOR_RAMP", "path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/color_ramp.gdshaderinc"}
	])