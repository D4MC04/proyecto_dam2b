extends SceneTree
## Genera la animación de mejora de la Cryo ventisca (nivel 2) al Doble remolino (nivel 3): cada pieza
## del vórtice se convierte en una del Doble remolino (assets/sprites/turrets/cryo_level3/
## cryo_transform_sheet.png y resources/sprite_frames/cryo_level3_transform.tres).
##
## Uso (si cambian los sprites del nivel 2 o del 3, volver a lanzarlo):
##   godot --headless --path . -s scripts/tools/make_cryo_twin_transform.gd
##
## El cañón se pinta con las mismas medidas, rampas y reglas que make_cryo_vortex.gd (nivel 2) y
## make_cryo_twin_vortex.gd (nivel 3), pero con radios, ranuras y giros que se interpolan; la base es
## la de los dos niveles (cryo_fusion/cryo_base.png) y no se mueve. Frames de 64x64 con la torreta en
## el centro, para que quepan las chispas y el vapor. Una sola capa (la Cryo no gira el cañón).
## Tiempos (s):
##   0 a 0,5: el aro frena hasta pararse; de 0,12 a 0,44 los 14 copos se meten en el núcleo y el
##     remolino se apaga; las luces de la base se apagan una a una y de 0,32 a 0,6 se encienden en círculo.
##   0,5 a 0,83: los 4 rodillos se hunden en el aro, cada uno con una bocanada de vapor.
##   0,86 a 1,06: la banda de hielo se ensancha hasta ser el aro interior (el cristal se encoge 0,5 px)
##     y de 1,02 a 1,12 se vuelve metal desde fuera.
##   1,14: se abre el hueco de 1 px entre los aros ("clac" de 1 px y chispas de hielo); de 1,18 a 1,4 las
##     placas dejan el aro viejo con 6 ranuras y abren las 6 del interior.
##   1,4 a 1,62: el borde del aro sale en 6 segmentos que se estrechan hasta ser los dientes; 1,62
##     "clac" y chispas en la raíz; de 1,64 a 1,8 la escarcha sube a la punta.
##   1,85 a 2,28: los dos aros arrancan en sentidos contrarios y aceleran hasta el giro del reposo; al
##     alinearse (2,07) las ranuras de dentro y las puntas destellan en blanco. Termina en el reposo.

const L2_DIR: String = "res://assets/sprites/turrets/cryo_fusion/"
const DIR: String = "res://assets/sprites/turrets/cryo_level3/"
const TRANSFORM_PATH: String = "res://resources/sprite_frames/cryo_level3_transform.tres"
const SHEET_NAME: String = "cryo_transform_sheet.png"
const SIZE: int = 32
const FRAME: int = 64
const OFFSET: int = (FRAME - SIZE) / 2
const FPS: int = 25
const FRAME_COUNT: int = 58
const HALF: float = SIZE / 2.0

# Tiempos de cada paso (s)
const SPIN_FULL: float = 560.0
const STOP_TIME: float = 0.5
const SNOW_IN: Vector2 = Vector2(0.12, 0.44)
const SWIRL_OFF: Vector2 = Vector2(0.2, 0.45)
const LIGHTS_OFF: float = 0.04
const LIGHTS_ON: float = 0.32
const ROLLER_SINK: float = 0.5
const ROLLER_GAP: float = 0.07
const ROLLER_TIME: float = 0.12
const BAND_WIDEN: Vector2 = Vector2(0.86, 1.06)
const BAND_METAL: Vector2 = Vector2(1.02, 1.12)
const GAP_TIME: float = 1.14
const SLOTS_SLIDE: Vector2 = Vector2(1.18, 1.4)
const TEETH_OUT: Vector2 = Vector2(1.4, 1.62)
const FROST_UP: Vector2 = Vector2(1.64, 1.8)
const CLAC_TIME: float = 0.08
# Arranque de los aros: aceleran hasta SPIN_FULL y en el último frame han girado SPIN_TURN (la figura se
# repite cada 60°, así que acaba igual que el frame 0 del reposo, que sigue a 560°/s).
const SPIN_TURN: float = 120.0
const SPIN_TIME: float = 2.0 * SPIN_TURN / SPIN_FULL
const END_TIME: float = float(FRAME_COUNT - 1) / FPS
const SPIN_START: float = END_TIME - SPIN_TIME
# Giro relativo de los aros al alinearse por primera vez, y frames que dura el destello
const ALIGN_TURN: float = 30.0
const FLASH_TIME: float = 0.08

# Medidas del nivel 2 (make_cryo_vortex.gd)
const L2_CORE_R: float = 6.5
const L2_BAND: Vector2 = Vector2(7.5, 8.5)
const L2_RING: Vector2 = Vector2(9.5, 12.5)
const ROLLER_ORBIT: float = 11.0
const SNOW_COUNT: int = 14
const OLD_SLOTS: int = 8
# Medidas del nivel 3 (make_cryo_twin_vortex.gd)
const CORE_R: float = 6.2
const INNER: Vector2 = Vector2(6.6, 9.0)
const OUTER: Vector2 = Vector2(10.0, 12.6)
const TOOTH_R1: float = 16.2
const TOOTH_TIP_R: float = 14.8
const TOOTH_HALF: float = 13.0
const TOOTH_TAPER: float = 2.2
const SLOT_WIDTH: float = 12.0
# Media anchura (°) de cada segmento del borde al salir
const SEGMENT_HALF: float = 27.0

const O: Color = Color("#0c0e16")
const M0: Color = Color("#232838")
const M1: Color = Color("#3c465c")
const M2: Color = Color("#6c7a94")
const M3: Color = Color("#b4c2da")
const I0: Color = Color("#122248")
const I1: Color = Color("#245296")
const I2: Color = Color("#54a0e2")
const I3: Color = Color("#a6defa")
const I4: Color = Color("#ecfaff")
const W: Color = Color("#ffffff")
const L2_RAMPS: Dictionary = {
	"normal": [I1, I2, I3, I4],
	"dark": [I0, I1, I1, I2],
}
const L3_RAMPS: Dictionary = {
	"dark": [I1, I1, I2, I2],
	"reload_0": [I1, I1, I2, I3],
	"reload_1": [I1, I2, I3, I4],
	"reload_2": [I2, I2, I3, I4],
	"charged": [I2, I3, I4, W],
}
const LIGHTS: Array = [[M0, I3], [I4, I4], [W, W]]
# Luz de la base apagada
const LIGHT_OFF: Color = I1
const SPARK_HOT: Color = I4
const SPARK: Color = I3
const STEAM_COLOR: Color = Color(0.85, 0.92, 0.98, 0.75)
const STEAM_LIFE: float = 0.14
const SPARK_LIFE: float = 0.3

var _base: Image
# Píxeles de luz de la base: [x, y, sector] (sector de 45° en sentido horario desde arriba)
var _base_lights: Array = []
# Ranuras del aro viejo: [centro viejo, centro nuevo o -1 si se cierra] (° en sentido horario desde arriba)
var _slot_moves: Array = []
var _sparks: Array[Dictionary] = []
var _steam: Array[Dictionary] = []
var _emitted: Array[String] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _initialize() -> void:
	_rng.seed = 7
	_base = _load(L2_DIR + "cryo_base.png")
	for y: int in SIZE:
		for x: int in SIZE:
			var color: Color = _base.get_pixel(x, y)
			if color.a > 0.0 and (color == W or color == I3):
				var sector: int = int(_angle_top(x + 0.5 - HALF, y + 0.5 - HALF) / 45.0) % 8
				_base_lights.append([x, y, sector])
	_plan_slots()
	var frames: Array[Image] = []
	for i: int in FRAME_COUNT:
		frames.append(_frame(float(i) / FPS))
	# Comprobación: el primero tiene que ser la Cryo ventisca en reposo y el último el Doble remolino.
	var start: Image = _base.duplicate()
	_over(start, _load(L2_DIR + "cryo_cannon_idle_sheet.png").get_region(Rect2i(0, 0, SIZE, SIZE)))
	var rest: Image = _base.duplicate()
	_over(rest, _load(DIR + "cryo_cannon_idle_sheet.png").get_region(Rect2i(0, 0, SIZE, SIZE)))
	_check(frames[0], _framed(start), "primer")
	_check(frames[FRAME_COUNT - 1], _framed(rest), "último")
	frames[0] = _framed(start)
	frames[FRAME_COUNT - 1] = _framed(rest)
	var error: Error = _save(_sheet(frames), DIR + SHEET_NAME)
	error = maxi(error, _save_frames())
	quit(error)


func _check(frame: Image, expected: Image, label: String) -> void:
	var diff: int = 0
	for y: int in FRAME:
		for x: int in FRAME:
			if not frame.get_pixel(x, y).is_equal_approx(expected.get_pixel(x, y)):
				diff += 1
	if diff > 0:
		push_warning("El %s frame difiere del reposo en %d píxeles; se usa el reposo" % [label, diff])


func _load(path: String) -> Image:
	var image: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	return image


func _blank(size: int = SIZE) -> Image:
	return Image.create(size, size, false, Image.FORMAT_RGBA8)


func _framed(image: Image) -> Image:
	var out: Image = _blank(FRAME)
	out.blit_rect(image, Rect2i(0, 0, SIZE, SIZE), Vector2i(OFFSET, OFFSET))
	return out


func _over(dst: Image, src: Image) -> void:
	dst.blend_rect(src, Rect2i(0, 0, src.get_width(), src.get_height()), Vector2i.ZERO)


func _seg(t: float, span: Vector2) -> float:
	return clampf((t - span.x) / (span.y - span.x), 0.0, 1.0)


func _smooth(q: float) -> float:
	q = clampf(q, 0.0, 1.0)
	return q * q * (3.0 - 2.0 * q)


# Ángulo en grados, en sentido horario desde arriba (como el nivel 2).
func _angle_top(dx: float, dy: float) -> float:
	return fposmod(rad_to_deg(atan2(dx, -dy)), 360.0)


# Diferencia con signo entre dos ángulos (-180 a 180).
func _wrap(a: float) -> float:
	return fposmod(a + 180.0, 360.0) - 180.0


func _blend(image: Image, x: int, y: int, color: Color, alpha: float) -> void:
	if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height() or alpha <= 0.0:
		return
	var top: Color = color
	top.a = minf(alpha, 1.0)
	image.set_pixel(x, y, image.get_pixel(x, y).blend(top))


# Giro del aro del nivel 2 (° en sentido horario): frena de 560°/s a 0 en STOP_TIME.
func _ring_angle(t: float) -> float:
	var s: float = minf(t, STOP_TIME)
	return SPIN_FULL * (s - s * s / (2.0 * STOP_TIME))


# Giro de los aros del nivel 3 al arrancar (aceleración constante).
func _spin(t: float) -> float:
	var s: float = maxf(0.0, t - SPIN_START)
	return 0.5 * (SPIN_FULL / SPIN_TIME) * s * s


func _align_time() -> float:
	return SPIN_START + sqrt(2.0 * ALIGN_TURN * SPIN_TIME / SPIN_FULL)


# Cada ranura nueva (las del nivel 3 en reposo) se queda con la ranura vieja más cercana; las dos que
# sobran se cierran.
func _plan_slots() -> void:
	var stop: float = _ring_angle(STOP_TIME)
	var old: Array[float] = []
	for i: int in OLD_SLOTS:
		old.append(fposmod(stop + 45.0 * i, 360.0))
	var pairs: Array = []
	for k: int in 6:
		# Ranura del nivel 3: fposmod(th, 60) < 12 con th desde la derecha, es decir, centro en 96 + 60k
		var target: float = fposmod(90.0 + SLOT_WIDTH / 2.0 + 60.0 * k, 360.0)
		for i: int in OLD_SLOTS:
			pairs.append([absf(_wrap(old[i] - target)), i, target])
	pairs.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var targets: Array = []
	targets.resize(OLD_SLOTS)
	targets.fill(-1.0)
	var used: Array[float] = []
	for pair: Array in pairs:
		if targets[pair[1]] < 0.0 and not used.has(pair[2]):
			targets[pair[1]] = pair[2]
			used.append(pair[2])
	for i: int in OLD_SLOTS:
		_slot_moves.append([old[i], targets[i]])


# ¿Está el píxel en una ranura del aro exterior? (antes de la mejora, las 8 que giran con el aro)
func _outer_slot(t: float, d: float, a: float, th: float, rot: float) -> bool:
	var q: float = _smooth(_seg(t, SLOTS_SLIDE))
	if q >= 1.0:
		return fposmod(th - rot, 60.0) < SLOT_WIDTH
	var ang: float = _ring_angle(t)
	if q <= 0.0:
		for i: int in OLD_SLOTS:
			if absf(d * deg_to_rad(_wrap(a - ang - 45.0 * i))) < 0.8:
				return true
		return false
	var old_half: float = rad_to_deg(0.8 / d)
	for move: Array in _slot_moves:
		var target: float = move[1]
		var center: float = move[0]
		var half: float = lerpf(old_half, 0.0, q)
		if target >= 0.0:
			center = move[0] + _wrap(target - move[0]) * q
			half = lerpf(old_half, SLOT_WIDTH / 2.0, q)
		if absf(_wrap(a - center)) < half:
			return true
	return false


func _inner_slot(t: float, th: float, rot: float) -> bool:
	var q: float = _smooth(_seg(t, SLOTS_SLIDE))
	if q >= 1.0:
		return fposmod(th + rot, 60.0) < SLOT_WIDTH
	return absf(fposmod(th + rot, 60.0) - SLOT_WIDTH / 2.0) < SLOT_WIDTH / 2.0 * q


func _lights(t: float) -> Array:
	var align: float = _align_time()
	if t < align:
		return LIGHTS[0]
	return LIGHTS[2] if t < align + FLASH_TIME else LIGHTS[1]


func _core_ramp(t: float) -> Array:
	if t < SPIN_START:
		return L3_RAMPS["dark"]
	var p: float = (t - SPIN_START) / SPIN_TIME
	return L3_RAMPS["reload_0" if p < 0.3 else "reload_1" if p < 0.6 else "reload_2" if p < 0.9 else "charged"]


func _cannon(t: float) -> Image:
	var layer: Image = _blank()
	var rot: float = _spin(t)
	var lights: Array = _lights(t)
	var band_q: float = _smooth(_seg(t, BAND_WIDEN))
	var widened: bool = t >= BAND_WIDEN.x
	var core_r: float = lerpf(L2_CORE_R, CORE_R, band_q)
	var in0: float = lerpf(L2_BAND.x, INNER.x, band_q)
	var in1: float = lerpf(L2_BAND.y, INNER.y, band_q)
	var metal_front: float = lerpf(in1, in0 - 0.1, _seg(t, BAND_METAL))
	var gap_open: bool = t >= GAP_TIME
	var out0: float = OUTER.x if gap_open else L2_RING.x
	var out1: float = OUTER.y if gap_open else L2_RING.y
	var tooth_q: float = _smooth(_seg(t, TEETH_OUT))
	var tooth_top: float = OUTER.y + (TOOTH_R1 - OUTER.y) * tooth_q
	var frost_front: float = lerpf(OUTER.y, TOOTH_R1 + 1.2, _seg(t, FROST_UP))
	var l2_ramp: Array = L2_RAMPS["normal" if t < SWIRL_OFF.y else "dark"]
	var l3_ramp: Array = _core_ramp(t)
	for y: int in SIZE:
		for x: int in SIZE:
			var dx: float = x + 0.5 - HALF
			var dy: float = y + 0.5 - HALF
			var r: float = Vector2(dx, dy).length()
			var th: float = fposmod(rad_to_deg(atan2(dy, dx)), 360.0)
			var a: float = _angle_top(dx, dy)
			var light: float = cos(deg_to_rad(th - 225.0))
			var color: Color = Color(0, 0, 0, 0)
			var tooth: float = absf(fposmod(th - rot, 60.0) - 30.0)
			var half: float = lerpf(SEGMENT_HALF, TOOTH_HALF - (r - OUTER.y) * TOOTH_TAPER, tooth_q)
			if tooth_q > 0.0 and r >= OUTER.y and r <= tooth_top:
				# Dientes: segmentos del borde que salen y se estrechan; la escarcha sube a la punta
				if tooth <= half:
					color = M3 if light > 0.3 else M2
					if tooth > half - 3.0:
						color = M1
					if r > TOOTH_TIP_R and r < frost_front:
						color = lights[1]
					elif r >= frost_front - 1.2 and r < frost_front:
						color = I3
			elif r >= out0 and r < out1:
				if _outer_slot(t, r, a, th, rot):
					color = M0
				elif gap_open:
					color = _outer_ring(r, light)
				else:
					color = _metal(-(dx + dy) / (1.4142 * r))
			elif r >= out1 and r < out1 + 1.0 and tooth_q <= 0.0:
				color = O
			elif r >= in1 and r < out0:
				color = O
			elif r >= in0 and r < in1:
				# Banda de hielo que se ensancha y se vuelve el aro interior de metal desde fuera
				if r >= metal_front:
					color = [M1, M2, M2][clampi(int((r - INNER.x) / 0.9), 0, 2)]
				else:
					color = I4
				if _inner_slot(t, th, rot):
					color = lights[0]
			elif widened and r <= core_r:
				color = _l3_core(r, th, dx, dy, rot, l3_ramp)
			elif not widened and r < core_r:
				color = _l2_core(r, dx, dy, l2_ramp)
			elif r < in0:
				color = O
			if color.a > 0.0:
				layer.set_pixel(x, y, color)
	if not widened:
		_draw_l2_details(layer, t)
	# Hasta que salen los dientes el contorno exterior es el aro de 1 px del nivel 2
	if tooth_q > 0.0:
		layer = _outline(layer)
	if not widened:
		_draw_rollers(layer, t)
		_draw_snow(layer, t)
	return layer


func _metal(light: float) -> Color:
	return M3 if light > 0.6 else M2 if light > -0.15 else M1 if light > -0.75 else M0


func _outer_ring(r: float, light: float) -> Color:
	var q: float = (r - OUTER.x) / (OUTER.y - OUTER.x)
	if q > 0.75:
		return M1
	if light > 0.5:
		return M3 if q < 0.4 else M2
	return M2 if light > -0.3 else M1


# Cristal del nivel 2 (sin contorno: lo pone el hueco).
func _l2_core(d: float, dx: float, dy: float, ramp: Array) -> Color:
	var s: float = 0.55 * (-(dx + dy) / (1.4142 * L2_CORE_R)) + 0.45 * (1.0 - d / L2_CORE_R)
	var i: int = 3 if s > 0.5 else 2 if s > 0.22 else 1 if s > -0.12 else 0
	if absf(dx - dy) < 0.8 and dx > 0.0:
		i = maxi(0, i - 1)
	if absf(dx + dy) < 0.8 and dx > 0.0 and dy < 0.0:
		i = maxi(0, i - 1)
	return ramp[i]


func _l3_core(r: float, th: float, dx: float, dy: float, rot: float, ramp: Array) -> Color:
	if dx < -1.0 and dy < -1.0 and r > 2.5 and r < 5.0:
		return ramp[3]
	if sin(deg_to_rad(2.0 * (th + 3.0 * rot)) + r * 0.9) > 0.8:
		return ramp[2]
	if r > 5.0 and dx + dy > 0.0:
		return ramp[0]
	return ramp[1]


# Brillo del cristal y remolino del nivel 2, que se apaga.
func _draw_l2_details(layer: Image, t: float) -> void:
	var normal: bool = t < SWIRL_OFF.y
	var sx: int = int(HALF - L2_CORE_R * 0.5)
	if normal:
		layer.set_pixel(sx, sx, W)
		layer.set_pixel(sx + 1, sx, I4)
	var alpha: float = 0.55 * (1.0 - _seg(t, SWIRL_OFF))
	if alpha <= 0.0:
		return
	var ang: float = _ring_angle(t)
	for y: int in SIZE:
		for x: int in SIZE:
			var dx: float = x + 0.5 - HALF
			var dy: float = y + 0.5 - HALF
			var d: float = Vector2(dx, dy).length()
			if d >= 2.0 and d < 5.5 and absf(fposmod(_angle_top(dx, dy) - ang * 2.0 - d * 40.0, 180.0) - 90.0) < 9.0:
				_blend(layer, x, y, W, alpha)


# Rodillos sobre el aro: se hunden uno tras otro.
func _draw_rollers(layer: Image, t: float) -> void:
	var ang: float = _ring_angle(t)
	for i: int in 4:
		var k: float = 1.0 - _seg(t, Vector2(ROLLER_SINK + ROLLER_GAP * i, ROLLER_SINK + ROLLER_GAP * i + ROLLER_TIME))
		if k <= 0.0:
			continue
		var a: float = deg_to_rad(ang + 90.0 * i)
		var roller: Vector2 = Vector2(HALF + ROLLER_ORBIT * sin(a), HALF - ROLLER_ORBIT * cos(a))
		for y: int in SIZE:
			for x: int in SIZE:
				var offset: Vector2 = Vector2(x + 0.5, y + 0.5) - roller
				var d: float = offset.length()
				if d >= 3.3 * k:
					continue
				var color: Color = O
				if d < 1.2 * k:
					color = I4
				elif d < 2.4 * k:
					color = M3 if offset.x + offset.y < -1.0 else M2
				layer.set_pixel(x, y, color)


# Copos en espiral (como el nivel 2) que se meten en el núcleo.
func _draw_snow(layer: Image, t: float) -> void:
	var s: float = _smooth(_seg(t, SNOW_IN))
	if s >= 1.0:
		return
	var ang: float = _ring_angle(t)
	for i: int in SNOW_COUNT:
		var phase: float = fposmod(float(i) / SNOW_COUNT + ang / 90.0 * 5.0 / SNOW_COUNT, 1.0)
		var radius: float = lerpf(16.0 - phase * 7.0, 2.0, s)
		var a: float = deg_to_rad(ang * 5.0 * 360.0 / SNOW_COUNT / 90.0 + i * 360.0 / SNOW_COUNT + phase * 160.0)
		var alpha: float = lerpf(0.85 * sin(phase * PI), 0.85, minf(1.0, s * 3.0)) * (1.0 - _seg(s, Vector2(0.75, 1.0)))
		_blend(layer, floori(HALF + radius * sin(a)), floori(HALF - radius * cos(a)), I4, alpha)


# Contorno de 1 px por fuera de todo lo pintado.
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


# Base: sus luces se apagan una a una y se vuelven a encender en círculo.
func _base_at(t: float) -> Image:
	var image: Image = _base.duplicate()
	for light: Array in _base_lights:
		var sector: int = light[2]
		if t >= LIGHTS_OFF + 0.03 * sector and t < LIGHTS_ON + 0.04 * sector:
			image.set_pixel(light[0], light[1], LIGHT_OFF)
	return image


func _frame(t: float) -> Image:
	var image: Image = _blank(FRAME)
	var corner: Vector2 = Vector2(OFFSET, OFFSET)
	var center: Vector2 = corner + Vector2(HALF, HALF)
	image.blit_rect(_base_at(t), Rect2i(0, 0, SIZE, SIZE), Vector2i(corner))
	# Vapor al hundirse cada rodillo
	for i: int in 4:
		var born: float = ROLLER_SINK + ROLLER_GAP * i + 0.04
		var key: String = "roller_%d" % i
		if t >= born and not _emitted.has(key):
			_emitted.append(key)
			var a: float = deg_to_rad(_ring_angle(STOP_TIME) + 90.0 * i)
			var direction: Vector2 = Vector2(sin(a), -cos(a))
			for j: int in 2:
				_steam.append({"pos": center + direction * (ROLLER_ORBIT + 2.0), "vel": direction * (12 + j * 8) + Vector2(0, -5 - j * 3), "born": born + j * 0.03})
	# "Clac" al abrirse el hueco (chispas en el hueco) y al encajar los dientes (chispas en la raíz)
	if t >= GAP_TIME:
		var points: Array[Vector2] = []
		for k: int in 6:
			points.append(center + Vector2.from_angle(deg_to_rad(60.0 * k + 36.0)) * 9.5)
		_emit("gap", points, 20.0, t)
	if t >= TEETH_OUT.y:
		var points: Array[Vector2] = []
		for k: int in 6:
			points.append(center + Vector2.from_angle(deg_to_rad(60.0 * k + 30.0)) * OUTER.y)
		_emit("teeth", points, 22.0, t)
	var clac: bool = (t >= GAP_TIME and t < GAP_TIME + CLAC_TIME) or (t >= TEETH_OUT.y and t < TEETH_OUT.y + CLAC_TIME)
	var cannon_at: Vector2i = Vector2i(corner) + Vector2i(0, 1 if clac else 0)
	image.blend_rect(_cannon(t), Rect2i(0, 0, SIZE, SIZE), cannon_at)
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
		for i: int in 3:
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


func _save_frames() -> Error:
	var text: String = '[gd_resource type="SpriteFrames" format=3]\n\n'
	text += '[ext_resource type="Texture2D" path="%s%s" id="1"]\n\n' % [DIR, SHEET_NAME]
	var frames: PackedStringArray = []
	for i: int in FRAME_COUNT:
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
