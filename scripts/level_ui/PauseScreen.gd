extends OverlayScreen
class_name PauseScreen

# Pantalla de pausa: título con cursor parpadeante.
# La opción SETTINGS abre aquí mismo el menú de opciones, en lugar del marco y también sin salir de PAUSED.

const CURSOR: String = "_"
const CURSOR_BLINK_TIME: float = 0.5

@onready var options_menu: OptionsMenu = %OptionsMenu
@onready var center: CenterContainer = $Center

var _cursor_timer: float = 0.0
var _cursor_label: Label

func _ready() -> void:
	super()
	# El oscurecido tapa toda la pantalla (también las barras), no solo el área de juego donde vive la pausa.
	background.top_level = true
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Los controles top_level se miran antes que el resto al buscar dónde cae el ratón: si el fondo lo
	# parase, taparía los botones de la pausa. Las barras no responden igualmente (LevelUI las pausa).
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_cursor()
	title_label.add_theme_color_override("font_color", accent_color)
	visibility_changed.connect(_on_visibility_changed)
	set_process(is_visible_in_tree())
	option_chosen.connect(_on_option_chosen)

# El cursor es una etiqueta aparte que parpadea con la opacidad, así el panel nunca cambia de tamaño.
# El hueco invisible a la izquierda del título tiene su mismo ancho: "PAUSA" queda centrada también con el cursor apagado.
func _add_cursor() -> void:
	var box: Node = title_label.get_parent()
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 0)
	box.add_child(row)
	box.move_child(row, title_label.get_index())
	var cursor_spacer: Label = title_label.duplicate() as Label
	cursor_spacer.unique_name_in_owner = false
	cursor_spacer.text = CURSOR
	cursor_spacer.modulate.a = 0.0
	row.add_child(cursor_spacer)
	title_label.reparent(row, false)
	_cursor_label = title_label.duplicate() as Label
	_cursor_label.unique_name_in_owner = false
	_cursor_label.text = CURSOR
	row.add_child(_cursor_label)

func _process(delta: float) -> void:
	_cursor_timer = fmod(_cursor_timer + delta, CURSOR_BLINK_TIME * 2.0)
	_cursor_label.modulate.a = 1.0 if _cursor_timer < CURSOR_BLINK_TIME else 0.0

func _on_visibility_changed() -> void:
	# Solo hay que animar mientras se ve.
	set_process(is_visible_in_tree())
	# Al pausar, el cursor sale encendido.
	if is_visible_in_tree():
		_cursor_timer = 0.0
	else:
		# Si se quita la pausa con las opciones abiertas, la siguiente empieza por el marco.
		options_menu.close()

func _on_option_chosen(option: Option) -> void:
	if option == Option.SETTINGS:
		options_menu.open_from(center)
