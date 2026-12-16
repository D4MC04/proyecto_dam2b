class_name OpacityGroup
extends CanvasGroup
## Torreta fuera del mapa (base y cañón, o las capas que tenga) que se transparenta siempre entera, sin que la
## placa se vea a través del cañón. Un CanvasGroup solo no basta: el `modulate` de los padres (la rejilla
## apagada en pausa, un panel que se funde) llega también a cada sprite. Aquí las capas lo ignoran y lo aplica
## solo el grupo. El tinte va en el grupo o en sus padres, no en las capas.

const LAYER_SHADER: Shader = preload("res://resources/shaders/opacity_group_layer.gdshader")

static var _layer_material: ShaderMaterial


func _enter_tree() -> void:
	if _layer_material == null:
		_layer_material = ShaderMaterial.new()
		_layer_material.shader = LAYER_SHADER
	for child: Node in get_children():
		_setup_layer(child)
	if not child_entered_tree.is_connected(_setup_layer):
		child_entered_tree.connect(_setup_layer)


func _setup_layer(child: Node) -> void:
	if child is CanvasItem:
		(child as CanvasItem).material = _layer_material
