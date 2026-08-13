@tool
extends Resource

const LIB_ID := "gsl.blender"
const MappingNode := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/Mapping.gd")
#const TextureCoordModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Texture_Coord.gd")
#const PrincipledBSDFModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Principled_BSDF.gd")
#const CombineColorModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Combine_Color.gd")
#const CombineXYZModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Combine_XYZ.gd")
#const SeparateColorModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Separate_Color.gd")
#const SeparateXYZModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Separate_XYZ.gd")
#const MathModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Math.gd")
#const NormalMapModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Normal_Map.gd")
#const NoiseTextureModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Noise_Texture.gd")
#const MixModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Mix.gd")
#const VectorMathModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Vector_Math.gd")
#const MapRangeModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Map_Range.gd")
#const TexWhiteNoiseModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Tex_White_Noise.gd")
#const TextureImageModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Texture_Image.gd")
#const ColorRampModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Color_Ramp.gd")
#const BumpModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/nodes/Bump.gd")



static func register(registry: LibraryRegistry) -> void:
	#registry.register_node(LIB_ID, "texture_coord", TextureCoordModule, ["TexCoordModule"])
	registry.register_node(LIB_ID, "mapping", MappingNode, ["MappingModule"])
	#registry.register_node(LIB_ID, "principled_bsdf", PrincipledBSDFModule, ["BsdfPrincipledModule"])
	#registry.register_node(LIB_ID, "combine_color", CombineColorModule, ["CombineColorModule"])
	#registry.register_node(LIB_ID, "combine_xyz", CombineXYZModule, ["CombineXYZModule"])
	#registry.register_node(LIB_ID, "separate_color", SeparateColorModule, ["SeparateColorModule"])
	#registry.register_node(LIB_ID, "separate_xyz", SeparateXYZModule, ["SeparateXYZModule"])
	#registry.register_node(LIB_ID, "math", MathModule, ["MathModule"])
	#registry.register_node(LIB_ID, "normal_map", NormalMapModule, ["NormalMapModule"])
	#registry.register_node(LIB_ID, "noise_texture", NoiseTextureModule, ["TexNoiseModule"])
	#registry.register_node(LIB_ID, "mix", MixModule, ["MixModule"])
	#registry.register_node(LIB_ID, "vector_math", VectorMathModule, ["VectorMathModule"])
	#registry.register_node(LIB_ID, "map_range", MapRangeModule, ["MapRangeModule"])
	#registry.register_node(LIB_ID, "tex_white_noise", TexWhiteNoiseModule, ["TexWhiteNoiseModule"])
	#registry.register_node(LIB_ID, "tex_image", TextureImageModule, ["TexImageModule"])
	#registry.register_node(LIB_ID, "bump", BumpModule, ["BumpModule"])
	#registry.register_node(LIB_ID, "color_ramp", ColorRampModule, ["ColorRampModule"])



static func register_includes(registry: LibraryRegistry) -> void:
	registry.register_includes(LIB_ID, [
		{"key": "TEX_COORD", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Tex_Cord.gdshaderinc"},

		{"key": "MAPPING", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Mapping.gdshaderinc"},

		{"key": "MATERIAL_OUT", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Material_Output.gdshaderinc"},

		{"key": "BSDF_PRINCIPLED", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/BSDF_principled.gdshaderinc"},

		{"key": "TEX_IMAGE", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Tex_image.gdshaderinc"},

		{"key": "BUMP", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Bump.gdshaderinc"},

		{"key": "NORMAL_MAP", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Normal_map.gdshaderinc"},

		{"key": "BLENDER_HASH", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/blender_hash.gdshaderinc"},

		{"key": "NOISE_BASE", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/noise_base.gdshaderinc"},

		{"key": "FRACTAL_NOISE", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/fractal_noise.gdshaderinc"},

		{"key": "NOISE_TEXTURE", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/noise_texture.gdshaderinc"},
			
		{"key": "COLOR_CONVERSIONS", 
		"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/color_conversions.gdshaderinc"},

		{"key": "MIX_MODES", "path": 
			"res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/mix_modes.gdshaderinc"},

		{"key": "MIX_FUNCTIONS", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/mix_functions.gdshaderinc"},
			
		{"key": "COLOR_RAMP", 
			"path": "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/color_ramp.gdshaderinc"}
	])
