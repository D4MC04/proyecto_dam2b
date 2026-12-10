class_name SectorsCloseUp
extends Control

# Mesa del radar de cerca: MainMenu se acerca a la mesa de la oficina (RadarConsole) y, por el camino,
# esta la sustituye. Se dibuja como la mesa de center_static.png (gen_center.py › build_table): el
# mismo bisel de metal, los proyectores ámbar de las esquinas, los pilotos cian de arriba (que
# parpadean como los de la oficina) y el canto de delante. Con `tilt` 1 tiene justo la forma de la mesa
# de la oficina acercada (en trapecio, con el canto y sus píxeles a la escala de la oficina), así que el
# cambio no se ve; al bajar a 0 se endereza hasta verse de frente, nítida y a PIXEL px por píxel, y el
# canto desaparece, como si la vista girara hacia la mesa. Dentro, `Screen` (shader office_radar, con el
# mismo trapecio) pinta la cuadrícula de la pantalla y encima la textura de RadarViewport, así que
# mientras la pantalla de Sectores sigue ahí ya se ve en su sitio; al acabar, MainMenu pone la pantalla
# de Sectores encima, igual.

# Tamaño en píxeles del menú de cada píxel de la mesa de frente (la oficina se acerca más o menos al doble).
const PIXEL: int = 2
# Bisel de la mesa desde fuera hacia la pantalla: (luz arriba e izquierda, sombra abajo y derecha).
const PROFILE: Array[Array] = [
	[OfficePaint.OUTLINE, OfficePaint.OUTLINE],
	[OfficePaint.OUTLINE, OfficePaint.OUTLINE],
	[OfficePaint.METAL_SHINE, OfficePaint.METAL],
	[OfficePaint.METAL_LIGHT, OfficePaint.METAL_DARK],
	[OfficePaint.METAL, OfficePaint.METAL],
	[OfficePaint.METAL, OfficePaint.METAL],
	[OfficePaint.METAL_LIGHT, OfficePaint.METAL],
	[OfficePaint.METAL, OfficePaint.METAL],
	[OfficePaint.METAL, OfficePaint.METAL],
	[OfficePaint.METAL_DARK, OfficePaint.METAL_DARK],
	[OfficePaint.METAL_DARK, OfficePaint.METAL_DARK],
	[OfficePaint.WALL_LIGHT, OfficePaint.WALL_LIGHT],
	[OfficePaint.OUTLINE, OfficePaint.OUTLINE],
	[OfficePaint.OUTLINE, OfficePaint.OUTLINE],
]
# Proyector de las esquinas (12x8 píxeles de la mesa), como EMIT en gen_center.py.
const PROJECTOR: Array[String] = [
	"oooooooooooo",
	"ommmmmmmmmmo",
	"omhaaaaaahso",
	"omaccccccaso",
	"omacbbbbcaso",
	"omaccccccaso",
	"omssssssssso",
	"oooooooooooo",
]
const PROJECTOR_COLORS: Dictionary[String, Color] = {
	"o": OfficePaint.OUTLINE, "m": OfficePaint.METAL_LIGHT, "h": OfficePaint.METAL_SHINE,
	"a": OfficePaint.AMBER_DARK, "c": OfficePaint.AMBER, "b": OfficePaint.AMBER_LIGHT, "s": OfficePaint.METAL_DARK,
}
# Canto de delante de la mesa (gen_center.py › TABLE_EDGE), de arriba abajo; la última fila es el
# contorno (como lo deja thickness()).
const EDGE: Array[Color] = [OfficePaint.METAL_DARK, OfficePaint.METAL_DARK, Color("#4f596d"), Color("#4f596d"),
		Color("#3a4256"), Color("#3a4256"), Color("#2c3446"), OfficePaint.OUTLINE]

# Trapecio con las bases en horizontal: arriba (`top`) y abajo (`bottom`, el borde de debajo de la
# última fila), y la x de los dos extremos de cada una.
class Trapezoid:
	var top: float
	var bottom: float
	var tl: float
	var tr: float
	var bl: float
	var br: float

	func _init(top_y: float, bottom_y: float, top_left: float, top_right: float, bottom_left: float, bottom_right: float) -> void:
		top = top_y
		bottom = bottom_y
		tl = top_left
		tr = top_right
		bl = bottom_left
		br = bottom_right

	static func from_rect(r: Rect2) -> Trapezoid:
		return Trapezoid.new(r.position.y, r.end.y, r.position.x, r.end.x, r.position.x, r.end.x)

	func lerp_to(other: Trapezoid, weight: float) -> Trapezoid:
		return Trapezoid.new(lerpf(top, other.top, weight), lerpf(bottom, other.bottom, weight), lerpf(tl, other.tl, weight),
				lerpf(tr, other.tr, weight), lerpf(bl, other.bl, weight), lerpf(br, other.br, weight))

	# Con la escala `scale` y luego el desplazamiento `offset`.
	func transformed(scale: Vector2, offset: Vector2) -> Trapezoid:
		return Trapezoid.new(top * scale.y + offset.y, bottom * scale.y + offset.y, tl * scale.x + offset.x,
				tr * scale.x + offset.x, bl * scale.x + offset.x, br * scale.x + offset.x)

	func left_at(y: float) -> float:
		return lerpf(tl, bl, (y - top) / (bottom - top))

	func right_at(y: float) -> float:
		return lerpf(tr, br, (y - top) / (bottom - top))

@onready var screen: ColorRect = $Screen

## Pilotos de la vista central (los pone MainMenu): los de la mesa parpadean igual que en la oficina.
var lights: OfficeLights

# Pantalla (dentro del bisel) y mesa entera de frente, en píxeles del menú.
var _screen_rect: Rect2i
var _body: Rect2i
# Mesa de la oficina (sin el canto) y su pantalla, en píxeles de la vista, de OfficeLayout.
var _office_face: Trapezoid
var _office_inner: Trapezoid
# Borde de abajo del canto, en la vista.
var _office_edge_bottom: float
# Pilotos de la mesa: rectángulo en la vista (para OfficeLights), fila desde arriba de la mesa y parte
# del ancho de esa fila (0 a 1) donde empiezan.
var _leds: Array[Dictionary] = []
# Inclinación (1 la mesa de la oficina, 0 de frente) y transformación que lleva la vista a la mesa de
# cerca (escala y desplazamiento al final del zoom).
var _tilt: float = 0.0
var _office_scale: Vector2 = Vector2.ONE
var _office_offset: Vector2 = Vector2.ZERO
# Lo que se pinta ahora: cara de la mesa, pantalla, borde de abajo del canto y tamaño de un píxel de la mesa.
var _face: Trapezoid
var _inner: Trapezoid
var _edge_bottom: float
var _pixel: Vector2

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var table_in: Dictionary = OfficeLayout.CENTER.table_in
	var table_out: Array = OfficeLayout.CENTER.table_out
	_office_inner = Trapezoid.new(table_in.top, table_in.bot + 1, table_in.tl, table_in.tr, table_in.bl, table_in.br)
	# table_out es el contorno con el canto (que baja en vertical desde la cara): la cara acaba
	# PROFILE.size() filas por debajo de la pantalla.
	_office_face = Trapezoid.new(table_out[0][1], _office_inner.bottom + PROFILE.size(), table_out[0][0], table_out[1][0],
			table_out[3][0], table_out[2][0])
	_office_edge_bottom = table_out[2][1] + 1
	for led: Dictionary in OfficeLayout.CENTER.leds:
		var y: float = led.y
		var left: float = _office_face.left_at(y)
		if y >= _office_face.top and y < _office_face.top + PROFILE.size() and led.x >= left and led.x < _office_face.right_at(y):
			_leds.append({"rect": Rect2i(led.x, led.y, led.w, led.h), "row": y - _office_face.top,
					"along": (led.x - left) / (_office_face.right_at(y) - left)})
	_layout()

## Coloca la pantalla de la mesa de frente en `rect` (en píxeles del menú; el bisel va por fuera) y le
## pasa la textura que enseña: `texture` es la vista entera (`view_size`), de la que se ve la parte de `rect`.
func set_screen(rect: Rect2, texture: Texture2D, view_size: Vector2) -> void:
	_screen_rect = Rect2i(rect.position.round(), rect.size.round())
	_body = _screen_rect.grow(PROFILE.size() * PIXEL)
	var material: ShaderMaterial = screen.material as ShaderMaterial
	material.set_shader_parameter(&"screen_texture", texture)
	material.set_shader_parameter(&"crop", Vector4(rect.position.x / view_size.x, rect.position.y / view_size.y,
			rect.size.x / view_size.x, rect.size.y / view_size.y))
	_layout()

## Mesa entera de frente (con el bisel) en la vista, para que MainMenu sepa adónde acercarse.
func get_body_rect() -> Rect2:
	return Rect2(_body)

## Inclinación: 1 con la forma de la mesa de la oficina acercada, 0 de frente. `office_scale` y
## `office_offset` llevan la vista a la mesa de cerca (la oficina al final del zoom).
func set_tilt(tilt: float, office_scale: Vector2, office_offset: Vector2) -> void:
	_tilt = tilt
	_office_scale = office_scale
	_office_offset = office_offset
	_layout()

func _process(_delta: float) -> void:
	# Los pilotos parpadean.
	if is_visible_in_tree():
		queue_redraw()

# Mezcla la mesa de frente y la de la oficina según `_tilt` y coloca la pantalla.
func _layout() -> void:
	if _office_face == null:
		return
	_face = Trapezoid.from_rect(Rect2(_body)).lerp_to(_office_face.transformed(_office_scale, _office_offset), _tilt)
	_inner = Trapezoid.from_rect(Rect2(_screen_rect)).lerp_to(_office_inner.transformed(_office_scale, _office_offset), _tilt)
	_edge_bottom = lerpf(_body.end.y, _office_edge_bottom * _office_scale.y + _office_offset.y, _tilt)
	_pixel = (Vector2.ONE * PIXEL).lerp(_office_scale, _tilt)
	# La pantalla, en sus propios píxeles: de frente los del menú y en la oficina los de la vista (así
	# las líneas y el borde de la cuadrícula salen como en la oficina).
	var screen_pixel: Vector2 = Vector2.ONE.lerp(_office_scale, _tilt)
	var left: float = minf(_inner.tl, _inner.bl)
	var right: float = maxf(_inner.tr, _inner.br)
	screen.position = Vector2(left, _inner.top)
	screen.scale = screen_pixel
	screen.size = Vector2(right - left, _inner.bottom - _inner.top) / screen_pixel
	var material: ShaderMaterial = screen.material as ShaderMaterial
	material.set_shader_parameter(&"rect_size", screen.size)
	material.set_shader_parameter(&"top_span", Vector2(_inner.tl - left, _inner.tr - left) / screen_pixel.x)
	material.set_shader_parameter(&"bottom_span", Vector2(_inner.bl - left, _inner.br - left) / screen_pixel.x)
	queue_redraw()

func _draw() -> void:
	if _face == null:
		return
	_draw_edge()
	_draw_bevel()
	var projector: Vector2 = Vector2(PROJECTOR[0].length(), PROJECTOR.size())
	_draw_projector(Vector2(_face.tl + _pixel.x, _face.top + _pixel.y))
	_draw_projector(Vector2(_face.tr - (projector.x + 1.0) * _pixel.x, _face.top + _pixel.y))
	_draw_projector(Vector2(_face.bl + _pixel.x, _face.bottom - (projector.y + 1.0) * _pixel.y))
	_draw_projector(Vector2(_face.br - (projector.x + 1.0) * _pixel.x, _face.bottom - (projector.y + 1.0) * _pixel.y))
	_draw_leds()

# Canto de delante, debajo de la cara: una fila por color, con contorno a los lados. De frente no se ve.
func _draw_edge() -> void:
	var row: float = (_edge_bottom - _face.bottom) / EDGE.size()
	if row <= 0.0:
		return
	var width: float = _face.br - _face.bl
	for i: int in EDGE.size():
		var y: float = _face.bottom + i * row
		draw_rect(Rect2(_face.bl, y, width, row), EDGE[i])
		draw_rect(Rect2(_face.bl, y, _pixel.x, row), OfficePaint.OUTLINE)
		draw_rect(Rect2(_face.br - _pixel.x, y, _pixel.x, row), OfficePaint.OUTLINE)

# Bisel: cada anillo de PROFILE es un trapecio entre la cara y la pantalla. Como la mesa de frente
# hecha con píxeles: la fila de abajo y la columna de la derecha en sombra enteras, y la de arriba y la
# de la izquierda con luz hasta ellas.
func _draw_bevel() -> void:
	var rings: int = PROFILE.size()
	for i: int in rings:
		var outer: Trapezoid = _face.lerp_to(_inner, float(i) / rings)
		var inner: Trapezoid = _face.lerp_to(_inner, float(i + 1) / rings)
		var light: Color = PROFILE[i][0]
		var shadow: Color = PROFILE[i][1]
		# Abajo y derecha, en sombra.
		_quad(Vector2(outer.left_at(inner.bottom), inner.bottom), Vector2(outer.right_at(inner.bottom), inner.bottom),
				Vector2(outer.br, outer.bottom), Vector2(outer.bl, outer.bottom), shadow)
		_quad(Vector2(inner.right_at(outer.top), outer.top), Vector2(outer.tr, outer.top),
				Vector2(outer.br, outer.bottom), Vector2(inner.right_at(outer.bottom), outer.bottom), shadow)
		# Arriba e izquierda, con luz.
		_quad(Vector2(outer.tl, outer.top), Vector2(inner.right_at(outer.top), outer.top),
				Vector2(inner.right_at(inner.top), inner.top), Vector2(outer.left_at(inner.top), inner.top), light)
		_quad(Vector2(outer.tl, outer.top), Vector2(inner.left_at(outer.top), outer.top),
				Vector2(inner.left_at(inner.bottom), inner.bottom), Vector2(outer.left_at(inner.bottom), inner.bottom), light)

func _quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([a, b, c, d]), color)

func _draw_projector(at: Vector2) -> void:
	for y: int in PROJECTOR.size():
		for x: int in PROJECTOR[y].length():
			draw_rect(Rect2(at + Vector2(x, y) * _pixel, _pixel), PROJECTOR_COLORS[PROJECTOR[y][x]])

# Los pilotos de la mesa de la oficina, en su fila y repartidos por el ancho igual que allí, con su hueco.
func _draw_leds() -> void:
	for led: Dictionary in _leds:
		var rect: Rect2i = led.rect
		var y: float = _face.top + led.row * _pixel.y
		var left: float = _face.left_at(y)
		var at: Vector2 = Vector2(left + led.along * (_face.right_at(y) - left), y)
		var box: Rect2 = Rect2(at, Vector2(rect.size) * _pixel)
		draw_rect(box.grow_individual(_pixel.x, _pixel.y, _pixel.x, _pixel.y), OfficePaint.OUTLINE)
		draw_rect(box, lights.led_color(rect) if lights else OfficePaint.CYAN)
