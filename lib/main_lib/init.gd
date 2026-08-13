@tool
extends Resource

const LIB_ID := "gsl.main"
#const MaterialOutputNode := preload("res://addons/godot_shader_linker_(gsl)/lib/main_lib/nodes/Material_Output.gd")


static func register(registry: LibraryRegistry) -> void:
	#registry.register_node(LIB_ID, "material_output", MaterialOutputNode, ["OutputMaterialModule"])
	pass


static func register_includes(registry: LibraryRegistry) -> void:
	registry.register_include(LIB_ID, "COORDS", "res://addons/godot_shader_linker_(gsl)/lib/main_lib/inc/coords.gdshaderinc")
	registry.register_include(LIB_ID, "EVAL", "res://addons/godot_shader_linker_(gsl)/lib/main_lib/inc/eval.gdshaderinc")
	registry.register_include(LIB_ID, "PHYSICAL", "res://addons/godot_shader_linker_(gsl)/lib/main_lib/inc/physical.gdshaderinc")
	registry.register_include(LIB_ID, "MATH", "res://addons/godot_shader_linker_(gsl)/lib/main_lib/inc/math.gdshaderinc")
	registry.register_include(LIB_ID, "MATERIAL", "res://addons/godot_shader_linker_(gsl)/lib/main_lib/inc/struct_Material.gdshaderinc")
	registry.register_include(LIB_ID, "MATERIAL_OUT", "res://addons/godot_shader_linker_(gsl)/lib/blender_lib/inc/Material_Output.gdshaderinc")
	registry.register_include(LIB_ID, "STRUCT_TEX_IMG", "res://addons/godot_shader_linker_(gsl)/lib/main_lib/inc/struct_Tex_img.gdshaderinc")
	registry.register_include(LIB_ID, "STRUCT_NOISE_PARAMS", "res://addons/godot_shader_linker_(gsl)/lib/main_lib/inc/struct_noise_params.gdshaderinc")
