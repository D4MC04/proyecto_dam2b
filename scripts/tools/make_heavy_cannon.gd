extends SceneTree
## Genera los sprites de los tres niveles del Cañón pesado y sus animaciones.
##
## Uso: godot --headless --path . -s scripts/tools/make_heavy_cannon.gd
## (si salen PNG nuevos, después: godot --headless --path . --import)
##
## Cada nivel dispara un solo cohete, cada vez más gordo:
## - Nivel 1 (turret2/): un cañón gordo con un pistón a cada lado y una recámara con una ventana
##   donde se ve el cohete (4x9) y su cerrojo.
## - Nivel 2 (turret2_fusion/): tubo gordo con hombreras, cuerpo con una ventana grande y el cohete
##   (6x12) brillando, barra de carga debajo y dos depósitos de combustible a los lados.
## - Nivel 3 (turret2_level3/): el cohete (10x20) a la vista en una cuna entre dos raíles con mordazas,
##   un travesaño detrás por donde entra el siguiente y dos depósitos en cápsula; rebufo al lanzar.
##
## Por nivel escribe: t2_base.png, t2_cannon_sheet.png (un frame por estado distinto del disparo),
## t2_full_up.png (icono), t2_bullet_sheet.png (el cohete de la recámara tumbado, con halo),
## t2_trail_sheet.png (llama y brasas, 3 frames en bucle), t2_smoke_sheet.png (4 frames) y sus
## SpriteFrames en resources/sprite_frames/ (base, _cannon, _bullet, _trail y _smoke).
## La explosión no sale de aquí: la genera el juego al radio del área (ExplosionCache).
##
## fire_0 va a 100 fps y cada frame dura lo que dura su estado; la recarga se ajusta a la cadencia
## (attack_cooldown) de cada TurretData: si cambia, volver a lanzar este script.

const SIZE: int = 32
const TICKS_PER_SECOND: int = 100
const DIRS: Array[String] = ["res://assets/sprites/turrets/turret2/",
	"res://assets/sprites/turrets/turret2_fusion/", "res://assets/sprites/turrets/turret2_level3/"]
const DATA: Array[String] = ["res://resources/turret_data/rocket_launcher.tres",
	"res://resources/turret_data/rocket_launcher_fusion.tres", "res://resources/turret_data/rocket_launcher_level3.tres"]
const FRAMES_DIR: String = "res://resources/sprite_frames/"
const PREFIXES: Array[String] = ["rocket_launcher", "rocket_launcher_fusion", "rocket_launcher_level3"]
# Largo de la estela y tamaño del humo por nivel
const TRAIL_LENGTH: Array[int] = [12, 16, 22]
const SMOKE_SIZE: Array[int] = [7, 9, 11]
const HALO_ALPHA: float = 0.43
const SMOKE_COLOR: Color = Color(0.47, 0.5, 0.57)

const PALETTE: Dictionary = {
	"A": Color("#0c0e16"), "B": Color("#343a4a"), "F": Color("#606a7c"), "C": Color("#96a2b6"),
	"D": Color("#8c2a14"), "E": Color("#dc461e"), "G": Color("#ffb464"), "H": Color("#ff8c32"),
	"Y": Color("#ffe28c"), "W": Color("#ffffff"), "V": Color("#fff4e0"),
	"K": Color("#ecb23c"), "L": Color("#96641e"), "M": Color("#ffe082"),
}

# Cohetes vistos desde arriba (punta arriba, luz a la izquierda); el que vuela es el mismo tumbado.
const SHELL_1: Array[String] = [".GE.", "GEED", "EEDD", "AAAA", "MKKL", "MKKL", "MKKL", "MKKL", "LLLL"]
const SHELL_2: Array[String] = [
	"..HH..",
	".HYGH.",
	"HYYGEH",
	"EGGEED",
	"AAAAAA",
	"KMMMKL",
	"KMVMKL",
	"KMMMKL",
	"KMMMKL",
	"KMMMKL",
	"LKKKLL",
	"ALLLLA",
]
const SHELL_3: Array[String] = [
	"....HH....",
	"...HYGH...",
	"..HYWYGH..",
	"..HYYGEH..",
	".HYYGGEED.",
	".EGGEEEDD.",
	".AAAAAAAA.",
	".KMMMMMKL.",
	".KMVVMMKL.",
	".KMVVMMKL.",
	".KMMMMMKL.",
	".EGEEEEDD.",
	".KMMMMMKL.",
	".KMMMMMKL.",
	".KMMMMMKL.",
	".AAAAAAAA.",
	"EKMMMMMKLD",
	"EKMMMMMKLD",
	"EKKKKKKKLD",
	"ELLLLLLLLD",
]
# Aletas de metal que se le añaden al cohete en vuelo (el del nivel 3 ya las lleva)
const FLIGHT_FINS: Array[int] = [1, 2, 0]

# Nivel 1: ventana (x de su columna izquierda), filas que ocupa y cerrojo
const W1_X: int = 14
const W1_TOP: int = 16
const W1_BOTTOM: int = 24
const BOLT1_Y: int = 25
const SHELL1_TRAVEL: int = 10
# Nivel 2: ventana grande
const W2_X: int = 13
const W2_TOP: int = 12
const W2_BOTTOM: int = 23
const SHELL2_TRAVEL: int = 13
# Nivel 3: cohete en la cuna
const M3_X: int = 11
const M3_TOP: int = 0
const M3_BOTTOM: int = 19
const MISSILE3_TRAVEL: int = 20

# Bases (plantillas de texto): la del nivel 2 lleva franjas de aviso en las vainas; la del 1 y la del 3, vainas lisas.
const BASE_1: Array[String] = [
	"................................",
	".........AAAAAAAAAAAAAA.........",
	"........ABCBBBBBBBBBBCBA........",
	".......ABBCCCCDEEDCFFFBBA.......",
	"....AAAAACCCCCCCCCFFFFFAAAAA....",
	"....AGGEACCCCCCCCFFFFFFAGGEA....",
	"....AGEEACCCCCCCFFFFFFFAGEEA....",
	"...AAEEEACCCAAAAAAAAFFFAEEEAA...",
	"..ABAAAAACAABBBBBBBBAAFAAAAABA..",
	".ABBCCCCCAABBBBBBBBBBAAFFFFFBBA.",
	".ABCCCCCAABBBBBBBBBBBBAAFFFFFBA.",
	".ABCCCCCABBBBBBBBBBBBBBAFFFFFBA.",
	".ABCCCCABBBBBBBBBBBBBBBBAFFFFBA.",
	".ABCCCCABBBBBBBBBBBBBBBBAFFFFBA.",
	".ABCCCCABBBBBBBBBBBBBBBBAFFFFBA.",
	".ABECCCABBBBBBBBBBBBBBBBAFFFEBA.",
	".ABECCFABBBBBBBBBBBBBBBBAFFBEBA.",
	".ABCCFFABBBBBBBBBBBBBBBBAFBBBBA.",
	".ABCFFFABBBBBBBBBBBBBBBBABBBBBA.",
	".ABFFFFABBBBBBBBBBBBBBBBABBBBBA.",
	".ABFFFFFABBBBBBBBBBBBBBABBBBBBA.",
	".ABFFFFFAABBBBBBBBBBBBAABBBBBBA.",
	".ABBFFFFFAABBBBBBBBBBAABBBBBBBA.",
	"..ABAAAAAFAABBBBBBBBAABAAAAABA..",
	"...AAGGEAFFFAAAAAAAABBBAGGEAA...",
	"....AGEEAFFFFFFFFFBBBBBAGEEA....",
	"....AEEEAFFFFFFFFBBBBBBAEEEA....",
	"....AAAAAFFFFFFFBBBBBBBAAAAA....",
	".......ABBFFFFDEEDBBBBBBA.......",
	"........ABCBBBBBBBBBBCBA........",
	".........AAAAAAAAAAAAAA.........",
	"................................",
]

const BASE_2: Array[String] = [
	"................................",
	".........AAAAAAAAAAAAAA.........",
	"........ABCBBBBBBBBBBCBA........",
	".......ABBCCCCDEEDCFFFBBA.......",
	"....AAAAACCCCCCCCCFFFFFAAAAA....",
	"....AGGEACCCCCCCCFFFFFFAGGEA....",
	"....AGEEACCCCCCCFFFFFFFAGEEA....",
	"...AAEEEACCCAAAAAAAAFFFAEEEAA...",
	"..ABAAAAACAABBBBBBBBAAFAAAAABA..",
	".ACBCCCCCAABBBBBBBBBBAAFFFFFBCA.",
	".AEEAACCAABBBBBBBBBBBBAAFFEEAAA.",
	".AEAAECCABBBBBBBBBBBBBBAFFEAAEA.",
	".AAAEECABBBBBBBBBBBBBBBBAFAAEEA.",
	".AAEEACABBBBBBBBBBBBBBBBAFAEEAA.",
	".AEEAACABBBBBBBBBBBBBBBBAFEEAAA.",
	".AEAAECABBBBBBBBBBBBBBBBAFEAAEA.",
	".AAAEEFABBBBBBBBBBBBBBBBAFAAEEA.",
	".AAEEAFABBBBBBBBBBBBBBBBAFAEEAA.",
	".AEEAAFABBBBBBBBBBBBBBBBABEEAAA.",
	".AEAAEFABBBBBBBBBBBBBBBBABEAAEA.",
	".AAAEEFFABBBBBBBBBBBBBBABBAAEEA.",
	".AAEEAFFAABBBBBBBBBBBBAABBAEEAA.",
	".ACBFFFFFAABBBBBBBBBBAABBBBBBCA.",
	"..ABAAAAAFAABBBBBBBBAABAAAAABA..",
	"...AAGGEAFFFAAAAAAAABBBAGGEAA...",
	"....AGEEAFFFFFFFFFBBBBBAGEEA....",
	"....AEEEAFFFFFFFFBBBBBBAEEEA....",
	"....AAAAAFFFFFFFBBBBBBBAAAAA....",
	".......ABBFFFFDEEDBBBBBBA.......",
	"........ABCBBBBBBBBBBCBA........",
	".........AAAAAAAAAAAAAA.........",
	"................................",
]

const BASE_3: Array[String] = [
	"................................",
	".........AAAAAAAAAAAAAA.........",
	"........ABCBBBBBBBBBBCBA........",
	".......ABBCCCCDEEDCFFFBBA.......",
	"....AAAAACCCCCCCCCFFFFFAAAAA....",
	"....AGGEACCCCCCCCFFFFFFAGGEA....",
	"....AGEEACCCCCCCFFFFFFFAGEEA....",
	"...AAEEEACCCAAAAAAAAFFFAEEEAA...",
	"..ABAAAAACAABBBBBBBBAAFAAAAABA..",
	".ACBCCCCCAABBBBBBBBBBAAFFFFFBCA.",
	".ACFFBCCAABBBBBBBBBBBBAAFFCFFBA.",
	".ACFFBCCABBBBBBBBBBBBBBAFFCFFBA.",
	".ACFFBCABBBBBBBBBBBBBBBBAFCFFBA.",
	".ACFFBCABBBBBBBBBBBBBBBBAFCFFBA.",
	".ACFFBCABBBBBBBBBBBBBBBBAFCFFBA.",
	".ACFFBCABBBBBBBBBBBBBBBBAFCFFBA.",
	".ACFFBFABBBBBBBBBBBBBBBBAFCFFBA.",
	".ACFFBFABBBBBBBBBBBBBBBBAFCFFBA.",
	".ACFFBFABBBBBBBBBBBBBBBBABCFFBA.",
	".ACFFBFABBBBBBBBBBBBBBBBABCFFBA.",
	".ACFFBFFABBBBBBBBBBBBBBABBCFFBA.",
	".ACFFBFFAABBBBBBBBBBBBAABBCFFBA.",
	".ACBFFFFFAABBBBBBBBBBAABBBBBBCA.",
	"..ABAAAAAFAABBBBBBBBAABAAAAABA..",
	"...AAGGEAFFFAAAAAAAABBBAGGEAA...",
	"....AGEEAFFFFFFFFFBBBBBAGEEA....",
	"....AEEEAFFFFFFFFBBBBBBAEEEA....",
	"....AAAAAFFFFFFFBBBBBBBAAAAA....",
	".......ABBFFFFDEEDBBBBBBA.......",
	"........ABCBBBBBBBBBBCBA........",
	".........AAAAAAAAAAAAAA.........",
	"................................",
]


func _initialize() -> void:
	var error: Error = OK
	for level: int in 3:
		error = maxi(error, _make_level(level))
	quit(error)


func _make_level(level: int) -> Error:
	var dir: String = DIRS[level]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var prefix: String = FRAMES_DIR + PREFIXES[level]
	var error: Error = OK
	var base: Image = _template([BASE_1, BASE_2, BASE_3][level])
	error = maxi(error, _save(base, dir + "t2_base.png"))
	error = maxi(error, _write_frames(prefix + ".tres", dir + "t2_base.png", Vector2i(SIZE, SIZE), [[0, 1]], "default", true, 5.0))
	# Disparo: un estado por tick; los iguales seguidos se juntan en un frame que dura más.
	var cadence: int = roundi(float(load(DATA[level]).get("attack_cooldown")) * TICKS_PER_SECOND)
	var states: Array = _states(level, cadence)
	var images: Array[Image] = [_cannon(level, _rest(level))]
	var fire: Array = []
	for state: Array in states:
		var image: Image = _cannon(level, state)
		var index: int = _find_image(images, image)
		if index < 0:
			images.append(image)
			index = images.size() - 1
		if not fire.is_empty() and fire[-1][0] == index:
			fire[-1][1] += 1
		else:
			fire.append([index, 1])
	error = maxi(error, _save(_sheet(images), dir + "t2_cannon_sheet.png"))
	error = maxi(error, _write_cannon_frames(prefix + "_cannon.tres", dir + "t2_cannon_sheet.png", images.size(), fire))
	var icon: Image = base.duplicate()
	icon.blend_rect(images[0], Rect2i(0, 0, SIZE, SIZE), Vector2i.ZERO)
	error = maxi(error, _save(icon, dir + "t2_full_up.png"))
	# Cohete en vuelo, estela y humo
	var bullet: Image = _flight(level)
	error = maxi(error, _save(bullet, dir + "t2_bullet_sheet.png"))
	error = maxi(error, _write_frames(prefix + "_bullet.tres", dir + "t2_bullet_sheet.png", bullet.get_size(), [[0, 1]], "default", true, 5.0))
	var trail: Array[Image] = []
	for f: int in 3:
		trail.append(_trail(f, TRAIL_LENGTH[level], bullet.get_height(), level > 0))
	error = maxi(error, _save(_sheet(trail), dir + "t2_trail_sheet.png"))
	error = maxi(error, _write_frames(prefix + "_trail.tres", dir + "t2_trail_sheet.png", trail[0].get_size(),
		[[0, 1], [1, 1], [2, 1]], "default", true, 14.0))
	var smoke: Array[Image] = []
	for f: int in 4:
		smoke.append(_smoke(f, SMOKE_SIZE[level]))
	error = maxi(error, _save(_sheet(smoke), dir + "t2_smoke_sheet.png"))
	error = maxi(error, _write_frames(prefix + "_smoke.tres", dir + "t2_smoke_sheet.png", smoke[0].get_size(),
		[[0, 1], [1, 1], [2, 1], [3, 1]], "default", false, 12.0))
	return error


# ------------------------------------------------------------------ dibujo

func _px(image: Image, x: int, y: int, value: Variant) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, PALETTE[value] if value is String else value)


func _rect(image: Image, x0: int, y0: int, x1: int, y1: int, key: Variant) -> void:
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			_px(image, x, y, key)


# Pieza con contorno y luz arriba a la izquierda, de metal o del acento rojo.
func _part(image: Image, x0: int, y0: int, x1: int, y1: int, accent: bool = false) -> void:
	var light: String = "G" if accent else "C"
	var mid: String = "E" if accent else "F"
	var dark: String = "D" if accent else "B"
	_rect(image, x0, y0, x1, y1, "A")
	_rect(image, x0 + 1, y0 + 1, x1 - 1, y1 - 1, mid)
	_rect(image, x0 + 1, y0 + 1, x1 - 1, y0 + 1, light)
	_rect(image, x0 + 1, y0 + 1, x0 + 1, y1 - 1, light)
	_rect(image, x1 - 1, y0 + 2, x1 - 1, y1 - 1, dark)
	_rect(image, x0 + 2, y1 - 1, x1 - 1, y1 - 1, dark)


# Rellena una figura (celdas Vector2i) con contorno, luz arriba a la izquierda y sombra abajo a la derecha.
func _mask_part(image: Image, cells: Dictionary) -> void:
	var edge: Dictionary = {}
	for cell: Vector2i in cells:
		for dir: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			if not cells.has(cell + dir):
				edge[cell] = true
	for cell: Vector2i in cells:
		var key: String = "F"
		if edge.has(cell):
			key = "A"
		elif edge.has(cell + Vector2i.LEFT) or edge.has(cell + Vector2i.UP):
			key = "C"
		elif edge.has(cell + Vector2i.RIGHT) or edge.has(cell + Vector2i.DOWN):
			key = "B"
		_px(image, cell.x, cell.y, key)


# Plantilla de texto (un carácter por píxel); solo pinta las filas entre clip_top y clip_bottom.
func _stamp(image: Image, template: Array[String], x0: int, y0: int, clip_top: int = -999, clip_bottom: int = 999) -> void:
	for j: int in template.size():
		if y0 + j < clip_top or y0 + j > clip_bottom:
			continue
		for i: int in template[j].length():
			var key: String = template[j][i]
			if key != ".":
				_px(image, x0 + i, y0 + j, key)


func _template(rows: Array[String]) -> Image:
	var image: Image = Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	_stamp(image, rows, 0, 0)
	return image


func _smooth(q: float) -> float:
	q = clampf(q, 0.0, 1.0)
	return q * q * (3.0 - 2.0 * q)


# ------------------------------------------------------------------ cañones

func _rest(level: int) -> Array:
	match level:
		0:
			return [0, 0, true, 0]
		1:
			return [0, 0, 1.0, 1.0, 0, 0]
	return [0, 0, 1.0, 1.0, 0, 0, -1.0]


func _cannon(level: int, state: Array) -> Image:
	match level:
		0:
			return _cannon_1(state[0], state[1], state[2], state[3])
		1:
			return _cannon_2(state[0], state[1], state[2], state[3], state[4], state[5])
	return _cannon_3(state[0], state[1], state[2], state[3], state[4], state[5], state[6])


# Nivel 1: retroceso, bajada del cohete (0 = dentro), cerrojo cerrado y destello de la boca (0, 1 o 2).
func _cannon_1(recoil: int, drop: int, bolt: bool, flash: int) -> Image:
	var image: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	# Cilindros fijos de los pistones
	_part(image, 4, 14, 8, 24)
	_part(image, 23, 14, 27, 24)
	var r: int = recoil
	# Vástagos y brazos, que retroceden con el cañón
	_part(image, 5, 8 + r, 7, 15 + r)
	_part(image, 5, 7 + r, 12, 10 + r)
	_part(image, 24, 8 + r, 26, 15 + r)
	_part(image, 19, 7 + r, 26, 10 + r)
	# Cañón gordo y boca roja
	_part(image, 11, 2 + r, 20, 17 + r)
	_rect(image, 15, 4 + r, 16, 16 + r, "B")
	_part(image, 10, r, 21, 3 + r, true)
	if flash > 0:
		_rect(image, 11, 1 + r, 20, 2 + r, "Y" if flash == 1 else "G")
		_rect(image, 12, 1 + r, 19, 1 + r, "W" if flash == 1 else "Y")
	# Recámara con la ventana del cohete y su cerrojo
	_part(image, 10, 15, 21, 27)
	_rect(image, W1_X - 1, 15, W1_X + 4, 26, "A")
	_stamp(image, SHELL_1, W1_X, W1_TOP + drop, W1_TOP, W1_BOTTOM)
	_rect(image, W1_X, BOLT1_Y, W1_X + 3, BOLT1_Y, "C" if bolt else "B")
	_px(image, 12, 25, "C")
	_px(image, 19, 25, "C")
	return image


# Depósito del nivel 2: cúpula roja, cuerpo de metal y ventana con el combustible (glow de 0 a 1).
func _tank_2(image: Image, x0: int, glow: float) -> void:
	_part(image, x0, 12, x0 + 5, 26)
	_part(image, x0, 9, x0 + 5, 13, true)
	_rect(image, x0 + 1, 14, x0 + 4, 24, "A")
	var level: int = 24 - roundi(glow * 10)
	for y: int in range(15, 24):
		if y >= level:
			var key: String = "Y" if y == level else ("K" if y < 22 else "L")
			_rect(image, x0 + 2, y, x0 + 3, y, key)
			_px(image, x0 + 2, y, "M" if y == level else ("K" if y < 22 else "L"))
		else:
			_rect(image, x0 + 2, y, x0 + 3, y, "B")


# Nivel 2: retroceso, bajada del cohete, barra de carga (0 a 1), combustible, destello y luces (0, 1 o 2).
func _cannon_2(recoil: int, drop: int, bar: float, glow: float, flash: int, pulse: int) -> Image:
	var image: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	_tank_2(image, 2, glow)
	_tank_2(image, 24, glow)
	# Luces entre los depósitos y el cuerpo: se encienden al disparar
	var light: String = "E" if pulse == 0 else ("Y" if pulse == 1 else "H")
	for y: int in range(14, 27, 2):
		_px(image, 8, y, light)
		_px(image, 23, y, light)
	var r: int = recoil
	# Hombreras en ángulo a los lados del tubo (fijas)
	var left: Dictionary = {}
	var right: Dictionary = {}
	for y: int in range(4, 12):
		for x: int in range(maxi(6, 11 - (y - 4)), 12):
			left[Vector2i(x, y)] = true
			right[Vector2i(31 - x, y)] = true
	_mask_part(image, left)
	_mask_part(image, right)
	# Tubo gordo con la boca roja
	_part(image, 10, 2 + r, 21, 13 + r)
	_rect(image, 15, 5 + r, 16, 12 + r, "B")
	_part(image, 9, r, 22, 4 + r, true)
	if flash > 0:
		_rect(image, 10, 1 + r, 21, 3 + r, "Y" if flash == 1 else "H")
		_rect(image, 11, 1 + r, 20, 1 + r, "W" if flash == 1 else "Y")
	# Cuerpo con la ventana del cohete
	_part(image, 9, 10, 22, 30)
	_rect(image, W2_X - 1, 11, W2_X + 6, 24, "A")
	_stamp(image, SHELL_2, W2_X, W2_TOP + drop, W2_TOP, W2_BOTTOM)
	# Barra de carga bajo la ventana: se llena al recargar
	_rect(image, 12, 25, 19, 28, "A")
	var filled: int = roundi(bar * 6)
	for i: int in 6:
		_rect(image, 13 + i, 26, 13 + i, 27, ("M" if filled == 6 else "K") if i < filled else "B")
	_px(image, 11, 29, "C")
	_px(image, 20, 29, "C")
	return image


# Depósito del nivel 3: cápsula de esquinas redondeadas con la ventana del combustible.
func _capsule(image: Image, x0: int, glow: float) -> void:
	var cut: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(5, 0), Vector2i(4, 0),
		Vector2i(5, 1), Vector2i(0, 14), Vector2i(1, 14), Vector2i(0, 13), Vector2i(5, 14), Vector2i(4, 14), Vector2i(5, 13)]
	var cells: Dictionary = {}
	for j: int in 15:
		for i: int in 6:
			if not cut.has(Vector2i(i, j)):
				cells[Vector2i(x0 + i, 9 + j)] = true
	_mask_part(image, cells)
	_rect(image, x0 + 2, 11, x0 + 3, 21, "A")
	var level: int = 21 - roundi(glow * 9)
	for y: int in range(12, 21):
		var key: String = "B"
		if y >= level:
			key = "M" if y == level else ("K" if y < 19 else "L")
		_rect(image, x0 + 2, y, x0 + 3, y, key)


# Nivel 3: retroceso, subida del cohete (-1 = no hay), mordazas (1 = cerradas), combustible, destello,
# luces y rebufo (0 a 1 mientras dura, -1 = nada).
func _cannon_3(recoil: int, rise: int, clamp_closed: float, glow: float, flash: int, pulse: int, blast: float) -> Image:
	var image: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var r: int = recoil
	_capsule(image, 1, glow)
	_capsule(image, 25, glow)
	# Raíles gordos con tres luces rojas (se encienden al disparar)
	_part(image, 6, 7 + r, 11, 25 + r)
	_part(image, 20, 7 + r, 25, 25 + r)
	var light: String = "E" if pulse == 0 else ("Y" if pulse == 1 else "H")
	for y: int in [11, 15, 19]:
		_rect(image, 8, y + r, 9, y + r, light)
		_rect(image, 22, y + r, 23, y + r, light)
	# Mordazas delanteras, más estrechas, con la punta roja
	_part(image, 8, 2 + r, 11, 9 + r)
	_part(image, 20, 2 + r, 23, 9 + r)
	_part(image, 8, r, 11, 3 + r, true)
	_part(image, 20, r, 23, 3 + r, true)
	# Cuna entre los raíles (empieza detrás de la punta: el cohete sobresale)
	_rect(image, 12, 6 + r, 19, 22 + r, "A")
	_rect(image, 13, 7 + r, 18, 22 + r, "B")
	_rect(image, 15, 7 + r, 16, 22 + r, "A")
	# Travesaño de atrás, por donde entra el cohete nuevo
	_part(image, 9, 21 + r, 22, 26 + r)
	_rect(image, 12, 23 + r, 19, 24 + r, "A")
	_px(image, 11, 23 + r, "C")
	_px(image, 20, 23 + r, "C")
	if rise >= 0:
		_stamp(image, SHELL_3, M3_X, M3_TOP + rise + r, -999, M3_BOTTOM + r)
	# Abrazaderas de las mordazas: claras cuando el cohete está puesto
	for y: int in [5, 6]:
		_px(image, 11, y + r, "C" if clamp_closed >= 1.0 else "B")
		_px(image, 20, y + r, "C" if clamp_closed >= 1.0 else "B")
	if flash > 0:
		_rect(image, 9, 1 + r, 10, 2 + r, "Y" if flash == 1 else "H")
		_rect(image, 21, 1 + r, 22, 2 + r, "Y" if flash == 1 else "H")
	# Rebufo por detrás al lanzar: fuego y luego humo
	if blast >= 0.0 and blast < 1.0:
		var colors: Array[String] = []
		if blast < 0.4:
			colors = ["V", "Y", "H", "E"]
		elif blast < 0.7:
			colors = ["Y", "H", "E", "D"]
		var radius: float = 3.0 + blast * 6.0
		for y: int in range(25, 32):
			for x: int in range(10, 22):
				var d: float = Vector2(x + 0.5 - 16.0, (y - 24) * 1.3).length()
				if d <= radius and ((x * 7 + y * 3) % 5 != 0 or blast < 0.3):
					if colors.is_empty():
						var smoke: Color = SMOKE_COLOR
						smoke.a = 0.59 * (1.0 - blast)
						_px(image, x, y, smoke)
					else:
						_px(image, x, y, colors[mini(3, int(d / radius * 4.0))])
	return image


# Estados del disparo tick a tick (t = 0 es el disparo); acaban igual que el reposo.
func _states(level: int, cadence: int) -> Array:
	var states: Array = []
	var end: int = cadence - 20
	for t: int in range(end + 1):
		match level:
			0:
				var progress: float = clampf(float(t - 12) / (cadence - 45), 0.0, 1.0)
				var drop: int = roundi((1.0 - _smooth(progress)) * SHELL1_TRAVEL)
				var flash: int = 1 if t < 4 else (2 if t < 8 else 0)
				states.append([maxi(0, 3 - t / 6), drop, progress >= 1.0, flash])
			1:
				var progress: float = clampf(float(t - 20) / (cadence - 50), 0.0, 1.0)
				var drop: int = roundi((1.0 - _smooth(progress)) * SHELL2_TRAVEL)
				var glow: float = lerpf(1.0, 0.25, minf(t / 15.0, 1.0)) if t < 20 else 0.25 + 0.75 * _smooth(progress)
				var flash: int = 1 if t < 5 else (2 if t < 10 else 0)
				var pulse: int = 1 if t < 8 else (2 if t < 18 else 0)
				states.append([maxi(0, 2 - t / 8), drop, progress, glow, flash, pulse])
			2:
				var progress: float = clampf(float(t - 30) / (cadence - 60), 0.0, 1.0)
				var rise: int = roundi((1.0 - _smooth(progress)) * MISSILE3_TRAVEL) if t >= 30 else -1
				var glow: float = lerpf(1.0, 0.2, minf(t / 15.0, 1.0)) if t < 30 else 0.2 + 0.8 * _smooth(progress)
				var flash: int = 1 if t < 5 else (2 if t < 10 else 0)
				var pulse: int = 1 if t < 10 else (2 if t < 22 else 0)
				var blast: float = t / 40.0 if t < 40 else -1.0
				states.append([maxi(0, 2 - t / 8), rise, progress if t >= 30 else 0.0, glow, flash, pulse, blast])
	return states


func _find_image(images: Array[Image], image: Image) -> int:
	var bytes: PackedByteArray = image.get_data()
	for i: int in images.size():
		if images[i].get_data() == bytes:
			return i
	return -1


# ------------------------------------------------------------------ cohete en vuelo, estela y humo

# El cohete de la recámara tumbado (punta a la derecha), con aletas de metal y halo naranja de 1 px.
func _flight(level: int) -> Image:
	var shell: Array[String] = [SHELL_1, SHELL_2, SHELL_3][level]
	var fin: int = FLIGHT_FINS[level]
	var h: int = shell[0].length()
	var w: int = shell.size()
	var body: Image = Image.create(w + 1, h + 2 * fin, false, Image.FORMAT_RGBA8)
	for j: int in w:
		for i: int in h:
			if shell[j][i] != ".":
				_px(body, w - 1 - j, fin + i, shell[j][i])
	for f: int in range(1, fin + 1):
		for x: int in range(0, 4 - f):
			_px(body, x, fin - f, "C")
			_px(body, x, fin + h - 1 + f, "B")
	var image: Image = Image.create(body.get_width() + 2, body.get_height() + 2, false, Image.FORMAT_RGBA8)
	var halo: Color = PALETTE["H"]
	halo.a = HALO_ALPHA
	for y: int in body.get_height():
		for x: int in body.get_width():
			if body.get_pixel(x, y).a > 0.0:
				for dy: int in range(-1, 2):
					for dx: int in range(-1, 2):
						image.set_pixel(x + 1 + dx, y + 1 + dy, halo)
	image.blend_rect(body, Rect2i(Vector2i.ZERO, body.get_size()), Vector2i.ONE)
	return image


# Llama en cuña pegada a la cola (a la derecha) y brasas que se desvanecen.
func _trail(f: int, length: int, height: int, big: bool) -> Image:
	var image: Image = Image.create(length, height, false, Image.FORMAT_RGBA8)
	var cy: int = height / 2
	var embers: Array[String] = ["Y", "H", "H", "E", "E", "D", "D", "D", "D", "D", "D", "D"]
	var count: int = length - (6 if big else 4)
	var jump: int = 2 if big else 1
	for k: int in count:
		var color: Color = PALETTE[embers[mini(k, 11)]]
		color.a = 0.9 * (1.0 - float(k) / count)
		var x: int = count - 1 - k
		_px(image, x, cy, color)
		if (k + f) % 3 == 0 and k > 1:
			_px(image, x - 1, cy - jump if (k + f) % 2 == 1 else cy + jump, color)
	var flame_length: int = (length / 3 if big else 4) - (1 if f == 1 else 0)
	var half_height: int = height / 4 if big else 1
	for d: int in flame_length:
		var half: int = roundi(half_height * (1.0 - float(d) / flame_length))
		var x: int = length - 1 - d
		for y: int in range(cy - half, cy + half + 1):
			var key: String = "E"
			if d == 0 and y == cy:
				key = "W"
			elif y == cy or d < 2:
				key = "Y"
			elif absi(y - cy) < half_height:
				key = "H"
			var color: Color = PALETTE[key]
			color.a = 1.0 if key in ["W", "Y"] else 0.84
			_px(image, x, y, color)
	return image


# Bocanada de humo que crece y se desvanece.
func _smoke(f: int, size: int) -> Image:
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var radius: float = 1.2 + f * size / 12.0
	var color: Color = SMOKE_COLOR
	color.a = 0.6 * (1.0 - f / 4.0)
	for y: int in size:
		for x: int in size:
			if Vector2(x - size / 2, y - size / 2).length() <= radius:
				image.set_pixel(x, y, color)
	return image


# ------------------------------------------------------------------ guardar

func _save(image: Image, path: String) -> Error:
	var error: Error = image.save_png(ProjectSettings.globalize_path(path))
	if error != OK:
		push_error("No se pudo guardar %s" % path)
	return error


func _sheet(frames: Array[Image]) -> Image:
	var width: int = frames[0].get_width()
	var sheet: Image = Image.create(width * frames.size(), frames[0].get_height(), false, Image.FORMAT_RGBA8)
	for i: int in frames.size():
		sheet.blit_rect(frames[i], Rect2i(Vector2i.ZERO, frames[i].get_size()), Vector2i(i * width, 0))
	return sheet


# uid que ya tiene un archivo (el .tres en su cabecera o el PNG en su .import), para no cambiarlo al regenerar.
func _existing_uid(path: String, import_file: bool) -> String:
	var file: FileAccess = FileAccess.open(path + (".import" if import_file else ""), FileAccess.READ)
	if file == null:
		return ""
	# En un .tres solo cuenta su cabecera (la primera línea); las demás son de sus recursos.
	var text: String = file.get_as_text() if import_file else file.get_line()
	var start: int = text.find('uid="')
	if start < 0:
		return ""
	start += 5
	return text.substr(start, text.find('"', start) - start)


func _header(path: String, sheet: String) -> String:
	var uid: String = _existing_uid(path, false)
	var sheet_uid: String = _existing_uid(sheet, true)
	# Un uid igual al de su hoja es un error de una versión anterior de este script: se descarta.
	if uid == sheet_uid:
		uid = ""
	var text: String = '[gd_resource type="SpriteFrames" format=3%s]\n\n' % (' uid="%s"' % uid if uid != "" else "")
	text += '[ext_resource type="Texture2D"%s path="%s" id="1"]\n\n' % [(' uid="%s"' % sheet_uid if sheet_uid != "" else ""), sheet]
	return text


func _atlas(count: int, size: Vector2i) -> String:
	var text: String = ""
	for i: int in count:
		text += '[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]\natlas = ExtResource("1")\n' % i
		text += "region = Rect2(%d, 0, %d, %d)\n\n" % [i * size.x, size.x, size.y]
	return text


func _frame_list(frames: Array) -> String:
	var parts: PackedStringArray = []
	for frame: Array in frames:
		parts.append('{\n"duration": %d.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % [frame[1], frame[0]])
	return "[%s]" % ", ".join(parts)


func _store(path: String, text: String) -> Error:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo guardar %s" % path)
		return FileAccess.get_open_error()
	file.store_string(text)
	return OK


# SpriteFrames de una sola animación; frames = [[índice en la hoja, duración], ...].
func _write_frames(path: String, sheet: String, size: Vector2i, frames: Array, animation: String, loop: bool, fps: float) -> Error:
	var count: int = 0
	for frame: Array in frames:
		count = maxi(count, frame[0] + 1)
	var text: String = _header(path, sheet) + _atlas(count, size)
	text += "[resource]\nanimations = [{\n"
	text += '"frames": %s,\n"loop": %s,\n"name": &"%s",\n"speed": %.1f\n}]\n' % [_frame_list(frames), str(loop), animation, fps]
	return _store(path, text)


# default (reposo, frame 0) y fire_0 con el disparo y la recarga.
func _write_cannon_frames(path: String, sheet: String, count: int, fire: Array) -> Error:
	var text: String = _header(path, sheet) + _atlas(count, Vector2i(SIZE, SIZE))
	text += "[resource]\nanimations = [{\n"
	text += '"frames": %s,\n"loop": false,\n"name": &"default",\n"speed": 5.0\n}, {\n' % _frame_list([[0, 1]])
	text += '"frames": %s,\n"loop": false,\n"name": &"fire_0",\n"speed": %d.0\n}]\n' % [_frame_list(fire), TICKS_PER_SECOND]
	return _store(path, text)
