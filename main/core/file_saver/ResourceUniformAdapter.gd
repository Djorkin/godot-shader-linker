@tool
class_name ResourceUniformAdapter
extends RefCounted


enum GradientMode { ONE_DIMENSIONAL, TWO_DIMENSIONAL }

var gradient_mode: int = GradientMode.ONE_DIMENSIONAL
var gradient_texture_width: int = 256
var noise_texture_size: int = 512
var curve_texture_width: int = 256
var generated: Array[Resource] = []


func adapt(resource: Resource) -> Resource:
	if resource is Texture2D:
		return resource
	
	if resource is Gradient:
		return adapt_gradient(resource)
	
	if resource is FastNoiseLite:
		return adapt_fast_noise(resource)
	
	if resource is Curve:
		return adapt_curve(resource)
	
	if resource is Image:
		return adapt_image(resource)
	
	return null


func adapt_gradient(gradient: Gradient) -> Texture2D:
	if gradient_mode == GradientMode.TWO_DIMENSIONAL:
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.fill_from = Vector2(0.0, 0.0)
		tex.fill_to = Vector2(1.0, 0.0)
		tex.width = gradient_texture_width
		tex.height = gradient_texture_width
		return tex
	
	var tex := GradientTexture1D.new()
	tex.gradient = gradient
	tex.width = gradient_texture_width
	return tex


func adapt_fast_noise(noise: FastNoiseLite) -> Texture2D:
	var tex := NoiseTexture2D.new()
	tex.noise = noise
	tex.width = noise_texture_size
	tex.height = noise_texture_size
	tex.seamless = true
	tex.as_normal_map = false
	return tex


func adapt_curve(curve: Curve) -> Texture2D:
	var tex := CurveTexture.new()
	tex.curve = curve
	tex.width = curve_texture_width
	return tex


func adapt_image(image: Image) -> Texture2D:
	var tex := ImageTexture.new()
	tex.set_image(image)
	return tex


func take_ownership() -> Array[Resource]:
	var owned := generated.duplicate()
	generated.clear()
	return owned
