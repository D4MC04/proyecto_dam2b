class_name DiscoBall
extends Control

# Bola de discoteca del modo fiesta (código de las luces del panel de acceso, MainMenu._light_show):
# baja del techo colgada de su cable, gira lanzando haces de luz de colores que dan vueltas con ella y
# al acabar vuelve a subir. Va dentro de Office (encima de las vistas), así que se acerca con el zoom
# como el resto de la oficina, y no recibe el ratón. Se pinta en código, en píxeles enteros. Los espejitos están repartidos por una esfera
# (MIRRORS_AROUND por vuelta y MIRROR_ROWS de polo a polo), así que al girar se estrechan hacia los
# bordes; cada uno tiene un solo tono según la luz (de arriba a la izquierda), con juntas oscuras de
# 1 px, alguno que refleja un color de la sala y destellos en estrella que salen y se apagan.

const RADIUS: int = 26
const MIRRORS_AROUND: int = 28
const MIRROR_ROWS: int = 18
# Vueltas por segundo.
const SPIN_SPEED: float = 0.12
# Altura del centro de la bola colgada y segundos que tarda en bajar (y en subir al final).
const HANG_Y: int = 120
const DROP_TIME: float = 1.0
const LIGHT: Vector3 = Vector3(-0.5, -0.55, 0.67)
const SHADES: Array[Color] = [OfficePaint.WALL_LIGHT, OfficePaint.METAL_DARK, OfficePaint.METAL,
		OfficePaint.METAL_LIGHT, OfficePaint.METAL_SHINE]
# Colores de la sala que reflejan algunos espejitos (uno de cada TINT_EVERY).
const TINTS: Array[Color] = [Color("#ff7eb6"), OfficePaint.CYAN, OfficePaint.AMBER_LIGHT, Color("#b48cff")]
const TINT_EVERY: int = 19
# Destellos: cuántos, cada cuánto (s) sale cada uno y qué parte de ese tiempo dura.
const SPARKLES: int = 3
const SPARKLE_PERIOD: float = 1.3
const SPARKLE_PART: float = 0.3

# Haces de luz: cuántos, largo, medio ancho en la punta, opacidad junto a la bola y giro (rad/s). Se
# desvanecen hacia la punta.
const BEAMS: int = 8
const BEAM_LENGTH: float = 620.0
const BEAM_HALF_WIDTH: float = 26.0
const BEAM_ALPHA: float = 0.28
const BEAM_SPIN: float = 0.5

var _time: float = 0.0
var _duration: float = 0.0
var _left: float = 0.0
# Por cada píxel del cuadrado de la bola (lado 2 * RADIUS): su longitud en la esfera (sin girar) y su
# fila de espejitos (-1 fuera de la bola). Solo cambia el giro, así que se calcula una vez.
var _longitude: PackedFloat32Array = PackedFloat32Array()
var _rows: PackedInt32Array = PackedInt32Array()
# Píxeles del contorno, respecto al centro.
var _outline: Array[Vector2i] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	var side: int = RADIUS * 2
	_longitude.resize(side * side)
	_rows.resize(side * side)
	for y: int in range(-RADIUS, RADIUS):
		for x: int in range(-RADIUS, RADIUS):
			var i: int = _index(x, y)
			var normal: Vector2 = (Vector2(x, y) + Vector2.ONE * 0.5) / RADIUS
			if normal.length_squared() > 1.0:
				_rows[i] = -1
				continue
			_longitude[i] = atan2(normal.x, sqrt(1.0 - normal.length_squared()))
			_rows[i] = floori((asin(normal.y) / PI + 0.5) * MIRROR_ROWS)
	for y: int in range(-RADIUS - 1, RADIUS + 1):
		for x: int in range(-RADIUS - 1, RADIUS + 1):
			if not _inside(x, y) and (_inside(x + 1, y) or _inside(x - 1, y) or _inside(x, y + 1) or _inside(x, y - 1)):
				_outline.append(Vector2i(x, y))

## Baja, gira `duration` segundos (contando la bajada y la subida) y vuelve a subir. Si ya estaba
## puesta, se queda abajo y empieza de nuevo (sin volver a subir ni bajar).
func play(duration: float) -> void:
	_duration = duration
	_left = duration - DROP_TIME if visible else duration
	show()

func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	_left -= delta
	if _left <= 0.0:
		hide()
		return
	queue_redraw()

func _draw() -> void:
	# 0 arriba, fuera de la vista; 1 colgada. Baja al empezar y sube al acabar.
	var drop: float = smoothstep(0.0, DROP_TIME, minf(_duration - _left, _left))
	var center: Vector2i = Vector2i(roundi(size.x / 2.0), roundi(lerpf(-RADIUS - 6.0, HANG_Y, drop)))
	var top: int = center.y - RADIUS
	_draw_beams(Vector2(center), drop)
	# Cable y enganche.
	OfficePaint.rect(self, Rect2i(center.x, 0, 1, maxi(top - 3, 0)), OfficePaint.METAL_DARK)
	OfficePaint.rect(self, Rect2i(center.x - 4, top - 4, 8, 4), OfficePaint.OUTLINE)
	OfficePaint.rect(self, Rect2i(center.x - 3, top - 3, 6, 3), OfficePaint.METAL)
	OfficePaint.rect(self, Rect2i(center.x - 3, top - 3, 6, 1), OfficePaint.METAL_LIGHT)
	for point: Vector2i in _outline:
		OfficePaint.rect(self, Rect2i(center + point, Vector2i.ONE), OfficePaint.OUTLINE)
	_draw_mirrors(center)
	_draw_sparkles(center)

# Haces de luz de colores desde el centro de la bola, que giran y se desvanecen hacia la punta.
func _draw_beams(center: Vector2, drop: float) -> void:
	for i: int in BEAMS:
		var direction: Vector2 = Vector2.from_angle(i * TAU / BEAMS + _time * BEAM_SPIN)
		var tip: Vector2 = center + direction * BEAM_LENGTH
		var side: Vector2 = direction.orthogonal() * BEAM_HALF_WIDTH
		var color: Color = Color.from_hsv(fmod(float(i) / BEAMS + _time * 0.15, 1.0), 0.6, 1.0, BEAM_ALPHA * drop)
		var faded: Color = Color(color, 0.0)
		draw_polygon(PackedVector2Array([center, tip + side, tip - side]), PackedColorArray([color, faded, faded]))

# Fila a fila, en tramos del mismo color: cada píxel toma el tono de su espejito, o la junta si el de
# la derecha o el de debajo es de otro espejito. El espejito de cada píxel y el tono de cada espejito
# se calculan una vez por fotograma.
func _draw_mirrors(center: Vector2i) -> void:
	var spin: float = _time * SPIN_SPEED * TAU
	var side: int = RADIUS * 2
	var ids: PackedInt32Array = PackedInt32Array()
	ids.resize(side * side)
	for i: int in ids.size():
		ids[i] = -1 if _rows[i] < 0 else 				posmod(floori((_longitude[i] + spin) / TAU * MIRRORS_AROUND), MIRRORS_AROUND) + _rows[i] * MIRRORS_AROUND
	var colors: Array[Color] = []
	for id: int in MIRRORS_AROUND * MIRROR_ROWS:
		@warning_ignore("integer_division")
		colors.append(_mirror_color(Vector2i(id % MIRRORS_AROUND, id / MIRRORS_AROUND), spin))
	for y: int in side:
		var run_start: int = 0
		var run_color: Color = Color.TRANSPARENT
		for x: int in side + 1:
			var color: Color = Color.TRANSPARENT
			var id: int = ids[y * side + x] if x < side else -1
			if id >= 0:
				var right: int = ids[y * side + x + 1] if x + 1 < side else -1
				var below: int = ids[(y + 1) * side + x] if y + 1 < side else -1
				color = OfficePaint.OUTLINE if right != id or below != id else colors[id]
			if color != run_color:
				if run_color.a > 0.0:
					OfficePaint.rect(self, Rect2i(center.x - RADIUS + run_start, center.y - RADIUS + y, x - run_start, 1), run_color)
				run_start = x
				run_color = color

# Tono del espejito: la luz en su centro (cada uno algo inclinado al azar), blanco donde da de lleno
# y, alguno, el color de la sala que refleja.
func _mirror_color(mirror: Vector2i, spin: float) -> Color:
	var longitude: float = (mirror.x + 0.5) / MIRRORS_AROUND * TAU - spin
	var latitude: float = ((mirror.y + 0.5) / MIRROR_ROWS - 0.5) * PI
	var normal: Vector3 = Vector3(sin(longitude) * cos(latitude), sin(latitude), cos(longitude) * cos(latitude))
	var hash_value: int = (mirror.x * 73856093) ^ (mirror.y * 19349663) ^ (mirror.x * mirror.y * 83492791)
	hash_value &= 0xffff
	var light: float = normal.dot(LIGHT.normalized()) * 0.8 + 0.15 + (hash_value % 5 - 2) * 0.08
	if light > 0.93:
		return Color.WHITE
	var shade: int = clampi(int(light * SHADES.size()), 0, SHADES.size() - 1)
	if hash_value % TINT_EVERY == 0 and shade >= 2:
		return TINTS[hash_value % TINTS.size()]
	return SHADES[shade]

# Destellos en estrella de cuatro puntas en sitios fijos de la bola, que crecen y se apagan.
func _draw_sparkles(center: Vector2i) -> void:
	for i: int in SPARKLES:
		var phase: float = fmod(_time / SPARKLE_PERIOD + i * 0.37, 1.0)
		if phase >= SPARKLE_PART:
			continue
		var angle: float = i * 2.1 + 1.0
		var at: Vector2i = center + Vector2i(roundi(cos(angle) * RADIUS * 0.55), roundi(sin(angle) * RADIUS * 0.55))
		var arm: int = 1 + roundi((SPARKLE_PART / 2.0 - absf(phase - SPARKLE_PART / 2.0)) * 20.0)
		OfficePaint.rect(self, Rect2i(at.x - arm, at.y, arm * 2 + 1, 1), Color.WHITE)
		OfficePaint.rect(self, Rect2i(at.x, at.y - arm, 1, arm * 2 + 1), Color.WHITE)

func _inside(x: int, y: int) -> bool:
	return x >= -RADIUS and x < RADIUS and y >= -RADIUS and y < RADIUS and _rows[_index(x, y)] >= 0

func _index(x: int, y: int) -> int:
	return (y + RADIUS) * RADIUS * 2 + x + RADIUS
