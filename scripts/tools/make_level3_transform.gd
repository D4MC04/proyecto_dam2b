extends "res://scripts/tools/make_siege_transform.gd"
## Genera la animación de mejora del Cañón de asedio (nivel 2) al Cañón de asedio III: cada pieza del
## nivel 2 se mueve y se convierte en una del nivel 3 (assets/sprites/turrets/turret2_level3/
## t2_transform_sheet.png y resources/sprite_frames/rocket_launcher_level3_transform.tres).
##
## Uso (usa las mismas piezas que make_heavy_cannon.gd):
##   godot --headless --path . -s scripts/tools/make_level3_transform.gd
##
## Tiempos (s): 0,4 el cohete sale de la ventana por abajo y se vacía la barra; 0,5 las cúpulas de los
## depósitos se hunden y se vacía el combustible; 0,7 "clac": el tubo y el cuerpo se parten a lo
## largo, cada mitad se aparta y se convierte en una mordaza y un raíl, y entre ellas queda la cuna;
## las hombreras se meten bajo las mordazas, los depósitos se encogen en cápsulas y se apagan las luces
## del nivel 2; 1,1 la parte de abajo del cuerpo se convierte en el travesaño; 1,35 suben las franjas
## de aviso de la base; 1,45 se encienden las luces de los raíles; 1,6 sube el cohete gigante desde
## detrás del travesaño y se llenan las cápsulas; 2,2 se cierran las mordazas con un "clac".

const DIR_3: String = "res://assets/sprites/turrets/turret2_level3/"
const TRANSFORM_3_PATH: String = "res://resources/sprite_frames/rocket_launcher_level3_transform.tres"
const END_3: float = 2.7
# Depósito del nivel 2 y cápsula del nivel 3 de cada lado: [x0, y0, x1, y1]
const CAPSULES: Array = [[1, 9, 6, 23], [25, 9, 30, 23]]
# Mitades del nivel 2 (tubo, boca y cuerpo) y en qué pieza del nivel 3 acaban (mordaza, punta y raíl)
const TUBE_HALVES: Array = [[10, 2, 15, 13], [16, 2, 21, 13]]
const JAWS: Array = [[8, 2, 11, 9], [20, 2, 23, 9]]
const MUZZLE_HALVES: Array = [[9, 0, 15, 4], [16, 0, 22, 4]]
const TIPS: Array = [[8, 0, 11, 3], [20, 0, 23, 3]]
const BODY_HALVES: Array = [[9, 10, 15, 30], [16, 10, 22, 30]]
const RAILS: Array = [[6, 7, 11, 25], [20, 7, 25, 25]]

var _base_3: Image


func _initialize() -> void:
	_rng.seed = 7
	_base_2 = _template(BASE_2)
	_base_3 = _template(BASE_3)
	var frames: Array[Image] = []
	var count: int = roundi((END_3 - START) * FPS)
	for i: int in count:
		frames.append(_frame(START + float(i) / FPS))
	var error: Error = _save(_sheet(frames), DIR_3 + "t2_transform_sheet.png")
	var list: Array = []
	for i: int in count:
		list.append([i, 1])
	var text: String = _header(TRANSFORM_3_PATH, DIR_3 + "t2_transform_sheet.png") + _atlas_size(count, FRAME)
	text += "[resource]\nanimations = [{\n"
	text += '"frames": %s,\n"loop": false,\n"name": &"default",\n"speed": %d.0\n}]\n' % [_frame_list(list), FPS]
	error = maxi(error, _store(TRANSFORM_3_PATH, text))
	quit(error)


# La base no se mueve: las franjas de aviso de las vainas suben y se recogen.
func _base_at(t: float) -> Image:
	var image: Image = _base_3.duplicate()
	var q: float = _seg(t, 1.35, 1.6)
	for plate: Rect2i in STRIPES:
		var rows: int = roundi((1.0 - q) * plate.size.y)
		if rows > 0:
			image.blit_rect(_base_2, Rect2i(plate.position.x, plate.end.y - rows, plate.size.x, rows), plate.position)
	return image


func _turret_at(t: float) -> Image:
	var image: Image = _base_at(t)
	var unload: float = _smooth(_seg(t, 0.4, 0.6))
	if t < 0.5:
		# Nivel 2 tal cual: el cohete sale por abajo y la barra se vacía.
		image.blend_rect(_cannon_2(0, roundi(unload * SHELL2_TRAVEL), 1.0 - unload, 1.0, 0, 0), Rect2i(0, 0, SIZE, SIZE), Vector2i.ZERO)
		return image
	var sink: float = _smooth(_seg(t, 0.5, 0.7))
	var split: float = _smooth(_seg(t, 0.75, 1.15))
	var cross: float = _overshoot(_seg(t, 1.1, 1.35))
	var rise: float = _smooth(_seg(t, 1.6, 2.15))
	var glow: float = _smooth(_seg(t, 1.6, 2.1))
	# Depósitos: la cúpula se hunde y se vacían; luego se encogen hasta ser las cápsulas.
	for side: int in 2:
		if split >= 1.0:
			_capsule(image, CAPSULES[side][0], glow)
			continue
		var box: Array[int] = _lerp_box(TANKS[side], CAPSULES[side], split)
		if sink < 1.0:
			var x0: int = TANKS[side][0]
			var down: int = roundi(sink * 4)
			_part(image, x0, 9 + down, x0 + 5, 13 + down, true)
		_part(image, box[0], box[1], box[2], box[3])
		_rect(image, box[0] + 1, box[1] + 2, box[2] - 1, box[3] - 2, "A")
		var fuel: int = roundi((1.0 - sink) * (box[3] - box[1] - 5))
		if fuel > 0:
			_rect(image, box[0] + 2, box[3] - 2 - fuel, box[2] - 2, box[3] - 3, "K")
	# Luces del nivel 2 que se apagan de abajo arriba
	var lights: int = 7 - roundi(_seg(t, 0.75, 0.95) * 7)
	for k: int in lights:
		_px(image, 8, 14 + k * 2, "E")
		_px(image, 23, 14 + k * 2, "E")
	# Cuna: queda a la vista cuando las mitades se apartan
	_rect(image, 12, 6, 19, 22, "A")
	_rect(image, 13, 7, 18, 22, "B")
	_rect(image, 15, 7, 16, 22, "A")
	# Hombreras que se meten bajo las mordazas
	var inward: int = roundi(_seg(t, 0.75, 1.05) * 6)
	if inward < 6:
		var left: Dictionary = {}
		var right: Dictionary = {}
		for y: int in range(4, 12):
			for x: int in range(maxi(6, 11 - (y - 4)), 12):
				left[Vector2i(x + inward, y)] = true
				right[Vector2i(31 - x - inward, y)] = true
		_mask_part(image, left)
		_mask_part(image, right)
	# El cuerpo y el tubo se parten a lo largo: cada mitad se convierte en un raíl y una mordaza.
	for side: int in 2:
		var rail: Array[int] = _lerp_box(BODY_HALVES[side], RAILS[side], split)
		_part(image, rail[0], rail[1], rail[2], rail[3])
		var jaw: Array[int] = _lerp_box(TUBE_HALVES[side], JAWS[side], split)
		_part(image, jaw[0], jaw[1], jaw[2], jaw[3])
		var tip: Array[int] = _lerp_box(MUZZLE_HALVES[side], TIPS[side], split)
		_part(image, tip[0], tip[1], tip[2], tip[3], true)
	if split < 0.15:
		# Mientras está cerrado se sigue viendo la ventana vacía del nivel 2.
		_rect(image, W2_X - 1, 11, W2_X + 6, 24, "A")
	# Luces de los raíles, que se encienden de arriba abajo
	var rail_lights: int = roundi(_seg(t, 1.45, 1.6) * 3)
	for k: int in rail_lights:
		var y: int = [11, 15, 19][k]
		_rect(image, 8, y, 9, y, "E")
		_rect(image, 22, y, 23, y, "E")
	# La parte de abajo del cuerpo se convierte en el travesaño.
	if t >= 1.1:
		var bar: Array[int] = _lerp_box([12, 25, 19, 28], [9, 21, 22, 26], cross)
		_part(image, bar[0], bar[1], bar[2], bar[3])
		if cross >= 1.0:
			_rect(image, 12, 23, 19, 24, "A")
			_px(image, 11, 23, "C")
			_px(image, 20, 23, "C")
	# El cohete gigante sube desde detrás del travesaño.
	if t >= 1.6:
		_stamp(image, SHELL_3, M3_X, M3_TOP + roundi((1.0 - rise) * MISSILE3_TRAVEL), -999, M3_BOTTOM)
	if split >= 1.0:
		for y: int in [5, 6]:
			_px(image, 11, y, "C" if t >= 2.2 else "B")
			_px(image, 20, y, "C" if t >= 2.2 else "B")
	return image


func _frame(t: float) -> Image:
	var image: Image = Image.create(FRAME, FRAME, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(FRAME, FRAME) / 2.0
	# "Clac": baja 1 px al partirse y al cerrar las mordazas sobre el cohete.
	var dy: int = 1 if (t >= 0.7 and t < 0.75) or (t >= 2.2 and t < 2.26) else 0
	var corner: Vector2i = Vector2i(OFFSET, OFFSET + dy)
	if t >= 0.5 and not _emitted.has("caps"):
		_emitted.append("caps")
		for side: int in [-1, 1]:
			_steam.append({"pos": center + Vector2(side * 11, -6), "vel": Vector2(side * 6, -8), "born": 0.55})
	if t >= 0.7:
		_emit("split", [center + Vector2(0, -12), center + Vector2(0, 4)], 25.0, t)
	if t >= 2.2:
		_emit("lock", [Vector2(corner) + Vector2(11, 6), Vector2(corner) + Vector2(20, 6)], 30.0, t)
		if not _emitted.has("steam"):
			_emitted.append("steam")
			for side: int in [-1, 1]:
				for k: int in 3:
					_steam.append({"pos": center + Vector2(side * 12, -4), "vel": Vector2(side * (8 + k * 5), -5 - k * 3), "born": 2.25 + k * 0.05})
	image.blend_rect(_turret_at(t), Rect2i(0, 0, SIZE, SIZE), corner)
	_draw_particles(image, t)
	return image
