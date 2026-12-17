class_name ArchiveTablet
extends OfficeObject

# Tablet del Archivo en su bandeja de la consola inclinada: abre la Navedex. La bandeja es parte de
# center_static.png y la tablet es la Navedex de verdad, terminal entero (carcasa, asas, pantalla y
# botones con su texto), como la mesa del radar enseña la pantalla de Sectores: MainMenu la pinta en
# NavedexViewport y `Screen` (un TiltedScreen) la lleva a la forma inclinada de la tablet, la de
# tablet.png (que ya no se pinta). Así, al acercarse, la de cerca es igual. Con el ratón encima la
# tablet sube un poco, como para sacarla, con su sombra, se enciende la luz del fondo de la bandeja y
# baja una línea de escaneo.

# Cuánto sube la tablet con el ratón encima y lo deprisa que llega.
const LIFT: int = 8
const LIFT_SPEED: float = 12.0
const SHADOW: Color = Color(0, 0, 0, 0.45)
# Aumento de la Navedex sobre el tamaño que le da la pantalla de tablet.png, para que llene la bandeja
# como la mesa del radar y la consola de opciones llenan la suya (medido: deja unos 4 px a los lados y
# 12 arriba y abajo, sitio para cuando se saca).
const GROW: float = 1.18
# Línea de escaneo con el ratón encima: velocidad (filas por segundo), alto y color.
const SCAN_SPEED: float = 50.0
const SCAN_HEIGHT: int = 2
const SCAN_COLOR: Color = Color(OfficePaint.CYAN_LIGHT, 0.3)
# Con la Navedex cerrada, cada cuánto pasa sola a la siguiente entrada conocida.
const CYCLE_TIME: float = 3.0

## MainMenu lo pone mientras la Navedex está abierta: la tablet se queda sacada aunque el ratón no esté encima.
var held: bool = false
## La Navedex que enseña la pantalla (la pone MainMenu).
var navedex: Navedex

var _screen_view: TiltedScreen
var _scan_layer: Control
var _cycle_time: float = 0.0
var _lift: float = 0.0
var _tablet: Dictionary
var _screen: Dictionary
# Lo que se mueve el terminal (ya aumentado) para quedar centrado en la bandeja.
var _offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	super()
	_tablet = OfficeLayout.CENTER.tablet
	_screen = _tablet.screen
	# Centro de la bandeja: a media altura, en medio de su fila.
	var tray: Array = OfficeLayout.CENTER.tray_quad
	var tray_mid: float = (tray[0][1] + tray[2][1]) / 2.0
	var v: float = (tray_mid - tray[0][1]) / (tray[2][1] - tray[0][1])
	var tray_center: Vector2 = Vector2((lerpf(tray[0][0], tray[3][0], v) + lerpf(tray[1][0], tray[2][0], v)) / 2.0, tray_mid)
	_offset = (tray_center - _center(_base_face())).round()
	_screen_view = TiltedScreen.new()
	_screen_view.name = "Screen"
	add_child(_screen_view)
	# La línea de escaneo va encima de la pantalla.
	_scan_layer = Control.new()
	_scan_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scan_layer.draw.connect(_draw_scan)
	add_child(_scan_layer)

## Textura de NavedexViewport, de la que se enseña la Navedex.
func set_screen_texture(texture: Texture2D) -> void:
	_screen_view.texture = texture

func _process(delta: float) -> void:
	_lift = lerpf(_lift, 1.0 if hovered or held else 0.0, minf(1.0, delta * LIFT_SPEED))
	# Cerrada, la Navedex va pasando sola de una entrada a otra (y la tablet con ella).
	_cycle_time += delta
	if held or navedex == null:
		_cycle_time = 0.0
	elif _cycle_time >= CYCLE_TIME:
		_cycle_time = 0.0
		navedex.show_next()
	super(delta)
	# Sacada para la Navedex: ni corchetes ni línea de escaneo, que se verían crecer con el zoom.
	if held:
		hovered = false

## Terminal de la Navedex (Navedex.FRAME_SIZE) en la oficina tal como se ve ahora, en la vista:
## _base_face() aumentada GROW veces, centrada en la bandeja y con lo que esté sacada. Guarda sus
## proporciones, así que las letras no se estiran.
func get_face() -> SectorsCloseUp.Trapezoid:
	var base: SectorsCloseUp.Trapezoid = _base_face()
	var center: Vector2 = _center(base)
	return base.transformed(Vector2.ONE * GROW, center * (1.0 - GROW) + _offset - Vector2(0.0, roundi(_lift * LIFT)))

# El terminal con su pantalla (Navedex.SCREEN_RECT, con su borde) sobre el trapecio de la pantalla de
# tablet.png, sin sacar, y lo demás a la misma escala de cada fila.
func _base_face() -> SectorsCloseUp.Trapezoid:
	var origin: Vector2 = Vector2(_tablet.x, _tablet.y)
	var screen: Rect2 = Rect2(Navedex.SCREEN_RECT.grow(1))
	var frame: Vector2 = Vector2(Navedex.FRAME_SIZE)
	var screen_top: float = origin.y + _screen.top
	var screen_rows: float = _screen.bot + 1 - _screen.top
	# Filas de la vista por fila del terminal.
	var rows: float = screen_rows / screen.size.y
	var top: float = screen_top - screen.position.y * rows
	var bottom: float = screen_top + (frame.y - screen.position.y) * rows
	# Lados del terminal en la fila `y` de la vista, a partir de los de la pantalla (alargados).
	var span: Callable = func(y: float) -> Vector2:
		var t: float = (y - screen_top) / screen_rows
		var left: float = origin.x + lerpf(_screen.tl, _screen.bl, t)
		var per_pixel: float = (origin.x + lerpf(_screen.tr, _screen.br, t) - left) / screen.size.x
		return Vector2(left - screen.position.x * per_pixel, left + (frame.x - screen.position.x) * per_pixel)
	var top_span: Vector2 = span.call(top)
	var bottom_span: Vector2 = span.call(bottom)
	return SectorsCloseUp.Trapezoid.new(top, bottom, top_span.x, top_span.y, bottom_span.x, bottom_span.y)

# Centro de un trapecio: a media altura, en medio de su fila.
static func _center(face: SectorsCloseUp.Trapezoid) -> Vector2:
	var y: float = (face.top + face.bottom) / 2.0
	return Vector2((face.left_at(y) + face.right_at(y)) / 2.0, y)

func _draw_object() -> void:
	var lift: int = roundi(_lift * LIFT)
	var light: Array = OfficeLayout.CENTER.tray_light
	var light_at: Vector2i = Vector2i(to_local_point(Vector2(light[0], light[1])))
	OfficePaint.rect(self, Rect2i(light_at, Vector2i(light[2], 1)), OfficePaint.CYAN if hovered or held else OfficePaint.SCREEN_LINE)
	var face: SectorsCloseUp.Trapezoid = get_face().transformed(Vector2.ONE, -position)
	if lift > 0:
		# La sombra, donde estaría la tablet sin sacar, un poco a la derecha y por debajo de su borde de arriba.
		draw_colored_polygon(PackedVector2Array([Vector2(face.tl + 2, face.top + lift + 4), Vector2(face.tr + 2, face.top + lift + 4),
				Vector2(face.br + 2, face.bottom + lift), Vector2(face.bl + 2, face.bottom + lift)]), SHADOW)
	# Igual que el panel de cerca al empezar a enderezarse (MainMenu._set_tilted_zoom con `tilt` 1).
	if navedex != null:
		_screen_view.place(face, navedex.get_body_rect())
	_scan_layer.queue_redraw()

# Línea de escaneo que baja por la pantalla (Navedex.SCREEN_RECT dentro del terminal) con el ratón encima.
func _draw_scan() -> void:
	if not hovered:
		return
	var face: SectorsCloseUp.Trapezoid = get_face().transformed(Vector2.ONE, -position)
	var screen: Rect2 = Rect2(Navedex.SCREEN_RECT)
	var frame: Vector2 = Vector2(Navedex.FRAME_SIZE)
	var top: float = lerpf(face.top, face.bottom, screen.position.y / frame.y)
	var bottom: float = lerpf(face.top, face.bottom, screen.end.y / frame.y)
	var y: float = top + fmod(time * SCAN_SPEED, bottom - top - SCAN_HEIGHT)
	var left: float = lerpf(face.left_at(y), face.right_at(y), screen.position.x / frame.x)
	var right: float = lerpf(face.left_at(y), face.right_at(y), screen.end.x / frame.x)
	_scan_layer.draw_rect(Rect2(roundf(left), roundf(y), roundf(right - left), SCAN_HEIGHT), SCAN_COLOR)

# Los corchetes siguen el contorno inclinado de la bandeja.
func hover_quad() -> PackedVector2Array:
	return to_local_quad(OfficeLayout.CENTER.tray_quad)
