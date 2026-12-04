extends SceneTree
## Genera los sprites del Doble remolino, nivel 3 de la Cryo (assets/sprites/turrets/cryo_level3/), y su
## animación de cañón (resources/sprite_frames/cryo_level3_cannon.tres).
##
## Uso: godot --headless --path . -s scripts/tools/make_cryo_twin_vortex.gd
##
## - Base: la de la Cryo ventisca (cryo_fusion/cryo_base.png), sin cambios; no se genera aquí.
## - Cañón, desde el centro (16,16): núcleo de cristal de radio 6 con brillo y remolino; aro interior
##   de metal (r 6,6 a 9) con 6 ranuras; hueco de 1 px; aro exterior (r 10 a 12,6) con 6 ranuras y
##   6 dientes trapeciales (r 12,6 a 16,2) con la punta helada. Contorno de 1 px por fuera. Los dos
##   aros giran en sentidos contrarios (solo aspecto): a tope en reposo, en la carga y en el pulso;
##   200°/s en el enfriado; en la recarga suben de 40°/s a 560°/s (p²). Al llegar a tope, las ranuras
##   del aro interior y las puntas de los dientes se encienden. La figura se repite cada 60°: 12 frames
##   de ángulo de 5°.
##   - cryo_cannon_idle_sheet.png: default (cargada, a tope, en bucle).
##   - cryo_cannon_charge_sheet.png, _pulse_sheet.png, _cool_sheet.png (enfriado y recarga): fire_0.
## - cryo_full_up.png: icono (base y cañón cargado).
## - Onda, impacto y escarcha: los de la Cryo ventisca, escalados (wave_scale 1,75).
##
## fire_0 va a 100 fps, cada frame dura lo que dura su estado y acaba a 1,75 s, antes del pulso
## siguiente (attack_cooldown 1,8). El frame del pulso se escribe en resources/pulse_data/cryo_level3.tres.

const SIZE: int = 32
const DIR: String = "res://assets/sprites/turrets/cryo_level3/"
const BASE_SOURCE: String = "res://assets/sprites/turrets/cryo_fusion/cryo_base.png"
const CANNON_FRAMES_PATH: String = "res://resources/sprite_frames/cryo_level3_cannon.tres"
const PULSE_DATA_PATH: String = "res://resources/pulse_data/cryo_level3.tres"
# uid de la animación y de sus hojas (no cambian al regenerar)
const CANNON_FRAMES_UID: String = "uid://bq7tw3vortx3c"
const SHEETS: Array[String] = ["idle", "charge", "pulse", "cool"]
const SHEET_UIDS: Array[String] = ["uid://d1j0x0kn2240a", "uid://hgvvoq8g55m", "uid://wcbd17uca4w", "uid://ba71y7m3f1fh7"]

# Tiempos del ciclo, en ticks de 0,01 s
const TICKS_PER_SECOND: int = 100
const CHARGE_END: int = 21
const PULSE_END: int = 36
const COOL_END: int = 50
const CYCLE_END: int = 175
# Velocidades de los aros (°/s)
const SPIN_FULL: float = 560.0
const SPIN_COOL: float = 200.0
const SPIN_RELOAD_MIN: float = 40.0
const SPIN_RELOAD_GAIN: float = 520.0
const ANGLE_STEP: float = 5.0
const ANGLE_FRAMES: int = 12
# A partir de esta recarga las ranuras y las puntas se encienden
const LIT_PROGRESS: float = 0.92

# Medidas del cañón (radios en px)
const CORE_R: float = 6.2
const INNER_R0: float = 6.6
const INNER_R1: float = 9.0
const OUTER_R0: float = 10.0
const OUTER_R1: float = 12.6
const TOOTH_R1: float = 16.2
const TOOTH_TIP_R: float = 14.8
const TOOTH_HALF: float = 13.0
const TOOTH_TAPER: float = 2.2
const SLOT_WIDTH: float = 12.0

const O: Color = Color("#0c0e16")
const M0: Color = Color("#232838")
const M1: Color = Color("#3c465c")
const M2: Color = Color("#6c7a94")
const M3: Color = Color("#b4c2da")
const I1: Color = Color("#245296")
const I2: Color = Color("#54a0e2")
const I3: Color = Color("#a6defa")
const I4: Color = Color("#ecfaff")
const W: Color = Color("#ffffff")
# Núcleo según el momento del ciclo: [borde en sombra, cristal, remolino, brillo]
const CORE_RAMPS: Dictionary = {
	"dark": [I1, I1, I2, I2],
	"reload_0": [I1, I1, I2, I3],
	"reload_1": [I1, I2, I3, I4],
	"reload_2": [I2, I2, I3, I4],
	"charged": [I2, I3, I4, W],
	"charge": [I3, I4, W, W],
	"flash": [I4, W, W, W],
}
# Ranuras del aro interior y puntas de los dientes: [ranura, punta] según lo encendidas que estén
const LIGHTS: Array = [[M0, I3], [I4, I4], [W, W]]


func _initialize() -> void:
	var error: Error = OK
	var base: Image = Image.load_from_file(ProjectSettings.globalize_path(BASE_SOURCE))
	base.convert(Image.FORMAT_RGBA8)
	# Estados tick a tick de fire_0, agrupados: [[clave, ticks], ...]. Clave: [hoja, ángulo, núcleo, luz].
	var states: Array = _cycle_states()
	var keys_by_sheet: Array = [[], [], [], []]
	for i: int in ANGLE_FRAMES:
		keys_by_sheet[0].append([0, i, "charged", 1])
	for state: Array in states:
		var key: Array = state[0]
		if not keys_by_sheet[key[0]].has(key):
			keys_by_sheet[key[0]].append(key)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for s: int in SHEETS.size():
		var images: Array[Image] = []
		for key: Array in keys_by_sheet[s]:
			images.append(_make_cannon(key))
		error = maxi(error, _save(_sheet(images), DIR + "cryo_cannon_%s_sheet.png" % SHEETS[s]))
		if s == 0:
			var icon: Image = base.duplicate()
			icon.blend_rect(images[0], Rect2i(0, 0, SIZE, SIZE), Vector2i.ZERO)
			error = maxi(error, _save(icon, DIR + "cryo_full_up.png"))
	var fire_frame: int = 0
	var tick: int = 0
	for i: int in states.size():
		if tick == CHARGE_END:
			fire_frame = i
		tick += states[i][1]
	error = maxi(error, _save_cannon_frames(states, keys_by_sheet))
	error = maxi(error, _save_fire_frame(fire_frame))
	quit(error)


func _save(image: Image, path: String) -> Error:
	var error: Error = image.save_png(ProjectSettings.globalize_path(path))
	if error != OK:
		push_error("No se pudo guardar %s" % path)
	return error


func _save_text(path: String, text: String) -> Error:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo guardar %s" % path)
		return FileAccess.get_open_error()
	file.store_string(text)
	return OK


func _sheet(frames: Array[Image]) -> Image:
	var sheet: Image = Image.create(SIZE * frames.size(), SIZE, false, Image.FORMAT_RGBA8)
	for i: int in frames.size():
		sheet.blit_rect(frames[i], Rect2i(0, 0, SIZE, SIZE), Vector2i(i * SIZE, 0))
	return sheet


func _spin_speed(tick: int) -> float:
	if tick < PULSE_END:
		return SPIN_FULL
	if tick < COOL_END:
		return SPIN_COOL
	var p: float = _reload_progress(tick)
	return SPIN_RELOAD_MIN + SPIN_RELOAD_GAIN * p * p


func _reload_progress(tick: int) -> float:
	return clampf(float(tick - COOL_END) / (CYCLE_END - COOL_END), 0.0, 1.0)


func _cycle_states() -> Array:
	var angles: Array[float] = [0.0]
	for tick: int in range(1, CYCLE_END):
		angles.append(angles[-1] + _spin_speed(tick - 1) / TICKS_PER_SECOND)
	# Empieza girado para acabar en el ángulo 0, el primer frame de default.
	var offset: float = -(angles[-1] + _spin_speed(CYCLE_END - 1) / TICKS_PER_SECOND)
	var states: Array = []
	for tick: int in CYCLE_END:
		var angle: int = posmod(roundi((angles[tick] + offset) / ANGLE_STEP), ANGLE_FRAMES)
		var key: Array
		if tick < CHARGE_END:
			key = [1, angle, "charge", 1]
		elif tick < PULSE_END:
			key = [2, angle, "flash", 2]
		elif tick < COOL_END:
			key = [3, angle, "dark", 0]
		else:
			var p: float = _reload_progress(tick)
			var core: String = "reload_0" if p < 0.3 else "reload_1" if p < 0.6 else "reload_2" if p < 0.9 else "charged"
			key = [3, angle, core, 1 if p >= LIT_PROGRESS else 0]
		if not states.is_empty() and states[-1][0] == key:
			states[-1][1] += 1
		else:
			states.append([key, 1])
	return states


# Distancia en grados entre dos ángulos (0 a 180).
func _angle_diff(a: float, b: float) -> float:
	return absf(fposmod(a - b + 180.0, 360.0) - 180.0)


func _make_cannon(key: Array) -> Image:
	var layer: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var rot: float = key[1] * ANGLE_STEP
	var ramp: Array = CORE_RAMPS[key[2]]
	var lights: Array = LIGHTS[key[3]]
	for y: int in SIZE:
		for x: int in SIZE:
			var dx: float = x + 0.5 - SIZE / 2.0
			var dy: float = y + 0.5 - SIZE / 2.0
			var r: float = Vector2(dx, dy).length()
			# Ángulo en sentido horario desde la derecha; la luz viene de arriba a la izquierda (225°)
			var th: float = fposmod(rad_to_deg(atan2(dy, dx)), 360.0)
			var light: float = cos(deg_to_rad(th - 225.0))
			var color: Color = Color(0, 0, 0, 0)
			var tooth: float = absf(fposmod(th - rot, 60.0) - 30.0)
			var half: float = TOOTH_HALF - (r - OUTER_R1) * TOOTH_TAPER
			if r >= OUTER_R1 and r <= TOOTH_R1:
				# Dientes del aro exterior: trapecios con bordes oscuros y punta helada
				if tooth <= half:
					color = M3 if light > 0.3 else M2
					if tooth > half - 3.0:
						color = M1
					if r > TOOTH_TIP_R:
						color = lights[1]
			elif r >= OUTER_R0 and r < OUTER_R1:
				color = _outer_ring(r, th, rot, light)
			elif r >= INNER_R0 and r < INNER_R1:
				# Aro interior: gira al revés que el exterior
				if fposmod(th + rot, 60.0) < SLOT_WIDTH:
					color = lights[0]
				else:
					color = [M1, M2, M2][mini(2, int((r - INNER_R0) / 0.9))]
			elif r <= CORE_R:
				color = _core(r, th, dx, dy, rot, ramp)
			if color.a > 0.0:
				layer.set_pixel(x, y, color)
	return _outline(layer)


# Aro exterior con 6 ranuras oscuras que giran con los dientes; luz arriba a la izquierda.
func _outer_ring(r: float, th: float, rot: float, light: float) -> Color:
	if fposmod(th - rot, 60.0) < SLOT_WIDTH:
		return M0
	var t: float = (r - OUTER_R0) / (OUTER_R1 - OUTER_R0)
	if t > 0.75:
		return M1
	if light > 0.5:
		return M3 if t < 0.4 else M2
	return M2 if light > -0.3 else M1


# Cristal con brillo arriba a la izquierda, borde en sombra abajo a la derecha y un remolino de dos
# brazos que gira al triple que los aros, en el sentido del interior (se repite cada 60° de giro).
func _core(r: float, th: float, dx: float, dy: float, rot: float, ramp: Array) -> Color:
	if dx < -1.0 and dy < -1.0 and r > 2.5 and r < 5.0:
		return ramp[3]
	if sin(deg_to_rad(2.0 * (th + 3.0 * rot)) + r * 0.9) > 0.8:
		return ramp[2]
	if r > 5.0 and dx + dy > 0.0:
		return ramp[0]
	return ramp[1]


# Contorno de 1 px por fuera de todo lo pintado (también rellena el hueco entre los aros).
func _outline(layer: Image) -> Image:
	var out: Image = layer.duplicate()
	for y: int in SIZE:
		for x: int in SIZE:
			if layer.get_pixel(x, y).a > 0.0:
				continue
			for n: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + n
				if q.x >= 0 and q.y >= 0 and q.x < SIZE and q.y < SIZE and layer.get_pixel(q.x, q.y).a > 0.0:
					out.set_pixel(x, y, O)
					break
	return out


func _save_cannon_frames(states: Array, keys_by_sheet: Array) -> Error:
	var text: String = '[gd_resource type="SpriteFrames" format=3 uid="%s"]\n\n' % CANNON_FRAMES_UID
	for s: int in SHEETS.size():
		text += '[ext_resource type="Texture2D" uid="%s" path="%scryo_cannon_%s_sheet.png" id="%d"]\n' % [
				SHEET_UIDS[s], DIR, SHEETS[s], s + 1]
	text += "\n"
	# Id de cada AtlasTexture por clave
	var ids: Dictionary = {}
	for s: int in SHEETS.size():
		for i: int in keys_by_sheet[s].size():
			ids[keys_by_sheet[s][i]] = ids.size()
			text += '[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]\natlas = ExtResource("%d")\n' % [ids.size() - 1, s + 1]
			text += "region = Rect2(%d, 0, %d, %d)\n\n" % [i * SIZE, SIZE, SIZE]
	var idle: PackedStringArray = []
	for key: Array in keys_by_sheet[0]:
		idle.append('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % ids[key])
	var fire: PackedStringArray = []
	for state: Array in states:
		fire.append('{\n"duration": %d.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % [state[1], ids[state[0]]])
	text += "[resource]\nanimations = [{\n"
	text += '"frames": [%s],\n' % ", ".join(idle)
	text += '"loop": true,\n"name": &"default",\n"speed": %s\n}, {\n' % str(SPIN_FULL / ANGLE_STEP)
	text += '"frames": [%s],\n' % ", ".join(fire)
	text += '"loop": false,\n"name": &"fire_0",\n"speed": %d.0\n}]\n' % TICKS_PER_SECOND
	return _save_text(CANNON_FRAMES_PATH, text)


func _save_fire_frame(fire_frame: int) -> Error:
	var text: String = FileAccess.get_file_as_string(PULSE_DATA_PATH)
	var regex: RegEx = RegEx.create_from_string("fire_frame = \\d+")
	return _save_text(PULSE_DATA_PATH, regex.sub(text, "fire_frame = %d" % fire_frame))
