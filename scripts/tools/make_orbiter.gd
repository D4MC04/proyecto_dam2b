extends SceneTree
## Genera los sprites de los tres niveles del Orbitador (Orbitador, Cinturón y Armilla, en
## assets/sprites/turrets/orbiter/, orbiter_fusion/ y orbiter_level3/), las dos animaciones de mejora
## (orbiter_transform_sheet.png en orbiter_fusion/ y orbiter_level3/) y los SpriteFrames del nivel 3 y
## de las mejoras y los del impacto de los tres niveles en resources/sprite_frames/.
##
## Uso: godot --headless --path . -s scripts/tools/make_orbiter.gd
## Con `-- --preview=<carpeta>` solo escribe en esa carpeta los PNG del nivel 3 y de las dos mejoras.
##
## Por carpeta: orbiter_base.png (32x32), orbiter_cannon_idle_sheet.png (en bucle: 4 frames de 32x32,
## 8 en el nivel 3), orbiter_cannon_fire_sheet.png (6 frames de 32x32: el núcleo crece, destella en el
## frame 3, cuando sale la carga, y vuelve), orbiter_bullet_sheet.png (4 frames en bucle de 10x10, 12x12
## en el nivel 3: la carga que orbita), orbiter_impact_sheet.png (5 frames de 16x16: el chispazo sobre la
## nave a la que pega) y orbiter_full_up.png
## (icono con el núcleo encendido).
##
## La base es la plantilla del Cañón de plasma con las luces en violeta. El emisor no gira: aro de metal
## con abrazaderas que tienen una luz en la punta y una esfera de contención oscura con un remolino de
## plasma y un núcleo claro. El Cinturón añade a la base un aro discontinuo violeta y luces más grandes
## en las esquinas; su emisor es una esfera más pequeña sin abrazaderas, rodeada por dos aros de
## giroscopio cruzados (metal con el borde violeta y las puntas blancas) que giran, con tres brazos de
## remolino en vez de dos y el núcleo blanco (también en la carga), para no confundirse con la Tormenta.
## La Armilla tapa la placa con un marco redondo y grueso, sujeto por cuatro abrazaderas, y dentro, sobre
## un plato oscuro, tres anillos de plasma tipo átomo giran alrededor de una esfera más pequeña.
## Caracteres de la plantilla: "." vacío, "O" contorno, "1" a "4" metal de sombra a luz y "a" a "c"
## violeta de oscuro a claro.

const SIZE: int = 32
const ORB_SIZE: int = 10
const IMPACT_SIZE: int = 16
const IDLE_FRAMES: int = 4
const FIRE_FRAMES: int = 6
const IMPACT_FRAMES: int = 5

const OUTLINE: Color = Color("#0c0e16")
# Metal gris azulado de las torretas, de sombra a luz (ver docs/design/art.md)
const METAL: PackedColorArray = [Color("#343a4a"), Color("#606a7c"), Color("#96a2b6"), Color("#d2dceb")]
# Acento del Orbitador: violeta de oscuro a claro y casi blanco
const VIOLET: PackedColorArray = [Color("#3c2a8a"), Color("#7a5ae6"), Color("#c0aaff"), Color("#f4f0ff")]
# Cristal oscuro de la esfera de contención
const GLASS: Color = Color("#1a1430")
const WHITE: Color = Color("#ffffff")

# Base: la misma silueta y luz que la del Cañón de plasma (t1_base.png), con luces en las esquinas.
const BASE: Array[String] = [
	"................................",
	"..........OOOOOOOOOOOO..........",
	".........O111111111111O.........",
	"........O11333333333211O........",
	".......O1133333333322211O.......",
	"......O113333333332222211O......",
	".....Oba33333333322222221ba.....",
	"....O1aa3333OOOOOOOO22222aaO....",
	"...O1133333OO111111OO2222211O...",
	"..O113333OO1111111111OO222211O..",
	".O1133333O111111111111O2222211O.",
	".O133333O11111111111111O222221O.",
	".O13333OO11111111111111OO22221O.",
	".O13333O1111111111111111O22221O.",
	".O13333O1111111111111111O22211O.",
	".O13333O1111111111111111O22111O.",
	".O13333O1111111111111111O21111O.",
	".O13332O1111111111111111O11111O.",
	".O13322O1111111111111111O11111O.",
	".O13222OO11111111111111OO11111O.",
	".O122222O11111111111111O111111O.",
	".O1122222O111111111111O1111111O.",
	"..O112222OO1111111111OO111111O..",
	"...O1122222OO111111OO1111111O...",
	"....O1122222OOOOOOOO1111111O....",
	".....Oba22222222211111111ba.....",
	"......aa12222222111111111aa.....",
	".......O1122222111111111O.......",
	"........O11222111111111O........",
	".........O111111111111O.........",
	"..........OOOOOOOOOOOO..........",
	"................................",
]

const CENTER: Vector2 = Vector2(15.5, 15.5)
# Radio del núcleo en cada frame de generar: crece, destella (frame 3) y vuelve al reposo.
const FIRE_CORE: Array[float] = [2.2, 3.0, 3.8, 1.2, 1.2, 1.6]
const FLASH_FRAME: int = 3
# Nivel 3: el reposo tiene más frames para que se vea correr lo que gira, y la carga es más grande.
# Los anillos giran 7,5° por frame y el bucle da la vuelta entera (48 frames, 6 s a 8 fps): un anillo
# girado media vuelta cae sobre la misma elipse pero con su mitad de delante detrás, así que con un
# bucle más corto algún anillo cambiaría de golpe de lado al cerrarlo. El remolino da una vuelta cada
# 8 frames. Todo esto va en la capa de la base, que siempre está en bucle; el emisor solo pinta encima
# el núcleo que crece al generar, así que generar no reinicia el giro.
const LEVEL3_IDLE_FRAMES: int = 48
const LEVEL3_RING_STEP: float = PI / 24.0
const LEVEL3_SPIN_FRAMES: int = 8
const LEVEL3_ORB_SIZE: int = 12
# Armilla: radio exterior del marco redondo, radio de la esfera y semiejes y grosor de los anillos
const ARMILLA_RADIUS: float = 14.8
const LEVEL3_SPHERE_RADIUS: float = 6.4
const ATOM_RING_SIZE: Vector2 = Vector2(10.6, 4.2)
const ATOM_RING_WIDTH: float = 1.4
# Carpetas de los sprites de cada nivel
const LEVEL_DIRS: Array[String] = [
	"res://assets/sprites/turrets/orbiter/",
	"res://assets/sprites/turrets/orbiter_fusion/",
	"res://assets/sprites/turrets/orbiter_level3/",
]
const FRAMES_DIR: String = "res://resources/sprite_frames/"
const TRANSFORM_SHEET: String = "orbiter_transform_sheet.png"
# Animaciones de mejora: frames de 64x64 a 25 fps con la torreta en el centro
const TRANSFORM_FRAME: int = 64
const TRANSFORM_OFFSET: int = (TRANSFORM_FRAME - SIZE) / 2
const TRANSFORM_FPS: int = 25
const TRANSFORM_DURATION: float = 2.32
const SPARK_LIFE: float = 0.3
const STEAM_LIFE: float = 0.14
const STEAM_COLOR: Color = Color(0.59, 0.62, 0.69, 0.5)

var _image: Image
var _major: bool = false
## Nivel que se genera (1, 2 o 3).
var _level: int = 1
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
# Chispas y vapor de la animación de mejora que se está generando
var _sparks: Array[Dictionary] = []
var _steam: Array[Dictionary] = []
var _emitted: Array[String] = []


func _initialize() -> void:
	var preview_dir: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--preview="):
			preview_dir = arg.get_slice("=", 1)
	var error: Error = OK
	if preview_dir != "":
		DirAccess.make_dir_recursive_absolute(preview_dir)
		_set_level(3)
		error = maxi(error, _save_level(preview_dir.path_join("")))
		error = maxi(error, _save(_sheet(_make_transform(2)), preview_dir.path_join("fusion_transform_sheet.png")))
		error = maxi(error, _save(_sheet(_make_transform(3)), preview_dir.path_join("level3_transform_sheet.png")))
		quit(error)
		return
	for level: int in [1, 2, 3]:
		_set_level(level)
		var dir: String = ProjectSettings.globalize_path(LEVEL_DIRS[level - 1])
		DirAccess.make_dir_recursive_absolute(dir)
		error = maxi(error, _save_level(dir))
	for to_level: int in [2, 3]:
		var sheet: String = LEVEL_DIRS[to_level - 1] + TRANSFORM_SHEET
		var frames: Array[Image] = _make_transform(to_level)
		error = maxi(error, _save(_sheet(frames), ProjectSettings.globalize_path(sheet)))
		var resource: String = "orbiter_fusion_transform.tres" if to_level == 2 else "orbiter_level3_transform.tres"
		error = maxi(error, _write_frames(resource, [_animation(&"default", sheet, TRANSFORM_FRAME, frames.size(), false, TRANSFORM_FPS)]))
	error = maxi(error, _write_level3_frames())
	error = maxi(error, _write_frames("orbiter_impact.tres", [_animation(&"default", LEVEL_DIRS[0] + "orbiter_impact_sheet.png", IMPACT_SIZE, IMPACT_FRAMES, false, 14)]))
	error = maxi(error, _write_frames("orbiter_fusion_impact.tres", [_animation(&"default", LEVEL_DIRS[1] + "orbiter_impact_sheet.png", IMPACT_SIZE, IMPACT_FRAMES, false, 14)]))
	quit(error)


func _set_level(level: int) -> void:
	_level = level
	_major = level >= 2


## Genera y guarda todos los sprites del nivel actual en dir (ruta absoluta acabada en "/").
func _save_level(dir: String) -> Error:
	var error: Error = OK
	var base: Image = _make_base()
	if _level == 3:
		var bases: Array[Image] = []
		for frame: int in LEVEL3_IDLE_FRAMES:
			bases.append(_make_level3_base(frame))
		error = maxi(error, _save(_sheet(bases), dir + "orbiter_base_sheet.png"))
	var idle: Array[Image] = []
	for frame: int in _idle_count():
		idle.append(_make_emitter(frame, -1))
	var fire: Array[Image] = []
	for frame: int in FIRE_FRAMES:
		fire.append(_make_emitter(0, frame))
	var orbs: Array[Image] = []
	for frame: int in IDLE_FRAMES:
		orbs.append(_make_orb(frame))
	var impacts: Array[Image] = []
	for frame: int in IMPACT_FRAMES:
		impacts.append(_make_impact(frame))
	var icon: Image = base.duplicate()
	# El icono enseña el núcleo cargado.
	icon.blend_rect(fire[2], Rect2i(0, 0, SIZE, SIZE), Vector2i.ZERO)
	error = maxi(error, _save(base, dir + "orbiter_base.png"))
	error = maxi(error, _save(_sheet(idle), dir + "orbiter_cannon_idle_sheet.png"))
	error = maxi(error, _save(_sheet(fire), dir + "orbiter_cannon_fire_sheet.png"))
	error = maxi(error, _save(_sheet(orbs), dir + "orbiter_bullet_sheet.png"))
	error = maxi(error, _save(_sheet(impacts), dir + "orbiter_impact_sheet.png"))
	error = maxi(error, _save(icon, dir + "orbiter_full_up.png"))
	return error


## SpriteFrames del nivel 3: base, emisor (reposo y generar), carga e impacto.
func _write_level3_frames() -> Error:
	var dir: String = LEVEL_DIRS[2]
	var error: Error = _write_frames("orbiter_level3.tres", [_animation(&"default", dir + "orbiter_base_sheet.png", SIZE, LEVEL3_IDLE_FRAMES, true, 8)])
	error = maxi(error, _write_frames("orbiter_level3_cannon.tres", [
		_animation(&"default", dir + "orbiter_cannon_idle_sheet.png", SIZE, 1, true, 8),
		_animation(&"fire_0", dir + "orbiter_cannon_fire_sheet.png", SIZE, FIRE_FRAMES, false, 12),
	]))
	error = maxi(error, _write_frames("orbiter_level3_orb.tres", [_animation(&"default", dir + "orbiter_bullet_sheet.png", LEVEL3_ORB_SIZE, IDLE_FRAMES, true, 8)]))
	error = maxi(error, _write_frames("orbiter_level3_impact.tres", [_animation(&"default", dir + "orbiter_impact_sheet.png", IMPACT_SIZE, IMPACT_FRAMES, false, 14)]))
	return error


func _animation(animation_name: StringName, sheet: String, frame_size: int, count: int, loop: bool, speed: int) -> Dictionary:
	return {"name": animation_name, "sheet": sheet, "size": frame_size, "count": count, "loop": loop, "speed": speed}


## Escribe en resources/sprite_frames/ un SpriteFrames con las animaciones dadas (de _animation), con un
## frame cuadrado por cada trozo de su tira.
func _write_frames(file_name: String, animations: Array[Dictionary]) -> Error:
	var sheets: PackedStringArray = []
	for animation: Dictionary in animations:
		if not sheets.has(animation["sheet"]):
			sheets.append(animation["sheet"])
	var path: String = FRAMES_DIR + file_name
	# Si el recurso ya existía, conserva su uid y el de sus texturas.
	var old_text: String = FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	var text: String = '[gd_resource type="SpriteFrames" format=3%s]\n\n' % _uid_in(old_text.get_slice("\n", 0))
	for i: int in sheets.size():
		var uid: String = ""
		for line: String in old_text.split("\n"):
			if line.begins_with("[ext_resource") and line.contains('path="%s"' % sheets[i]):
				uid = _uid_in(line)
		text += '[ext_resource type="Texture2D"%s path="%s" id="%d"]\n' % [uid, sheets[i], i + 1]
	text += "\n"
	var index: int = 0
	var blocks: PackedStringArray = []
	for animation: Dictionary in animations:
		var frames: PackedStringArray = []
		var size: int = animation["size"]
		for frame: int in int(animation["count"]):
			text += '[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]\natlas = ExtResource("%d")\n' % [index, sheets.find(animation["sheet"]) + 1]
			text += "region = Rect2(%d, 0, %d, %d)\n\n" % [frame * size, size, size]
			frames.append('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % index)
			index += 1
		blocks.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %d.0\n}' % [", ".join(frames), "true" if animation["loop"] else "false", animation["name"], animation["speed"]])
	text += "[resource]\nanimations = [%s]\n" % ", ".join(blocks)
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("No se pudo guardar %s" % path)
		return FileAccess.get_open_error()
	file.store_string(text)
	print("Guardado %s" % path)
	return OK


## ' uid="..."' de una línea de cabecera o de ext_resource, o "" si no lleva.
func _uid_in(line: String) -> String:
	var start: int = line.find(' uid="')
	if start < 0:
		return ""
	return line.substr(start, line.find('"', start + 6) - start + 1)


func _save(image: Image, path: String) -> Error:
	var error: Error = image.save_png(path)
	print("Guardado %s (error %d)" % [path, error])
	return error


## Une varias imágenes del mismo tamaño en una tira horizontal.
func _sheet(frames: Array[Image]) -> Image:
	var width: int = frames[0].get_width()
	var sheet: Image = Image.create(width * frames.size(), frames[0].get_height(), false, Image.FORMAT_RGBA8)
	for i: int in frames.size():
		sheet.blit_rect(frames[i], Rect2i(0, 0, width, frames[i].get_height()), Vector2i(width * i, 0))
	return sheet


func _new_image(size: int) -> void:
	_image = Image.create(size, size, false, Image.FORMAT_RGBA8)


# --- Base ---

func _make_base() -> Image:
	if _level == 3:
		return _make_level3_base()
	_new_image(SIZE)
	for y: int in SIZE:
		_paint_row(0, y, BASE[y])
	# Luces arriba y abajo
	_paint_row(15, 2, "ab")
	_paint_row(15, 29, "aa")
	if _major:
		_draw_major_ring()
	return _image


## El Cinturón añade un aro discontinuo violeta alrededor del hueco y luces más grandes en las esquinas.
func _draw_major_ring() -> void:
	for y: int in SIZE:
		for x: int in SIZE:
			var offset: Vector2 = Vector2(x, y) - CENTER
			var distance: float = offset.length()
			if distance < 9.6 or distance >= 10.6 or _image.get_pixel(x, y).is_equal_approx(OUTLINE):
				continue
			# Ocho tramos con un hueco entre ellos
			var segment: float = fposmod(offset.angle() / TAU * 8.0 + 0.5, 1.0)
			if segment > 0.2:
				_put(x, y, VIOLET[1] if offset.x + offset.y < 0.0 else VIOLET[0])
	for corner: Vector2i in [Vector2i(6, 6), Vector2i(25, 6), Vector2i(6, 25), Vector2i(25, 25)]:
		_paint_row(corner.x, corner.y, "cb")
		_paint_row(corner.x, corner.y + 1, "ba")


# --- Emisor ---

## Un frame del emisor. Con fire_frame -1 es el reposo (idle_frame, en bucle); si no, el frame de la
## animación de generar una carga.
func _make_emitter(idle_frame: int, fire_frame: int) -> Image:
	if _level == 3:
		return _make_level3_emitter(idle_frame, fire_frame)
	_new_image(SIZE)
	var ring_radius: float = 8.6 if _major else 10.0
	var glass_radius: float = ring_radius - 3.0
	var arms: int = 3 if _major else 2
	var core_radius: float = 2.2 if _major else 1.6
	var flash: bool = fire_frame == FLASH_FRAME
	var spin: float = idle_frame * TAU / IDLE_FRAMES
	if fire_frame >= 0:
		core_radius = FIRE_CORE[fire_frame] + (0.6 if _major else 0.0)
		spin = fire_frame * TAU / IDLE_FRAMES
	if _major:
		_draw_gimbals(idle_frame if fire_frame < 0 else fire_frame)
	for y: int in SIZE:
		for x: int in SIZE:
			var offset: Vector2 = Vector2(x, y) - CENTER
			var distance: float = offset.length()
			if distance >= ring_radius:
				continue
			if distance >= ring_radius - 2.0:
				# Aro de metal: banda de fuera más clara, luz arriba a la izquierda
				_put(x, y, _metal_lit(_light(offset), distance >= ring_radius - 1.0))
			elif distance >= glass_radius:
				# Junta oscura entre el aro y la esfera
				_put(x, y, OUTLINE)
			else:
				_put(x, y, _plasma_color(offset, distance, arms, spin, flash))
	_draw_core(core_radius, fire_frame)
	# Brillo del cristal arriba a la izquierda
	if _major:
		_put(12, 12, METAL[3])
	else:
		_put(12, 11, METAL[3])
		_put(11, 12, METAL[2])
		_draw_clamps(ring_radius, idle_frame, fire_frame)
	_close_outline()
	return _image


## 1 de cara a la luz (arriba a la izquierda), -1 en sombra.
func _light(offset: Vector2) -> float:
	return -(offset.x + offset.y) / maxf(offset.length(), 0.001) / sqrt(2.0)


func _metal_lit(light: float, outer: bool) -> Color:
	var level: int = 2 if light > 0.45 else (1 if light > -0.35 else 0)
	return METAL[mini(level + (1 if outer else 0), 3)]


## Esfera de contención: cristal oscuro con brazos de remolino (el ángulo avanza con la distancia) que
## giran con spin. En el destello la esfera entera se ilumina.
func _plasma_color(offset: Vector2, distance: float, arms: int, spin: float, flash: bool) -> Color:
	if flash and distance < 6.0:
		return VIOLET[2] if distance > 3.0 else VIOLET[3]
	var arm: float = fposmod(offset.angle() - distance * 0.55 - spin, TAU / arms)
	if arm < 0.55 and distance > 2.0:
		return VIOLET[1] if distance < 5.0 else VIOLET[0]
	return GLASS


## Núcleo de plasma: borde claro y centro casi blanco (blanco puro en el Cinturón).
func _draw_core(radius: float, fire_frame: int) -> void:
	_fill_circle(CENTER, radius, VIOLET[2])
	var center_color: Color = WHITE if _major and fire_frame >= 0 else VIOLET[3]
	_fill_circle(CENTER, maxf(radius - 1.2, 0.5), center_color)


## Dos aros de giroscopio del Cinturón, a 90° entre sí, que pasan por debajo de la esfera. Giran 22,5°
## por frame, así que el bucle cierra en 4 frames. Banda de metal con el borde violeta (más claros en la
## mitad de cara a la luz) y una punta blanca en cada extremo.
func _draw_gimbals(step: int) -> void:
	for ring: int in 2:
		var angle: float = PI / 4.0 + ring * PI / 2.0 + step * PI / 8.0
		for y: int in SIZE:
			for x: int in SIZE:
				var offset: Vector2 = (Vector2(x, y) - CENTER).rotated(-angle)
				var value: float = pow(offset.x / 14.2, 2.0) + pow(offset.y / 6.0, 2.0)
				if value < 0.72 or value >= 1.0:
					continue
				if value >= 0.86:
					_put(x, y, VIOLET[2] if offset.y < 0.0 else VIOLET[1])
				else:
					_put(x, y, METAL[2] if offset.y < 0.0 else METAL[1])
		for side: float in [-1.0, 1.0]:
			_fill_circle(CENTER + Vector2(13.0 * side, 0.0).rotated(angle), 1.0, WHITE)


## Abrazaderas de metal del Orbitador con una luz violeta en la punta, que en reposo parpadea y al
## generar se enciende mientras se carga y destella.
func _draw_clamps(ring_radius: float, idle_frame: int, fire_frame: int) -> void:
	var count: int = 3
	var lit: bool = (fire_frame >= 2 and fire_frame <= FLASH_FRAME) or (fire_frame < 0 and idle_frame % 2 == 0)
	for i: int in count:
		var direction: Vector2 = Vector2.from_angle(-PI / 2.0 + i * TAU / count)
		for step: float in [ring_radius - 1.0, ring_radius, ring_radius + 1.0]:
			_fill_circle(CENTER + direction * step, 1.1, METAL[2] if direction.x + direction.y < 0.0 else METAL[1])
		_fill_circle(CENTER + direction * (ring_radius + 1.6), 0.7, VIOLET[2] if lit else VIOLET[0])


# --- Carga en órbita ---

## Bola de plasma sin contorno: halo transparente, bola violeta y un brillo que da vueltas. La del
## Cinturón es un giroscopio en pequeño (ver _make_major_orb).
func _make_orb(frame: int) -> Image:
	if _level == 3:
		return _make_level3_orb(frame)
	_new_image(ORB_SIZE)
	var center: Vector2 = Vector2(4.5, 4.5)
	if _major:
		_make_major_orb(center, frame)
		return _image
	var halo: Color = VIOLET[1]
	halo.a = 0.45
	_fill_circle(center, 4.0, halo)
	_fill_circle(center, 3.0, VIOLET[1])
	_fill_circle(center, 2.0, VIOLET[2])
	var shine: Vector2 = center + Vector2.from_angle(-PI * 0.75 + frame * TAU / IDLE_FRAMES) * 1.2
	_put(roundi(shine.x), roundi(shine.y), VIOLET[3])
	_put(4, 4, VIOLET[3])
	return _image


## Carga del Cinturón: halo tenue, bola violeta con el núcleo blanco y un aro claro inclinado, como los
## del emisor, que gira 45° por frame (el aro es simétrico a 180°, así que el bucle cierra en 4 frames).
## La mitad de atrás del aro queda tapada por la bola.
func _make_major_orb(center: Vector2, frame: int) -> void:
	var halo: Color = VIOLET[1]
	halo.a = 0.3
	_fill_circle(center, 4.6, halo)
	var angle: float = PI / 4.0 + frame * PI / 4.0
	_draw_orb_ring(center, angle, false)
	_fill_circle(center, 2.6, VIOLET[1])
	_fill_circle(center, 1.8, VIOLET[2])
	_fill_circle(center, 1.0, WHITE)
	_draw_orb_ring(center, angle, true)


func _draw_orb_ring(center: Vector2, angle: float, front: bool) -> void:
	for y: int in ORB_SIZE:
		for x: int in ORB_SIZE:
			var offset: Vector2 = (Vector2(x, y) - center).rotated(-angle)
			var value: float = pow(offset.x / 4.4, 2.0) + pow(offset.y / 1.7, 2.0)
			if value < 0.72 or value >= 1.12 or (offset.y > 0.0) != front:
				continue
			_put(x, y, WHITE if absf(offset.x) > 3.6 else VIOLET[3])


# --- Impacto ---

## Chispazo sobre la nave a la que pega una carga (las cargas pegan a un solo enemigo): destello que
## crece con cuatro chispas (en cruz en el Orbitador, en aspa en el Cinturón y ocho en el nivel 3), aro
## que se abre (roto en ocho trozos en el nivel 3) y se deshace; en el Cinturón y el nivel 3 el centro
## es blanco. A escala 1 en el juego, como los impactos de bala.
func _make_impact(frame: int) -> Image:
	_new_image(IMPACT_SIZE)
	_rng.seed = 11 + frame
	var center: Vector2 = Vector2(7.5, 7.5)
	var core: Color = WHITE if _level >= 2 else VIOLET[3]
	match frame:
		0:
			_fill_circle(center, 2.6, VIOLET[2])
			_fill_circle(center, 1.5, core)
		1:
			_fill_circle(center, 4.2, VIOLET[1])
			_fill_circle(center, 3.2, VIOLET[2])
			_fill_circle(center, 2.0, core)
			var sparks: int = 8 if _level == 3 else 4
			for i: int in sparks:
				var angle: float = i * TAU / sparks + (PI / 4.0 if _level == 2 else 0.0)
				var point: Vector2 = center + Vector2.from_angle(angle) * 5.6
				_put(roundi(point.x - 0.5), roundi(point.y - 0.5), core)
		2:
			_impact_ring(center, 6.2, 1.6, VIOLET[2], 1.0)
			_fill_circle(center, 1.0, core)
		3:
			_impact_ring(center, 7.2, 1.0, VIOLET[1], 0.8)
		4:
			_impact_ring(center, 7.8, 1.0, VIOLET[0], 0.45)
	if frame >= 3:
		for i: int in 3:
			var spark: Vector2 = center + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(3.0, 6.5)
			_put(roundi(spark.x), roundi(spark.y), core if i == 0 else VIOLET[2])
	return _image


## Aro del chispazo: entero en el nivel 1 y 2 al abrirse y luego punteado; en el nivel 3, roto en ocho
## trozos que se separan.
func _impact_ring(center: Vector2, radius: float, width: float, color: Color, alpha: float) -> void:
	if _level < 3:
		_ring(center, radius, width, color, alpha, 1.0 if alpha >= 1.0 else 0.55)
		return
	var tinted: Color = color
	tinted.a = alpha
	for y: int in IMPACT_SIZE:
		for x: int in IMPACT_SIZE:
			var offset: Vector2 = Vector2(x, y) - center
			var distance: float = offset.length()
			if distance < radius - width or distance >= radius:
				continue
			if fposmod(offset.angle() / TAU * 8.0, 1.0) < 0.3 + (1.0 - alpha) * 0.4:
				continue
			_put(x, y, tinted)


## Anillo de grosor width por dentro de radius. Con density < 1 sale punteado.
func _ring(center: Vector2, radius: float, width: float, color: Color, alpha: float, density: float = 1.0) -> void:
	var tinted: Color = color
	tinted.a = alpha
	var size: int = _image.get_width()
	for y: int in size:
		for x: int in size:
			var distance: float = (Vector2(x, y) - center).length()
			if distance < radius - width or distance >= radius:
				continue
			if density < 1.0 and _rng.randf() > density:
				continue
			_put(x, y, tinted)


# --- Nivel 3: la Armilla ---

func _idle_count() -> int:
	# En el nivel 3 el emisor en reposo está vacío (lo que gira va en la base).
	return 1 if _level == 3 else IDLE_FRAMES


## Base del nivel 3 en el frame frame de su bucle: la base del Orbitador recortada al círculo del marco
## (la Armilla la tapa entera con su marco redondo y así nada de la placa asoma) con la Armilla encima.
func _make_level3_base(frame: int = 0) -> Image:
	_level = 1
	_major = false
	var base: Image = _make_base()
	_level = 3
	_major = true
	_image = base
	for y: int in SIZE:
		for x: int in SIZE:
			if (Vector2(x, y) - CENTER).length() >= ARMILLA_RADIUS:
				_image.set_pixel(x, y, Color(0, 0, 0, 0))
	var plate: Image = _image
	plate.blend_rect(_make_armilla(frame), Rect2i(0, 0, SIZE, SIZE), Vector2i.ZERO)
	_image = plate
	return _image


## Emisor del nivel 3: en reposo vacío; al generar, el núcleo crece por encima de los anillos y en el
## frame 3 destella todo el cristal de la esfera.
func _make_level3_emitter(_idle_frame: int, fire_frame: int) -> Image:
	_new_image(SIZE)
	if fire_frame < 0:
		return _image
	var core: float = FIRE_CORE[fire_frame] + 0.4
	if fire_frame == FLASH_FRAME:
		_fill_circle(CENTER, LEVEL3_SPHERE_RADIUS - 3.0, VIOLET[3])
	_fill_circle(CENTER, core, VIOLET[2])
	_fill_circle(CENTER, maxf(core - 1.2, 0.5), WHITE)
	return _image


## Armilla: marco redondo grueso y fijo, sujeto por cuatro abrazaderas, y dentro, sobre un plato oscuro,
## tres anillos de plasma que giran alrededor de una esfera más pequeña.
func _make_armilla(step: int) -> Image:
	_new_image(SIZE)
	var flash: bool = false
	var core: float = 2.2
	_draw_armilla_frame(true)
	_draw_armilla_clamps(1.0)
	var turn: float = step * LEVEL3_RING_STEP
	var angles: Array[float] = []
	for ring: int in 3:
		angles.append(PI / 2.0 + ring * PI / 3.0 + turn)
	for ring: int in 3:
		_draw_atom_ring(angles[ring], ATOM_RING_SIZE.x, ATOM_RING_SIZE.y, false, flash)
	_draw_sphere(LEVEL3_SPHERE_RADIUS, 3, step * TAU / LEVEL3_SPIN_FRAMES, flash, core, WHITE, true)
	for ring: int in 3:
		_draw_atom_ring(angles[ring], ATOM_RING_SIZE.x, ATOM_RING_SIZE.y, true, flash)
	_put(13, 13, METAL[3])
	_close_outline()
	return _image


## Marco redondo de la Armilla (contorno, banda de metal con la luz arriba a la izquierda y junta
## oscura por dentro) y, con plate, el plato oscuro de dentro.
func _draw_armilla_frame(plate: bool) -> void:
	for y: int in SIZE:
		for x: int in SIZE:
			var offset: Vector2 = Vector2(x, y) - CENTER
			var distance: float = offset.length()
			if distance >= ARMILLA_RADIUS or (distance < 11.0 and not plate):
				continue
			if distance >= ARMILLA_RADIUS - 1.0 or (distance >= 11.0 and distance < 11.8):
				_put(x, y, OUTLINE)
			elif distance >= 11.8:
				_put(x, y, _metal_lit(_light(offset), distance >= 12.8))
			else:
				_put(x, y, METAL[0])


## Abrazaderas en las diagonales: collares de metal oscuro que rodean el marco de lado a lado sin
## salirse del círculo (la silueta sigue redonda), muerden 1 px del plato y cierran con dos cantos
## oscuros. Con grow < 1 son más estrechas y cortas (en la mejora crecen desde las puntas blancas de
## los giroscopios, y mientras son pequeñas son blancas).
func _draw_armilla_clamps(grow: float) -> void:
	var half_width: float = lerpf(1.0, 3.1, grow)
	var inner: float = lerpf(12.0, 10.0, grow)
	for i: int in 4:
		var diagonal: float = PI / 4.0 + i * PI / 2.0
		for y: int in SIZE:
			for x: int in SIZE:
				var offset: Vector2 = Vector2(x, y) - CENTER
				var local: Vector2 = offset.rotated(-diagonal)
				if local.x < inner or offset.length() >= ARMILLA_RADIUS or absf(local.y) > half_width:
					continue
				if absf(local.y) > half_width - 0.9 or local.x < inner + 0.9 or offset.length() >= ARMILLA_RADIUS - 1.0:
					_put(x, y, OUTLINE)
				else:
					_put(x, y, WHITE if grow < 0.35 else METAL[1])


## Distancia aproximada en píxeles al borde de una elipse de semiejes a y b (negativa dentro).
func _ellipse_distance(offset: Vector2, a: float, b: float) -> float:
	var f: float = sqrt(pow(offset.x / a, 2.0) + pow(offset.y / b, 2.0))
	var gradient: float = Vector2(offset.x / (a * a), offset.y / (b * b)).length() / maxf(f, 0.001)
	return (f - 1.0) / maxf(gradient, 0.001)


## Anillo de plasma elíptico de semiejes a y b girado angle, con contorno oscuro a los dos lados. Con
## front pinta solo la mitad de delante (y >= 0 en sus ejes), que pasa por encima de la esfera y es un
## tono más clara que la de atrás. Con bright, todo en el violeta más claro (destello).
func _draw_atom_ring(angle: float, a: float, b: float, front: bool, bright: bool) -> void:
	for y: int in SIZE:
		for x: int in SIZE:
			var offset: Vector2 = (Vector2(x, y) - CENTER).rotated(-angle)
			if (offset.y >= 0.0) != front:
				continue
			var distance: float = _ellipse_distance(offset, a, b)
			if distance >= 1.0 or distance < -ATOM_RING_WIDTH - 1.0:
				continue
			if distance >= 0.0 or distance < -ATOM_RING_WIDTH:
				_put(x, y, OUTLINE)
			elif bright:
				_put(x, y, VIOLET[3])
			else:
				var outer: bool = distance >= -ATOM_RING_WIDTH / 2.0
				_put(x, y, VIOLET[(3 if outer else 2) - (0 if front else 1)])


## Carga del nivel 3 (12x12): la Armilla en pequeño, un aro con dos luces blancas que giran 45° por
## frame y la bola con el núcleo blanco dentro.
func _make_level3_orb(frame: int) -> Image:
	_new_image(LEVEL3_ORB_SIZE)
	var center: Vector2 = Vector2(5.5, 5.5)
	var halo: Color = VIOLET[1]
	halo.a = 0.3
	_fill_circle(center, 5.4, halo)
	for y: int in LEVEL3_ORB_SIZE:
		for x: int in LEVEL3_ORB_SIZE:
			var distance: float = (Vector2(x, y) - center).length()
			if distance >= 4.0 and distance < 5.1:
				_put(x, y, VIOLET[2])
	for i: int in 2:
		var point: Vector2 = center + Vector2.from_angle(frame * PI / 4.0 + i * PI) * 4.5
		_fill_circle(point, 0.8, WHITE)
	_fill_circle(center, 2.3, VIOLET[1])
	_fill_circle(center, 1.5, VIOLET[2])
	_fill_circle(center, 0.8, WHITE)
	return _image


# --- Animaciones de mejora (una capa: el emisor no gira) ---
# Frames de 64x64 con la torreta en el centro para que quepan chispas y vapor. La base no se mueve:
# los "clac" bajan 1 px solo el emisor.

## Una animación de mejora (to_level 2: Orbitador → Cinturón; 3: Cinturón → nivel 3).
func _make_transform(to_level: int) -> Array[Image]:
	_sparks.clear()
	_steam.clear()
	_emitted.clear()
	_rng.seed = 5 + to_level
	var frames: Array[Image] = []
	var count: int = roundi(TRANSFORM_DURATION * TRANSFORM_FPS)
	for i: int in count:
		var t: float = float(i) / TRANSFORM_FPS
		frames.append(_transform_frame(to_level, t))
	# El primer frame es el nivel anterior en reposo y el último el nuevo en reposo.
	frames[0] = _framed(_rest(to_level - 1), 0)
	frames[count - 1] = _framed(_rest(to_level), 0)
	return frames


func _transform_frame(to_level: int, t: float) -> Image:
	var base: Image = _fusion_transform_base(t) if to_level == 2 else _level3_transform_base(t)
	var emitter: Image = _fusion_transform_emitter(t) if to_level == 2 else _level3_transform_emitter(t)
	var clacs: Array[float] = [0.56, 1.16]
	if to_level == 3:
		clacs = [0.56, 1.44]
	var dy: int = 0
	for clac: float in clacs:
		if t >= clac and t < clac + 0.08:
			dy = 1
	var image: Image = _framed(base, 0)
	image.blend_rect(emitter, Rect2i(0, 0, SIZE, SIZE), Vector2i(TRANSFORM_OFFSET, TRANSFORM_OFFSET + dy))
	_transform_effects(to_level, t)
	_draw_effects(image, t)
	return image


## Torreta de un nivel en reposo (base y primer frame del emisor).
func _rest(level: int) -> Image:
	var saved_level: int = _level
	var saved_major: bool = _major
	_level = level
	_major = level >= 2
	var image: Image = _make_base()
	image.blend_rect(_make_emitter(0, -1), Rect2i(0, 0, SIZE, SIZE), Vector2i.ZERO)
	_level = saved_level
	_major = saved_major
	return image


func _framed(image: Image, dy: int) -> Image:
	var out: Image = Image.create(TRANSFORM_FRAME, TRANSFORM_FRAME, false, Image.FORMAT_RGBA8)
	out.blend_rect(image, Rect2i(0, 0, SIZE, SIZE), Vector2i(TRANSFORM_OFFSET, TRANSFORM_OFFSET + dy))
	return out


func _smooth(from: float, to: float, t: float) -> float:
	return smoothstep(from, to, t)


## Base del Orbitador con los primeros lit tramos del aro discontinuo del Cinturón encendidos (en el
## sentido de las agujas del reloj desde arriba) y, con corners, las luces grandes de las esquinas.
func _transform_base(lit: int, corners: bool) -> Image:
	_level = 1
	_major = false
	var base: Image = _make_base()
	for y: int in SIZE:
		for x: int in SIZE:
			var offset: Vector2 = Vector2(x, y) - CENTER
			var distance: float = offset.length()
			if distance < 9.6 or distance >= 10.6 or base.get_pixel(x, y).is_equal_approx(OUTLINE):
				continue
			var segment: float = fposmod(offset.angle() / TAU * 8.0 + 0.5, 1.0)
			var index: int = posmod(floori(fposmod(offset.angle() + PI / 2.0, TAU) / TAU * 8.0 + 0.5), 8)
			if segment > 0.2 and index < lit:
				base.set_pixel(x, y, VIOLET[1] if offset.x + offset.y < 0.0 else VIOLET[0])
	if corners:
		for corner: Vector2i in [Vector2i(6, 6), Vector2i(25, 6), Vector2i(6, 25), Vector2i(25, 25)]:
			base.set_pixel(corner.x, corner.y, VIOLET[2])
			base.set_pixel(corner.x + 1, corner.y, VIOLET[1])
			base.set_pixel(corner.x, corner.y + 1, VIOLET[1])
			base.set_pixel(corner.x + 1, corner.y + 1, VIOLET[0])
	return base


## Esfera de contención con todas sus medidas como parámetros (la de _make_emitter y la del nivel 3).
func _draw_sphere(ring_radius: float, arms: int, spin: float, flash: bool, core_radius: float, center: Color, outlined: bool) -> void:
	var glass_radius: float = ring_radius - 3.0
	for y: int in SIZE:
		for x: int in SIZE:
			var offset: Vector2 = Vector2(x, y) - CENTER
			var distance: float = offset.length()
			if distance >= ring_radius + (1.0 if outlined else 0.0):
				continue
			if distance >= ring_radius:
				_put(x, y, OUTLINE)
			elif distance >= ring_radius - 2.0:
				_put(x, y, _metal_lit(_light(offset), distance >= ring_radius - 1.0))
			elif distance >= glass_radius:
				_put(x, y, OUTLINE)
			else:
				_put(x, y, _plasma_color(offset, distance, arms, spin, flash))
	_fill_circle(CENTER, core_radius, VIOLET[2])
	_fill_circle(CENTER, maxf(core_radius - 1.2, 0.5), center)


## Dos aros de giroscopio con los semiejes y el giro como parámetros (los del Cinturón son 14,2 x 6).
func _draw_gimbals_shaped(a: float, b: float, turn: float, violet: bool, tips: bool) -> void:
	for ring: int in 2:
		var angle: float = PI / 4.0 + ring * PI / 2.0 + turn
		for y: int in SIZE:
			for x: int in SIZE:
				var offset: Vector2 = (Vector2(x, y) - CENTER).rotated(-angle)
				var value: float = pow(offset.x / a, 2.0) + pow(offset.y / b, 2.0)
				if value < 0.72 or value >= 1.0:
					continue
				if value >= 0.86 and violet:
					_put(x, y, VIOLET[2] if offset.y < 0.0 else VIOLET[1])
				else:
					_put(x, y, METAL[2] if offset.y < 0.0 else METAL[1])
		if tips:
			for side: float in [-1.0, 1.0]:
				_fill_circle(CENTER + Vector2((a - 1.2) * side, 0.0).rotated(angle), 1.0, WHITE)


# Orbitador → Cinturón. Tiempos (s): 0,12 se apagan las luces de las abrazaderas; 0,16-0,52 las
# abrazaderas se meten por debajo del aro; 0,56 "clac" con chispas; 0,68-1,16 el aro suelta su capa
# de fuera, que se desdobla en los dos aros de giroscopio (de círculo de radio 10 a elipses de
# 14,2 x 6) mientras la esfera se encoge de 10 a 8,6; 0,9-2,28 los aros dan un cuarto de vuelta
# frenando; 1,16 "clac" con vapor en las puntas, que se encienden; 1,28-1,76 el aro discontinuo de la
# placa se enciende tramo a tramo; 1,8 las esquinas; 1,84 destello y el remolino pasa de 2 a 3 brazos
# y el núcleo crece.

func _fusion_transform_base(t: float) -> Image:
	var lit: int = clampi(floori((t - 1.28) / 0.06) + 1, 0, 8) if t >= 1.28 else 0
	return _transform_base(lit, t >= 1.8)


func _fusion_transform_emitter(t: float) -> Image:
	_new_image(SIZE)
	var spin: float = 3.0 * TAU * t / TRANSFORM_DURATION
	var retract: float = _smooth(0.16, 0.52, t)
	var split: float = _smooth(0.68, 1.16, t)
	var ring_radius: float = lerpf(10.0, 8.6, split)
	if split > 0.0:
		var turn: float = PI / 2.0 * _smooth(0.9, 2.28, t)
		_draw_gimbals_shaped(lerpf(10.0, 14.2, split), lerpf(10.0, 6.0, split), turn, split >= 0.85, t >= 1.16)
	var arms: int = 3 if t >= 1.88 else 2
	var core: float = lerpf(1.6, 2.2, _smooth(1.84, 2.0, t))
	_draw_sphere(ring_radius, arms, spin, t >= 1.84 and t < 1.92, core, VIOLET[3], false)
	if split < 0.5:
		_put(12, 11, METAL[3])
		_put(11, 12, METAL[2])
	else:
		_put(12, 12, METAL[3])
	if retract < 1.0:
		_draw_clamps_retracting(10.0, retract, t < 0.12)
	_close_outline()
	return _image


## Abrazaderas del Orbitador metiéndose por debajo del aro: bajan hacia el centro y lo que queda
## dentro del borde del aro (que sube con amount) no se pinta.
func _draw_clamps_retracting(ring_radius: float, amount: float, lit: bool) -> void:
	var shift: float = 2.4 * amount
	var clip: float = lerpf(ring_radius - 3.0, ring_radius + 0.2, amount)
	var clamps: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var saved: Image = _image
	_image = clamps
	for i: int in 3:
		var direction: Vector2 = Vector2.from_angle(-PI / 2.0 + i * TAU / 3.0)
		for step: float in [ring_radius - 1.0, ring_radius, ring_radius + 1.0]:
			_fill_circle(CENTER + direction * (step - shift), 1.1, METAL[2] if direction.x + direction.y < 0.0 else METAL[1])
		_fill_circle(CENTER + direction * (ring_radius + 1.6 - shift), 0.7, VIOLET[2] if lit else VIOLET[0])
	_image = saved
	for y: int in SIZE:
		for x: int in SIZE:
			if clamps.get_pixel(x, y).a > 0.0 and (Vector2(x, y) - CENTER).length() >= clip:
				_put(x, y, clamps.get_pixel(x, y))


# Cinturón → nivel 3 (Armilla). Tiempos (s): 0,08-0,56 los dos aros de giroscopio se abren hasta ser
# círculos de radio 14,3 y se juntan; 0,56 "clac" con chispas: son el marco redondo; 0,64-1,0 sus
# cuatro puntas blancas crecen hasta ser las abrazaderas; 0,64-1,0 se apagan uno a uno los tramos del
# aro discontinuo y luego las esquinas; 1,04-1,44 el plato se cierra como un iris desde el marco
# mientras la esfera se encoge de 8,6 a 6,4; 1,44 "clac" con vapor en las abrazaderas; 1,56-1,96
# salen de la esfera los tres anillos de energía, primero blancos, girando hasta su sitio; 1,96 el
# núcleo se pone blanco.

func _level3_transform_base(t: float) -> Image:
	var lit: int = 8 - (clampi(floori((t - 0.64) / 0.045) + 1, 0, 8) if t >= 0.64 else 0)
	var base: Image = _transform_base(lit, t < 1.04)
	if t >= 0.56:
		for y: int in SIZE:
			for x: int in SIZE:
				if (Vector2(x, y) - CENTER).length() >= ARMILLA_RADIUS:
					base.set_pixel(x, y, Color(0, 0, 0, 0))
	return base


func _level3_transform_emitter(t: float) -> Image:
	_new_image(SIZE)
	var spin: float = 2.0 * TAU * t / TRANSFORM_DURATION
	var iris: float = _smooth(1.04, 1.44, t)
	var sphere_radius: float = lerpf(8.6, LEVEL3_SPHERE_RADIUS, iris)
	if t < 0.56:
		var open: float = _smooth(0.08, 0.56, t)
		_draw_gimbals_shaped(lerpf(14.2, 14.3, open), lerpf(6.0, 14.3, open), 0.0, true, true)
	else:
		_draw_armilla_frame(false)
		if iris > 0.0:
			var inner: float = lerpf(11.0, sphere_radius, iris)
			for y: int in SIZE:
				for x: int in SIZE:
					var distance: float = (Vector2(x, y) - CENTER).length()
					if distance >= inner and distance < 11.0:
						_put(x, y, OUTLINE if distance < inner + 0.8 and iris < 1.0 else METAL[0])
		_draw_armilla_clamps(_smooth(0.64, 1.0, t))
	var rings: float = _smooth(1.56, 1.96, t)
	var angles: Array[float] = []
	for ring: int in 3:
		angles.append(PI / 2.0 + ring * PI / 3.0 - PI / 3.0 * (1.0 - rings))
	var a: float = lerpf(LEVEL3_SPHERE_RADIUS, ATOM_RING_SIZE.x, rings)
	var b: float = lerpf(2.0, ATOM_RING_SIZE.y, rings)
	if rings > 0.0:
		for ring: int in 3:
			_draw_atom_ring(angles[ring], a, b, false, rings < 0.15)
	_draw_sphere(sphere_radius, 3, spin, false, 2.2, WHITE if t >= 1.96 else VIOLET[3], iris > 0.0)
	if rings > 0.0:
		for ring: int in 3:
			_draw_atom_ring(angles[ring], a, b, true, rings < 0.15)
	if iris >= 0.5:
		_put(13, 13, METAL[3])
	else:
		_put(12, 12, METAL[3])
	_close_outline()
	return _image


func _transform_effects(to_level: int, t: float) -> void:
	var center: Vector2 = Vector2(TRANSFORM_OFFSET, TRANSFORM_OFFSET) + CENTER
	if to_level == 2:
		if t >= 0.56:
			var points: Array[Vector2] = []
			for i: int in 3:
				points.append(center + Vector2.from_angle(-PI / 2.0 + i * TAU / 3.0) * 10.5)
			_emit("clamps", points, 20.0, t)
		if t >= 1.16 and not _emitted.has("tips"):
			_emitted.append("tips")
			var turn: float = PI / 2.0 * _smooth(0.9, 2.28, 1.16)
			for i: int in 4:
				var direction: Vector2 = Vector2.from_angle(PI / 4.0 + i * PI / 2.0 + turn)
				_steam.append({"pos": center + direction * 13.0, "vel": direction * 10.0 + Vector2(0, -5), "born": t})
	else:
		if t >= 0.56:
			var points: Array[Vector2] = []
			for i: int in 8:
				points.append(center + Vector2.from_angle(i * PI / 4.0) * 14.0)
			_emit("frame", points, 18.0, t)
		if t >= 1.44 and not _emitted.has("clamps"):
			_emitted.append("clamps")
			for i: int in 4:
				var direction: Vector2 = Vector2.from_angle(PI / 4.0 + i * PI / 2.0)
				for k: int in 2:
					_steam.append({"pos": center + direction * 14.0, "vel": direction * (10.0 + k * 6.0) + Vector2(0, -4 - k * 3), "born": t + k * 0.03})


func _draw_effects(image: Image, t: float) -> void:
	for spark: Dictionary in _sparks:
		var age: float = t - float(spark["born"])
		if age >= 0.0 and age <= SPARK_LIFE:
			var pos: Vector2 = (spark["pos"] as Vector2) + (spark["vel"] as Vector2) * age
			var x: int = roundi(pos.x)
			var y: int = roundi(pos.y)
			if x >= 0 and y >= 0 and x < TRANSFORM_FRAME and y < TRANSFORM_FRAME:
				image.set_pixel(x, y, WHITE if age < 0.12 else VIOLET[2])
	for puff: Dictionary in _steam:
		var age: float = t - float(puff["born"])
		if age >= 0.0 and age < STEAM_LIFE:
			var color: Color = STEAM_COLOR
			color.a *= 1.0 - age / STEAM_LIFE
			var pos: Vector2 = (puff["pos"] as Vector2) + (puff["vel"] as Vector2) * age
			var radius: float = 1.0 + age * 6.0
			for y: int in range(floori(pos.y - radius), ceili(pos.y + radius) + 1):
				for x: int in range(floori(pos.x - radius), ceili(pos.x + radius) + 1):
					if x >= 0 and y >= 0 and x < TRANSFORM_FRAME and y < TRANSFORM_FRAME and Vector2(x, y).distance_to(pos) <= radius:
						image.set_pixel(x, y, image.get_pixel(x, y).blend(color))


## Chispas que salen en todas direcciones desde cada punto (una sola vez por clave).
func _emit(key: String, points: Array[Vector2], speed: float, t: float) -> void:
	if _emitted.has(key):
		return
	_emitted.append(key)
	for point: Vector2 in points:
		for i: int in 3:
			var velocity: Vector2 = Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.4, 1.0) * speed
			_sparks.append({"pos": point, "vel": velocity, "born": t})


# --- Utilidades ---

func _put(x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < _image.get_width() and y < _image.get_height():
		_image.set_pixel(x, y, color)


## Pinta un trozo de plantilla desde (x, y) hacia la derecha; "." no pinta nada.
func _paint_row(x: int, y: int, row: String) -> void:
	for i: int in row.length():
		var symbol: String = row[i]
		if symbol != ".":
			_put(x + i, y, _color(symbol))


func _color(symbol: String) -> Color:
	match symbol:
		"O":
			return OUTLINE
		"1", "2", "3", "4":
			return METAL[int(symbol) - 1]
		"a":
			return VIOLET[0]
		"b":
			return VIOLET[1]
		"c":
			return VIOLET[2]
	push_error("Carácter de plantilla desconocido: %s" % symbol)
	return Color.MAGENTA


func _fill_circle(center: Vector2, radius: float, color: Color) -> void:
	for y: int in range(floori(center.y - radius), ceili(center.y + radius) + 1):
		for x: int in range(floori(center.x - radius), ceili(center.x + radius) + 1):
			if (Vector2(x, y) - center).length_squared() <= radius * radius:
				_put(x, y, color)


## Pinta de contorno los píxeles vacíos que tocan (en cruz) a uno opaco que no sea ya contorno.
func _close_outline() -> void:
	var source: Image = _image.duplicate()
	var width: int = _image.get_width()
	var height: int = _image.get_height()
	for y: int in height:
		for x: int in width:
			if source.get_pixel(x, y).a > 0.0:
				continue
			for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var neighbor: Vector2i = Vector2i(x, y) + offset
				if neighbor.x < 0 or neighbor.y < 0 or neighbor.x >= width or neighbor.y >= height:
					continue
				var color: Color = source.get_pixel(neighbor.x, neighbor.y)
				if color.a > 0.0 and not color.is_equal_approx(OUTLINE):
					_image.set_pixel(x, y, OUTLINE)
					break
