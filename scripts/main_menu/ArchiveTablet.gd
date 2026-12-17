class_name ArchiveTablet
extends OfficeObject

# Tablet del Archivo en su bandeja de la consola inclinada: abre la Navedex. La bandeja es parte de
# center_static.png y la tablet es tablet.png (terminal de mano militar: carcasa de metal con asas y
# tres botones físicos abajo; tablet_turrets.png con TORRETAS encendido). Su pantalla es la Navedex de
# verdad, como la mesa del radar enseña la pantalla de Sectores: MainMenu la pinta en NavedexViewport y
# `Screen` (un TiltedScreen) lleva la pantalla del terminal al trapecio de la de la tablet. Con el ratón
# encima la tablet sube un poco, como para sacarla, con su sombra, se enciende la luz del fondo de la
# bandeja y baja una línea de escaneo.

const TABLET: Texture2D = preload("res://assets/sprites/office/tablet.png")
const TABLET_TURRETS: Texture2D = preload("res://assets/sprites/office/tablet_turrets.png")
# Cuánto sube la tablet con el ratón encima y lo deprisa que llega.
const LIFT: int = 8
const LIFT_SPEED: float = 12.0
const SHADOW: Color = Color(0, 0, 0, 0.45)
# Carcasa de tablet.png sin las asas, en píxeles del sprite: filas de arriba y de abajo (por fuera) y
# sus lados en esas filas (el derecho por fuera), medidos en el sprite.
const BODY: Dictionary = {"top": 0.0, "bot": 160.0, "tl": 3.0, "tr": 100.5, "bl": 15.0, "br": 126.5}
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

func _ready() -> void:
	super()
	_tablet = OfficeLayout.CENTER.tablet
	_screen = _tablet.screen
	_screen_view = TiltedScreen.new()
	_screen_view.name = "Screen"
	add_child(_screen_view)
	# La línea de escaneo va encima de la pantalla.
	_scan_layer = Control.new()
	_scan_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scan_layer.draw.connect(_draw_scan)
	add_child(_scan_layer)

## Textura de NavedexViewport, de la que se enseña la pantalla de la Navedex.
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

# Esquina de arriba a la izquierda de tablet.png tal como se ve ahora (con lo que esté sacada), en la vista.
func _origin() -> Vector2:
	return Vector2(_tablet.x, _tablet.y - roundi(_lift * LIFT))

## Terminal de la Navedex (Navedex.FRAME_SIZE) con la forma de la tablet tal como se ve ahora, en la
## vista: su carcasa (Navedex.BODY_RECT) sobre la de la tablet (BODY) y las asas por fuera, a la misma
## escala de cada fila. MainMenu cambia la tablet por la Navedex con esta forma.
func get_face() -> SectorsCloseUp.Trapezoid:
	var origin: Vector2 = _origin()
	var body: Rect2 = Rect2(Navedex.BODY_RECT)
	var frame_width: float = Navedex.FRAME_SIZE.x
	# Lados del terminal a partir de los de la carcasa de una fila (izquierdo, derecho).
	var span: Callable = func(left: float, right: float) -> Vector2:
		var per_pixel: float = (right - left) / body.size.x
		return Vector2(origin.x + left - body.position.x * per_pixel, origin.x + right + (frame_width - body.end.x) * per_pixel)
	var top: Vector2 = span.call(BODY.tl, BODY.tr)
	var bottom: Vector2 = span.call(BODY.bl, BODY.br)
	return SectorsCloseUp.Trapezoid.new(origin.y + BODY.top, origin.y + BODY.bot, top.x, top.y, bottom.x, bottom.y)

## Pantalla de la tablet tal como se ve ahora, en la vista: ahí cae la de la Navedex (Navedex.get_screen_rect()).
func get_screen_face() -> SectorsCloseUp.Trapezoid:
	var origin: Vector2 = _origin()
	return SectorsCloseUp.Trapezoid.new(origin.y + _screen.top, origin.y + _screen.bot + 1, origin.x + _screen.tl,
			origin.x + _screen.tr, origin.x + _screen.bl, origin.x + _screen.br)

func _draw_object() -> void:
	var lift: int = roundi(_lift * LIFT)
	var light: Array = OfficeLayout.CENTER.tray_light
	var light_at: Vector2i = Vector2i(to_local_point(Vector2(light[0], light[1])))
	OfficePaint.rect(self, Rect2i(light_at, Vector2i(light[2], 1)), OfficePaint.CYAN if hovered or held else OfficePaint.SCREEN_LINE)
	if lift > 0:
		var s: Dictionary = _tablet.shadow
		var shadow: PackedVector2Array = PackedVector2Array([Vector2(s.tl + 2, s.top + 4), Vector2(s.tr + 2, s.top + 4),
				Vector2(s.br + 2, s.bot + 2), Vector2(s.bl + 2, s.bot + 2)])
		for i: int in shadow.size():
			shadow[i] = to_local_point(shadow[i])
		draw_colored_polygon(shadow, SHADOW)
	var turrets: bool = navedex != null and navedex.is_turret_tab()
	draw_texture(TABLET_TURRETS if turrets else TABLET, to_local_point(_origin()))
	if navedex != null:
		_screen_view.place(get_screen_face().transformed(Vector2.ONE, -position), navedex.get_screen_rect())
	_scan_layer.queue_redraw()

# Línea de escaneo que baja por la pantalla con el ratón encima, fila a fila del trapecio.
func _draw_scan() -> void:
	if not hovered:
		return
	var rows: int = _screen.bot - _screen.top + 1
	var row: int = int(time * SCAN_SPEED) % rows
	var origin: Vector2 = to_local_point(_origin())
	for y: int in range(row, mini(row + SCAN_HEIGHT, rows)):
		var span: Vector2 = OfficePaint.quad_span(_screen, y)
		_scan_layer.draw_rect(Rect2(origin + Vector2(span.x, _screen.top + y), Vector2(span.y - span.x, 1.0)), SCAN_COLOR)

# Los corchetes siguen el contorno inclinado de la bandeja.
func hover_quad() -> PackedVector2Array:
	return to_local_quad(OfficeLayout.CENTER.tray_quad)
