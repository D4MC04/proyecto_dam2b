class_name UnlitCannon
extends AnimatedSprite2D
## El cañón con las luces apagadas, encima del de siempre: hijo del cañón de una torreta de tubos rotativos
## cuyo SpriteFrames trae la animación "off" (los mismos frames que "spin" sin luz). Con los tubos parados
## tapa la luz del todo y se funde según arrancan. Solo es visual: no decide nada del combate.

## Lo que giran los tubos, de 0 a 1 (Turret._spin). Se guarda para que lo conserve la copia de Turret.play_sell().
@export_storage var spin: float = 0.0


func _ready() -> void:
	animation = &"off"
	# Los efectos que ponen su material al cañón (holograma, escaneo) lo pintan igual que a él.
	use_parent_material = true
	_process(0.0)


func _process(_delta: float) -> void:
	var cannon: RotatingSprite = get_parent() as RotatingSprite
	frame = cannon.frame
	# El tinte de calor va en self_modulate, que no pasa a los hijos (ver Turret._set_heat_tint).
	self_modulate = cannon.self_modulate
	# El holograma de construir no mezcla capas: con él puesto no hay medias tintas.
	modulate.a = 1.0 - (spin if cannon.is_resting() else roundf(spin))
	visible = modulate.a > 0.0
