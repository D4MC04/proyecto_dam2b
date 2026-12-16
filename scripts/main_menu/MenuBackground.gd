extends Node2D
class_name MenuBackground
## Fondo del inicio y de la oficina: pone la nebulosa, el planeta y la viñeta de la paleta de la
## sesión (BackgroundPalette.session()). El planeta y la viñeta son nodos hermanos de la escena.

## Por paleta, en el orden de BackgroundPalette.Palette (Turquesa, Violeta, Granate)
const NEBULAS: Array[Texture2D] = [
	preload("res://assets/sprites/backgrounds/menu/menu_nebula.png"),
	preload("res://assets/sprites/backgrounds/menu/menu_nebula_violeta.png"),
	preload("res://assets/sprites/backgrounds/menu/menu_nebula_granate.png"),
]
const VIGNETTES: Array[Texture2D] = [
	preload("res://assets/sprites/backgrounds/menu/menu_vignette.png"),
	preload("res://assets/sprites/backgrounds/menu/menu_vignette_violeta.png"),
	preload("res://assets/sprites/backgrounds/menu/menu_vignette_granate.png"),
]
const PLANETS: Array[Texture2D] = [
	preload("res://assets/sprites/backgrounds/menu/menu_planet.png"),
	preload("res://assets/sprites/backgrounds/menu/menu_planet_hielo.png"),
	preload("res://assets/sprites/backgrounds/menu/menu_planet_rocoso.png"),
]
## En el inicio, cada planeta en su esquina a 24 px de los bordes, anillos incluidos
const START_PLANET_POSITIONS: Array[Vector2] = [Vector2(794, 424), Vector2(137, 450), Vector2(848, 112)]
## En la oficina, la esfera centrada en la ventana derecha (los anillos se salen bajo el marco)
const OFFICE_PLANET_POSITION: Vector2 = Vector2(829, 141)

@export var planet: Sprite2D
@export var vignette: Sprite2D
## En la oficina el planeta va en la ventana; en el inicio, donde diga su paleta.
@export var in_office: bool = false:
	set(value):
		in_office = value
		if is_node_ready():
			_place_planet()

@onready var nebula_image: Sprite2D = $Nebula/Image


func _ready() -> void:
	var palette: BackgroundPalette.Palette = BackgroundPalette.session()
	nebula_image.texture = NEBULAS[palette]
	if planet != null:
		planet.texture = PLANETS[palette]
	_place_planet()
	if vignette != null:
		vignette.texture = VIGNETTES[palette]


func _place_planet() -> void:
	if planet != null:
		planet.position = OFFICE_PLANET_POSITION if in_office else START_PLANET_POSITIONS[BackgroundPalette.session()]
