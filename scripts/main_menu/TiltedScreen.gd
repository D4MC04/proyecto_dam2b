class_name TiltedScreen
extends ColorRect

# Enseña una parte de la textura de un SubViewport (la Navedex o la consola de opciones de cerca, que
# ocupan la vista entera) llevada a un trapecio, con el shader close_up_tilt. Opcionalmente, una parte
# de dentro de esa zona (la pantalla de la Navedex) cae justo en otro trapecio de dentro (la pantalla
# de la tablet de la oficina), y lo de alrededor se estira hasta el contorno.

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

## Lleva `source` (en píxeles de la vista de la textura) a `face` (en coordenadas del padre). Con
## `inner`, `source_inner` (dentro de `source`) cae justo en él.
func place(face: SectorsCloseUp.Trapezoid, source: Rect2, inner: SectorsCloseUp.Trapezoid = null,
		source_inner: Rect2 = Rect2()) -> void:
	var left: float = minf(face.tl, face.bl)
	size = Vector2(maxf(face.tr, face.br) - left, face.bottom - face.top)
	position = Vector2(left, face.top)
	var material: ShaderMaterial = _material()
	material.set_shader_parameter(&"rect_size", size)
	material.set_shader_parameter(&"crop", Vector4(source.position.x / VIEW_SIZE.x, source.position.y / VIEW_SIZE.y,
			source.size.x / VIEW_SIZE.x, source.size.y / VIEW_SIZE.y))
	if inner == null:
		# Reparto parejo: líneas a un tercio y a dos tercios.
		inner = SectorsCloseUp.Trapezoid.new(lerpf(face.top, face.bottom, 1.0 / 3.0), lerpf(face.top, face.bottom, 2.0 / 3.0),
				0.0, 0.0, 0.0, 0.0)
		for side: int in 2:
			var y: float = inner.top if side == 0 else inner.bottom
			var span: Vector2 = Vector2(face.left_at(y), face.right_at(y))
			var a: float = lerpf(span.x, span.y, 1.0 / 3.0)
			var b: float = lerpf(span.x, span.y, 2.0 / 3.0)
			if side == 0:
				inner.tl = a
				inner.tr = b
			else:
				inner.bl = a
				inner.br = b
		source_inner = Rect2(source.position + source.size / 3.0, source.size / 3.0)
	material.set_shader_parameter(&"top_knots", Vector4(face.tl, inner.left_at(face.top), inner.right_at(face.top), face.tr)
			- Vector4.ONE * left)
	material.set_shader_parameter(&"bottom_knots", Vector4(face.bl, inner.left_at(face.bottom), inner.right_at(face.bottom),
			face.br) - Vector4.ONE * left)
	material.set_shader_parameter(&"v_knots", Vector4(0.0, inner.top - face.top, inner.bottom - face.top, size.y))
	var start: Vector2 = (source_inner.position - source.position) / source.size
	var end: Vector2 = (source_inner.end - source.position) / source.size
	material.set_shader_parameter(&"src_u", Vector4(0.0, start.x, end.x, 1.0))
	material.set_shader_parameter(&"src_v", Vector4(0.0, start.y, end.y, 1.0))

func _material() -> ShaderMaterial:
	if material == null:
		var shader_material: ShaderMaterial = ShaderMaterial.new()
		shader_material.shader = SHADER
		material = shader_material
	return material as ShaderMaterial
