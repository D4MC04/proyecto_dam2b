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
# Nave que pasa por delante de las torretas en la vitrina.
const PASSING_SHIP: SpriteFrames = preload("res://resources/sprite_frames/nave_normal.tres")
const SELECTED_FILL: Color = Color("#13414f")
# Cuánto sube la tablet con el ratón encima y lo deprisa que llega.
const LIFT: int = 8
const LIFT_SPEED: float = 12.0
const SHADOW: Color = Color(0, 0, 0, 0.45)
# Maqueta de la pantalla (en píxeles de la pantalla de frente), la Navedex a un tercio: margen,
# celdas del carrusel, alto de las filas de stats y de las pestañas de versión, alto de la vitrina de
# las torretas y medio alto del pasillo libre de la vitrina.
const MARGIN: int = 4
const CELL: int = 13
const CELL_GAP: int = 1
const ROW: int = 5
const VERSION_TAB: int = 7
const TURRET_SHOWCASE: int = 30
const LANE_HALF: int = 7
# Ancho de una letra del nombre (24 px) y de la descripción (16 px) de la Navedex, a un tercio.
const NAME_CHAR: float = 3.0
const TEXT_CHAR: float = 2.0
const SHIP_SPEED: float = 14.0
const BAR_TIME: float = 0.25
# Las naves y torretas se ven a un tercio, como la Navedex vista desde la oficina.
const MINI: int = 3

## MainMenu lo pone mientras la Navedex está abierta: la tablet se queda sacada aunque el ratón no esté encima.
var held: bool = false
## La Navedex de la que se copia lo que se enseña (la pone MainMenu).
var navedex: Navedex

# Por SpriteFrames, su animación de reposo en miniatura: [frames de pie, frames tumbados (mirando a la
# derecha, para cruzar la vitrina), frames por segundo].
var _minis: Dictionary[SpriteFrames, Array] = {}
var _lock: Image
# Color de cada icono de stat (el que más se repite).
var _icon_colors: Dictionary[Texture2D, Color] = {}
# Barras: lo que se enseñaba antes, su largo al cambiar y cuándo cambió.
var _shown: InspectableData
var _shown_known: bool = false
var _stats: Array[StatEntry] = []
var _bar_from: Dictionary[String, float] = {}
var _bar_now: Dictionary[String, float] = {}
var _bar_since: float = 0.0
var _lift: float = 0.0
var _tablet: Dictionary
var _screen: Dictionary
var _source: Vector2i

func _ready() -> void:
	super()
	_tablet = OfficeLayout.CENTER.tablet
	_screen = _tablet.screen
	_source = OfficePaint.quad_source_size(_screen)
	_lock = make_mini(TurretButton.get_locked_texture(Vector2i(CELL - 2, CELL - 2) * MINI))

func _process(delta: float) -> void:
	_lift = lerpf(_lift, 1.0 if hovered or held else 0.0, minf(1.0, delta * LIFT_SPEED))
	super(delta)

## Caja de la tablet sacada (con el ratón encima), en coordenadas de la vista.
func get_lifted_rect() -> Rect2:
	return Rect2(_tablet.x, _tablet.y - LIFT, _tablet.w, _tablet.h)

## Sprite a un tercio: cada bloque de 3x3 toma el color que más se repite en él (sin mezclar colores),
## o transparente si casi no hay sprite.
static func make_mini(texture: Texture2D) -> Image:
	var image: Image = texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var size: Vector2i = (image.get_size() + Vector2i(MINI - 1, MINI - 1)) / MINI
	var mini: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y: int in size.y:
		for x: int in size.x:
			var block: Rect2i = Rect2i(x * MINI, y * MINI, MINI, MINI).intersection(Rect2i(Vector2i.ZERO, image.get_size()))
			var counts: Dictionary[Color, int] = _count_colors(image, block)
			var solid: int = 0
			for color: Color in counts:
				solid += counts[color]
			if solid * 2 >= MINI * MINI - 1:
				mini.set_pixel(x, y, _most_common(counts))
	return mini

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

# Miniaturas de la animación de reposo de `frames`, hechas la primera vez que se piden.
func _mini_of(frames: SpriteFrames) -> Array:
	if not _minis.has(frames):
		var animation: StringName = IdlePreview.idle_animation(frames)
		var upright: Array[Image] = []
		var flying: Array[Image] = []
		for i: int in frames.get_frame_count(animation):
			var mini: Image = make_mini(frames.get_frame_texture(animation, i))
			upright.append(mini)
			var turned: Image = mini.duplicate()
			turned.rotate_90(CLOCKWISE)
			flying.append(turned)
		_minis[frames] = [upright, flying, frames.get_animation_speed(animation)]
	return _minis[frames]

# Frame que toca ahora de la miniatura (de pie o tumbada), en bucle a la velocidad de su animación.
func _mini_frame(frames: SpriteFrames, flying: bool) -> Image:
	var mini: Array = _mini_of(frames)
	var list: Array = mini[1 if flying else 0]
	return list[int(time * float(mini[2])) % list.size()]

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
	if navedex != null:
		_draw_screen(origin, turrets)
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
	var stats_y: int = stats_end - stats.size() * ROW
	_draw_stats(origin, stats, Rect2i(column.position.x, stats_y, column.size.x, stats.size() * ROW), false)
	var above: int = stats_y - 2
	var enemy: EnemyData = data as EnemyData
	if known and enemy != null and not enemy.get_ability().is_empty():
		# Ficha ámbar de la habilidad: su nombre y la frase debajo.
		var card: Rect2i = Rect2i(column.position.x + 4, above - 8, column.size.x - 8, 8)
		_quad_rect(card, OfficePaint.AMBER_DARK, origin)
		_quad_rect(card.grow(-1), OfficePaint.PLATE_DARK, origin)
		_quad_rect(Rect2i(card.position.x + 3, card.position.y + 2, 14, 1), OfficePaint.AMBER, origin)
		_quad_rect(Rect2i(card.position.x + 3, card.position.y + 5, card.size.x - 6, 1), OfficePaint.AMBER_DARK, origin)
		above = card.position.y - 2
	elif description != "":
		above -= _text_lines(description) * 3
		_draw_text_lines(origin, above, description)
		above -= 1
	var name_y: int = above - 2
	_draw_name(origin, name_y, name)
	_draw_showcase(origin, Rect2i(column.position.x, column.position.y, column.size.x, name_y - 2 - column.position.y), data, known, false)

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
		_quad_rect(tab, OfficePaint.CYAN if on else OfficePaint.SCREEN_LINE, origin)
		_quad_rect(tab.grow(-1), SELECTED_FILL if on else OfficePaint.SCREEN_DARK, origin)
		_quad_rect(Rect2i(tab.position.x + 2, tab.position.y + 2, 3, 3), OfficePaint.METAL_LIGHT if on else OfficePaint.METAL_DARK, origin)
		@warning_ignore("integer_division")
		_quad_rect(Rect2i(tab.position.x + 7, tab.position.y + 3, mini(10, tab_w - 9), 1), OfficePaint.CYAN if on else OfficePaint.SCREEN_LINE, origin)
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
	var inner: Rect2i = box.grow(-1)
	@warning_ignore("integer_division")
	var lane: int = inner.position.y + (inner.size.y * 2 / 3 if turret else inner.size.y / 2)
	@warning_ignore("integer_division")
	var post: Vector2i = Vector2i(inner.position.x + inner.size.x / 2, inner.position.y + inner.size.y / 3)
	# Mapa fijo (misma semilla cada vez): estrellas y rocas redondas en dos franjas, dejando libre el
	# pasillo por donde pasan las naves (y, en las torretas, el sitio de la torreta).
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for i: int in 30:
		var star: Vector2i = inner.position + Vector2i(rng.randi_range(0, inner.size.x - 1), rng.randi_range(0, inner.size.y - 1))
		_quad_rect(Rect2i(star, Vector2i.ONE), OfficePaint.SCREEN_LINE if i % 3 else OfficePaint.CYAN_DARK, origin)
	for i: int in 26:
		var radius: int = rng.randi_range(1, 4)
		var cx: int = inner.position.x + rng.randi_range(-2, inner.size.x + 1)
		var free: int = LANE_HALF + radius
		var cy: int = rng.randi_range(inner.position.y - 2, lane - free) if i % 2 else rng.randi_range(lane + free, inner.end.y + 1)
		if turret and Vector2i(cx, cy).distance_to(post) < 9 + radius:
			continue
		_draw_rock(origin, Vector2i(cx, cy), radius, inner)
	if turret:
		_draw_rock(origin, post, 6, inner)
		if known:
			for layer: SpriteFrames in data.get_inspect_frames():
				var mini: Image = _mini_frame(layer, false)
				_draw_image(origin, mini, post - mini.get_size() / 2, inner)
		else:
			_draw_image(origin, _lock, post - _lock.get_size() / 2, inner)
	var ship_frames: Array[SpriteFrames] = [PASSING_SHIP]
	if not turret:
		ship_frames = data.get_inspect_frames()
	if not (turret and not known) and not ship_frames.is_empty():
		var ship: Image = _mini_frame(ship_frames[0], true)
		var lap: float = float(inner.size.x + ship.get_width()) / SHIP_SPEED
		var x: int = inner.position.x - ship.get_width() + roundi(fmod(time, lap) * SHIP_SPEED)
		@warning_ignore("integer_division")
		_draw_image(origin, ship, Vector2i(x, lane - ship.get_height() / 2), inner, known or turret)
	# Borde y escuadras.
	for edge: Rect2i in [Rect2i(box.position.x, box.position.y, box.size.x, 1), Rect2i(box.position.x, box.end.y - 1, box.size.x, 1),
			Rect2i(box.position.x, box.position.y, 1, box.size.y), Rect2i(box.end.x - 1, box.position.y, 1, box.size.y)]:
		_quad_rect(edge, OfficePaint.SCREEN_LINE, origin)
	for corner: Vector2i in [box.position, Vector2i(box.end.x - 3, box.position.y), Vector2i(box.position.x, box.end.y - 3), box.end - Vector2i(3, 3)]:
		var right: bool = corner.x > box.position.x
		var bottom: bool = corner.y > box.position.y
		_quad_rect(Rect2i(corner.x, box.end.y - 1 if bottom else box.position.y, 3, 1), OfficePaint.CYAN, origin)
		_quad_rect(Rect2i(box.end.x - 1 if right else box.position.x, corner.y, 1, 3), OfficePaint.CYAN, origin)

# Roca redonda de radio `radius`: cuerpo gris con luz arriba a la izquierda, recortada a `clip`.
func _draw_rock(origin: Vector2i, center: Vector2i, radius: int, clip: Rect2i) -> void:
	for dy: int in range(-radius, radius + 1):
		var half: int = floori(sqrt(float(radius * radius - dy * dy)) + 0.3)
		var row: Rect2i = Rect2i(center.x - half, center.y + dy, 2 * half + 1, 1).intersection(clip)
		_quad_rect(row, OfficePaint.METAL_DARK, origin)
		if dy < 0 or radius == 1:
			_quad_rect(Rect2i(row.position, Vector2i(maxi(row.size.x - half - 1, 1), 1)).intersection(clip), OfficePaint.METAL, origin)

# Carrusel: flechas y 5 celdas con lo de cada una (silueta si no se ha visto, candado si es una
# torreta no conocida); la del medio, la elegida, en cian y animada.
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
		var cell: Rect2i = Rect2i(x + 5 + i * (CELL + CELL_GAP), y, CELL, CELL)
		@warning_ignore("integer_division")
		var on: bool = i == cells.size() / 2
		_quad_rect(cell, OfficePaint.CYAN if on else OfficePaint.SCREEN_LINE, origin)
		_quad_rect(cell.grow(-1), SELECTED_FILL if on else OfficePaint.SCREEN_DARK, origin)
		var data: InspectableData = cells[i]
		var known: bool = navedex.is_known(data)
		if data is TurretData and not known:
			_draw_image(origin, _lock, cell.get_center() - _lock.get_size() / 2, cell.grow(-1))
			continue
		for layer: SpriteFrames in data.get_inspect_frames():
			var mini: Image = _mini_frame(layer, false) if on else _mini_of(layer)[0][0]
			_draw_image(origin, mini, cell.get_center() - mini.get_size() / 2, cell.grow(-1), known)

# Imagen en miniatura píxel a píxel (sigue el trapecio como lo demás), recortada a `clip`; en
# silueta negra si `colored` es false.
func _draw_image(origin: Vector2i, image: Image, at: Vector2i, clip: Rect2i, colored: bool = true) -> void:
	for y: int in image.get_height():
		for x: int in image.get_width():
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a > 0.0 and clip.has_point(at + Vector2i(x, y)):
				_quad_rect(Rect2i(at.x + x, at.y + y, 1, 1), pixel if colored else Color.BLACK, origin)

# Los corchetes siguen el contorno inclinado de la bandeja.
func hover_quad() -> PackedVector2Array:
	return to_local_quad(OfficeLayout.CENTER.tray_quad)

func _quad_rect(r: Rect2i, color: Color, origin: Vector2i) -> void:
	OfficePaint.quad_rect(self, _screen, _source, r, color, origin)
