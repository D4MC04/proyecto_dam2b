extends Node
## Vista previa del ticket fondos-variantes en un nivel: las teclas 1, 2 y 3 cambian el fondo
## (nebulosa y planeta gigante) entre las 3 paletas. Se lanza con argumentos de DevLaunch (--level=N).

const FOLDER: String = "res://scripts/dev_preview/fondos/"
const VARIANTS: Array[Dictionary] = [
	{"name": "1  TURQUESA", "nebula": FOLDER + "fondo_nebulosa_tall_turquesa.png", "planet": FOLDER + "planeta_gigante_turquesa.png"},
	{
		"name": "2  VIOLETA (actual)",
		"nebula": "res://assets/sprites/backgrounds/espacio/fondo_nebulosa_tall.png",
		"planet": "res://assets/sprites/backgrounds/espacio/planeta_gigante.png",
	},
	{"name": "3  GRANATE", "nebula": FOLDER + "fondo_nebulosa_tall_granate.png", "planet": FOLDER + "planeta_gigante_granate.png"},
]
const KEYS: Array[Key] = [KEY_1, KEY_2, KEY_3]

var _index: int = 1
var _textures: Dictionary = {}
var _timer: float = 0.0
var _label: Label = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 128
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(134, 520)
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


# Las teclas 1 a 3 eligen torreta en el nivel: este nodo va el último de la raíz para recibirlas antes.
func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var index: int = KEYS.find(key.physical_keycode)
	if index < 0:
		return
	get_viewport().set_input_as_handled()
	_index = index
	_apply()


# El nivel se crea (y se reinicia) después del cambio de escena: se vuelve a aplicar cada medio segundo.
func _process(delta: float) -> void:
	if get_index() != get_parent().get_child_count() - 1:
		get_parent().move_child(self, -1)
	_timer -= delta
	if _timer <= 0.0:
		_timer = 0.5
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
	for background: Node in scene.find_children("Background", "", true, false):
		var image: Sprite2D = background.get_node_or_null("Nebula/Image")
		if image != null:
			image.texture = _texture(variant["nebula"])
		var planet: Sprite2D = background.get_node_or_null("GiantPlanet")
		if planet != null:
			planet.texture = _texture(variant["planet"])
