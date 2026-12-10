extends Node
## Vista previa del ticket fondos-variantes: el juego normal (inicio, ranuras y oficina) y las
## teclas 1, 2 y 3 cambian el fondo del inicio y de la oficina entre las 3 paletas. La elegida se
## mantiene al pasar del inicio a la oficina, como en una sesión.

const FOLDER: String = "res://scripts/dev_preview/fondos/"
const OFFICE_PLANET_POS: Vector2 = Vector2(829, 141)
const VARIANTS: Array[Dictionary] = [
	{
		"name": "1  TURQUESA (actual) + gigante ámbar",
		"nebula": "res://assets/sprites/backgrounds/menu/menu_nebula.png",
		"vignette": "res://assets/sprites/backgrounds/menu/menu_vignette.png",
		"planet": "res://assets/sprites/backgrounds/menu/menu_planet.png",
		"start_pos": Vector2(794, 424),
	},
	{
		"name": "2  VIOLETA + gigante de hielo",
		"nebula": FOLDER + "menu_nebula_violeta.png",
		"vignette": FOLDER + "menu_vignette_violeta.png",
		"planet": FOLDER + "menu_planet_hielo.png",
		"start_pos": Vector2(137, 450),
	},
	{
		"name": "3  GRANATE + mundo rocoso",
		"nebula": FOLDER + "menu_nebula_granate.png",
		"vignette": FOLDER + "menu_vignette_granate.png",
		"planet": FOLDER + "menu_planet_rocoso.png",
		"start_pos": Vector2(848, 112),
	},
]
const KEYS: Array[Key] = [KEY_1, KEY_2, KEY_3]

var _index: int = 0
var _textures: Dictionary = {}
var _last_scene: Node = null
var _label: Label = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 128
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(6, 520)
	_label.add_theme_font_override(&"font", load("res://assets/fonts/Monogram.ttf"))
	_label.add_theme_font_size_override(&"font_size", 16)
	_label.add_theme_color_override(&"font_color", Color("#befaff"))
	_label.add_theme_color_override(&"font_outline_color", Color("#02060a"))
	_label.add_theme_constant_override(&"outline_size", 4)
	layer.add_child(_label)
	_open_start.call_deferred()


func _open_start() -> void:
	get_tree().current_scene = null
	get_tree().change_scene_to_file("res://scenes/StartScreen.tscn")


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var index: int = KEYS.find(key.keycode)
	if index < 0:
		return
	get_viewport().set_input_as_handled()
	_index = index
	_apply()


func _process(_delta: float) -> void:
	var scene: Node = get_tree().current_scene
	if scene != _last_scene and scene != null:
		_last_scene = scene
		_apply()


func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(path)))
	return _textures[path]


func _apply() -> void:
	var variant: Dictionary = VARIANTS[_index]
	_label.text = "FONDO %s   (teclas 1 2 3)" % variant["name"]
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	for nebula: Node in scene.find_children("Nebula", "Parallax2D", true, false):
		var image: Sprite2D = nebula.get_node_or_null("Image")
		if image != null:
			image.texture = _texture(variant["nebula"])
	var planet: Sprite2D = scene.find_child("RingedPlanet", true, false)
	if planet != null:
		planet.texture = _texture(variant["planet"])
		planet.position = variant["start_pos"] if scene.scene_file_path.ends_with("StartScreen.tscn") else OFFICE_PLANET_POS
	var vignette: Sprite2D = scene.find_child("Vignette", true, false)
	if vignette != null:
		vignette.texture = _texture(variant["vignette"])
