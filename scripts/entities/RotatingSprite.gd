class_name RotatingSprite
extends AnimatedSprite2D
## Sprite que gira (el cañón de las torretas, las naves con `rotate_sprite`). Lleva de material el shader
## de giro limpio (`smooth_rotation.gdshader`), puesto en su escena. Los efectos (holograma al construir,
## escaneo del Amplificador, curación, camuflaje) ponen su propio material encima y al acabar lo dejan en
## null: entonces se vuelve a poner el de giro.

var _rest_material: Material


func _ready() -> void:
	_rest_material = material


func _process(_delta: float) -> void:
	if material == null:
		material = _rest_material


## True si no lleva ningún efecto encima (solo el material de giro).
func is_resting() -> bool:
	return material == null or material == _rest_material
