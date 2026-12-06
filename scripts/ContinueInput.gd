class_name ContinueInput
extends RefCounted

## Lo que cuenta como "seguir" en el título y en los diálogos de NOVA: clic izquierdo, Intro o Espacio
## (ui_accept). Ninguna otra tecla (ni Tabulador, ni Escape, ni Alt de Alt+Tab) pasa nada.
static func is_pressed(event: InputEvent) -> bool:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click != null:
		return click.pressed and click.button_index == MOUSE_BUTTON_LEFT
	return event.is_action_pressed(&"ui_accept")
