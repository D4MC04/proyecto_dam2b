class_name ArchiveTablet
extends OfficeObject

# Tablet del Archivo en su bandeja de la consola inclinada: abre la Navedex. La bandeja es parte de
# center_static.png y la tablet es tablet.png (terminal de mano militar: carcasa de metal con asas y
# tres botones físicos abajo; tablet_turrets.png con TORRETAS encendido). La pantalla es la Navedex en
# pequeño, a un tercio, y enseña lo mismo que ella (la pestaña y lo elegido al cerrarla): vitrina con
# un trozo de mapa, nombre, la ficha de habilidad o la descripción, stats con barra y el carrusel,
# llevados al trapecio de la tablet. Con el ratón encima la tablet sube un poco, como para sacarla,
# con su sombra, se enciende la luz del fondo de la bandeja y baja una línea de escaneo.

const TABLET: Texture2D = preload("res://assets/sprites/office/tablet.png")
const TABLET_TURRETS: Texture2D = preload("res://assets/sprites/office/tablet_turrets.png")
const SELECTED_FILL: Color = Color("#13414f")
# Cuánto sube la tablet con el ratón encima y lo deprisa que llega.
const LIFT: int = 8
const LIFT_SPEED: float = 12.0
const SHADOW: Color = Color(0, 0, 0, 0.45)
# Maqueta de la pantalla (en píxeles de la pantalla de frente), la Navedex a un tercio: margen,
# celdas del carrusel, alto de las filas de stats y de las pestañas de versión y alto de la vitrina de
# las torretas.
const MARGIN: int = 4
const CELL: int = 13
const CELL_GAP: int = 1
const ROW: int = 5
const VERSION_TAB: int = 7
const TURRET_SHOWCASE: int = 30
# Ancho de una letra del nombre (24 px) y de la descripción (16 px) de la Navedex, a un tercio.
const NAME_CHAR: float = 3.0
const TEXT_CHAR: float = 2.0
const SHIP_SPEED: float = 14.0
const BAR_TIME: float = 0.25
# Las naves y torretas se ven a un tercio, como la Navedex vista desde la oficina.
const MINI: int = 3
# Con la Navedex cerrada, cada cuánto pasa sola a la siguiente entrada conocida.
const CYCLE_TIME: float = 3.0

## MainMenu lo pone mientras la Navedex está abierta: la tablet se queda sacada aunque el ratón no esté encima.
var held: bool = false
## La Navedex de la que se copia lo que se enseña (la pone MainMenu).
var navedex: Navedex

var _lock: Texture2D
# Color de cada icono de stat (el que más se repite).
var _icon_colors: Dictionary[Texture2D, Color] = {}
# Barras: lo que se enseñaba antes, su largo al cambiar y cuándo cambió.
var _shown: InspectableData
var _shown_known: bool = false
var _stats: Array[StatEntry] = []
var _bar_from: Dictionary[String, float] = {}
var _bar_now: Dictionary[String, float] = {}
var _bar_since: float = 0.0
# Vitrina: el mini nivel de la Navedex (mapa real y torreta real, quieto y sin naves) en un SubViewport
# a su tamaño de la Navedex, y de qué es ([lo enseñado, si se conoce, tamaño]).
var _map_view: SubViewport
var _map_showcase: NavedexShowcase
var _map_key: Array = []
# Lo que se pinta suave (a la resolución de la ventana, con filtro lineal, no a píxeles de la oficina):
# la vitrina (recortada a su caja) y las naves y torretas del carrusel. Se apunta al pintar la pantalla.
var _showcase_layer: Control
var _sprite_layer: Control
var _map_quad: PackedVector2Array = []
var _ship_draw: Array = []
var _sprite_draws: Array[Array] = []
var _cycle_time: float = 0.0
var _lift: float = 0.0
var _tablet: Dictionary
var _screen: Dictionary
var _source: Vector2i

func _ready() -> void:
	super()
	_tablet = OfficeLayout.CENTER.tablet
	_screen = _tablet.screen
	_source = OfficePaint.quad_source_size(_screen)
	_lock = TurretButton.get_locked_texture(Vector2i(CELL - 2, CELL - 2) * MINI)
	_showcase_layer = _add_layer(true, _draw_showcase_layer)
	_sprite_layer = _add_layer(false, _draw_sprite_layer)

func _add_layer(clip: bool, draw: Callable) -> Control:
	var layer: Control = Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.clip_contents = clip
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	layer.draw.connect(draw)
	add_child(layer)
	return layer

func _process(delta: float) -> void:
	_lift = lerpf(_lift, 1.0 if hovered or held else 0.0, minf(1.0, delta * LIFT_SPEED))
	# Cerrada, la Navedex va pasando sola de una entrada a otra (y la tablet con ella).
	_cycle_time += delta
	if held or navedex == null or navedex.visible:
		_cycle_time = 0.0
	elif _cycle_time >= CYCLE_TIME:
		_cycle_time = 0.0
		navedex.show_next()
	super(delta)

## Caja de la tablet sacada (con el ratón encima), en coordenadas de la vista.
func get_lifted_rect() -> Rect2:
	return Rect2(_tablet.x, _tablet.y - LIFT, _tablet.w, _tablet.h)

## Terminal de la Navedex (Navedex.FRAME_SIZE) con la forma de la tablet sacada, en la vista: el
## trapecio que deja su pantalla (Navedex.SCREEN_RECT) justo sobre la de la tablet, con sus lados
## alargados por arriba y por abajo. MainMenu cambia la tablet por la Navedex con esta forma.
func get_face() -> SectorsCloseUp.Trapezoid:
	var origin: Vector2 = get_lifted_rect().position
	var screen: Rect2 = Rect2(Navedex.SCREEN_RECT)
	var frame: Vector2 = Vector2(Navedex.FRAME_SIZE)
	var screen_top: float = origin.y + _screen.top
	# Filas de la vista por fila del terminal.
	var rows: float = (_screen.bot + 1 - _screen.top) / screen.size.y
	var top: float = screen_top - screen.position.y * rows
	var bottom: float = screen_top + (frame.y - screen.position.y) * rows
	# Extremos del terminal en la fila `y` de la vista, a partir de los de la pantalla de la tablet.
	var span: Callable = func(y: float) -> Vector2:
		var v: float = (y - screen_top) / (_screen.bot + 1 - _screen.top)
		var left: float = origin.x + lerpf(_screen.tl, _screen.bl, v)
		var per_pixel: float = (origin.x + lerpf(_screen.tr, _screen.br, v) - left) / screen.size.x
		return Vector2(left - screen.position.x * per_pixel, left + (frame.x - screen.position.x) * per_pixel)
	var top_span: Vector2 = span.call(top)
	var bottom_span: Vector2 = span.call(bottom)
	return SectorsCloseUp.Trapezoid.new(top, bottom, top_span.x, top_span.y, bottom_span.x, bottom_span.y)

static func _count_colors(image: Image, block: Rect2i) -> Dictionary[Color, int]:
	var counts: Dictionary[Color, int] = {}
	for y: int in range(block.position.y, block.end.y):
		for x: int in range(block.position.x, block.end.x):
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a >= 0.5:
				counts[pixel] = counts.get(pixel, 0) + 1
	return counts

static func _most_common(counts: Dictionary[Color, int]) -> Color:
	var best: Color = Color.TRANSPARENT
	for color: Color in counts:
		if best.a == 0.0 or counts[color] > counts[best]:
			best = color
	return best

# Frame que toca ahora de la animación de reposo de `frames`, en bucle a su velocidad.
func _frame_now(frames: SpriteFrames) -> Texture2D:
	var animation: StringName = IdlePreview.idle_animation(frames)
	var count: int = frames.get_frame_count(animation)
	return frames.get_frame_texture(animation, int(time * frames.get_animation_speed(animation)) % count)

func _icon_color(icon: Texture2D) -> Color:
	if not _icon_colors.has(icon):
		var image: Image = icon.get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		_icon_colors[icon] = _most_common(_count_colors(image, Rect2i(Vector2i.ZERO, image.get_size())))
	return _icon_colors[icon]

func _draw_object() -> void:
	var lift: int = roundi(_lift * LIFT)
	var light: Array = OfficeLayout.CENTER.tray_light
	var light_at: Vector2i = Vector2i(to_local_point(Vector2(light[0], light[1])))
	OfficePaint.rect(self, Rect2i(light_at, Vector2i(light[2], 1)), OfficePaint.CYAN if hovered else OfficePaint.SCREEN_LINE)
	if lift > 0:
		var s: Dictionary = _tablet.shadow
		var shadow: PackedVector2Array = PackedVector2Array([Vector2(s.tl + 2, s.top + 4), Vector2(s.tr + 2, s.top + 4),
				Vector2(s.br + 2, s.bot + 2), Vector2(s.bl + 2, s.bot + 2)])
		for i: int in shadow.size():
			shadow[i] = to_local_point(shadow[i])
		draw_colored_polygon(shadow, SHADOW)
	var origin: Vector2i = Vector2i(to_local_point(Vector2(_tablet.x, _tablet.y - lift)))
	var turrets: bool = navedex != null and navedex.is_turret_tab()
	draw_texture(TABLET_TURRETS if turrets else TABLET, origin)
	_map_quad = []
	_ship_draw = []
	_sprite_draws.clear()
	if navedex != null:
		_draw_screen(origin, turrets)
	_showcase_layer.queue_redraw()
	_sprite_layer.queue_redraw()
	if hovered:
		_quad_rect(Rect2i(0, int(time * 50.0) % _source.y, _source.x, 2), Color(OfficePaint.CYAN_LIGHT, 0.3), origin)

# Pantalla pintada de frente (tamaño _source) y llevada al trapecio de la tablet, colocada como la de
# la Navedex. De abajo arriba: el carrusel, su línea y los stats. Naves: encima la ficha de la
# habilidad (o la descripción) y el nombre, y la vitrina se lleva el hueco que sobra. Torretas: la
# vitrina de alto fijo arriba, el nombre, las pestañas de versión y la descripción, y los stats se
# reparten el hueco que sobra.
func _draw_screen(origin: Vector2i, turrets: bool) -> void:
	var w: int = _source.x
	var h: int = _source.y
	for y: int in range(1, h, 2):
		_quad_rect(Rect2i(0, y, w, 1), OfficePaint.SCREEN_DARK, origin)
	var column: Rect2i = Rect2i(MARGIN, MARGIN, w - 2 * MARGIN, h - 2 * MARGIN)
	var data: InspectableData = navedex.get_shown()
	var known: bool = navedex.is_known(data)
	_update_bars(data, known)
	var stats: Array[StatEntry] = _stats
	var carousel_y: int = column.end.y - CELL
	_draw_carousel(origin, carousel_y)
	_quad_rect(Rect2i(column.position.x, carousel_y - 3, column.size.x, 1), OfficePaint.SCREEN_LINE, origin)
	var stats_end: int = carousel_y - 5
	var name: String = data.get_inspect_name().to_upper() if known else Navedex.UNKNOWN_TEXT
	var description: String = data.get_inspect_description() if known else ""
	if turrets:
		var showcase: Rect2i = Rect2i(column.position, Vector2i(column.size.x, TURRET_SHOWCASE))
		var y: int = _draw_name(origin, showcase.end.y + 2, name)
		y = _draw_version_tabs(origin, Rect2i(column.position.x, y + 2, column.size.x, VERSION_TAB)) + 2
		y = _draw_text_lines(origin, y, description)
		_draw_stats(origin, stats, Rect2i(column.position.x, y, column.size.x, stats_end - y), true)
		_draw_showcase(origin, showcase, data, known, true)
		return
	var showcase: Rect2i = Rect2i(column.position, Vector2i(column.size.x, TURRET_SHOWCASE))
	var y: int = _draw_name(origin, showcase.end.y + 2, name) + 2
	var enemy: EnemyData = data as EnemyData
	# La ficha de la habilidad ocupa el sitio de las pestañas de versión: ámbar si tiene, apagada si no.
	var card: Rect2i = Rect2i(column.position.x + 4, y, column.size.x - 8, 8)
	var has_ability: bool = known and enemy != null and not enemy.get_ability().is_empty()
	_quad_rect(card, OfficePaint.AMBER_DARK if has_ability else OfficePaint.SCREEN_LINE, origin)
	_quad_rect(card.grow(-1), OfficePaint.PLATE_DARK if has_ability else OfficePaint.SCREEN_DARK, origin)
	if known:
		_quad_rect(Rect2i(card.position.x + 3, card.position.y + 2, 14, 1), OfficePaint.AMBER if has_ability else OfficePaint.METAL_DARK, origin)
		if has_ability:
			_quad_rect(Rect2i(card.position.x + 3, card.position.y + 5, card.size.x - 6, 1), OfficePaint.AMBER_DARK, origin)
	else:
		_draw_cipher_dashes(origin, card.position.x + 3, card.position.y + 2, NavedexCipher.scramble(NavedexCipher.LABEL_CHARS + 5, 20, time), OfficePaint.METAL_LIGHT)
		_draw_cipher_dashes(origin, card.position.x + 3, card.position.y + 5, NavedexCipher.scramble(NavedexCipher.LABEL_CHARS * 3, 30, time), OfficePaint.METAL)
	y = card.end.y + 2
	if not known:
		y = _draw_cipher_lines(origin, y)
	elif description != "":
		y = _draw_text_lines(origin, y, description)
	y += 2
	var rest: Rect2i = Rect2i(column.position.x, y, column.size.x, stats_end - y)
	if known:
		_draw_stats(origin, stats, rest, true)
	else:
		_draw_cipher_stats(origin, rest)
	_draw_showcase(origin, showcase, data, known, false)

# Nave sin ver: la descripción cifrada, en líneas de rayitas que cambian. Devuelve dónde acaba.
func _draw_cipher_lines(origin: Vector2i, y: int) -> int:
	var text: String = NavedexCipher.description(time)
	var per_line: int = int((_source.x - 2 * MARGIN) / TEXT_CHAR)
	var lines: int = ceili(float(text.length()) / per_line)
	for i: int in text.length():
		if text[i] != " ":
			@warning_ignore("integer_division")
			var x: int = MARGIN + (i % per_line) * 2
			_quad_rect(Rect2i(x, y + (i / per_line) * 3 + 1, 1, 1), OfficePaint.METAL, origin)
	return y + lines * 3

# Nave sin ver: filas de stats cifradas, con la barra parpadeando y etiqueta y valor en rayitas que cambian.
func _draw_cipher_stats(origin: Vector2i, box: Rect2i) -> void:
	@warning_ignore("integer_division")
	var slot: int = box.size.y / NavedexCipher.ROWS
	var row_h: int = mini(ROW, slot)
	for k: int in NavedexCipher.ROWS:
		@warning_ignore("integer_division")
		var row: Rect2i = Rect2i(box.position.x, box.position.y + k * slot + (slot - row_h) / 2, box.size.x, row_h)
		if k % 2 == 0:
			_quad_rect(row, Color(OfficePaint.SCREEN_LINE, 0.4), origin)
		var length: int = roundi(row.size.x * NavedexCipher.bar_ratio(k, time))
		_quad_rect(Rect2i(row.position, Vector2i(length, row.size.y - 1)), OfficePaint.SCREEN_LINE, origin)
		_quad_rect(Rect2i(row.position.x, row.end.y - 1, length, 1), OfficePaint.CYAN, origin)
		@warning_ignore("integer_division")
		var text_y: int = row.position.y + (row.size.y - 1) / 2
		_draw_cipher_dashes(origin, row.position.x + 6, text_y, NavedexCipher.scramble(NavedexCipher.LABEL_CHARS, k, time), OfficePaint.METAL_LIGHT)
		var value: String = NavedexCipher.scramble(NavedexCipher.VALUE_CHARS, k + 10, time)
		_draw_cipher_dashes(origin, row.end.x - 2 - roundi(value.length() * TEXT_CHAR), text_y, value, OfficePaint.CYAN_LIGHT)

# Un texto cifrado como rayitas de 1 px: una por símbolo, a un lado u otro según el símbolo.
func _draw_cipher_dashes(origin: Vector2i, x: int, y: int, text: String, color: Color) -> void:
	for i: int in text.length():
		_quad_rect(Rect2i(x + i * 2, y, 1, 1), color if text.unicode_at(i) % 2 == 0 else color.darkened(0.4), origin)

# Nombre centrado, tan largo como el texto de la Navedex a un tercio. Devuelve dónde acaba.
func _draw_name(origin: Vector2i, y: int, text: String) -> int:
	var width: int = mini(roundi(text.length() * NAME_CHAR), _source.x - 2 * MARGIN)
	@warning_ignore("integer_division")
	_quad_rect(Rect2i((_source.x - width) / 2, y, width, 2), OfficePaint.CYAN_LIGHT, origin)
	return y + 2

func _text_lines(text: String) -> int:
	return ceili(text.length() * TEXT_CHAR / (_source.x - 2 * MARGIN)) if text != "" else 0

# La descripción, centrada en líneas tenues de 1 px cada 3. Devuelve dónde acaba.
func _draw_text_lines(origin: Vector2i, y: int, text: String) -> int:
	var column: int = _source.x - 2 * MARGIN
	var left: int = roundi(text.length() * TEXT_CHAR)
	for i: int in _text_lines(text):
		var width: int = mini(left, column)
		left -= width
		@warning_ignore("integer_division")
		_quad_rect(Rect2i((_source.x - width) / 2, y + i * 3 + 1, width, 1), OfficePaint.METAL, origin)
	return y + _text_lines(text) * 3

# Una pestaña por versión, a partes iguales: un icono y la línea de "NV n"; la que se ve, en cian.
func _draw_version_tabs(origin: Vector2i, box: Rect2i) -> int:
	var count: int = navedex.get_version_count()
	@warning_ignore("integer_division")
	var tab_w: int = (box.size.x - (count - 1) * 2) / count
	for i: int in count:
		var tab: Rect2i = Rect2i(box.position.x + i * (tab_w + 2), box.position.y, tab_w, box.size.y)
		var on: bool = i == navedex.get_version_index()
		var row: int = tab.get_center().y
		_quad_rect(tab, OfficePaint.CYAN if on else OfficePaint.SCREEN_LINE, origin, row)
		_quad_rect(tab.grow(-1), SELECTED_FILL if on else OfficePaint.SCREEN_DARK, origin, row)
		_quad_rect(Rect2i(tab.position.x + 2, tab.position.y + 2, 3, 3), OfficePaint.METAL_LIGHT if on else OfficePaint.METAL_DARK, origin, row)
		_quad_rect(Rect2i(tab.position.x + 7, tab.position.y + 3, mini(10, tab_w - 9), 1), OfficePaint.CYAN if on else OfficePaint.SCREEN_LINE, origin, row)
	return box.end.y

# Al cambiar lo que se enseña (o al verse por primera vez) se leen sus stats, y cada barra sale del
# largo que tenía ese mismo stat (o de 0).
func _update_bars(data: InspectableData, known: bool) -> void:
	if data == _shown and known == _shown_known:
		return
	_shown = data
	_shown_known = known
	_stats.clear()
	if known:
		_stats = data.get_stats()
	_bar_from = _bar_now.duplicate()
	_bar_since = time
	for entry: StatEntry in _stats:
		_bar_now[entry.label] = maxf(navedex.get_bar_ratio(entry), 0.0)

# Filas de stat en `box`: en las torretas cada una en el centro de su parte del hueco; en las naves,
# seguidas.
func _draw_stats(origin: Vector2i, stats: Array[StatEntry], box: Rect2i, spread: bool) -> void:
	if stats.is_empty():
		return
	@warning_ignore("integer_division")
	var slot: int = box.size.y / stats.size() if spread else ROW
	var row_h: int = mini(ROW, slot)
	var t: float = 1.0 - pow(1.0 - minf((time - _bar_since) / BAR_TIME, 1.0), 3.0)
	for k: int in stats.size():
		var entry: StatEntry = stats[k]
		@warning_ignore("integer_division")
		var y: int = box.position.y + k * slot + (slot - row_h) / 2
		var ratio: float = lerpf(_bar_from.get(entry.label, 0.0), _bar_now.get(entry.label, 0.0), t)
		_draw_stat(origin, Rect2i(box.position.x, y, box.size.x, row_h), ratio, k, entry)

# Fila de stat: fondo alterno, la barra de fondo (relleno con su línea cian abajo) tan larga como el
# valor, el icono (de su color) y la etiqueta a la izquierda y el valor a la derecha.
func _draw_stat(origin: Vector2i, row: Rect2i, ratio: float, index: int, entry: StatEntry) -> void:
	if index % 2 == 0:
		_quad_rect(row, Color(OfficePaint.SCREEN_LINE, 0.4), origin)
	if navedex.get_bar_ratio(entry) >= 0.0:
		var length: int = roundi(row.size.x * ratio)
		_quad_rect(Rect2i(row.position, Vector2i(length, row.size.y - 1)), OfficePaint.SCREEN_LINE, origin)
		_quad_rect(Rect2i(row.position.x, row.end.y - 1, length, 1), OfficePaint.CYAN, origin)
	@warning_ignore("integer_division")
	var text_y: int = row.position.y + (row.size.y - 1) / 2
	if entry.icon != null:
		_quad_rect(Rect2i(row.position.x + 2, text_y - 1, 2, 2), _icon_color(entry.icon), origin)
	_quad_rect(Rect2i(row.position.x + 6, text_y, roundi(entry.label.length() * TEXT_CHAR), 1), OfficePaint.METAL_LIGHT, origin)
	var value_w: int = roundi(entry.value.length() * TEXT_CHAR)
	_quad_rect(Rect2i(row.end.x - 2 - value_w, text_y, value_w, 1), OfficePaint.CYAN_LIGHT, origin)

# Vitrina: un trozo de mapa (rocas arriba y abajo, pasillo libre) con su borde y escuadras cian. Naves:
# la elegida cruza el pasillo de izquierda a derecha (en silueta si no se ha visto). Torretas: la
# elegida en su roca, con una nave que pasa por debajo (o el candado, sin naves, si no se conoce).
func _draw_showcase(origin: Vector2i, box: Rect2i, data: InspectableData, known: bool, turret: bool) -> void:
	_quad_rect(box, OfficePaint.SCREEN, origin)
	var key: Array = [data, known, box.size]
	if key != _map_key:
		_show_map(key)
	var inner: Rect2i = box.grow(-1)
	_map_quad = PackedVector2Array([_to_office(origin, inner.position), _to_office(origin, Vector2(inner.end.x, inner.position.y)),
			_to_office(origin, Vector2(inner.end.x, inner.end.y - 1)) + Vector2(0, 1), _to_office(origin, Vector2(inner.position.x, inner.end.y - 1)) + Vector2(0, 1)])
	var bounds: Rect2 = Rect2(_map_quad[0], Vector2.ZERO)
	for point: Vector2 in _map_quad:
		bounds = bounds.expand(point)
	_showcase_layer.position = bounds.position
	_showcase_layer.size = bounds.size
	if not turret:
		# La nave elegida cruza el pasillo (a media altura, como en la Navedex) de izquierda a derecha.
		var texture: Texture2D = _frame_now(data.get_inspect_frames()[0])
		var length: float = texture.get_height() / float(MINI)
		var lap: float = (inner.size.x + length) / SHIP_SPEED
		var center: Vector2 = Vector2(inner.position.x - length / 2.0 + fmod(time, lap) * SHIP_SPEED, inner.get_center().y)
		_ship_draw = [texture, _to_office(origin, center), Color.WHITE if known else Color.BLACK]
	# Borde y escuadras.
	for edge: Rect2i in [Rect2i(box.position.x, box.position.y, box.size.x, 1), Rect2i(box.position.x, box.end.y - 1, box.size.x, 1),
			Rect2i(box.position.x, box.position.y, 1, box.size.y), Rect2i(box.end.x - 1, box.position.y, 1, box.size.y)]:
		_quad_rect(edge, OfficePaint.SCREEN_LINE, origin)
	for corner: Vector2i in [box.position, Vector2i(box.end.x - 3, box.position.y), Vector2i(box.position.x, box.end.y - 3), box.end - Vector2i(3, 3)]:
		var right: bool = corner.x > box.position.x
		var bottom: bool = corner.y > box.position.y
		_quad_rect(Rect2i(corner.x, box.end.y - 1 if bottom else box.position.y, 3, 1), OfficePaint.CYAN, origin)
		_quad_rect(Rect2i(box.end.x - 1 if right else box.position.x, corner.y, 1, 3), OfficePaint.CYAN, origin)

# El mini nivel de la Navedex (el mismo NavedexShowcase, al triple del hueco de la tablet) en un
# SubViewport parado y sin naves; su imagen se pinta suave en la vitrina.
func _show_map(key: Array) -> void:
	_map_key = key
	if _map_view == null:
		_map_view = SubViewport.new()
		_map_view.process_mode = Node.PROCESS_MODE_DISABLED
		_map_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		_map_showcase = NavedexShowcase.new()
		_map_view.add_child(_map_showcase)
		add_child(_map_view)
	var size: Vector2i = (key[2] as Vector2i) * MINI
	_map_view.size = size
	_map_showcase.size = Vector2(size)
	_map_showcase.show_data(key[0], key[1])
	# Las naves de la vitrina se quitan: se quedarían congeladas.
	for node: Node in _map_showcase.find_children("*", "", true, false):
		if node is Enemy:
			(node as Enemy).hide()

func _draw_showcase_layer() -> void:
	if _map_quad.is_empty():
		return
	var shift: Vector2 = -_showcase_layer.position
	var points: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in _map_quad:
		points.append(point + shift)
	_showcase_layer.draw_polygon(points, PackedColorArray([Color.WHITE]),
			PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]), _map_view.get_texture())
	if not _ship_draw.is_empty():
		# De pie mira arriba: girada un cuarto a la derecha cruza mirando a la derecha.
		var texture: Texture2D = _ship_draw[0]
		var size: Vector2 = texture.get_size() / float(MINI)
		_showcase_layer.draw_set_transform(_ship_draw[1] + shift, PI / 2.0)
		_showcase_layer.draw_texture_rect(texture, Rect2(-size / 2.0, size), false, _ship_draw[2])
		_showcase_layer.draw_set_transform(Vector2.ZERO)

func _draw_sprite_layer() -> void:
	for item: Array in _sprite_draws:
		_sprite_layer.draw_texture_rect(item[0], item[1], false, item[2])

# Punto de la pantalla de frente (en píxeles de _source) llevado al trapecio, en coordenadas locales.
func _to_office(origin: Vector2i, point: Vector2) -> Vector2:
	var span: Vector2 = OfficePaint.quad_span(_screen, clampi(int(point.y), 0, _source.y - 1))
	return Vector2(origin) + Vector2(span.x + point.x * (span.y - span.x) / _source.x, _screen.top + point.y)

# Sprite a un tercio, centrado en `center` (de la pantalla de frente), recto y suave.
func _add_sprite(origin: Vector2i, texture: Texture2D, center: Vector2, color: Color = Color.WHITE) -> void:
	var size: Vector2 = texture.get_size() / float(MINI)
	var at: Vector2 = _to_office(origin, center)
	_sprite_draws.append([texture, Rect2((at - size / 2.0).round(), size), color])

func _draw_carousel(origin: Vector2i, y: int) -> void:
	var cells: Array[InspectableData] = navedex.get_carousel()
	var width: int = cells.size() * CELL + (cells.size() - 1) * CELL_GAP + 10
	@warning_ignore("integer_division")
	var x: int = (_source.x - width) / 2
	# Flechas "<" y ">" de 3x5, con la punta hacia fuera.
	@warning_ignore("integer_division")
	var middle: int = y + CELL / 2
	for k: int in 3:
		for arrow_x: int in [x + k, x + width - 1 - k]:
			_quad_rect(Rect2i(arrow_x, middle - k, 1, 1), OfficePaint.CYAN_DARK, origin)
			_quad_rect(Rect2i(arrow_x, middle + k, 1, 1), OfficePaint.CYAN_DARK, origin)
	for i: int in cells.size():
		var cell: Rect2i = Rect2i(x + 5 + i * (CELL + CELL_GAP) + roundi(navedex.get_slide() * (CELL + CELL_GAP)), y, CELL, CELL)
		@warning_ignore("integer_division")
		var on: bool = i == cells.size() / 2
		var row: int = cell.get_center().y
		_quad_rect(cell, OfficePaint.CYAN if on else OfficePaint.SCREEN_LINE, origin, row)
		_quad_rect(cell.grow(-1), SELECTED_FILL if on else OfficePaint.SCREEN_DARK, origin, row)
		var data: InspectableData = cells[i]
		var known: bool = navedex.is_known(data)
		var center: Vector2 = Vector2(cell.position) + Vector2(cell.size) / 2.0
		if not known:
			_add_sprite(origin, _lock, center)
			continue
		for layer: SpriteFrames in data.get_inspect_frames():
			var texture: Texture2D = _frame_now(layer) if on else layer.get_frame_texture(IdlePreview.idle_animation(layer), 0)
			_add_sprite(origin, texture, center)

# Los corchetes siguen el contorno inclinado de la bandeja.
func hover_quad() -> PackedVector2Array:
	return to_local_quad(OfficeLayout.CENTER.tray_quad)

# `straight_row`: la pieza va recta con el ancho de esa fila (las pequeñas, para que no salga un escalón).
func _quad_rect(r: Rect2i, color: Color, origin: Vector2i, straight_row: int = -1) -> void:
	OfficePaint.quad_rect(self, _screen, _source, r, color, origin, straight_row)
