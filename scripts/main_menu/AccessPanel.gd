class_name AccessPanel
extends OfficeObject

# Panel de acceso de la pared izquierda, junto a la puerta: al pulsarlo, MainMenu se acerca a él y
# aparece de cerca (AccessCloseUp). El panel es parte de left_static.png; aquí solo se pinta la
# pantallita, que enseña lo mismo que la de cerca (sus guiones, lo tecleado y los mensajes) a escala
# 1 / AccessCloseUp.BODY_SCALE, para que el zoom encaje.

## El panel de cerca, del que se copia la pantallita (lo pone MainMenu).
var close_up: AccessCloseUp

func _draw_object() -> void:
	if close_up == null:
		return
	var s: Array = OfficeLayout.LEFT.access.screen
	var rim: int = AccessCloseUp.SCREEN_RIM
	close_up.draw_screen(self, to_local_point(Vector2(s[0] + rim, s[1] + rim)), 1.0 / AccessCloseUp.BODY_SCALE)
