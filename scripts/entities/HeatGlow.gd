extends Node2D
class_name HeatGlow
# Humo del calor de la Ametralladora (ver Turret._show_heat): dos hilos que salen de las bocas de los tubos cuando
# está muy caliente y, sobre todo, durante la Parada, cada vez más finos hasta apagarse. Cuelga de la torreta, no
# del cañón: el humo sale en la dirección del cañón pero se pinta sin girar, en la rejilla de píxeles del juego, como
# una sola nube de discos con sombra, cuerpo y luz arriba a la izquierda. Con un EMP se congela. Solo visual.

const COLORS: Array[Color] = [Color("565a70cd"), Color("7e849acd"), Color("aab0c2cd")]
# Bocanadas por segundo y boca, velocidad (px/s), giro respecto al cañón y frenado (por cada 0,03 s).
const RATE: float = 24.0
const SPEED: float = 24.0
const ANGLE: float = deg_to_rad(4.0)
const DRAG: float = 0.975
const DRAG_STEP: float = 0.03
# Vida (s) con el humo más espeso y diámetro (px) a lo largo de ella.
const LIFE: float = 0.85
const SIZES: Array[int] = [1, 2, 2, 3, 3, 4, 3, 2, 1]
# Vaivén de lado a lado: amplitud máxima (px), lo que crece por segundo y fase por segundo.
const SWAY: float = 2.6
const SWAY_GROWTH: float = 5.0
const SWAY_SPEED: float = 8.0
# Calor a partir del que humea mientras dispara, y cuánto como mucho; en la Parada deja de salir al final.
const SMOKE_HEAT: float = 0.7
const FIRING_STRENGTH: float = 0.6
const PARADA_END: float = 0.88
# Pasadas de la nube: tono, cuánto encoge el disco y cuánto se corre (la luz, arriba a la izquierda).
const PASSES: Array = [[0, 0, 0], [1, 1, 0], [2, 3, 1]]
# Esquinas que se recortan a un disco de n px de lado.
const DISC_CUT: Array[int] = [0, 0, 0, 1, 1, 1, 2, 2, 3, 3]

## Calor de 0 a 1 y avance de la Parada de 0 a 1 (-1 si no está parada); los pone la torreta. Sin humo duerme hasta
## que vuelven a cambiar.
var heat: float = 0.0:
	set(value):
		if value != heat:
			heat = value
			set_process(true)
var parada: float = -1.0:
	set(value):
		if value != parada:
			parada = value
			set_process(true)

## El cañón (para su giro), la boca (TurretData.muzzle_offset) y la distancia de cada boca de tubo al eje.
var cannon: Node2D
var muzzle: Vector2
var spread: float = 2.0
var _time: float = 0.0
var _debt: float = 0.0
# Cada bocanada: [posición, velocidad, edad, vida, grosor de 0 a 1, fase del vaivén].
var _puffs: Array[Array] = []


func _ready() -> void:
	z_index = 1


func _process(delta: float) -> void:
	if (get_parent() as Turret).disabled:
		return
	_time += delta
	var drag: float = pow(DRAG, delta / DRAG_STEP)
	for puff: Array in _puffs:
		puff[0] += puff[1] * delta
		puff[1] *= drag
		puff[2] += delta
	_puffs = _puffs.filter(func(puff: Array) -> bool: return puff[2] < puff[3])
	var strength: float = _strength()
	if strength > 0.0:
		_debt += RATE * delta
		while _debt >= 1.0:
			_debt -= 1.0
			for side: int in [-1, 1]:
				_emit(side, strength)
	else:
		_debt = 0.0
		if _puffs.is_empty():
			set_process(false)
	queue_redraw()


# Cuánto humea, de 0 a 1: con calor alto mientras dispara y a tope al pararse, aclarando en la segunda mitad.
func _strength() -> float:
	if parada < 0.0:
		return clampf((heat - SMOKE_HEAT) / (1.0 - SMOKE_HEAT), 0.0, 1.0) * FIRING_STRENGTH
	if parada >= PARADA_END:
		return 0.0
	return 1.0 - 0.75 * smoothstep(0.3, 0.9, parada)


func _emit(side: int, strength: float) -> void:
	var angle: float = cannon.rotation
	var start: Vector2 = Vector2(side * spread, muzzle.y - 1.0).rotated(angle)
	var velocity: Vector2 = Vector2.UP.rotated(angle + ANGLE) * SPEED
	_puffs.append([start, velocity, 0.0, LIFE * (0.45 + 0.55 * strength), strength, _time * SWAY_SPEED + 0.5 * side])


func _draw() -> void:
	# Una sola nube: cada pasada pisa a la anterior y cada píxel se pinta una vez.
	var tones: Dictionary = {}
	for pass_data: Array in PASSES:
		var tone: int = pass_data[0]
		for puff: Array in _puffs:
			var size: int = SIZES[mini(SIZES.size() - 1, int(puff[2] / puff[3] * SIZES.size()))]
			size = maxi(1, roundi(size * (0.5 + 0.5 * puff[4])))
			var disc: int = size - pass_data[1]
			if disc < 1 or (tone == 2 and size < 4):
				if not (tone == 1 and size == 1):
					continue
				disc = 1
			var sway: float = minf(SWAY, puff[2] * SWAY_GROWTH) * sin(puff[5])
			var position_x: int = roundi(puff[0].x + sway - size / 2.0) + pass_data[2]
			var position_y: int = roundi(puff[0].y - size / 2.0) + pass_data[2]
			for dy: int in disc:
				for dx: int in disc:
					if mini(dx, disc - 1 - dx) + mini(dy, disc - 1 - dy) >= DISC_CUT[disc]:
						tones[Vector2i(position_x + dx, position_y + dy)] = tone
	for cell: Vector2i in tones:
		draw_rect(Rect2(cell, Vector2.ONE), COLORS[tones[cell]])
