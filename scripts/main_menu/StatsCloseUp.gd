class_name StatsCloseUp
extends Control

# Monitor de stats de cerca: las estadísticas del menú principal. MainMenu acerca la oficina al monitor de
# la pared izquierda (CombatScoreboard) a BODY_SCALE, y lo que se ve de cerca es ese mismo monitor: la
# pantalla, pintada por StatsPainter a escala 1 / BODY_SCALE, queda a escala 1, así que no hay cambio de
# pantalla. Este nodo no pinta nada: aparece encima al final del zoom solo para el ratón. Con él encima
# de una barra se lee el nombre de la torreta (lo pinta el monitor, que comparte el StatsPainter).
# "Volver", Escape (lo lleva MainMenu) o un clic fuera del monitor emiten back_pressed.

signal back_pressed

const VIEW_SIZE: Vector2i = Vector2i(960, 540)
## Aumento del monitor de la oficina: el zoom de MainMenu acaba con él a este tamaño, y la pantalla de
## cerca (StatsPainter.SIZE) es la de lejos por este aumento.
const BODY_SCALE: float = 1.5

# Marco (el monitor entero) y pantalla, en coordenadas del nodo.
var _body: Rect2i
var _screen: Rect2i
## El de CombatScoreboard (lo pone MainMenu): lo que se marca con el ratón aquí lo pinta el monitor.
var painter: StatsPainter

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var m: Array = OfficeLayout.LEFT.stats.rect
	var s: Array = OfficeLayout.LEFT.stats.screen
	var monitor: Rect2i = Rect2i(m[0], m[1], m[2], m[3])
	var body_size: Vector2i = Vector2i((Vector2(monitor.size) * BODY_SCALE).round())
	@warning_ignore("integer_division")
	_body = Rect2i((VIEW_SIZE - body_size) / 2, body_size)
	_screen = Rect2i(_body.position + Vector2i((Vector2(s[0] - m[0], s[1] - m[1]) * BODY_SCALE).round()), StatsPainter.SIZE)

## Rectángulo del monitor en la vista (lo de fuera cierra al pulsarlo).
func get_body_rect() -> Rect2:
	return Rect2(_body)

## Pantalla del monitor en la vista: el zoom de MainMenu acaba con la de la oficina justo aquí.
func get_screen_rect() -> Rect2:
	return Rect2(_screen)

# Al irse, la barra y "Volver" dejan de estar marcados (también de lejos).
func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree() and painter:
		painter.hovered_bar = -1
		painter.back_hovered = false

func _gui_input(event: InputEvent) -> void:
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion:
		var point: Vector2i = Vector2i(motion.position) - _screen.position
		painter.back_hovered = StatsPainter.BACK_RECT.has_point(point)
		painter.hovered_bar = painter.bar_at(point)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if painter.back_hovered else Control.CURSOR_ARROW
		return
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if painter.back_hovered or not _body.has_point(Vector2i(click.position)):
			back_pressed.emit()
