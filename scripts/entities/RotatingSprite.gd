class_name RotatingSprite
extends AnimatedSprite2D
## Sprite que gira (el cañón de las torretas, las naves con `rotate_sprite`). Lleva de material el shader
## de giro limpio (`smooth_rotation.gdshader`), puesto en su escena. Los efectos (holograma al construir,
## escaneo del Amplificador, curación, camuflaje) ponen su propio material encima y al acabar lo dejan en
## null: entonces se vuelve a poner el de giro.

var _rest_material: Material


func _ready() -> void:
	_rest_material = material
	# Se interpola su giro; lo que lleva pegado (efectos, halo) no se mueve respecto a él.
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_ON
	child_entered_tree.connect(func(child: Node) -> void: child.physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF)


func _process(_delta: float) -> void:
	if material == null:
		material = _rest_material


## Cambia el shader de giro por otro (ver TurretData.cannon_shader).
func set_rotation_shader(shader: Shader) -> void:
	var rotation_material: ShaderMaterial = ShaderMaterial.new()
	rotation_material.shader = shader
	_rest_material = rotation_material
	material = rotation_material


## True si no lleva ningún efecto encima (solo el material de giro).
func is_resting() -> bool:
	return material == null or material == _rest_material
