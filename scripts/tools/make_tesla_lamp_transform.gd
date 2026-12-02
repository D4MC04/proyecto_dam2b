extends SceneTree
## Genera la animación de mejora de la Tormenta (nivel 2 de la Tesla) a la Lámpara de plasma (nivel 3):
## cada pieza de la Tormenta se convierte en una de la Lámpara (assets/sprites/turrets/tesla_level3/
## tesla_transform_sheet.png y resources/sprite_frames/tesla_level3_transform.tres).
##
## Uso (si cambian los sprites del nivel 2 o del 3, volver a lanzarlo):
##   godot --headless --path . -s scripts/tools/make_tesla_lamp_transform.gd
##
## Parte de los sprites que ya hay (base y hojas de reposo de cada nivel) y los recorta en piezas.
## Cada frame es de 64x64 con la torreta en el centro, para que quepan las chispas y el vapor.
## Tiempos (s): 0,04 se apaga el arco; 0,08 las 4 luces de la base pasan de violeta a cian en
## círculo; 0,4 las torres de bobina se recogen hacia la esfera y a 0,66 hacen "clac" con chispas;
## 0,74 los brazos salen hasta el aro; 0,9 se curvan por el aro hasta unirse en el donut, que a
## 1,2 encaja con otro "clac" y vapor en las juntas; 1,24 las luces de las esquinas se redondean en
## las bombillas y de 1,36 a 1,6 se encienden una a una; 1,6 la capa de fuera de la esfera crece
## hasta ser el cristal y la de dentro se encoge hasta el núcleo; 1,84 aparece el brillo del borde;
## 1,88 los segmentos del donut se encienden uno a uno; 2,04 el primer filamento y 2,12 tres; 2,2
## el filamento y el arco de la bombilla encendida. Termina en la Lámpara en reposo.

const L2_DIR: String = "res://assets/sprites/turrets/tesla_fusion/"
const DIR: String = "res://assets/sprites/turrets/tesla_level3/"
const TRANSFORM_PATH: String = "res://resources/sprite_frames/tesla_level3_transform.tres"
const SHEET_NAME: String = "tesla_transform_sheet.png"
const SIZE: int = 32
const FRAME: int = 64
const OFFSET: int = (FRAME - SIZE) / 2
const FPS: int = 25
const DURATION: float = 2.32
const CENTER: Vector2 = Vector2(15.5, 15.5)
const L2_IDLE_FRAMES: int = 6
const OUTLINE: Color = Color("#0c0e16")
const V_DEEP: Color = Color("#3c2a8a")
const V_MID: Color = Color("#7a5ae6")
const V_LIGHT: Color = Color("#c0aaff")
const WHITE: Color = Color("#f4f0ff")
const CYAN: Color = Color("#40e0f0")
const CYAN_LIGHT: Color = Color("#befaff")
const GLASS: Color = Color("#1c1238")
const GLASS_IN: Color = Color("#2a1c5a")
const SPARK_HOT: Color = Color("#f4f0ff")
const SPARK: Color = Color("#40e0f0")
const STEAM_COLOR: Color = Color(0.59, 0.62, 0.69, 0.5)
const STEAM_LIFE: float = 0.12
const SPARK_LIFE: float = 0.3
# Luces violetas de la base de la Tormenta (arriba, derecha, abajo, izquierda: orden del círculo)
const BASE_LIGHTS: Array[Rect2i] = [Rect2i(14, 3, 2, 1), Rect2i(29, 15, 1, 2), Rect2i(14, 27, 2, 1), Rect2i(2, 15, 1, 2)]
# Luces de las esquinas de la base de la Tormenta y bombillas de la Lámpara (arriba izquierda,
# arriba derecha, abajo derecha, abajo izquierda)
const CORNER_LIGHTS: Array[Rect2i] = [Rect2i(4, 4, 4, 4), Rect2i(24, 4, 4, 4), Rect2i(24, 24, 4, 4), Rect2i(4, 24, 4, 4)]
const BULBS: Array[Rect2i] = [Rect2i(2, 2, 7, 7), Rect2i(23, 2, 7, 7), Rect2i(23, 23, 7, 7), Rect2i(2, 23, 7, 7)]
# Frames del reposo de la Lámpara con cada bombilla encendida sin arco, y con ella apagada
const BULB_LIT_FRAME: Array[int] = [2, 5, 8, 14]
const BULB_OFF_FRAME: Array[int] = [4, 0, 0, 0]
# Torres de bobina de la Tormenta (esquinas del cañón) y hacia dónde se recogen
const TOWERS: Array[Rect2i] = [Rect2i(0, 0, 11, 11), Rect2i(21, 0, 11, 11), Rect2i(21, 21, 11, 11), Rect2i(0, 21, 11, 11)]
const TOWER_IN: Array[Vector2i] = [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]
const TOWER_TRAVEL: int = 7
const SPHERE_RADIUS: float = 6.2
const ARM_TRAVEL: int = 3
# Radio desde el que el aro de la Tormenta pasa a ser el donut (lo de dentro lo tapa la bola)
const DONUT_INNER: float = 9.5
const BALL_RADIUS: float = 11.0
const CORE_RADIUS: float = 3.6
const SHINE_RADII: Vector2 = Vector2(8.4, 9.6)
const SHINE_ANGLES: Vector2 = Vector2(-170.0, -105.0)
# Ángulos (grados) de los tres filamentos del reposo, en el frame 0
const FILAMENT_ANGLES: Array[float] = [0.0, 134.6, 255.6]

var _l2_base: Image
var _l3_base: Image
var _l2_cannon: Image
var _l3_rest: Image
var _l3_idle: Image
var _l2_ring: Image
var _l2_sphere: Image
var _towers: Array[Image] = []
# Brazos: arriba, derecha, abajo, izquierda
var _arms: Array[Image] = []
var _ball_body: Image
var _shine: Image
var _core: Image
var _filaments: Array[Image] = []
# Filamento blanco y arco hacia la bombilla encendida del reposo
var _bulb_spark: Image
var _sparks: Array[Dictionary] = []
var _steam: Array[Dictionary] = []
var _emitted: Array[String] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 11
	_l2_base = _load(L2_DIR + "tesla_base.png")
	_l3_base = _load(DIR + "tesla_base.png")
	_l3_idle = _load(DIR + "tesla_cannon_idle_sheet.png")
	_l3_rest = _l3_idle.get_region(Rect2i(0, 0, SIZE, SIZE))
	_l2_cannon = _without_arc(_load(L2_DIR + "tesla_cannon_idle_sheet.png"))
	_prepare_l2()
	_prepare_l3()
	var frames: Array[Image] = []
	var count: int = roundi(DURATION * FPS)
	for i: int in count:
		frames.append(_frame(float(i) / FPS))
	# El primer frame es la Tormenta en reposo (con su arco) y el último la Lámpara en reposo.
	var start: Image = _l2_base.duplicate()
	_over(start, _load(L2_DIR + "tesla_cannon_idle_sheet.png").get_region(Rect2i(0, 0, SIZE, SIZE)))
	frames[0] = _framed(start)
	var rest: Image = _l3_base.duplicate()
	_over(rest, _l3_rest)
	rest = _framed(rest)
	if not frames[count - 1].get_data() == rest.get_data():
		push_warning("El final de la animación no coincide con el reposo; se fuerza el último frame")
	frames[count - 1] = rest
	var error: Error = _save(_sheet(frames), DIR + SHEET_NAME)
	error = maxi(error, _save_frames(count))
	quit(error)


func _load(path: String) -> Image:
	var image: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	return image


func _blank() -> Image:
	return Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)


func _framed(image: Image) -> Image:
	var out: Image = Image.create(FRAME, FRAME, false, Image.FORMAT_RGBA8)
	out.blit_rect(image, Rect2i(0, 0, SIZE, SIZE), Vector2i(OFFSET, OFFSET))
	return out


func _over(dst: Image, src: Image) -> void:
	dst.blend_rect(src, Rect2i(0, 0, src.get_width(), src.get_height()), Vector2i.ZERO)


func _shifted(image: Image, offset: Vector2i) -> Image:
	var out: Image = _blank()
	out.blit_rect(image, Rect2i(0, 0, SIZE, SIZE), offset)
	return out


# Trozo de la imagen en su sitio; el resto transparente.
func _cut(image: Image, rect: Rect2i) -> Image:
	var out: Image = _blank()
	out.blit_rect(image, rect, rect.position)
	return out


func _seg(t: float, t0: float, t1: float) -> float:
	return clampf((t - t0) / (t1 - t0), 0.0, 1.0)


func _smooth(q: float) -> float:
	q = clampf(q, 0.0, 1.0)
	return q * q * (3.0 - 2.0 * q)


func _distance(x: int, y: int) -> float:
	return Vector2(x, y).distance_to(CENTER)


# Ángulo en grados (0 a la derecha, 90 abajo), entre -180 y 180.
func _angle(x: int, y: int) -> float:
	return rad_to_deg(atan2(y - CENTER.y, x - CENTER.x))


func _angle_gap(a: float, b: float) -> float:
	return absf(wrapf(a - b, -180.0, 180.0))


# Reposo de la Tormenta sin arco: en cada píxel, el color que más se repite en los frames del reposo.
func _without_arc(sheet: Image) -> Image:
	var out: Image = _blank()
	for y: int in SIZE:
		for x: int in SIZE:
			var counts: Dictionary = {}
			for i: int in L2_IDLE_FRAMES:
				var color: Color = sheet.get_pixel(i * SIZE + x, y)
				counts[color] = int(counts.get(color, 0)) + 1
			var best: Color = Color.TRANSPARENT
			for color: Color in counts:
				if int(counts[color]) > int(counts.get(best, 0)):
					best = color
			out.set_pixel(x, y, best)
	return out


# Piezas de la Tormenta: aro de la base sin las luces de las esquinas, torres, esfera y brazos.
func _prepare_l2() -> void:
	_l2_ring = _l2_base.duplicate()
	for rect: Rect2i in CORNER_LIGHTS:
		_l2_ring.fill_rect(rect, Color.TRANSPARENT)
	for rect: Rect2i in TOWERS:
		_towers.append(_cut(_l2_cannon, rect))
	_l2_sphere = _blank()
	for k: int in 4:
		_arms.append(_blank())
	for y: int in SIZE:
		for x: int in SIZE:
			var color: Color = _l2_cannon.get_pixel(x, y)
			if color.a == 0.0 or TOWERS.any(func(rect: Rect2i) -> bool: return rect.has_point(Vector2i(x, y))):
				continue
			if _distance(x, y) <= SPHERE_RADIUS:
				_l2_sphere.set_pixel(x, y, color)
				continue
			var dx: float = x - CENTER.x
			var dy: float = y - CENTER.y
			var side: int = (1 if dx > 0.0 else 3) if absf(dx) > absf(dy) else (2 if dy > 0.0 else 0)
			_arms[side].set_pixel(x, y, color)


# Piezas de la Lámpara: cuerpo de la bola sin filamentos ni brillo, brillo, núcleo y filamentos.
func _prepare_l3() -> void:
	_ball_body = _blank()
	_shine = _blank()
	_core = _blank()
	_bulb_spark = _blank()
	for k: int in FILAMENT_ANGLES.size():
		_filaments.append(_blank())
	for y: int in SIZE:
		for x: int in SIZE:
			var color: Color = _l3_rest.get_pixel(x, y)
			var d: float = _distance(x, y)
			if color.a == 0.0 or BULBS.any(func(rect: Rect2i) -> bool: return rect.has_point(Vector2i(x, y))):
				continue
			if color == CYAN_LIGHT or (color == WHITE and d < SHINE_RADII.y):
				_bulb_spark.set_pixel(x, y, color)
			elif d > BALL_RADIUS:
				continue
			elif d <= CORE_RADIUS:
				_core.set_pixel(x, y, color)
				continue
			elif d >= SHINE_RADII.x and d <= SHINE_RADII.y and _angle(x, y) >= SHINE_ANGLES.x and _angle(x, y) <= SHINE_ANGLES.y:
				_shine.set_pixel(x, y, color)
			elif color == V_LIGHT or color == WHITE:
				var nearest: int = 0
				for k: int in FILAMENT_ANGLES.size():
					if _angle_gap(_angle(x, y), FILAMENT_ANGLES[k]) < _angle_gap(_angle(x, y), FILAMENT_ANGLES[nearest]):
						nearest = k
				_filaments[nearest].set_pixel(x, y, color)
			else:
				_ball_body.set_pixel(x, y, color)
				continue
			# Lo que tapaban el filamento, el arco o el brillo: cristal (o el contorno en el borde).
			var under: Color = GLASS_IN if d < 7.0 else (OUTLINE if d > 10.4 else GLASS)
			_ball_body.set_pixel(x, y, under)


# Base: aro de la Tormenta con las luces pasando a cian y, desde los brazos, el donut que lo cubre.
func _base_at(t: float) -> Image:
	var image: Image = _l2_ring.duplicate()
	for k: int in BASE_LIGHTS.size():
		if t >= 0.08 + k * 0.08:
			image.fill_rect(BASE_LIGHTS[k], CYAN)
	var spread: float = _smooth(_seg(t, 0.9, 1.2))
	if t < 0.9:
		return image
	var half_width: float = lerpf(15.0, 46.0, spread)
	for y: int in SIZE:
		for x: int in SIZE:
			if _distance(x, y) < DONUT_INNER:
				continue
			var angle: float = _angle(x, y)
			for k: int in 4:
				if _angle_gap(angle, k * 90.0 - 90.0) <= half_width:
					image.set_pixel(x, y, _l3_base.get_pixel(x, y))
					break
	return image


# Brazos saliendo hacia el aro; lo que ya es donut deja de verse.
func _arms_at(t: float) -> Image:
	var image: Image = _blank()
	var out: int = roundi(_smooth(_seg(t, 0.74, 0.9)) * ARM_TRAVEL)
	var directions: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	for k: int in 4:
		_over(image, _shifted(_arms[k], directions[k] * out))
	if t >= 0.9:
		for y: int in SIZE:
			for x: int in SIZE:
				if _distance(x, y) >= DONUT_INNER:
					image.set_pixel(x, y, Color.TRANSPARENT)
	return image


func _towers_at(t: float) -> Image:
	var image: Image = _blank()
	var q: float = _seg(t, 0.4, 0.66)
	var travel: int = roundi(q * q * TOWER_TRAVEL)
	for k: int in 4:
		_over(image, _shifted(_towers[k], TOWER_IN[k] * travel))
	return image


# Luces de las esquinas: cuadradas, redondeándose hasta la bombilla, y luego encendiéndose en círculo.
func _corners_at(t: float) -> Image:
	var image: Image = _blank()
	var lit: int = -1
	for k: int in 4:
		if t >= 1.36 + k * 0.08:
			lit = (k + 1) % 4
	var rounding: float = _seg(t, 1.24, 1.36)
	for k: int in 4:
		if rounding <= 0.0:
			_over(image, _cut(_l2_base, CORNER_LIGHTS[k]))
			continue
		var frame: int = BULB_LIT_FRAME[k] if k == lit else BULB_OFF_FRAME[k]
		var bulb: Image = _l3_idle.get_region(Rect2i(frame * SIZE, 0, SIZE, SIZE))
		var reach: float = lerpf(2.0, 4.5, rounding)
		var middle: Vector2 = Vector2(BULBS[k].position) + Vector2(3.0, 3.0)
		var rect: Rect2i = BULBS[k]
		for y: int in range(rect.position.y, rect.end.y):
			for x: int in range(rect.position.x, rect.end.x):
				# Solo la silueta de la bombilla (rombo redondeado de 7x7), sin lo que cae en las esquinas.
				var inside: bool = absf(x - middle.x) + absf(y - middle.y) <= 4.0
				if inside and Vector2(x, y).distance_to(middle) <= reach:
					var color: Color = bulb.get_pixel(x, y)
					if color.a == 0.0:
						color = _l3_base.get_pixel(x, y)
					image.set_pixel(x, y, color)
	return image


# Esfera de la Tormenta creciendo hasta ser la bola, y su interior encogiéndose hasta el núcleo.
func _ball_at(t: float) -> Image:
	if t < 1.6:
		return _l2_sphere
	var image: Image = _blank()
	var q: float = _smooth(_seg(t, 1.6, 1.84))
	if q >= 1.0:
		_over(image, _ball_body)
		_over(image, _shine)
		_over(image, _core)
		return image
	var radius: float = lerpf(SPHERE_RADIUS - 0.4, BALL_RADIUS, q)
	var inner: float = lerpf(4.0, CORE_RADIUS, q)
	for y: int in SIZE:
		for x: int in SIZE:
			var d: float = _distance(x, y)
			if d > radius:
				continue
			var color: Color = OUTLINE
			if d <= inner:
				var hot: bool = Vector2(x, y).distance_to(Vector2(14.5, 14.5)) <= 1.0
				color = (WHITE if hot else V_MID) if q < 0.5 else (Color("#e0d4ff") if d <= 2.0 else V_LIGHT)
			elif d <= radius - 1.0:
				color = _ball_body.get_pixel(x, y) if q >= 0.5 else V_DEEP
				if color == OUTLINE or color.a == 0.0:
					color = GLASS
			image.set_pixel(x, y, color)
	return image


# Un segmento encendido que da la vuelta al donut y se queda en el del reposo.
func _segments_at(t: float) -> Image:
	var image: Image = _blank()
	if t < 1.88 or t >= 2.2:
		return image
	var index: int = int((t - 1.88) / 0.04) % 8
	var a0: float = index * 45.0 - 90.0
	for y: int in SIZE:
		for x: int in SIZE:
			var d: float = _distance(x, y)
			var angle: float = fposmod(_angle(x, y) - a0, 360.0)
			if d >= 10.8 and d <= 12.7 and angle >= 6.0 and angle <= 39.0 and _l3_base.get_pixel(x, y) != OUTLINE:
				image.set_pixel(x, y, V_MID)
	return image


func _turret_at(t: float) -> Image:
	var layer: Image = _base_at(t)
	if t >= 2.2:
		_over(layer, _l3_rest)
		return layer
	# Las luces de las esquinas van bajo las torres hasta que estas se recogen.
	var corners: Image = _corners_at(t)
	if t < 1.24:
		_over(layer, corners)
	_over(layer, _arms_at(t))
	_over(layer, _towers_at(t))
	_over(layer, _ball_at(t))
	if t >= 2.04:
		_over(layer, _filaments[0])
	if t >= 2.12:
		_over(layer, _filaments[1])
		_over(layer, _filaments[2])
	_over(layer, _segments_at(t))
	if t >= 1.24:
		_over(layer, corners)
	return layer


func _frame(t: float) -> Image:
	var image: Image = Image.create(FRAME, FRAME, false, Image.FORMAT_RGBA8)
	# "Clac": la torreta baja 1 px al recogerse las torres y al encajar el donut.
	var dy: int = 1 if (t >= 0.66 and t < 0.74) or (t >= 1.2 and t < 1.28) else 0
	var corner: Vector2 = Vector2(OFFSET, OFFSET + dy)
	if t >= 0.66:
		var points: Array[Vector2] = []
		for k: int in 4:
			points.append(corner + CENTER + Vector2(TOWER_IN[k]) * -7.0)
		_emit("towers", points, 22.0, t)
	if t >= 1.2 and not _emitted.has("donut"):
		_emitted.append("donut")
		for k: int in 4:
			var direction: Vector2 = Vector2(-TOWER_IN[k]).normalized()
			for i: int in 2:
				_steam.append({"pos": corner + CENTER + direction * 14.0, "vel": direction * (10 + i * 6) + Vector2(0, -4 - i * 3), "born": 1.2 + i * 0.03})
	image.blend_rect(_turret_at(t), Rect2i(0, 0, SIZE, SIZE), Vector2i(corner))
	for spark: Dictionary in _sparks:
		var age: float = t - float(spark["born"])
		if age >= 0.0 and age <= SPARK_LIFE:
			var pos: Vector2 = (spark["pos"] as Vector2) + (spark["vel"] as Vector2) * age
			var x: int = roundi(pos.x)
			var y: int = roundi(pos.y)
			if x >= 0 and y >= 0 and x < FRAME and y < FRAME:
				image.set_pixel(x, y, SPARK_HOT if age < 0.12 else SPARK)
	for puff: Dictionary in _steam:
		var age: float = t - float(puff["born"])
		if age >= 0.0 and age < STEAM_LIFE:
			var color: Color = STEAM_COLOR
			color.a *= 1.0 - age / STEAM_LIFE
			_disc(image, (puff["pos"] as Vector2) + (puff["vel"] as Vector2) * age, 1.0 + age * 6.0, color)
	return image


# Chispas que salen en todas direcciones desde cada punto (una sola vez por clave).
func _emit(key: String, points: Array[Vector2], speed: float, t: float) -> void:
	if _emitted.has(key):
		return
	_emitted.append(key)
	for point: Vector2 in points:
		for i: int in 4:
			var velocity: Vector2 = Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.4, 1.0) * speed
			_sparks.append({"pos": point, "vel": velocity, "born": t})


func _disc(image: Image, center: Vector2, radius: float, color: Color) -> void:
	for y: int in range(floori(center.y - radius), ceili(center.y + radius) + 1):
		for x: int in range(floori(center.x - radius), ceili(center.x + radius) + 1):
			if x >= 0 and y >= 0 and x < FRAME and y < FRAME and Vector2(x, y).distance_to(center) <= radius:
				image.set_pixel(x, y, image.get_pixel(x, y).blend(color))


func _sheet(frames: Array[Image]) -> Image:
	var sheet: Image = Image.create(FRAME * frames.size(), FRAME, false, Image.FORMAT_RGBA8)
	for i: int in frames.size():
		sheet.blit_rect(frames[i], Rect2i(0, 0, FRAME, FRAME), Vector2i(i * FRAME, 0))
	return sheet


func _save(image: Image, path: String) -> Error:
	var error: Error = image.save_png(ProjectSettings.globalize_path(path))
	if error != OK:
		push_error("No se pudo guardar %s" % path)
	return error


func _save_frames(count: int) -> Error:
	var text: String = '[gd_resource type="SpriteFrames" format=3]\n\n'
	text += '[ext_resource type="Texture2D" path="%s%s" id="1"]\n\n' % [DIR, SHEET_NAME]
	var frames: PackedStringArray = []
	for i: int in count:
		text += '[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]\natlas = ExtResource("1")\n' % i
		text += "region = Rect2(%d, 0, %d, %d)\n\n" % [i * FRAME, FRAME, FRAME]
		frames.append('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % i)
	text += "[resource]\nanimations = [{\n"
	text += '"frames": [%s],\n' % ", ".join(frames)
	text += '"loop": false,\n"name": &"default",\n"speed": %d.0\n}]\n' % FPS
	var file: FileAccess = FileAccess.open(TRANSFORM_PATH, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo guardar %s" % TRANSFORM_PATH)
		return FileAccess.get_open_error()
	file.store_string(text)
	return OK
