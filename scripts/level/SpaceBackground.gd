extends Node2D
class_name SpaceBackground
## Fondo de los mapas. Sin llamar a set_palette se queda con las texturas de la escena (Violeta).

## Por paleta, en el orden de BackgroundPalette.Palette (Turquesa, Violeta, Granate)
const NEBULAS: Array[Texture2D] = [
	preload("res://assets/sprites/backgrounds/espacio/fondo_nebulosa_tall_turquesa.png"),
	preload("res://assets/sprites/backgrounds/espacio/fondo_nebulosa_tall.png"),
	preload("res://assets/sprites/backgrounds/espacio/fondo_nebulosa_tall_granate.png"),
]
const PLANETS: Array[Texture2D] = [
	preload("res://assets/sprites/backgrounds/espacio/planeta_gigante_turquesa.png"),
	preload("res://assets/sprites/backgrounds/espacio/planeta_gigante.png"),
	preload("res://assets/sprites/backgrounds/espacio/planeta_gigante_granate.png"),
]

@onready var nebula_image: Sprite2D = $Nebula/Image
@onready var giant_planet: Sprite2D = $GiantPlanet


## Cambia la nebulosa y el planeta gigante; las estrellas y el cometa son iguales en todas.
func set_palette(palette: BackgroundPalette.Palette) -> void:
	nebula_image.texture = NEBULAS[palette]
	giant_planet.texture = PLANETS[palette]
