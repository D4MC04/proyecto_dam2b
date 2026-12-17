class_name TiltedScreen
extends ColorRect

# Enseña una parte de la textura de un SubViewport (la Navedex o la consola de opciones de cerca, que
# ocupan la vista entera) llevada a un trapecio, con el shader close_up_tilt.

const SHADER: Shader = preload("res://resources/shaders/close_up_tilt.gdshader")
# Tamaño de la vista que pinta la textura (el de los SubViewport con size_2d_override).
const VIEW_SIZE: Vector2 = Vector2(960.0, 540.0)

## La textura que se enseña (la de un SubViewport).
var texture: Texture2D:
	set(value):
		texture = value
		_material().set_shader_parameter(&"screen_texture", value)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Lleva `source` (en píxeles de la vista de la textura) a `face` (en coordenadas del padre).
func place(face: SectorsCloseUp.Trapezoid, source: Rect2) -> void:
	var left: float = minf(face.tl, face.bl)
	size = Vector2(maxf(face.tr, face.br) - left, face.bottom - face.top)
	position = Vector2(left, face.top)
	var material: ShaderMaterial = _material()
	material.set_shader_parameter(&"rect_size", size)
	material.set_shader_parameter(&"top_span", Vector2(face.tl, face.tr) - Vector2.ONE * left)
	material.set_shader_parameter(&"bottom_span", Vector2(face.bl, face.br) - Vector2.ONE * left)
	material.set_shader_parameter(&"crop", Vector4(source.position.x / VIEW_SIZE.x, source.position.y / VIEW_SIZE.y,
			source.size.x / VIEW_SIZE.x, source.size.y / VIEW_SIZE.y))

func _material() -> ShaderMaterial:
	if material == null:
		var shader_material: ShaderMaterial = ShaderMaterial.new()
		shader_material.shader = SHADER
		material = shader_material
	return material as ShaderMaterial
