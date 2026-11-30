# SPDX-FileCopyrightText: 2025-2026 D.Jorkin
# SPDX-License-Identifier: GPL-3.0-or-later

@tool
extends GLSLModule


func is_root_node() -> bool:
	return true

func setup() -> void:
	set_node_name("Material Output")
	create_socket(InputSocket.new("Surface", GSLSocket.Type.SHADER))
	
	request_inc("MATERIAL")
	request_inc("MATERIAL_OUT")

	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
			"""
			// {node}: {uid}
			Material mat_{uid} = {surface};
			ALBEDO = mat_{uid}.albedo;
			ROUGHNESS = mat_{uid}.roughness;
			METALLIC = mat_{uid}.metallic;
			#ifdef ALPHA_TRANSFER
				ALPHA = mat_{uid}.alpha;
			#endif
			NORMAL = mat_{uid}.normal;
			SPECULAR = mat_{uid}.specular_level;
			EMISSION = mat_{uid}.emission;
			CLEARCOAT = mat_{uid}.coat_weight;
			CLEARCOAT_ROUGHNESS = mat_{uid}.coat_roughness;
			"""
		).bind_to_socket( 0, true, SocketBind.ANY_SOCKET)
	)

	request_template(
		GLSLCodeTemplate.new(
			GLSLCodeTemplate.Stage.FRAGMENT,
			"""
			// {node}: {uid}
			Material mat_{uid};
			mat_{uid}.albedo = vec3(0.0);
			mat_{uid}.metallic = 0.0;
			mat_{uid}.roughness = 0.5;
			mat_{uid}.alpha = 1.0;
			mat_{uid}.normal = NORMAL;
			mat_{uid}.specular_level = 0.0;
			mat_{uid}.emission = vec3(0.0);
			mat_{uid}.coat_weight = 0.0;
			mat_{uid}.coat_roughness = 0.0;

			ALBEDO = mat_{uid}.albedo;
			ROUGHNESS = mat_{uid}.roughness;
			METALLIC = mat_{uid}.metallic;
			#ifdef ALPHA_TRANSFER
				ALPHA = mat_{uid}.alpha;
			#endif
			NORMAL = mat_{uid}.normal;
			SPECULAR = mat_{uid}.specular_level;
			EMISSION = mat_{uid}.emission;
			CLEARCOAT = mat_{uid}.coat_weight;
			CLEARCOAT_ROUGHNESS = mat_{uid}.coat_roughness;
			"""
		).bind_to_socket(0, false, SocketBind.ANY_SOCKET)
	)
	
	request_render_mode("depth_draw_always")
	request_render_mode("blend_mix")
	request_render_mode("depth_prepass_alpha")
