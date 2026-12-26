@tool
extends Resource

const LIB_ID := "gsl.blender"
const MappingNode := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/Mapping.gd")
const TextureCoordModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/TextureCoord.gd")
const PrincipledBSDFModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/PrincipledBSDF.gd")
const CombineColorModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/CombineColor.gd")
const CombineXYZModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/CombineXYZ.gd")
const SeparateColorModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/SeparateColor.gd")
const SeparateXYZModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/SeparateXYZ.gd")
const MathModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/Math.gd")
const NormalMapModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/NormalMap.gd")
const NoiseTextureModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/NoiseTexture.gd")
const MixModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/Mix.gd")
const VectorMathModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/VectorMath.gd")
const MapRangeModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/MapRange.gd")
const TexWhiteNoiseModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/WhiteNoiseTexture.gd")
const TextureImageModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/TextureImage.gd")
const ColorRampModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/ColorRamp.gd")
const BumpModule := preload("res://addons/godot_shader_linker_(gsl)/lib/blender_lib/modules/new_modules/Bump.gd")



static func register(registry: LibraryRegistry) -> void:
	registry.register_node(LIB_ID, "texture_coord", TextureCoordModule, ["TexCoordModule"])
	registry.register_node(LIB_ID, "mapping", MappingNode, ["MappingModule"])
	registry.register_node(LIB_ID, "principled_bsdf", PrincipledBSDFModule, ["BsdfPrincipledModule"])
	registry.register_node(LIB_ID, "combine_color", CombineColorModule, ["CombineColorModule"])
	registry.register_node(LIB_ID, "combine_xyz", CombineXYZModule, ["CombineXYZModule"])
	registry.register_node(LIB_ID, "separate_color", SeparateColorModule, ["SeparateColorModule"])
	registry.register_node(LIB_ID, "separate_xyz", SeparateXYZModule, ["SeparateXYZModule"])
	registry.register_node(LIB_ID, "math", MathModule, ["MathModule"])
	registry.register_node(LIB_ID, "normal_map", NormalMapModule, ["NormalMapModule"])
	registry.register_node(LIB_ID, "noise_texture", NoiseTextureModule, ["TexNoiseModule"])
	registry.register_node(LIB_ID, "mix", MixModule, ["MixModule"])
	registry.register_node(LIB_ID, "vector_math", VectorMathModule, ["VectorMathModule"])
	registry.register_node(LIB_ID, "map_range", MapRangeModule, ["MapRangeModule"])
	registry.register_node(LIB_ID, "tex_white_noise", TexWhiteNoiseModule, ["TexWhiteNoiseModule"])
	registry.register_node(LIB_ID, "tex_image", TextureImageModule, ["TexImageModule"])
	registry.register_node(LIB_ID, "bump", BumpModule, ["BumpModule"])
	registry.register_node(LIB_ID, "color_ramp", ColorRampModule, ["ColorRampModule"])



static func register_includes(registry: LibraryRegistry) -> void:
		registry.register_include(LIB_ID, "MATERIAL", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/material.gdshaderinc")
		registry.register_include(LIB_ID, "TEX_COORD", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/tex_coord.gdshaderinc")
		registry.register_include(LIB_ID, "MAPPING", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/mapping.gdshaderinc")
		registry.register_include(LIB_ID, "BSDF_PRINCIPLED", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/BSDF_principled.gdshaderinc")
		registry.register_include(LIB_ID, "TEX_IMAGE", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Tex_image.gdshaderinc")
		registry.register_include(LIB_ID, "TEX_NOISE", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Tex_noise.gdshaderinc")
		registry.register_include(LIB_ID, "BUMP", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Bump.gdshaderinc")
		registry.register_include(LIB_ID, "NORMAL_MAP", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/normal_map.gdshaderinc")
		registry.register_include(LIB_ID, "BLENDER_HASH", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/blender_hash.gdshaderinc")
		registry.register_include(LIB_ID, "NOISE_BASE", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/noise_base.gdshaderinc")
		registry.register_include(LIB_ID, "FRACTAL_NOISE", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/fractal_noise.gdshaderinc")
		registry.register_include(LIB_ID, "NOISE_TEXTURE", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/noise_texture.gdshaderinc")
		registry.register_include(LIB_ID, "COLOR_CONVERSIONS", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/color_conversions.gdshaderinc")
		registry.register_include(LIB_ID, "MIX_MODES", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/mix_modes.gdshaderinc")
		registry.register_include(LIB_ID, "MIX_FUNCTIONS", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/mix_functions.gdshaderinc")
		registry.register_include(LIB_ID, "COLOR_RAMP", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/color_ramp.gdshaderinc")
