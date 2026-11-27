class_name DiscoBall
extends Control

# Bola de discoteca del código de las luces del panel de acceso (MainMenu._light_show): baja del techo
# colgada de su cable, gira con los espejitos destellando y llena la vista de puntos de luz de colores
# que dan vueltas por la oficina; al acabar vuelve a subir. Se pinta en código, en píxeles enteros,
# encima de la oficina, y no recibe el ratón.

const RADIUS: int = 22
const TILE: int = 4
# Altura del centro de la bola colgada y segundos que tarda en bajar (y en subir al final).
const HANG_Y: int = 112
const DROP_TIME: float = 1.5
# Píxeles de espejitos que pasan por segundo al girar y cuántas veces por segundo cambian los destellos.
const SPIN_SPEED: float = 8.0
const FLASH_RATE: float = 6.0
const SPOT_COUNT: int = 40
const SPOT_SIZE: int = 4
const SPOT_SPEED: float = 0.45
const SPOT_ALPHA: float = 0.6
# Uno de cada tantos puntos lleva un rayo tenue desde la bola.
const BEAM_EVERY: int = 5
const BEAM_ALPHA: float = 0.12
const SHADES: Array[Color] = [OfficePaint.METAL_DARK, OfficePaint.METAL, OfficePaint.METAL_LIGHT, OfficePaint.METAL_SHINE]

var _time: float = 0.0
var _duration: float = 0.0
var _left: float = 0.0
# Cada punto de luz: ángulo inicial, distancia (de 0 a 1) y matiz.
var _spots: Array[Vector3] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	# Semilla fija: los puntos salen siempre igual repartidos.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1337
	for i: int in SPOT_COUNT:
		_spots.append(Vector3(rng.randf() * TAU, rng.randf_range(0.2, 1.0), rng.randf()))

## Baja, gira `duration` segundos (contando la bajada y la subida) y vuelve a subir.
func play(duration: float) -> void:
	_duration = duration
	_left = duration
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
	var center: Vector2i = Vector2i(roundi(size.x / 2.0), roundi(lerpf(-RADIUS - 2.0, HANG_Y, drop)))
	_draw_spots(center, drop)
	OfficePaint.rect(self, Rect2i(center.x, 0, 1, maxi(center.y - RADIUS, 0)), OfficePaint.METAL_DARK)
	OfficePaint.disc(self, center, RADIUS + 1, OfficePaint.OUTLINE)
	_draw_mirrors(center)
	OfficePaint.rect(self, Rect2i(center.x - 3, center.y - RADIUS - 3, 7, 3), OfficePaint.METAL)

# Puntos de luz que dan vueltas por toda la vista, con algún rayo tenue desde la bola.
func _draw_spots(center: Vector2i, drop: float) -> void:
	for i: int in _spots.size():
		var spot: Vector3 = _spots[i]
		var angle: float = spot.x + _time * SPOT_SPEED
		var at: Vector2i = Vector2i(roundi(size.x / 2.0 + cos(angle) * spot.y * size.x * 0.55),
				roundi(size.y * 0.55 + sin(angle) * spot.y * size.y * 0.5))
		var color: Color = Color.from_hsv(fmod(spot.z + _time * 0.2, 1.0), 0.7, 1.0, SPOT_ALPHA * drop)
		if i % BEAM_EVERY == 0:
			draw_line(Vector2(center), Vector2(at), Color(color, BEAM_ALPHA * drop), 1.0)
		OfficePaint.rect(self, Rect2i(at - Vector2i.ONE * (SPOT_SIZE >> 1), Vector2i.ONE * SPOT_SIZE), color)

# Espejitos: cuadros de TILE px que se desplazan al girar, más claros arriba a la izquierda (de donde
# viene la luz), con juntas oscuras y alguno destellando.
func _draw_mirrors(center: Vector2i) -> void:
	var offset: int = int(_time * SPIN_SPEED) % TILE
	var flash: int = int(_time * FLASH_RATE)
	for dy: int in range(-RADIUS, RADIUS + 1):
		var half: int = floori(sqrt(float(RADIUS * RADIUS - dy * dy)))
		var row: int = floori(float(dy + RADIUS) / TILE)
		var x: int = -half
		while x <= half:
			var column: int = floori(float(x - offset) / TILE)
			var end: int = mini(half, (column + 1) * TILE + offset - 1)
			var color: Color = OfficePaint.METAL_DARK
			if (dy + RADIUS) % TILE != 0:
				var light: float = 1.0 - Vector2(x + RADIUS * 0.4, dy + RADIUS * 0.4).length() / (RADIUS * 2.0)
				var hash_value: int = absi(column * 7 + row * 13 + flash)
				color = SHADES[clampi(int(light * 4.0) + (1 if hash_value % 3 == 0 else 0), 0, SHADES.size() - 1)]
				if hash_value % 17 == 0:
					color = OfficePaint.CYAN_LIGHT
			OfficePaint.rect(self, Rect2i(center.x + x, center.y + dy, end - x + 1, 1), color)
			x = end + 1
