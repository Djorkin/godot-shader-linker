# Godot Shader Linker (GSL)

**Godot Shader Linker** brings procedural materials from Blender into Godot **without baking textures**. It reads the material graph in Blender's Shader Editor and generates a Godot shader from the supported nodes and their connections.

[About the project](docs/EN/ABOUT.md) · [Русский](docs/RU/README.md)

## Video demos

- [Silver Frost in Blender and Godot](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/Silver-Frost-Blender-Godot.mp4) (10 s)
- [Import a material and adjust frost in the Inspector](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/GSL-Silver-Frost-Workflow.mp4) (48 s)
- [Transfer five materials, including two separate ornament caps](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/GSL-Five-Materials.mp4) (51 s)

## How it works

A typical model export from Blender to Godot can transfer geometry, textures, and basic material properties. If a node graph generates the surface pattern, you often have to bake it into a texture or recreate it by hand in the engine.

GSL transfers the calculations that produce the pattern. The Blender add-on sends the active material's node graph through a local server. The Godot plugin turns that graph into a shader and lets you save it as a shader file (`.gdshader`) or a ready-to-use material (`.tres`).

Godot evaluates the pattern on the GPU in real time. You can edit shader parameters in the Inspector and animate them with GDScript or `AnimationPlayer`. For example, if one parameter controls a material's brightness in Blender, you can animate that parameter directly in Godot after import.

## Key features

- Import a Blender material graph in one click.
- Generate shaders (`.gdshader`) and materials (`.tres`).
- Preserve procedural logic without baking textures.
- Import textures used by the material automatically.
- Edit material parameters in the Inspector.
- Animate parameters with GDScript or `AnimationPlayer`.
- Inspect and edit the generated shader code.

<details>
<summary>Earlier demos (GSL v0.2.0)</summary>

<p align="center">
  <em>Linking a Blender material → Godot shader (GSL v0.2.0)</em>
  <img src="https://github.com/Djorkin/godot-shader-linker/releases/download/v0.2.0/1.gif" alt="GSL demo 1" width="720"><br>
</p>

<p align="center">
  <img src="https://github.com/Djorkin/godot-shader-linker/releases/download/v0.2.0/3.gif" alt="GSL demo 3" width="720">
</p>
</details>

## Installation

> GSL v1.0.0-alpha requires Godot 4.5 or later and Blender 5.3.
> Changes to the architecture and libraries may affect compatibility with materials created using earlier versions of GSL.

1. Extract [GSL-Godot.zip](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/GSL-Godot.zip) into your Godot project root so that `addons/godot_shader_linker_(gsl)` sits alongside your other plugins.
2. In Godot, go to **Project → Project Settings → Plugins** and enable **Godot Shader Linker (GSL)**.
3. Open the **Shader Linker** tab in the editor's bottom panel.

## Installing the Blender add-on

### Option 1 — Install from ZIP (recommended)

1. Download `GSL_blender_exp.zip` for your version of GSL from the [releases page](https://github.com/Djorkin/godot-shader-linker/releases).
2. In Blender, open **Edit → Preferences → Add-ons** and choose **Install from Disk** from the menu.
3. Select `GSL_blender_exp.zip` and enable **GSL Exporter** in the add-on list.
4. In Godot, check that the **Shader Linker** panel shows **Connected to Blender**.

### Option 2 — Use a scripts directory (for development)

1. In Blender, open **Edit → Preferences → File Paths → Script Directories** and click **Add**.
2. Select `addons/godot_shader_linker_(gsl)/main/transport/Blender_Godot/Blender_side` in your Godot project. This directory contains `addons/GSL_blender_exp`.
3. Restart Blender and enable **GSL Exporter** under **Add-ons**.
4. In Godot, check that the **Shader Linker** panel shows **Connected to Blender**.

## Quick start

1. In Blender, select the object and make the material you want to transfer active in the **Shader Editor**.
2. In Godot, open **Shader Linker** and click **Create Shader** or **Create Material**.
3. Choose where to save the shader (`.gdshader`) or material (`.tres`).
4. If you saved only the shader, assign it to a new `ShaderMaterial`. Apply the material to a `MeshInstance3D` and check the result.

## Supported nodes

- Coordinates
  - Texture Coordinate
  - Mapping
- Textures
  - Image Texture (Flat, Box, Sphere, and Tube projections, Linear and Closest interpolation, Repeat and Extend modes)
  - Noise Texture (including fractal noise)
  - White Noise Texture
- Color
  - Mix
  - Color Ramp (Linear and Constant)
- Converters
  - Map Range
  - Combine Color
  - Separate Color
  - Combine XYZ
  - Separate XYZ
- Math
  - Math (supported operations include Add, Subtract, Multiply, Divide, Power, Modulo, Floor, Ceil, Truncate, Ping-Pong, Arctan2, and Compare)
  - Vector Math (Add, Subtract, Multiply, Divide, Dot Product, Cross Product, Normalize, Length, Distance, Scale, Project, Reflect, Refract, Wrap, and Snap)
- Normals and surface detail
  - Normal Map (Tangent Space)
  - Bump (results may differ from Blender, and some node combinations may cause errors)
- Shading
  - Principled BSDF (basic features with simplified coat shading)
- Output
  - Material Output

## Known issues

> GSL reproduces the calculations performed by supported nodes. Differences between the Blender and Godot renderers can affect how materials look, especially with complex lighting, transparency, Transmission, and Bump.

- For materials with `Transmission > 0`, set the mesh instance's `transparency` above zero to prevent the object from appearing black.
- Before overwriting a material or shader, close the shader in Godot's Shader Editor. Otherwise, the editor may keep the previous version.
- For materials that use `Generated` coordinates, run **Bake AABB** before previewing the result.
- Some node combinations can produce an unfiltered signal that causes visible aliasing.

## Matching the Blender preview

- Match the camera perspective in Godot and Blender.
- Add a `WorldEnvironment` in Godot, load the same HDRI into the `Sky`, and rotate the sky by 90°.
- Under **Tonemap**, select **Linear**.

## License

GSL is distributed under the [GPL-3.0-or-later license](LICENSE).

## Attributions

Parts of GSL are adapted from Blender's source code (GPL-2.0-or-later) to match Blender's behavior as closely as possible.

- GPU Vector Math and utilities
  - source/blender/gpu/shaders/common/gpu_shader_math_vector_lib.glsl
  - source/blender/gpu/shaders/common/gpu_shader_math_base_lib.glsl
  - source/blender/gpu/shaders/material/gpu_shader_material_vector_math.glsl
- Color Ramp
  - source/blender/gpu/shaders/common/gpu_shader_common_color_ramp.glsl
- Principled BSDF and related utilities
  - source/blender/gpu/shaders/material/gpu_shader_material_principled.glsl
- Bump
  - source/blender/gpu/shaders/material/gpu_shader_material_bump.glsl
- Image Texture / projections and sampling
  - source/blender/gpu/shaders/material/gpu_shader_material_tex_image.glsl
- Noise / Fractal Noise
  - source/blender/gpu/shaders/material/gpu_shader_material_noise.glsl
- Hash/noise helpers
  - source/blender/gpu/shaders/common/gpu_shader_common_hash.glsl
- Color conversions (Cycles)
  - intern/cycles/kernel/svm/node_color.h (partial utilities port)

The headers of the corresponding `.gdshaderinc` files also reference the original implementations and formulas.


