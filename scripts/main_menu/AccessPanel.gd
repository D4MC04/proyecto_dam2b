class_name AccessPanel
extends OfficeObject

# Panel de acceso de la pared izquierda, junto a la puerta: al pulsarlo, MainMenu acerca la oficina a él
# y encima queda AccessCloseUp, que solo lleva el ratón y el teclado: lo que se ve de cerca es este
# panel. El panel es parte de left_static.png; aquí se pintan la pantallita (sus guiones, lo tecleado y
# los mensajes) y las teclas (rótulos, la hundida y la del ratón), con el estado de AccessCloseUp, a
# escala 1 / AccessCloseUp.BODY_SCALE: acercado a BODY_SCALE quedan como de cerca.

## El panel de cerca, del que se copia la pantallita (lo pone MainMenu).
var close_up: AccessCloseUp
## Opacidad de los rótulos de las teclas: MainMenu los va enseñando al acercarse (de lejos no se ven).
var labels_alpha: float = 0.0

func _draw_object() -> void:
	if close_up == null:
		return
	var s: Array = OfficeLayout.LEFT.access.screen
	var rim: int = AccessCloseUp.SCREEN_RIM
	var scale: float = 1.0 / AccessCloseUp.BODY_SCALE
	close_up.draw_screen(self, to_local_point(Vector2(s[0] + rim, s[1] + rim)), scale)
	var r: Array = OfficeLayout.LEFT.access.rect
	close_up.draw_keys(self, to_local_point(Vector2(r[0], r[1])), scale, labels_alpha)
