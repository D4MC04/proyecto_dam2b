extends "res://scripts/tools/make_heavy_cannon.gd"
## Genera la animación de mejora del Lanzacohetes (nivel 1) al nivel 2: cada pieza del nivel 1 se
## mueve y se convierte en una del nivel 2 (assets/sprites/turrets/turret2_fusion/t2_transform_sheet.png
## y resources/sprite_frames/rocket_launcher_fusion_transform.tres).
##
## Uso (usa las mismas piezas que make_heavy_cannon.gd):
##   godot --headless --path . -s scripts/tools/make_siege_transform.gd
##
## Cada frame es de 64x64 con la torreta en el centro, para que quepan las chispas y el vapor. Va en
## dos capas (animaciones "base" y "cannon"): en el juego la del cañón gira hacia donde apuntaba.
## Tiempos (s): 0,4 se descarga el cohete; 0,6 "clac", los vástagos se hunden en los pistones y los
## brazos se meten en el cañón; 1,0 a 1,4 los pistones se apartan y crecen hasta ser los depósitos, el
## cañón se ensancha en el tubo, la recámara crece hasta ser el cuerpo, la ventana se agranda y las
## hombreras salen de debajo del tubo; 1,35 suben las cúpulas rojas; 1,5 bajan las franjas de aviso y
## se encienden las luces; 1,7 entra el cohete grande, se llena el combustible y la barra; 2,2 "clac".

const DIR_2: String = "res://assets/sprites/turrets/turret2_fusion/"
const TRANSFORM_PATH: String = "res://resources/sprite_frames/rocket_launcher_fusion_transform.tres"
const FRAME: int = 64
const OFFSET: int = (FRAME - SIZE) / 2
const FPS: int = 25
const START: float = 0.3
const END: float = 2.7
const STEAM_COLOR: Color = Color(0.59, 0.62, 0.69, 0.5)
const STEAM_LIFE: float = 0.3
const SPARK_LIFE: float = 0.3
# Franjas de aviso de las vainas de la base (nivel 2)
const STRIPES: Array[Rect2i] = [Rect2i(2, 10, 4, 12), Rect2i(26, 10, 4, 12)]
# Pistón del nivel 1 y depósito del nivel 2 de cada lado: [x0, y0, x1, y1]
const CYLINDERS: Array = [[4, 14, 8, 24], [23, 14, 27, 24]]
const TANKS: Array = [[2, 12, 7, 26], [24, 12, 29, 26]]

var _base_1: Image
var _base_2: Image
var _sparks: Array[Dictionary] = []
var _steam: Array[Dictionary] = []
# Claves de las chispas y del vapor ya soltados
var _emitted: Array[String] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 3
	_base_1 = _template(BASE_1)
	_base_2 = _template(BASE_2)
	quit(_write_transform(END, DIR_2 + "t2_transform_sheet.png", TRANSFORM_PATH))


# Hoja con los frames de la base y detrás los del cañón, y su SpriteFrames con las animaciones "base"
# y "cannon". En el juego la capa del cañón gira hacia donde apuntaba la torreta.
func _write_transform(end: float, sheet: String, path: String) -> Error:
	var frames: Array[Image] = []
	var cannons: Array[Image] = []
	var count: int = roundi((end - START) * FPS)
	for i: int in count:
		var layers: Array[Image] = _layers(START + float(i) / FPS)
		frames.append(layers[0])
		cannons.append(layers[1])
	frames.append_array(cannons)
	var error: Error = _save(_sheet(frames), sheet)
	var base_list: Array = []
	var cannon_list: Array = []
	for i: int in count:
		base_list.append([i, 1])
		cannon_list.append([count + i, 1])
	var text: String = _header(path, sheet) + _atlas_size(count * 2, FRAME)
	text += "[resource]\nanimations = [%s, %s]\n" % [_animation(base_list, "base"), _animation(cannon_list, "cannon")]
	return maxi(error, _store(path, text))


func _animation(frames: Array, animation: String) -> String:
	return '{\n"frames": %s,\n"loop": false,\n"name": &"%s",\n"speed": %d.0\n}' % [_frame_list(frames), animation, FPS]


func _atlas_size(count: int, size: int) -> String:
	return _atlas(count, Vector2i(size, size))


func _seg(t: float, t0: float, t1: float) -> float:
	return clampf((t - t0) / (t1 - t0), 0.0, 1.0)


# Llega a 1 pasándose un poco y volviendo.
func _overshoot(q: float) -> float:
	if q >= 1.0:
		return 1.0
	return 1.0 - (1.0 - q) * (1.0 - q) + 0.2 * sin(q * PI)


func _lerp_box(from: Array, to: Array, q: float) -> Array[int]:
	var box: Array[int] = []
	for i: int in 4:
		box.append(roundi(lerpf(from[i], to[i], q)))
	return box


# La base no se mueve: solo bajan las franjas de aviso de las vainas.
func _base_at(t: float) -> Image:
	var image: Image = _base_1.duplicate()
	var q: float = _seg(t, 1.5, 1.8)
	for plate: Rect2i in STRIPES:
		var rows: int = roundi(q * plate.size.y)
		if rows > 0:
			image.blit_rect(_base_2, Rect2i(plate.position.x, plate.end.y - rows, plate.size.x, rows), plate.position)
	return image


# Todo lo que va sobre la base (la capa del cañón).
func _cannon_at(t: float) -> Image:
	var image: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var unload: float = _smooth(_seg(t, 0.4, 0.6))
	if t < 0.6:
		# Nivel 1 tal cual, con el cohete saliendo por abajo y el cerrojo abierto.
		image.blend_rect(_cannon_1(0, roundi(unload * SHELL1_TRAVEL), unload == 0.0, 0), Rect2i(0, 0, SIZE, SIZE), Vector2i.ZERO)
		return image
	var retract: float = _smooth(_seg(t, 0.6, 1.0))
	var morph: float = _smooth(_seg(t, 1.0, 1.4))
	var caps: float = _overshoot(_seg(t, 1.35, 1.5))
	var loaded: float = _seg(t, 1.7, 2.2)
	var glow: float = _smooth(_seg(t, 1.7, 2.1))
	# Vástagos que se hunden en los pistones y brazos que se meten en el cañón (quedan debajo).
	if retract < 1.0:
		var down: int = roundi(retract * 9)
		var inward: int = roundi(retract * 8)
		_part(image, 5, 8 + down, 7, 15 + down)
		_part(image, 24, 8 + down, 26, 15 + down)
		_part(image, 5 + inward, 7, 12 + inward, 10)
		_part(image, 19 - inward, 7, 26 - inward, 10)
	# Pistones que se apartan y crecen hasta ser los depósitos; luego sube su cúpula.
	for side: int in 2:
		var box: Array[int] = _lerp_box(CYLINDERS[side], TANKS[side], morph)
		if t >= 1.5:
			_tank_2(image, TANKS[side][0], glow)
			continue
		if t >= 1.35:
			var x0: int = TANKS[side][0]
			_part(image, x0, 9 + roundi((1.0 - caps) * 4), x0 + 5, 13 + roundi((1.0 - caps) * 4), true)
		_part(image, box[0], box[1], box[2], box[3])
		if morph >= 1.0:
			_rect(image, box[0] + 1, 14, box[0] + 4, 24, "A")
			_rect(image, box[0] + 2, 15, box[0] + 3, 23, "B")
	# Luces entre los depósitos y el cuerpo, que se encienden una a una
	var lights: int = roundi(_seg(t, 1.5, 1.7) * 7)
	for k: int in lights:
		_px(image, 8, 14 + k * 2, "E")
		_px(image, 23, 14 + k * 2, "E")
	# Hombreras que salen de debajo del tubo
	if morph > 0.0:
		var inward: int = roundi((1.0 - morph) * 5)
		var left: Dictionary = {}
		var right: Dictionary = {}
		for y: int in range(4, 12):
			for x: int in range(maxi(6, 11 - (y - 4)), 12):
				left[Vector2i(x + inward, y)] = true
				right[Vector2i(31 - x - inward, y)] = true
		_mask_part(image, left)
		_mask_part(image, right)
	# El cañón se ensancha y se acorta hasta ser el tubo; la boca se ensancha.
	var tube: Array[int] = _lerp_box([11, 2, 20, 17], [10, 2, 21, 13], morph)
	_part(image, tube[0], tube[1], tube[2], tube[3])
	_rect(image, 15, 4 + roundi(morph), 16, tube[3] - 1, "B")
	var muzzle: Array[int] = _lerp_box([10, 0, 21, 3], [9, 0, 22, 4], morph)
	_part(image, muzzle[0], muzzle[1], muzzle[2], muzzle[3], true)
	# La recámara crece hasta ser el cuerpo y su ventana se agranda.
	var body: Array[int] = _lerp_box([10, 15, 21, 27], [9, 10, 22, 30], morph)
	_part(image, body[0], body[1], body[2], body[3])
	var window: Array[int] = _lerp_box([W1_X - 1, 15, W1_X + 4, 26], [W2_X - 1, 11, W2_X + 6, 24], morph)
	_rect(image, window[0], window[1], window[2], window[3], "A")
	if morph < 1.0:
		_rect(image, W1_X, BOLT1_Y, W1_X + 3, BOLT1_Y, "B")
	else:
		_stamp(image, SHELL_2, W2_X, W2_TOP + roundi((1.0 - _smooth(loaded)) * SHELL2_TRAVEL), W2_TOP, W2_BOTTOM)
		_rect(image, 12, 25, 19, 28, "A")
		var filled: int = roundi(loaded * 6)
		for i: int in 6:
			_rect(image, 13 + i, 26, 13 + i, 27, ("M" if filled == 6 else "K") if i < filled else "B")
		_px(image, 11, 29, "C")
		_px(image, 20, 29, "C")
	return image


# Frame de las dos capas a los t segundos: [base, cañón]. Las chispas y el vapor salen de piezas del
# cañón y van en su capa.
func _layers(t: float) -> Array[Image]:
	var corner: Vector2i = Vector2i(OFFSET, OFFSET + _clack(t))
	_emit_all(t, corner)
	var base: Image = Image.create(FRAME, FRAME, false, Image.FORMAT_RGBA8)
	base.blend_rect(_base_at(t), Rect2i(0, 0, SIZE, SIZE), corner)
	var cannon: Image = Image.create(FRAME, FRAME, false, Image.FORMAT_RGBA8)
	cannon.blend_rect(_cannon_at(t), Rect2i(0, 0, SIZE, SIZE), corner)
	_draw_particles(cannon, t)
	return [base, cannon]


# "Clac": la torreta baja 1 px al desbloquearse y al cerrar con el cohete dentro.
func _clack(t: float) -> int:
	return 1 if (t >= 0.6 and t < 0.65) or (t >= 2.2 and t < 2.26) else 0


func _emit_all(t: float, corner: Vector2i) -> void:
	var center: Vector2 = Vector2(FRAME, FRAME) / 2.0
	if t >= 0.6:
		_emit("unlock", [center + Vector2(0, -6)], 25.0, t)
	if t >= 1.35 and not _emitted.has("caps"):
		_emitted.append("caps")
		for side: int in [-1, 1]:
			_steam.append({"pos": center + Vector2(side * 11, -6), "vel": Vector2(side * 6, -8), "born": 1.4})
	if t >= 2.2:
		_emit("lock", [Vector2(corner) + Vector2(13, 24), Vector2(corner) + Vector2(18, 24)], 30.0, t)
		if not _emitted.has("steam"):
			_emitted.append("steam")
			for side: int in [-1, 1]:
				for k: int in 3:
					_steam.append({"pos": center + Vector2(side * 12, -5), "vel": Vector2(side * (8 + k * 5), -5 - k * 3), "born": 2.25 + k * 0.05})


# Chispas y vapor ya soltados, encima de la torreta.
func _draw_particles(image: Image, t: float) -> void:
	for spark: Dictionary in _sparks:
		var age: float = t - float(spark["born"])
		if age >= 0.0 and age <= SPARK_LIFE:
			var pos: Vector2 = (spark["pos"] as Vector2) + (spark["vel"] as Vector2) * age
			_px(image, roundi(pos.x), roundi(pos.y), "Y" if age < 0.12 else "H")
	for puff: Dictionary in _steam:
		var age: float = t - float(puff["born"])
		if age >= 0.0 and age < STEAM_LIFE:
			var color: Color = STEAM_COLOR
			color.a *= 1.0 - age / STEAM_LIFE
			_disc(image, (puff["pos"] as Vector2) + (puff["vel"] as Vector2) * age, 1.0 + age * 4.0, color)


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
