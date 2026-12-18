extends Control
class_name SectorRadar

# Radar de la selección de nivel: la estación en el centro y un contacto por nivel de
# GameData.levels, colocado según LevelData.radar_distance y radar_bearing. Un barrido gira y
# enciende cada contacto al pasar. El alcance llega hasta el último nivel desbloqueado; fuera, niebla
# con ruido. Clic en un contacto = seleccionarlo; doble clic = lanzarlo.
#
# Todo se pinta en _draw, cada parte en su función (_draw_background, _draw_sweep, _draw_fog...),
# para que otros modos (p. ej. el radar corrupto del jefe) puedan cambiar o añadir partes.

signal sector_selected(index: int)
signal sector_launched(index: int)

enum ContactState { LOCKED, PENDING, COMPLETED }

const RING_COUNT: int = 4
# Hueco entre el borde del control y el borde del radar.
const EDGE_MARGIN: float = 4.0
# Alcance: margen tras el centro del último contacto visible (caben su icono, su rótulo y algo de
# aire), y tope.
const RANGE_MARGIN: float = 0.19
const RANGE_MAX: float = 0.95

const SHIP_DIR: String = "res://assets/sprites/enemies/radar/"
# Nombre del sprite por LevelData.RadarShip (los genera scripts/tools/make_radar_ships.gd).
const SHIP_FILES: Array[String] = ["raider", "fang", "crusher", "specter", "manta", "claw", "beetle", "lance", "executioner"]
const SHIP_SCALE: int = 2
const LABEL_SIZE: int = 16
# Distancia de la línea base del rótulo "SEC-0N" al centro del contacto.
const LABEL_OFFSET: float = 20.0
# Radio del área de clic de cada contacto.
const HIT_RADIUS: float = 16.0

const SWEEP_SPEED: float = 1.6
const TRAIL_STEPS: int = 36
const TRAIL_STEP_ANGLE: float = 0.0279253 # 1,6° en radianes
const TRAIL_ALPHA: float = 0.22
# Brillo de un contacto: se apaga en GLOW_FADE s desde que pasa el barrido, hasta un mínimo.
const GLOW_FADE: float = 2.6
const GLOW_MIN: float = 0.45
const GLOW_MIN_CURRENT: float = 0.75

const NOISE_DOTS: int = 120
const NOISE_ALPHA: float = 0.18
const FOG_SEGMENTS: int = 96

const DASH: float = 6.0
const RANGE_DASH_SPEED: float = 20.0
const ROUTE_DASH: float = 5.0
const ROUTE_DASH_SPEED: float = 25.0
# La ruta empieza tras la estación y acaba a ROUTE_GAP px de la mira del contacto.
const ROUTE_START: float = 9.0
const ROUTE_GAP: float = 5.0
# Alto de las mayúsculas del rótulo sobre su línea base.
const LABEL_CAP_HEIGHT: float = 7.0

# Salto al seleccionar y flotación posterior.
const JUMP_TIME: float = 0.35
const JUMP_HEIGHT: float = 6.0
const FLOAT_PERIOD: float = 1.6
const FLOAT_HEIGHT: float = 2.0

# Mira del seleccionado: cuatro esquinas a AIM_MARGIN px (con su grosor) de lo que se ve de la nave y
# el rótulo. Al elegirlo se cierra desde AIM_OPEN px más afuera y luego late 1 px.
const AIM_MARGIN: float = 7.0
const AIM_LENGTH: float = 8.0
const AIM_WIDTH: float = 2.0
const AIM_OPEN: float = 10.0
const AIM_CLOSE_TIME: float = 0.25
const AIM_PULSE_PERIOD: float = 1.2

# Parpadeo de los ojos: ciclo en s y tramos (fracción del ciclo, alfa) como en el boceto.
const BLINK_PERIOD: float = 3.5
const BLINK_KEYS: Array[Vector2] = [
	Vector2(0.0, 1.0), Vector2(0.90, 1.0), Vector2(0.93, 0.1), Vector2(0.96, 1.0),
	Vector2(0.98, 0.3), Vector2(1.0, 1.0),
]
# Desfase del parpadeo entre contactos, para que no parpadeen todos a la vez.
const BLINK_PHASE_STEP: float = 0.37

const DISK_INNER_COLOR: Color = Color("#122440")
const DISK_OUTER_COLOR: Color = Color("#060b14")
const DISK_BANDS: int = 6
const GRID_COLOR: Color = Color("#1c4a60")
const BORDER_COLOR: Color = Color("#1c7496")
const ACCENT_COLOR: Color = Color("#40e0f0")
const SWEEP_LINE_COLOR: Color = Color("#befaff")
const FOG_COLOR: Color = Color(0.01, 0.03, 0.05, 0.85)
const NOISE_COLOR: Color = Color("#96c8d2")
const STATION_HOLE_COLOR: Color = Color("#060b14")
const PENDING_COLOR: Color = Color("#ecb23c")
const COMPLETED_COLOR: Color = Color("#3cb860")
const SELECTED_COLOR: Color = Color("#54a0e2")
const AIM_COLOR: Color = Color("#befaff")
const EYE_COLOR: Color = Color("#f0323c")

# Un contacto por nivel.
class Contact:
	var index: int
	var data: LevelData
	var distance: float
	var bearing: float
	var state: SectorRadar.ContactState
	var hull: Texture2D
	# Parte pintada del casco (con su contorno), en píxeles del sprite.
	var hull_rect: Rect2i
	var eyes: Texture2D
	# Último momento (en _time) en que pasó el barrido.
	var hit_time: float = -100.0

var selected_index: int = -1
var _contacts: Array[Contact] = []
var _hover_index: int = -1
var _time: float = 0.0
var _sweep: float = 0.0
var _range: float = RANGE_MAX
var _select_time: float = -100.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	visibility_changed.connect(func() -> void: set_process(is_visible_in_tree()))
	set_process(is_visible_in_tree())
	refresh()

func _process(delta: float) -> void:
	var previous_sweep: float = _sweep
	_time += delta
	_sweep = fmod(_time * SWEEP_SPEED, TAU)
	for contact: Contact in _contacts:
		if _sweep_crossed(previous_sweep, _sweep, deg_to_rad(contact.bearing)):
			contact.hit_time = _time
	queue_redraw()

## Vuelve a leer los niveles y el progreso. Mantiene la selección si sigue visible; si no, elige
## el primer nivel sin completar (o el último visible).
func refresh() -> void:
	_contacts.clear()
	var last_visible: int = -1
	for i: int in GameData.levels.size():
		var contact: Contact = Contact.new()
		contact.index = i
		contact.data = GameData.levels[i]
		contact.distance = contact.data.radar_distance
		contact.bearing = contact.data.radar_bearing
		contact.state = get_level_state(i)
		contact.hull = _load_texture(SHIP_DIR + "radar_%s.png" % SHIP_FILES[contact.data.radar_ship])
		if contact.hull != null:
			contact.hull_rect = contact.hull.get_image().get_used_rect()
		contact.eyes = _load_texture(SHIP_DIR + "radar_%s_eyes.png" % SHIP_FILES[contact.data.radar_ship])
		_contacts.append(contact)
		if contact.state != ContactState.LOCKED:
			last_visible = i
	_range = _compute_range(last_visible)
	if last_visible < 0:
		selected_index = -1
	elif selected_index < 0 or selected_index >= _contacts.size() or selected_index > last_visible:
		select(_default_selection(last_visible))
	queue_redraw()

func select(index: int) -> void:
	if index < 0 or index >= _contacts.size() or _contacts[index].state == ContactState.LOCKED:
		return
	if index != selected_index:
		_select_time = _time
	selected_index = index
	sector_selected.emit(index)

## Estado del nivel `index` (desde 0) según GameState. El radar solo enseña hasta el progreso real
## (current_level), aunque is_unlocked() deje jugar todos los niveles mientras se prueba.
func get_level_state(index: int) -> ContactState:
	if not GameState.is_unlocked(index) or index >= GameState.current_level:
		return ContactState.LOCKED
	if GameState.get_level_stars(index + 1) > 0 or index + 1 < GameState.current_level:
		return ContactState.COMPLETED
	return ContactState.PENDING

static func get_sector_code(index: int) -> String:
	return String(TranslationServer.translate("RADAR_SECTOR_CODE")) % (index + 1)

func _load_texture(path: String) -> Texture2D:
	# Los sprites los genera un script aparte: si aún no existen, el contacto se pinta como un cuadro.
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null

# El alcance deja dentro el último contacto visible entero (los siguientes no se dibujan).
func _compute_range(last_visible: int) -> float:
	if last_visible < 0:
		return RANGE_MARGIN
	return minf(_contacts[last_visible].distance + RANGE_MARGIN, RANGE_MAX)

func _default_selection(last_visible: int) -> int:
	for contact: Contact in _contacts:
		if contact.state == ContactState.PENDING:
			return contact.index
	return last_visible

# El barrido ha pasado por `angle` entre los dos frames (con la vuelta de TAU a 0).
func _sweep_crossed(from: float, to: float, angle: float) -> bool:
	if to >= from:
		return angle > from and angle <= to
	return angle > from or angle <= to

func _get_center() -> Vector2:
	return (size / 2.0).round()

func _get_radius() -> float:
	return floorf(minf(size.x, size.y) / 2.0) - EDGE_MARGIN

# Rumbo en grados (0 = arriba, sentido horario) a dirección en pantalla.
func _direction(bearing: float) -> Vector2:
	return Vector2(sin(bearing), -cos(bearing))

func _contact_position(contact: Contact) -> Vector2:
	var offset: Vector2 = _direction(deg_to_rad(contact.bearing)) * contact.distance * _get_radius()
	return (_get_center() + offset).round()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_set_hover(_contact_at((event as InputEventMouseMotion).position))
	elif event is InputEventMouseButton:
		var button: InputEventMouseButton = event as InputEventMouseButton
		if button.button_index != MOUSE_BUTTON_LEFT or not button.pressed:
			return
		var index: int = _contact_at(button.position)
		if index < 0:
			return
		select(index)
		if button.double_click:
			sector_launched.emit(index)
		accept_event()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_set_hover(-1)

func _set_hover(index: int) -> void:
	_hover_index = index
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if index >= 0 else CURSOR_ARROW

func _contact_at(point: Vector2) -> int:
	var best: int = -1
	var best_distance: float = HIT_RADIUS
	for contact: Contact in _contacts:
		if contact.state == ContactState.LOCKED:
			continue
		var distance: float = point.distance_to(_contact_position(contact))
		if distance < best_distance:
			best = contact.index
			best_distance = distance
	return best

func _draw() -> void:
	var center: Vector2 = _get_center()
	var radius: float = _get_radius()
	var range_radius: float = roundf(_range * radius)
	_draw_background(center, radius)
	_draw_grid(center, radius)
	_draw_sweep(center, radius)
	_draw_fog(center, radius, range_radius)
	_draw_dashed_circle(center, range_radius, ACCENT_COLOR, _time * RANGE_DASH_SPEED)
	_draw_route(center)
	draw_arc(center, radius, 0.0, TAU, 128, ACCENT_COLOR, 2.0)
	_draw_station(center)
	_draw_contacts()

# Disco en bandas concéntricas, más claro en el centro.
func _draw_background(center: Vector2, radius: float) -> void:
	for band: int in DISK_BANDS:
		var weight: float = float(band) / float(DISK_BANDS - 1)
		draw_circle(center, radius * (1.0 - float(band) / float(DISK_BANDS)), DISK_OUTER_COLOR.lerp(DISK_INNER_COLOR, weight))

# Anillos, radios cada 30° y marcas del borde cada 5° (más largas cada 30°).
func _draw_grid(center: Vector2, radius: float) -> void:
	for ring: int in range(1, RING_COUNT + 1):
		draw_arc(center, roundf(radius * ring / RING_COUNT), 0.0, TAU, 96, GRID_COLOR, 1.0)
	for degrees: int in range(0, 360, 5):
		var direction: Vector2 = _direction(deg_to_rad(degrees))
		if degrees % 30 == 0:
			draw_line(center, center + direction * radius, GRID_COLOR, 1.0)
		var tick: float = 9.0 if degrees % 30 == 0 else 4.0
		draw_line(center + direction * (radius - tick), center + direction * radius, BORDER_COLOR, 1.0)

# Barrido: cuñas que se desvanecen detrás de la línea.
func _draw_sweep(center: Vector2, radius: float) -> void:
	for step: int in TRAIL_STEPS:
		var color: Color = ACCENT_COLOR
		color.a = TRAIL_ALPHA * (1.0 - float(step) / TRAIL_STEPS)
		var end_angle: float = _sweep - step * TRAIL_STEP_ANGLE
		var start_angle: float = end_angle - TRAIL_STEP_ANGLE
		draw_colored_polygon(PackedVector2Array([
			center, center + _direction(start_angle) * radius, center + _direction(end_angle) * radius,
		]), color)
	draw_line(center, center + _direction(_sweep) * radius, SWEEP_LINE_COLOR, 2.0)

# Niebla fuera del alcance (corona de trapecios) con puntos de ruido nuevos en cada frame.
func _draw_fog(center: Vector2, radius: float, range_radius: float) -> void:
	if range_radius >= radius:
		return
	for segment: int in FOG_SEGMENTS:
		var a: Vector2 = _direction(TAU * segment / FOG_SEGMENTS)
		var b: Vector2 = _direction(TAU * (segment + 1) / FOG_SEGMENTS)
		draw_colored_polygon(PackedVector2Array([
			center + a * range_radius, center + a * (radius + 1.0),
			center + b * (radius + 1.0), center + b * range_radius,
		]), FOG_COLOR)
	for _dot: int in NOISE_DOTS:
		var point: Vector2 = center + _direction(_rng.randf() * TAU) * _rng.randf_range(range_radius, radius - 2.0)
		var color: Color = NOISE_COLOR
		color.a = _rng.randf() * NOISE_ALPHA
		draw_rect(Rect2(point.floor(), Vector2(2, 2)), color)

# Ruta discontinua animada desde la estación hasta el contacto seleccionado.
func _draw_route(center: Vector2) -> void:
	if selected_index < 0:
		return
	var contact: Contact = _contacts[selected_index]
	var target: Vector2 = _contact_position(contact)
	var direction: Vector2 = center.direction_to(target)
	var box: Rect2 = _aim_rect(contact).grow(ROUTE_GAP)
	var length: float = ROUTE_START
	while length < center.distance_to(target) and not box.has_point(center + direction * length):
		length += 1.0
	var color: Color = SELECTED_COLOR
	color.a = 0.9
	_draw_dashed_line(center + direction * ROUTE_START, center + direction * length, color, ROUTE_DASH, _time * ROUTE_DASH_SPEED)

# Lo que se ve del icono de un contacto en reposo, sin el contorno oscuro.
func _icon_rect(contact: Contact) -> Rect2:
	var point: Vector2 = _contact_position(contact)
	if contact.hull == null:
		return Rect2(point - Vector2(5, 4), Vector2(10, 8))
	var ship_size: Vector2 = Vector2(contact.hull_rect.grow(-1).size * SHIP_SCALE)
	return Rect2(point - ship_size / 2.0, ship_size)

# Lo que se ve del rótulo "SEC-0N" de un contacto.
func _label_rect(contact: Contact) -> Rect2:
	var point: Vector2 = _contact_position(contact)
	var width: float = _label_width(contact)
	# La fuente deja 1 px libre detrás de la última letra.
	return Rect2(roundf(point.x - width / 2.0), point.y + LABEL_OFFSET - LABEL_CAP_HEIGHT, width - 1.0, LABEL_CAP_HEIGHT)

# Caja de la mira cerrada, centrada por lo que se ve de la nave y el rótulo juntos.
func _aim_rect(contact: Contact) -> Rect2:
	return _icon_rect(contact).merge(_label_rect(contact)).grow(AIM_MARGIN)

func _label_width(contact: Contact) -> float:
	return get_theme_default_font().get_string_size(get_sector_code(contact.index), HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE).x

# La estación: cruz y cuadro con un hueco en el centro.
func _draw_station(center: Vector2) -> void:
	draw_rect(Rect2(center - Vector2(3, 3), Vector2(6, 6)), ACCENT_COLOR)
	draw_rect(Rect2(center - Vector2(7, 1), Vector2(14, 2)), ACCENT_COLOR)
	draw_rect(Rect2(center - Vector2(1, 7), Vector2(2, 14)), ACCENT_COLOR)
	draw_rect(Rect2(center - Vector2(1, 1), Vector2(2, 2)), STATION_HOLE_COLOR)

func _draw_contacts() -> void:
	var font: Font = get_theme_default_font()
	var current: int = _default_selection(-1)
	for contact: Contact in _contacts:
		if contact.state == ContactState.LOCKED:
			continue
		var contact_point: Vector2 = _contact_position(contact)
		var is_selected: bool = contact.index == selected_index
		var color: Color = COMPLETED_COLOR if contact.state == ContactState.COMPLETED else PENDING_COLOR
		var alpha: float = maxf(GLOW_MIN_CURRENT if contact.index == current else GLOW_MIN, 1.0 - (_time - contact.hit_time) / GLOW_FADE)
		if is_selected or contact.index == _hover_index:
			color = SELECTED_COLOR
			alpha = 1.0
		color.a = alpha
		# El seleccionado salta y flota entero: la nave con su rótulo.
		if is_selected:
			contact_point.y -= _selected_lift()
		_draw_ship(contact, contact_point, color)
		var code: String = get_sector_code(contact.index)
		draw_string(font, Vector2(roundf(contact_point.x - _label_width(contact) / 2.0), contact_point.y + LABEL_OFFSET), code,
				HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE, color)
		if is_selected:
			_draw_aim(contact)

# Mira del seleccionado: salta y flota con él, así que siempre queda centrada.
func _draw_aim(contact: Contact) -> void:
	var elapsed: float = _time - _select_time
	var open: float = 0.0
	if elapsed < AIM_CLOSE_TIME:
		open = roundf(AIM_OPEN * pow(1.0 - elapsed / AIM_CLOSE_TIME, 2.0))
	elif fmod(elapsed, AIM_PULSE_PERIOD) > AIM_PULSE_PERIOD / 2.0:
		open = 1.0
	var box: Rect2 = _aim_rect(contact).grow(open)
	box.position.y -= _selected_lift()
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		for arm: Vector2 in [Vector2(AIM_LENGTH, AIM_WIDTH), Vector2(AIM_WIDTH, AIM_LENGTH)]:
			draw_rect(Rect2(box.position + (box.size - arm) * corner, arm), AIM_COLOR)

func _draw_ship(contact: Contact, point: Vector2, color: Color) -> void:
	if contact.hull == null:
		draw_rect(Rect2(point - Vector2(5, 4), Vector2(10, 8)), color)
		return
	var ship_size: Vector2 = contact.hull.get_size() * SHIP_SCALE
	# Centrada por lo que se ve, no por la imagen.
	var visible_center: Vector2 = Vector2(contact.hull_rect.position * 2 + contact.hull_rect.size) / 2.0 * SHIP_SCALE
	var rect: Rect2 = Rect2((point - visible_center).round(), ship_size)
	draw_texture_rect(contact.hull, rect, false, color)
	if contact.eyes != null:
		var eye_color: Color = EYE_COLOR
		eye_color.a = color.a * _eye_alpha(_time / BLINK_PERIOD + contact.index * BLINK_PHASE_STEP)
		draw_texture_rect(contact.eyes, rect, false, eye_color)

# Altura del icono seleccionado: un salto al elegirlo y luego flota arriba y abajo.
func _selected_lift() -> float:
	var elapsed: float = _time - _select_time
	if elapsed < JUMP_TIME:
		return roundf(JUMP_HEIGHT * sin(PI * elapsed / JUMP_TIME))
	var phase: float = (elapsed - JUMP_TIME) / FLOAT_PERIOD
	return roundf(FLOAT_HEIGHT * (0.5 - 0.5 * cos(TAU * phase)))

# Alfa de los ojos en la fracción `cycle` del parpadeo (se repite cada 1.0).
func _eye_alpha(cycle: float) -> float:
	var phase: float = fposmod(cycle, 1.0)
	for key: int in range(1, BLINK_KEYS.size()):
		var to: Vector2 = BLINK_KEYS[key]
		if phase <= to.x:
			var from: Vector2 = BLINK_KEYS[key - 1]
			return lerpf(from.y, to.y, inverse_lerp(from.x, to.x, phase))
	return 1.0

# Círculo discontinuo; `offset` (px) desplaza los trazos a lo largo del borde.
func _draw_dashed_circle(center: Vector2, radius: float, color: Color, offset: float) -> void:
	if radius <= 0.0:
		return
	var period: float = DASH * 2.0
	var count: int = maxi(roundi(TAU * radius / period), 1)
	var step: float = TAU / count
	var shift: float = fposmod(offset, period) / period * step
	for dash: int in count:
		var start: float = dash * step + shift
		draw_arc(center, radius, start, start + step / 2.0, 4, color, 1.0)

# Línea discontinua; `offset` (px) hace avanzar los trazos de `from` hacia `to`.
func _draw_dashed_line(from: Vector2, to: Vector2, color: Color, dash: float, offset: float) -> void:
	var length: float = from.distance_to(to)
	if length <= 0.0:
		return
	var direction: Vector2 = from.direction_to(to)
	var period: float = dash * 2.0
	var start: float = fposmod(offset, period) - period
	while start < length:
		var dash_from: float = maxf(start, 0.0)
		var dash_to: float = minf(start + dash, length)
		if dash_to > dash_from:
			draw_line(from + direction * dash_from, from + direction * dash_to, color, 2.0)
		start += period
