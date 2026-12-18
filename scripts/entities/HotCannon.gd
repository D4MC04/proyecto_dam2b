class_name HotCannon
extends Sprite2D
## Tubos al rojo de la Ametralladora (ver Turret._show_heat): hijo del cañón, encima de él y de UnlitCannon. Pinta una
## imagen con el cuello recoloreado según la temperatura de cada fila, la luz naranja que da a las piezas de al lado y
## un halo de hasta 3 px pegado al cuello por fuera. Qué es el cuello lo dice la animación "neck" del SpriteFrames del
## cañón (los frames apagados con solo el cuello, que saca su generador). Solo visual: no decide nada del combate.

# Margen alrededor del frame del cañón para el halo; el mismo por los cuatro lados para que siga centrado.
const PAD: int = 4
# Pasos de temperatura por fila: muchos, para que se caliente y se enfríe sin saltos.
const STEPS: float = 24.0
# Del metal al rojo blanco: a cada temperatura, el color de cada tono del metal, de sombra a luz.
const METAL_STOPS: Array = [
	[0.34, [Color("54161c"), Color("86221e"), Color("b43a24"), Color("d65c34")]],
	[0.67, [Color("a02c12"), Color("dc5216"), Color("ff8228"), Color("ffb050")]],
	[1.0, [Color("e0560e"), Color("ff9428"), Color("ffcc5c"), Color("fff4c4")]],
]
# Las rendijas entre tubos y las bocas, por dentro, se ponen al rojo oscuro.
const GAP_STOPS: Array = [[0.34, Color("240c12")], [0.67, Color("4c120e")], [1.0, Color("8a2408")]]
# Tono (0 sombra a 3 luz) de cada color del cuello: metal, aros de pintura carmesí y aro rojo del nivel 1.
const TONES: Dictionary = {
	"343a4a": 0, "606a7c": 1, "96a2b6": 2, "d2dceb": 3,
	"24060f": 0, "4a0a1c": 1,
}
const PAINT_TONES: Dictionary = {"3c0a18": 0, "6e1226": 1, "a81e38": 2, "e0485a": 3}
# Los aros de pintura se calientan algo menos que el metal, y las bocas menos que las rendijas.
const PAINT_HEAT: float = 0.8
const MOUTH_HEAT: float = 0.55
const OUTLINE: String = "0c0e16"
# Luz que da el cuello a lo que lo rodea (sin cambiar su brillo) y halo por fuera, por distancia al cuello:
# [hasta, cuánta luz, opacidad del halo de 0 a 255].
const WARM: Color = Color("ffa060")
const HALO: Color = Color("ff6420")
const GLOW_BANDS: Array = [[1.5, 0.7, 96.0], [2.3, 0.6, 52.0], [3.2, 0.32, 22.0]]
# Filas por debajo del cuello que aún reciben su luz.
const GLOW_BELOW: int = 4
# Al sobrecalentarse, un destello blanco de FLASH_TIME s en el metal.
const FLASH_TIME: float = 0.12
const FLASH_WHITE: float = 0.7

# Mapas del cuello por SpriteFrames y frame (ver _build_map).
static var _maps: Dictionary = {}

## SpriteFrames del cañón, con la animación "neck". Lo pone la torreta antes de añadirlo.
@export_storage var frames: SpriteFrames
## Calor de 0 a 1 (Turret._heat) y avance de la Parada de 0 a 1 (-1 si no está parada); los pone la torreta.
## Se guardan para que los conserve la copia de Turret.play_sell(). Sin calor duerme hasta que vuelven a cambiar.
@export_storage var heat: float = 0.0:
	set(value):
		if value != heat:
			heat = value
			set_process(true)
@export_storage var parada: float = -1.0:
	set(value):
		if value != parada:
			parada = value
			set_process(true)
## Segundos que dura la Parada (TurretData.overheat_time), para el destello del principio.
@export_storage var parada_time: float = 1.0

var _unlit: UnlitCannon
var _image: Image
var _key: Array = []


func _ready() -> void:
	# El shader de giro limpio del cañón (y los efectos que le pongan encima) la pintan igual que a él.
	use_parent_material = true
	for sibling: Node in get_parent().get_children():
		if sibling is UnlitCannon:
			_unlit = sibling
	var size: Vector2i = _map(0).size
	_image = Image.create_empty(size.x + PAD * 2, size.y + PAD * 2, false, Image.FORMAT_RGBA8)
	texture = ImageTexture.create_from_image(_image)
	visible = false


## Distancia media de las bocas de los tubos al eje (px), para el humo de HeatGlow.
func mouth_spread() -> float:
	return _map(0).spread


## Temperatura de 0 a 1 a la altura d del cuello (0 en la punta, 1 junto a la campana). Al calentarse el rojo baja
## desde la punta; en la Parada está al máximo, se enfría primero junto a la campana y acaba apagado del todo.
func temperature(d: float) -> float:
	if parada < 0.0:
		return clampf(1.75 * heat - 0.12 - 1.05 * d, 0.0, 1.0)
	var t: float = minf(1.0, (1.0 - parada) * 1.9 - 0.62 * d * minf(1.0, parada * 3.0))
	return clampf(t * (1.0 - smoothstep(0.86, 1.0, parada)), 0.0, 1.0)


func _process(_delta: float) -> void:
	var cannon: AnimatedSprite2D = get_parent() as AnimatedSprite2D
	var map: Dictionary = _map(cannon.frame)
	var top: int = map.top
	var span: float = maxf(1.0, map.bottom - top)
	var rows: PackedFloat32Array = PackedFloat32Array()
	var hottest: float = 0.0
	for y: int in range(top, map.bottom + 1):
		var t: float = roundf(temperature((y - top) / span) * STEPS) / STEPS
		rows.append(t)
		hottest = maxf(hottest, t)
	var flash: float = 0.0 if parada < 0.0 else clampf(1.0 - parada * parada_time / FLASH_TIME, 0.0, 1.0)
	visible = hottest > 0.0
	if not visible:
		_key = []
		set_process(false)
		return
	# Cuánto se ve la luz encendida debajo (UnlitCannon la tapa al pararse), en pasos de 1/8.
	var lit: float = roundf((1.0 - (_unlit.modulate.a if _unlit and _unlit.visible else 0.0)) * 8.0) / 8.0
	var key: Array = [cannon.frame, lit, rows, roundf(flash * STEPS)]
	if key == _key:
		return
	_key = key
	_paint(map, rows, lit, flash)


func _paint(map: Dictionary, rows: PackedFloat32Array, lit: float, flash: float) -> void:
	_image.fill(Color.TRANSPARENT)
	var on: Image = map.on
	var off: Image = map.off
	var top: int = map.top
	var span: float = maxf(1.0, map.bottom - top)
	for pixel: Array in map.neck:
		var x: int = pixel[0]
		var y: int = pixel[1]
		var t: float = rows[y - top]
		if t <= 0.0:
			continue
		var base: Color = off.get_pixel(x, y).lerp(on.get_pixel(x, y), lit)
		var color: Color
		match pixel[3]:
			&"gap", &"mouth":
				color = _gap_color(t * (MOUTH_HEAT if pixel[3] == &"mouth" else 1.0), base)
			&"paint":
				color = _metal_color(pixel[2], t * PAINT_HEAT, base).lerp(Color.WHITE, flash * FLASH_WHITE)
			_:
				color = _metal_color(pixel[2], t, base).lerp(Color.WHITE, flash * FLASH_WHITE)
		_image.set_pixel(x + PAD, y + PAD, color)
	for pixel: Array in map.near:
		var x: int = pixel[0]
		var y: int = pixel[1]
		var t: float = temperature(clampf((y - top) / span, 0.0, 1.0))
		if t > 0.0:
			_image.set_pixel(x + PAD, y + PAD, _warm(off.get_pixel(x, y).lerp(on.get_pixel(x, y), lit), pixel[2] * t))
	for pixel: Array in map.halo:
		var t: float = temperature(clampf((pixel[1] - top) / span, 0.0, 1.0))
		if t > 0.0:
			_image.set_pixel(pixel[0] + PAD, pixel[1] + PAD, Color(HALO, pixel[2] * t / 255.0))
	(texture as ImageTexture).update(_image)


# Del color de base al de cada temperatura, en línea recta entre las paradas de METAL_STOPS.
static func _metal_color(tone: int, t: float, base: Color) -> Color:
	var previous: float = 0.0
	var from: Color = base
	for stop: Array in METAL_STOPS:
		var to: Color = stop[1][tone]
		if t <= stop[0]:
			return from.lerp(to, (t - previous) / (stop[0] - previous))
		previous = stop[0]
		from = to
	return from


static func _gap_color(t: float, base: Color) -> Color:
	var previous: float = 0.0
	var from: Color = base
	for stop: Array in GAP_STOPS:
		if t <= stop[0]:
			return from.lerp(stop[1], (t - previous) / (stop[0] - previous))
		previous = stop[0]
		from = stop[1]
	return from


# Naranja con el mismo brillo que tenía: la pieza parece iluminada por el cuello, no pintada.
static func _warm(color: Color, amount: float) -> Color:
	var luma: Vector3 = Vector3(0.3, 0.59, 0.11)
	var ratio: float = Vector3(color.r, color.g, color.b).dot(luma) / Vector3(WARM.r, WARM.g, WARM.b).dot(luma)
	var target: Color = Color(minf(WARM.r * ratio, 1.0), minf(WARM.g * ratio, 1.0), minf(WARM.b * ratio, 1.0))
	return color.lerp(target, amount)


func _map(frame: int) -> Dictionary:
	if not _maps.has(frames):
		var maps: Array[Dictionary] = []
		for i: int in frames.get_frame_count(&"neck"):
			maps.append(_build_map(i))
		_maps[frames] = maps
	return _maps[frames][frame % _maps[frames].size()]


## Qué píxeles del frame son cuello (y de qué tipo), cuáles reciben su luz y dónde va el halo. Se calcula una vez por
## SpriteFrames y frame.
func _build_map(frame: int) -> Dictionary:
	var neck: Image = frames.get_frame_texture(&"neck", frame).get_image()
	var on: Image = frames.get_frame_texture(&"spin", frame).get_image()
	var off: Image = frames.get_frame_texture(&"off", frame).get_image()
	var size: Vector2i = neck.get_size()
	var inside: Dictionary = {}
	var top: int = size.y
	var bottom: int = -1
	for y: int in size.y:
		for x: int in size.x:
			if neck.get_pixel(x, y).a > 0.5:
				inside[Vector2i(x, y)] = true
				top = mini(top, y)
				bottom = maxi(bottom, y)
	var pixels: Array = []
	var mouths: Array[float] = []
	for y: int in range(top, bottom + 1):
		var first: int = size.x
		var last: int = -1
		for x: int in size.x:
			if inside.has(Vector2i(x, y)):
				first = mini(first, x)
				last = maxi(last, x)
		for x: int in range(first, last + 1):
			if not inside.has(Vector2i(x, y)):
				continue
			var hex: String = neck.get_pixel(x, y).to_html(false)
			if hex == OUTLINE and y > top and first < x and x < last:
				var mouth: bool = y <= top + 2
				pixels.append([x, y, 0, &"mouth" if mouth else &"gap"])
				if mouth:
					mouths.append(absf(x + 0.5 - size.x / 2.0))
			elif TONES.has(hex):
				pixels.append([x, y, TONES[hex], &"metal"])
			elif PAINT_TONES.has(hex):
				pixels.append([x, y, PAINT_TONES[hex], &"paint"])
	# Distancia de cada píxel de alrededor al cuello, hasta la última banda de luz.
	var reach: float = GLOW_BANDS[-1][0]
	var distance: Dictionary = {}
	var radius: int = ceili(reach)
	for cell: Vector2i in inside:
		for dy: int in range(-radius, radius + 1):
			for dx: int in range(-radius, radius + 1):
				var other: Vector2i = cell + Vector2i(dx, dy)
				var length: float = Vector2(dx, dy).length()
				if length <= reach and not inside.has(other) and length < distance.get(other, INF):
					distance[other] = length
	var near: Array = []
	var halo: Array = []
	for cell: Vector2i in distance:
		var band: Array = []
		for candidate: Array in GLOW_BANDS:
			if distance[cell] <= candidate[0]:
				band = candidate
				break
		var in_frame: bool = cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y
		var opaque: bool = in_frame and off.get_pixel(cell.x, cell.y).a > 0.5
		if opaque and cell.y <= bottom + GLOW_BELOW and off.get_pixel(cell.x, cell.y).to_html(false) != OUTLINE:
			near.append([cell.x, cell.y, band[1]])
		elif not opaque and cell.y <= bottom:
			halo.append([cell.x, cell.y, band[2]])
	var spread: float = 2.0
	if not mouths.is_empty():
		spread = 0.0
		for value: float in mouths:
			spread += value
		spread /= mouths.size()
	return {"size": size, "top": top, "bottom": bottom, "neck": pixels, "near": near, "halo": halo,
			"on": on, "off": off, "spread": spread}
