extends SceneTree
## Genera los sprites de la Shell: una nave fina de 32x32 mirando hacia arriba dentro de dos medias
## conchas de metal (valvas) que la abrazan, y el icono de blindaje de la ficha.
##
## Uso: godot --headless --path . -s scripts/tools/make_shell.gd
## Con `-- --preview=<carpeta>` solo escribe los PNG en esa carpeta (para enseñar el boceto).
##
## Es una figura calculada, como la Payload (make_saboteadora.gd), con la paleta y la luz desde la
## izquierda de las naves base (make_base_ships.gd). Los FRAME_COUNT frames solo cambian la llama.
##
## Escribe assets/sprites/enemies/shell/shell_<frame>.png, resources/sprite_frames/shell.tres y
## assets/ui/stat_icons/armor.png.

const SPRITE_DIR: String = "res://assets/sprites/enemies/shell/"
const FRAMES_PATH: String = "res://resources/sprite_frames/shell.tres"
const ICON_PATH: String = "res://assets/ui/stat_icons/armor.png"
const SIZE: int = 32
const FRAME_COUNT: int = 3
const ANIMATION_SPEED: float = 8.0
const ANIMATIONS: Array[String] = ["down", "left", "right", "up"]

const OUTLINE: Color = Color("#0a0810")
const HULL: Array[Color] = [Color("#140c1e"), Color("#221632"), Color("#462c62"), Color("#785096"), Color("#a882c8")]
const RED: Array[Color] = [Color("#2a0a1a"), Color("#561428"), Color("#8a2238"), Color("#c0384e")]
const LIGHT: Color = Color("#f0323c")
const METAL: Array[Color] = [Color("#2c303e"), Color("#545c6e"), Color("#8c96aa"), Color("#d2dceb")]
const FLAME: Array[Color] = [Color("#fff4dc"), Color("#ffdc78"), Color("#ff8c5a"), Color("#f0323c")]
# Llama de cada frame (índices de FLAME), desde la tobera hacia atrás: los lados y el centro del chorro
const SIDE_FLAMES: Array[Array] = [[1, 2, 3], [1, 1, 2, 3], [1, 2]]
const CORE_FLAMES: Array[Array] = [[0, 1, 2, 3], [0, 1, 1, 2, 3], [0, 1, 2]]

# Valvas: elipse de fuera menos elipse de dentro (semiejes), abiertas delante (VALVE_SLIT px desde el
# eje) y detrás (VALVE_END), con dos juntas
const VALVE_CENTER_Y: float = 14.0
const VALVE_OUTER: Vector2 = Vector2(14.0, 12.5)
const VALVE_INNER: Vector2 = Vector2(8.6, 10.0)
const VALVE_INNER_DROP: float = 1.5
const VALVE_SLIT: float = 2.0
const VALVE_END: int = 24
const VALVE_JOINTS: Array[int] = [9, 18]

# Icono de blindaje: escudo de metal con la luz a la izquierda (índices de METAL; O = contorno)
const ICON: Array[String] = [
	".OOOOOO.",
	"O332211O",
	"O322211O",
	"O322211O",
	"O322211O",
	".O3221O.",
	"..O21O..",
	"...OO...",
]
const ICON_OUTLINE: Color = Color("#0c0e16")

var _image: Image


func _initialize() -> void:
	var preview_dir: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--preview="):
			preview_dir = arg.get_slice("=", 1)
	var folder: String = preview_dir if preview_dir != "" else ProjectSettings.globalize_path(SPRITE_DIR)
	DirAccess.make_dir_recursive_absolute(folder)
	var error: Error = OK
	var paths: Array[String] = []
	for frame: int in FRAME_COUNT:
		var file: String = "shell_%d.png" % frame
		error = _draw(frame).save_png(folder.path_join(file))
		print("Guardado %s (error %d)" % [folder.path_join(file), error])
		if error != OK:
			quit(error)
			return
		paths.append(SPRITE_DIR + file)
	var icon_path: String = preview_dir.path_join("armor.png") if preview_dir != "" else ProjectSettings.globalize_path(ICON_PATH)
	error = _draw_icon().save_png(icon_path)
	if preview_dir == "" and error == OK:
		error = _write_frames(FRAMES_PATH, paths)
	quit(error)


# --- Dibujo -------------------------------------------------------------------------------

func _draw(frame: int) -> Image:
	_image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	_draw_ship()
	_outline()
	_draw_valves()
	_outline()
	_draw_flame(14, SIDE_FLAMES[frame])
	_draw_flame(15, CORE_FLAMES[frame])
	return _image


func _draw_ship() -> void:
	# Brazos que sujetan las valvas
	_rect_pair(Rect2i(7, 11, 6, 2), METAL[1], METAL[0])
	_rect_pair(Rect2i(7, 18, 6, 2), METAL[1], METAL[0])
	# Casco fino con el borde claro, la columna granate, la cabina roja y la tobera
	_poly_pair(PackedVector2Array([Vector2(16, 5), Vector2(15, 5), Vector2(12, 11), Vector2(11, 17), Vector2(11, 23), Vector2(13, 25), Vector2(16, 25)]), HULL[2], HULL[1])
	for point: Vector2i in Geometry2D.bresenham_line(Vector2i(14, 7), Vector2i(11, 16)):
		_pixel_pair(point.x, point.y, HULL[4], HULL[3])
	_rect_pair(Rect2i(15, 13, 1, 11), RED[2], RED[1])
	_rect_pair(Rect2i(15, 8, 1, 3), LIGHT, LIGHT)
	_rect_pair(Rect2i(13, 25, 3, 2), METAL[1], METAL[0])


func _draw_valves() -> void:
	for y: int in VALVE_END + 1:
		for x: int in SIZE / 2:
			var offset: Vector2 = Vector2(SIZE / 2.0 - 0.5 - x, y - VALVE_CENTER_Y)
			var outer: float = (offset / VALVE_OUTER).length()
			var inner: float = ((offset - Vector2(0, VALVE_INNER_DROP)) / VALVE_INNER).length()
			if outer > 1.0 or inner < 1.0 or offset.x < VALVE_SLIT:
				continue
			if y in VALVE_JOINTS:
				_pixel_pair(x, y, OUTLINE, OUTLINE)
			elif outer > 0.88:
				_pixel_pair(x, y, METAL[3], METAL[2])
			elif inner < 1.16:
				_pixel_pair(x, y, METAL[1], METAL[0])
			else:
				_pixel_pair(x, y, METAL[2], METAL[1])


func _draw_flame(x: int, flame: Array) -> void:
	for i: int in flame.size():
		_pixel_pair(x, 27 + i, FLAME[flame[i]], FLAME[flame[i]])


func _draw_icon() -> Image:
	var icon: Image = Image.create(ICON.size(), ICON.size(), false, Image.FORMAT_RGBA8)
	for y: int in ICON.size():
		for x: int in ICON.size():
			var symbol: String = ICON[y][x]
			if symbol != ".":
				icon.set_pixel(x, y, ICON_OUTLINE if symbol == "O" else METAL[symbol.to_int()])
	return icon


# --- Primitivas ---------------------------------------------------------------------------

# Píxel del lado izquierdo y su espejo en sombra.
func _pixel_pair(x: int, y: int, lit: Color, shade: Color) -> void:
	if x >= 0 and y >= 0 and x < SIZE and y < SIZE:
		_image.set_pixel(x, y, lit)
		_image.set_pixel(SIZE - 1 - x, y, shade)


func _rect_pair(rect: Rect2i, lit: Color, shade: Color) -> void:
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			_pixel_pair(x, y, lit, shade)


# Polígono del lado izquierdo y su espejo en sombra.
func _poly_pair(points: PackedVector2Array, lit: Color, shade: Color) -> void:
	for y: int in SIZE:
		for x: int in SIZE / 2:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				_pixel_pair(x, y, lit, shade)


# Contorno de 1 px alrededor de todo lo pintado (las llamas se pintan después, sin contorno).
func _outline() -> void:
	var source: Image = _image.duplicate()
	for y: int in SIZE:
		for x: int in SIZE:
			if source.get_pixel(x, y).a > 0.0:
				continue
			for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var neighbor: Vector2i = Vector2i(x, y) + offset
				if Rect2i(0, 0, SIZE, SIZE).has_point(neighbor) and source.get_pixelv(neighbor).a > 0.0:
					_image.set_pixel(x, y, OUTLINE)
					break


# --- SpriteFrames -------------------------------------------------------------------------

# Ids de ext_resource de las texturas: los que ya tenía el archivo (para no cambiarlos) o "<n>_f".
func _texture_ids(path: String, textures: Array[String]) -> PackedStringArray:
	var old_ids: Dictionary[String, String] = {}
	if FileAccess.file_exists(path):
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if line.begins_with("[ext_resource"):
				old_ids[line.get_slice("path=\"", 1).get_slice("\"", 0)] = line.get_slice(" id=\"", 1).get_slice("\"", 0)
	var ids: PackedStringArray = []
	for i: int in textures.size():
		ids.append(old_ids.get(textures[i], "%d_f" % (i + 1)))
	return ids


# SpriteFrames con las cuatro animaciones (el giro lo hace Enemy), escrito como el resto de enemigos.
func _write_frames(path: String, textures: Array[String]) -> Error:
	var ids: PackedStringArray = _texture_ids(path, textures)
	var lines: PackedStringArray = ["[gd_resource type=\"SpriteFrames\" format=3]", ""]
	for i: int in textures.size():
		lines.append("[ext_resource type=\"Texture2D\" path=\"%s\" id=\"%s\"]" % [textures[i], ids[i]])
	lines.append("")
	var frames: PackedStringArray = []
	for i: int in textures.size():
		frames.append("{\n\"duration\": 1.0,\n\"texture\": ExtResource(\"%s\")\n}" % ids[i])
	var animations: PackedStringArray = []
	for animation: String in ANIMATIONS:
		animations.append("{\n\"frames\": [%s],\n\"loop\": true,\n\"name\": &\"%s\",\n\"speed\": %.1f\n}" % [", ".join(frames), animation, ANIMATION_SPEED])
	lines.append("[resource]")
	lines.append("animations = [%s]" % ", ".join(animations))
	lines.append("")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string("\n".join(lines))
	file.close()
	print("Guardado %s" % path)
	return OK
