extends SceneTree
## Genera los sprites de la Damper: una nave acorazada de 32x32 mirando hacia arriba, con cuatro planchas de metal
## alrededor de un núcleo rojo y dos motores. También el icono de stat del tope de daño por golpe.
##
## Uso: godot --headless --path . -s scripts/tools/make_damper.gd
## Con `-- --preview=<carpeta>` solo escribe los PNG en esa carpeta (para enseñar el boceto).
##
## Plantillas de texto de la mitad izquierda (un carácter por píxel); la derecha es su espejo en sombra, con la
## paleta y las llamas de las naves base (make_base_ships.gd). Cada pieza lleva su contorno de 1 px. Los
## FRAME_COUNT frames solo cambian la llama de los motores.
##
## Escribe assets/sprites/enemies/damper/damper_<frame>.png, resources/sprite_frames/damper.tres y
## assets/ui/stat_icons/max_hit.png.

const SPRITE_DIR: String = "res://assets/sprites/enemies/damper/"
const FRAMES_PATH: String = "res://resources/sprite_frames/damper.tres"
const ICON_DIR: String = "res://assets/ui/stat_icons/"
const SIZE: int = 32
const FRAME_COUNT: int = 3
const ANIMATION_SPEED: float = 8.0
const ANIMATIONS: Array[String] = ["down", "left", "right", "up"]

const PALETTE: Dictionary[String, Color] = {
	"O": Color("#0a0810"),
	"K": Color("#140c1e"),
	"D": Color("#221632"),
	"M": Color("#462c62"),
	"H": Color("#785096"),
	"g": Color("#2a0a1a"),
	"G": Color("#561428"),
	"B": Color("#8a2238"),
	"b": Color("#c0384e"),
	"r": Color("#f0323c"),
	"o": Color("#ff8c5a"),
	"y": Color("#ffdc78"),
	"W": Color("#fff4dc"),
	"n": Color("#2c303e"),
	"m": Color("#545c6e"),
	"s": Color("#8c96aa"),
	"w": Color("#d2dceb"),
}

# Tono de cada cara del lado izquierdo en el lado derecho, en sombra
const SHADE_SWAP: Dictionary[String, String] = {"H": "M", "M": "D", "D": "K", "b": "B", "B": "G", "G": "g", "w": "s", "s": "m", "m": "n"}

# Llama de cada motor en cada frame, desde la tobera hacia atrás
const FLAMES: Array[String] = ["yor", "yyor", "yo"]
const ENGINE_COLUMNS: Array[int] = [8, 9]
const ENGINE_Y: int = 26

const HULL_Y: int = 3
const HULL: Array[String] = [
	"..............Bb",
	".............GBb",
	"............GGBb",
	"..........MMMGBb",
	".........HMMMGBB",
	"........HMMDDKGB",
	".......HMMDDDKGB",
	"......HMMDDDKKnn",
	"......HMDDDKKnms",
	".....HMMDDKKnmGB",
	".....HMDDDKKnsGB",
	".....gGGGGGgmsBr",
	".....gGGGGGgmsBy",
	".....HMDDDKKnsGB",
	".....HMMDDKKnmGB",
	"......HMDDDKKnms",
	"......HMMDDDKKnn",
	".......HMMDDDKGB",
	".......HHMMDDKGB",
	".......HMMMMMKGB",
	".......MMDDDDKGB",
	".......nmm....GB",
	".......mss......",
]

const FRONT_PLATE_Y: int = 3
const FRONT_PLATE: Array[String] = [
	".........wwww...",
	".......wwsssm...",
	"......wsssssm...",
	".....wssssssm...",
	"....wsssssssm...",
	"...wssssssssm...",
	"..wsssssssmmn...",
	"..wssssssm......",
	"..wBBBBBBm......",
	"..wssssssm......",
	"..mmmmmmmn......",
]

const BACK_PLATE_Y: int = 15
const BACK_PLATE: Array[String] = [
	"..wwwwwwwm......",
	"..wssssssm......",
	"..wBBBBBBm......",
	"..wssssssm......",
	"..wsssssssssm...",
	"...wssssssssm...",
	"....wsssssssm...",
	".....wssssssm...",
	"......mmmmmmn...",
]

# Icono de stat: un proyectil rojo parado en seco por una plancha
const ICON_PALETTE: Dictionary[String, Color] = {
	"O": Color("#0c0e16"),
	"R": Color("#961432"),
	"r": Color("#ff3c5a"),
	"p": Color("#ffaabe"),
	"s": Color("#96a2b6"),
	"w": Color("#d2dceb"),
}
const ICON: Array[String] = [
	"....OOO.",
	"...OwssO",
	"OO.OwssO",
	"rrpOwssO",
	"RRrOwssO",
	"OO.OwssO",
	"...OwssO",
	"....OOO.",
]

var _image: Image


func _initialize() -> void:
	var preview_dir: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--preview="):
			preview_dir = arg.get_slice("=", 1)
	var folder: String = preview_dir if preview_dir != "" else ProjectSettings.globalize_path(SPRITE_DIR)
	var icon_folder: String = preview_dir if preview_dir != "" else ProjectSettings.globalize_path(ICON_DIR)
	DirAccess.make_dir_recursive_absolute(folder)
	var error: Error = _draw_icon().save_png(icon_folder.path_join("max_hit.png"))
	var paths: Array[String] = []
	for frame: int in FRAME_COUNT:
		if error != OK:
			break
		var file: String = "damper_%d.png" % frame
		error = _draw(frame).save_png(folder.path_join(file))
		print("Guardado %s (error %d)" % [folder.path_join(file), error])
		paths.append(SPRITE_DIR + file)
	if error == OK and preview_dir == "":
		error = _write_frames(FRAMES_PATH, paths)
	quit(error)


# --- Dibujo -------------------------------------------------------------------------------

func _draw(frame: int) -> Image:
	_image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	_draw_piece(HULL, HULL_Y)
	_draw_piece(FRONT_PLATE, FRONT_PLATE_Y)
	_draw_piece(BACK_PLATE, BACK_PLATE_Y)
	var flame: String = FLAMES[frame]
	for x: int in ENGINE_COLUMNS:
		for i: int in flame.length():
			_image.set_pixel(x, ENGINE_Y + i, PALETTE[flame[i]])
			_image.set_pixel(SIZE - 1 - x, ENGINE_Y + i, PALETTE[flame[i]])
	return _image


# Pinta la plantilla y su espejo encima de lo que haya, con un contorno de 1 px.
func _draw_piece(rows: Array[String], top: int) -> void:
	var layer: Image = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	for y: int in rows.size():
		for x: int in rows[y].length():
			var key: String = rows[y][x]
			if key != ".":
				layer.set_pixel(x, top + y, PALETTE[key])
				layer.set_pixel(SIZE - 1 - x, top + y, PALETTE[SHADE_SWAP.get(key, key)])
	for y: int in SIZE:
		for x: int in SIZE:
			if layer.get_pixel(x, y).a > 0.0:
				_image.set_pixel(x, y, layer.get_pixel(x, y))
				continue
			for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var neighbor: Vector2i = Vector2i(x, y) + offset
				if Rect2i(0, 0, SIZE, SIZE).has_point(neighbor) and layer.get_pixelv(neighbor).a > 0.0:
					_image.set_pixel(x, y, PALETTE["O"])
					break


func _draw_icon() -> Image:
	var icon: Image = Image.create(ICON.size(), ICON.size(), false, Image.FORMAT_RGBA8)
	for y: int in ICON.size():
		for x: int in ICON[y].length():
			if ICON[y][x] != ".":
				icon.set_pixel(x, y, ICON_PALETTE[ICON[y][x]])
	return icon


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
