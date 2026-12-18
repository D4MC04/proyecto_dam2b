extends Control

# Pantalla de inicio (escena inicial): título con "PULSA CUALQUIER TECLA" y, al pulsar, las tres
# ranuras de guardado. Elegir una la carga en GameState, tapa la pantalla con ScreenWipe y pasa al
# menú principal. Escape vuelve de las ranuras al título y, en el título, cierra el juego.

enum Phase { TITLE, SLOTS, CONFIRM, NOTICE, ENTERING }

const MAIN_MENU: PackedScene = preload("res://scenes/MainMenu.tscn")
const GAME: PackedScene = preload("res://scenes/Game.tscn")
# Fila de arriba del bloque del título; al salir las ranuras sube TITLE_RISE px mientras se desvanece.
const TITLE_Y: float = 168.0
const TITLE_RISE: float = 16.0
const TITLE_FADE_TIME: float = 0.35
const INTRO_FADE_TIME: float = 0.6
# Paso máximo del fundido de entrada por fotograma: los primeros fotogramas al abrir el juego tardan
# mucho (0,1-0,3 s) y, con el delta real, el fundido saltaba casi entero en dos pasos.
const INTRO_MAX_STEP: float = 1.0 / 30.0
# Parpadeo de "HAZ CLIC O PULSA ENTER" (ciclo y parte encendida) y parpadeo rápido al pulsar.
const BLINK_PERIOD: float = 1.0
const BLINK_ON: float = 0.6
const ACK_BLINKS: int = 6
const ACK_BLINK_TIME: float = 0.05
const FADE_TIME: float = 0.2
# Entrada de las tarjetas: cada una se descubre de arriba abajo mientras llega desde la derecha.
const CARD_STAGGER: float = 0.09
const CARD_REVEAL_TIME: float = 0.24
const CARD_SLIDE: float = 16.0
const CONTENT_FADE_TIME: float = 0.15
# Botones a la derecha de la tarjeta: exportar arriba y borrar abajo, al ras de ella; en una ranura vacía,
# solo importar, centrado.
const SIDE_GAP: int = 9
const SIDE_SIZE: Vector2 = Vector2(36, 32)
const IMPORT_SIZE: Vector2 = Vector2(36, 36)
# Iconos de píxeles de los botones: la cruz de borrar y la bandeja con su flecha de exportar e importar.
const CROSS_SIZE: int = 10
const TRAY_SIZE: Vector2i = Vector2i(14, 13)
const TRAY_TOP: int = 5
const ARROW_HEIGHT: int = 7
const ARROW_HEAD: int = 4
# Caja de confirmar y de avisar: acento y tono claro de cada caso.
const BOX_RED: Color = Color("#ff3c5a")
const BOX_RED_LIGHT: Color = Color("#ffaabe")
const BOX_GREEN: Color = Color("#3cb860")
const BOX_GREEN_LIGHT: Color = Color("#c4f5d0")
# Nombre propuesto al exportar, y lo que se enseña como mucho del que elija el jugador.
const EXPORT_NAME: String = "astro-artillery-ranura-%d." + SaveTransfer.EXTENSION
const FILE_NAME_MAX: int = 40
const IMPORT_ERRORS: Dictionary[SaveTransfer.Result, String] = {
	SaveTransfer.Result.UNREADABLE: "IMPORT_ERROR_UNREADABLE",
	SaveTransfer.Result.NOT_A_SAVE: "IMPORT_ERROR_NOT_A_SAVE",
	SaveTransfer.Result.BROKEN: "IMPORT_ERROR_BROKEN",
	SaveTransfer.Result.NEWER: "IMPORT_ERROR_NEWER",
	SaveTransfer.Result.WRITE_FAILED: "IMPORT_ERROR_WRITE",
}
# Entrar: destellos de la tarjeta, tapado desde ella, pausa en negro y destapado del menú.
const ENTER_FLASHES: int = 3
const ENTER_FLASH_TIME: float = 0.07
const COVER_TIME: float = 0.7
const HOLD_TIME: float = 0.15
# Mismo tiempo que el tapado, para que los dos vayan al mismo ritmo.
const UNCOVER_TIME: float = COVER_TIME
# Partida nueva (aún sin nivel de emergencia): más pausa en negro y fundido en vez de destapado, para entrar al espacio de la llamada.
const NEW_GAME_HOLD_TIME: float = 1.5
const NEW_GAME_FADE_TIME: float = 1.2
# Subtítulo al azar bajo el título: claves TITLE_SUBTITLE_001 ... en translations/textos.csv.
# Si alguno no cabe en el ancho (menos el margen), se baja la letra hasta el mínimo.
const SUBTITLE_KEY: String = "TITLE_SUBTITLE_%03d"
const SUBTITLE_COUNT: int = 102
const SUBTITLE_FONT_SIZE: int = 24
const SUBTITLE_MIN_FONT_SIZE: int = 12
const SUBTITLE_MARGIN: float = 24.0
# El subtítulo que es solo el código del modo fiesta (easter egg) sale en amarillo en vez de cian.
const SUBTITLE_EGG_COLOR: Color = Color("#ffe082")

@onready var title_block: VBoxContainer = $TitleBlock
@onready var subtitle: Label = $TitleBlock/Subtitle
@onready var press_key_label: Label = $PressKeyLabel
@onready var slots_screen: Control = $SlotsScreen
@onready var slots_panel: OverlayFrame = %SlotsPanel
@onready var slot_list: VBoxContainer = %SlotList
@onready var confirm_layer: Control = $ConfirmLayer
@onready var confirm_panel: OverlayFrame = %ConfirmPanel
@onready var confirm_title: Label = %ConfirmTitle
@onready var confirm_message: Label = %ConfirmMessage
@onready var confirm_delete_button: Button = %ConfirmDeleteButton
@onready var confirm_cancel_button: Button = %CancelButton
@onready var input_blocker: Control = $InputBlocker

var _phase: Phase = Phase.TITLE
# Hay una animación en marcha: se ignoran teclas y el bloqueador para el ratón.
var _busy: bool = false
var _blinking: bool = true
var _blink_time: float = 0.0
var _cards: Array[SlotCard] = []
var _delete_buttons: Array[Button] = []
# Exportar o importar, según la ranura tenga partida o no.
var _transfer_buttons: Array[Button] = []
# Hijo de cada hueco de la lista: se mueve libre del contenedor para la entrada deslizada.
var _rows: Array[Control] = []
var _pending_delete: int = 0
# Carpeta de la última partida exportada o importada, para volver a abrir el diálogo en ella.
var _transfer_dir: String = ""
# Fundido de entrada: va en pausa y se avanza a mano en _process con el delta limitado.
var _intro_tween: Tween = null

func _ready() -> void:
	# Solo para probar (en depuración): con argumentos de prueba (ver DevLaunch) se va directo a la
	# oficina o a un nivel, sin ranura, así que no se guarda nada.
	if DevLaunch.is_active():
		_open_scene.call_deferred(DevLaunch.make_start_scene(MAIN_MENU, GAME))
		return
	_pick_subtitle()
	_build_slots()
	_fix_danger_pressed(confirm_delete_button)
	$ConfirmLayer/Dim.gui_input.connect(_on_dim_gui_input)
	slots_screen.hide()
	confirm_layer.hide()
	input_blocker.hide()
	_set_title_y(TITLE_Y)
	title_block.modulate.a = 0.0
	press_key_label.modulate.a = 0.0
	_intro_tween = create_tween()
	_intro_tween.tween_property(title_block, "modulate:a", 1.0, INTRO_FADE_TIME)
	_intro_tween.tween_property(press_key_label, "modulate:a", 1.0, FADE_TIME)
	_intro_tween.pause()

# Pone un subtítulo al azar y, si no cabe en el ancho de la pantalla, le baja el tamaño de letra.
func _pick_subtitle() -> void:
	var index: int = randi_range(1, SUBTITLE_COUNT)
	# Solo para probar: --subtitle=N fija el subtítulo (ver DevLaunch).
	var forced: String = DevLaunch.get_arg("subtitle")
	if forced.is_valid_int():
		index = clampi(forced.to_int(), 1, SUBTITLE_COUNT)
	subtitle.text = SUBTITLE_KEY % index
	var font: Font = subtitle.get_theme_font(&"font")
	var text: String = tr(subtitle.text).to_upper()
	if text == AccessCloseUp.CODE_LIGHTS:
		subtitle.add_theme_color_override(&"font_color", SUBTITLE_EGG_COLOR)
	var max_width: float = get_viewport_rect().size.x - 2.0 * SUBTITLE_MARGIN
	var font_size: int = SUBTITLE_FONT_SIZE
	while font_size > SUBTITLE_MIN_FONT_SIZE and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > max_width:
		font_size -= 1
	subtitle.add_theme_font_size_override(&"font_size", font_size)

func _process(delta: float) -> void:
	if _intro_tween != null and not _intro_tween.custom_step(minf(delta, INTRO_MAX_STEP)):
		_intro_tween = null
	if _blinking:
		_blink_time += delta
		press_key_label.visible = fmod(_blink_time, BLINK_PERIOD) < BLINK_ON

func _input(event: InputEvent) -> void:
	if _busy:
		return
	match _phase:
		Phase.TITLE:
			if event.is_action_pressed(&"ui_cancel"):
				get_viewport().set_input_as_handled()
				get_tree().quit()
			elif ContinueInput.is_pressed(event):
				get_viewport().set_input_as_handled()
				_show_slots()
		Phase.SLOTS:
			if event.is_action_pressed(&"ui_cancel"):
				get_viewport().set_input_as_handled()
				_show_title()
		Phase.CONFIRM, Phase.NOTICE:
			if event.is_action_pressed(&"ui_cancel"):
				get_viewport().set_input_as_handled()
				_close_confirm()

func _build_slots() -> void:
	for slot: int in range(1, GameState.SLOT_COUNT + 1):
		var holder: Control = Control.new()
		holder.name = "Slot%d" % slot
		holder.custom_minimum_size = Vector2(SlotCard.CARD_SIZE.x + SIDE_GAP + SIDE_SIZE.x, SlotCard.CARD_SIZE.y)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_list.add_child(holder)
		var row: Control = Control.new()
		row.name = "Row"
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(row)
		var card: SlotCard = SlotCard.new()
		card.name = "Card"
		card.slot = slot
		card.pressed.connect(_enter_slot.bind(card))
		row.add_child(card)
		var delete: Button = Button.new()
		delete.name = "DeleteButton"
		delete.theme_type_variation = &"DangerButton"
		delete.focus_mode = Control.FOCUS_NONE
		delete.size = SIDE_SIZE
		delete.position = Vector2(SlotCard.CARD_SIZE.x + SIDE_GAP, SlotCard.CARD_SIZE.y - SIDE_SIZE.y)
		delete.draw.connect(_draw_cross.bind(delete))
		delete.pressed.connect(_open_confirm.bind(slot))
		row.add_child(delete)
		_fix_danger_pressed(delete)
		var transfer: Button = Button.new()
		transfer.name = "TransferButton"
		transfer.focus_mode = Control.FOCUS_NONE
		transfer.draw.connect(_draw_tray.bind(transfer, card))
		transfer.pressed.connect(_on_transfer_pressed.bind(card))
		row.add_child(transfer)
		_cards.append(card)
		_delete_buttons.append(delete)
		_transfer_buttons.append(transfer)
		_rows.append(row)

# DangerButton no tiene estilo para pulsado con el ratón encima: se usa su hover (rojo, no cian).
func _fix_danger_pressed(button: Button) -> void:
	button.add_theme_stylebox_override(&"hover_pressed", button.get_theme_stylebox(&"hover"))
	button.add_theme_color_override(&"font_hover_pressed_color", button.get_theme_color(&"font_hover_color"))

# Cruz de píxeles de 2 px de grueso, en el color del texto del botón.
func _draw_cross(button: Button) -> void:
	var color: Color = button.get_theme_color(&"font_hover_color" if button.is_hovered() else &"font_color")
	var origin: Vector2i = Vector2i((button.size - Vector2(CROSS_SIZE, CROSS_SIZE)) / 2.0)
	for i: int in CROSS_SIZE - 1:
		button.draw_rect(Rect2(origin.x + i, origin.y + i, 2, 2), color)
		button.draw_rect(Rect2(origin.x + CROSS_SIZE - 2 - i, origin.y + i, 2, 2), color)

# Bandeja de trazo de 2 px con una flecha que sale de ella (exportar) o entra (importar), en el color del botón.
func _draw_tray(button: Button, card: SlotCard) -> void:
	var color: Color = button.get_theme_color(&"font_hover_color") if button.is_hovered() else SlotCard.ACCENT
	var origin: Vector2i = (Vector2i(button.size) - TRAY_SIZE) / 2
	var middle: int = TRAY_SIZE.x / 2
	for i: int in ARROW_HEIGHT:
		# Desde la punta: la cabeza se ensancha 1 px por lado en cada fila y detrás va el palo.
		var half: int = i + 1 if i < ARROW_HEAD else 1
		var y: int = i if card.has_save() else ARROW_HEIGHT - 1 - i
		button.draw_rect(Rect2(origin.x + middle - half, origin.y + y, half * 2, 1), color)
	var side: int = TRAY_SIZE.y - TRAY_TOP
	button.draw_rect(Rect2(origin.x, origin.y + TRAY_TOP, 2, side), color)
	button.draw_rect(Rect2(origin.x + TRAY_SIZE.x - 2, origin.y + TRAY_TOP, 2, side), color)
	button.draw_rect(Rect2(origin.x + 2, origin.y + TRAY_SIZE.y - 2, TRAY_SIZE.x - 4, 2), color)

func _refresh_slots() -> void:
	for i: int in _cards.size():
		_cards[i].set_summary(GameState.get_slot_summary(i + 1))
		var has_save: bool = _cards[i].has_save()
		_delete_buttons[i].visible = has_save
		var transfer: Button = _transfer_buttons[i]
		transfer.size = SIDE_SIZE if has_save else IMPORT_SIZE
		transfer.position = Vector2(SlotCard.CARD_SIZE.x + SIDE_GAP,
				0.0 if has_save else roundf((SlotCard.CARD_SIZE.y - IMPORT_SIZE.y) / 2.0))
		transfer.queue_redraw()

func _show_slots() -> void:
	_phase = Phase.SLOTS
	_set_busy(true)
	_blinking = false
	var ack: Tween = create_tween()
	for i: int in ACK_BLINKS:
		ack.tween_callback(func() -> void: press_key_label.visible = not press_key_label.visible)
		ack.tween_interval(ACK_BLINK_TIME)
	ack.tween_callback(press_key_label.hide)
	await _fade_title(false)
	_refresh_slots()
	slots_screen.modulate.a = 1.0
	slots_panel.modulate.a = 0.0
	for i: int in _cards.size():
		_hide_card(i)
	slots_screen.show()
	create_tween().tween_property(slots_panel, "modulate:a", 1.0, FADE_TIME)
	await _reveal_cards(range(_cards.size()), FADE_TIME * 0.5)
	_set_busy(false)

func _show_title() -> void:
	_phase = Phase.TITLE
	_set_busy(true)
	var fade: Tween = create_tween()
	fade.tween_property(slots_screen, "modulate:a", 0.0, FADE_TIME)
	await fade.finished
	slots_screen.hide()
	await _fade_title(true)
	_blink_time = 0.0
	_blinking = true
	_set_busy(false)

# El título se desvanece subiendo (o aparece bajando a su sitio).
func _fade_title(appear: bool) -> void:
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_method(_set_title_y, title_block.position.y, TITLE_Y if appear else TITLE_Y - TITLE_RISE,
			TITLE_FADE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if appear else Tween.EASE_IN)
	tween.tween_property(title_block, "modulate:a", 1.0 if appear else 0.0, TITLE_FADE_TIME)
	await tween.finished

func _hide_card(i: int) -> void:
	_rows[i].position.x = CARD_SLIDE
	_cards[i].reveal = 0.0
	_cards[i].content_alpha = 0.0
	_delete_buttons[i].modulate.a = 0.0
	_transfer_buttons[i].modulate.a = 0.0

# Entrada escalonada de las tarjetas `indices`: llegan deslizándose, se descubren con una línea de
# escaneo y después aparecen sus textos y sus botones.
func _reveal_cards(indices: Array, start_delay: float) -> void:
	var tween: Tween = create_tween().set_parallel(true)
	for n: int in indices.size():
		var i: int = indices[n]
		var delay: float = start_delay + n * CARD_STAGGER
		_hide_card(i)
		tween.tween_method(_set_row_x.bind(_rows[i]), CARD_SLIDE, 0.0, CARD_REVEAL_TIME) \
				.set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(_cards[i], "reveal", 1.0, CARD_REVEAL_TIME).set_delay(delay)
		tween.tween_property(_cards[i], "content_alpha", 1.0, CONTENT_FADE_TIME).set_delay(delay + CARD_REVEAL_TIME)
		for button: Button in [_delete_buttons[i], _transfer_buttons[i]]:
			tween.tween_property(button, "modulate:a", 1.0, CONTENT_FADE_TIME).set_delay(delay + CARD_REVEAL_TIME)
	await tween.finished

# Las posiciones animadas se redondean para que el pixel art no caiga entre píxeles.
func _set_title_y(y: float) -> void:
	title_block.position.y = roundf(y)

func _set_row_x(x: float, row: Control) -> void:
	row.position.x = roundf(x)

func _set_busy(busy: bool) -> void:
	_busy = busy
	input_blocker.visible = busy

func _open_confirm(slot: int) -> void:
	if _busy or _phase != Phase.SLOTS:
		return
	_pending_delete = slot
	_phase = Phase.CONFIRM
	_open_box(tr("START_CONFIRM_TITLE"), tr("START_CONFIRM_DELETE") % slot, BOX_RED, BOX_RED_LIGHT)

# Aviso de que exportar o importar ha ido bien (verde) o mal (rojo), con un solo botón para cerrarlo.
func _open_notice(title: String, message: String, ok: bool) -> void:
	_phase = Phase.NOTICE
	_open_box(tr(title), message, BOX_GREEN if ok else BOX_RED, BOX_GREEN_LIGHT if ok else BOX_RED_LIGHT)

func _open_box(title: String, message: String, accent: Color, accent_light: Color) -> void:
	var is_question: bool = _phase == Phase.CONFIRM
	confirm_panel.accent_color = accent
	confirm_panel.accent_light_color = accent_light
	confirm_title.text = title
	confirm_title.add_theme_color_override(&"font_color", accent_light)
	confirm_message.text = message
	confirm_delete_button.visible = is_question
	confirm_cancel_button.text = "BTN_CANCEL" if is_question else "BTN_ACCEPT"
	confirm_layer.modulate.a = 0.0
	confirm_layer.show()
	create_tween().tween_property(confirm_layer, "modulate:a", 1.0, FADE_TIME)

func _close_confirm() -> void:
	_phase = Phase.SLOTS
	var tween: Tween = create_tween()
	tween.tween_property(confirm_layer, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(confirm_layer.hide)

# Clic fuera de la caja: como cancelar o aceptar.
func _on_dim_gui_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	# La rueda no cuenta como clic.
	if _is_box_open() and click != null and click.pressed and click.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		_close_confirm()

func _on_confirm_delete_pressed() -> void:
	if _phase != Phase.CONFIRM:
		return
	GameState.delete_slot(_pending_delete)
	_close_confirm()
	_refresh_slots()
	_set_busy(true)
	await _reveal_cards([_pending_delete - 1], FADE_TIME)
	_set_busy(false)

func _on_confirm_cancel_pressed() -> void:
	if _is_box_open():
		_close_confirm()

func _is_box_open() -> bool:
	return _phase == Phase.CONFIRM or _phase == Phase.NOTICE

# Abre el diálogo de Windows para guardar la partida de la ranura o para elegir la que se carga en ella.
func _on_transfer_pressed(card: SlotCard) -> void:
	if _busy or _phase != Phase.SLOTS:
		return
	var exporting: bool = card.has_save()
	var dialog: FileDialog = FileDialog.new()
	dialog.use_native_dialog = true
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE if exporting else FileDialog.FILE_MODE_OPEN_FILE
	dialog.title = tr("EXPORT_DIALOG_TITLE" if exporting else "IMPORT_DIALOG_TITLE") % card.slot
	dialog.add_filter("*." + SaveTransfer.EXTENSION, tr("TRANSFER_FILTER"))
	# La primera vez, donde se busca de normal: lo que se guarda, en Documentos; lo que te pasan, en Descargas.
	if _transfer_dir == "":
		_transfer_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS if exporting else OS.SYSTEM_DIR_DOWNLOADS)
	dialog.current_dir = _transfer_dir
	if exporting:
		dialog.current_file = EXPORT_NAME % card.slot
	dialog.file_selected.connect(func(path: String) -> void:
		dialog.queue_free()
		_transfer_dir = path.get_base_dir()
		if exporting:
			_export_slot(card.slot, path)
		else:
			_import_slot(card.slot, path))
	dialog.canceled.connect(func() -> void:
		dialog.queue_free()
		_set_busy(false))
	add_child(dialog)
	# Con el diálogo abierto no se toca nada de la pantalla.
	_set_busy(true)
	dialog.popup_centered_ratio()

func _export_slot(slot: int, path: String) -> void:
	_set_busy(false)
	var result: SaveTransfer.Result = GameState.export_slot(slot, path)
	if result == SaveTransfer.Result.OK:
		var file_name: String = path.get_file()
		if file_name.length() > FILE_NAME_MAX:
			file_name = file_name.left(FILE_NAME_MAX - 1) + "…"
		_open_notice("EXPORT_OK_TITLE", tr("EXPORT_OK") % [slot, file_name], true)
	else:
		_open_notice("EXPORT_ERROR_TITLE", tr("EXPORT_ERROR"), false)

func _import_slot(slot: int, path: String) -> void:
	var result: SaveTransfer.Result = GameState.import_slot(slot, path)
	if result == SaveTransfer.Result.OK:
		_refresh_slots()
		await _reveal_cards([slot - 1], 0.0)
		_open_notice("IMPORT_OK_TITLE", tr("IMPORT_OK") % slot, true)
	else:
		_open_notice("IMPORT_ERROR_TITLE", tr(IMPORT_ERRORS[result]) + "\n" + tr("IMPORT_ERROR_EMPTY") % slot, false)
	_set_busy(false)

func _enter_slot(card: SlotCard) -> void:
	if _busy or _phase != Phase.SLOTS:
		return
	_phase = Phase.ENTERING
	_set_busy(true)
	var is_new: bool = not GameState.has_save(card.slot)
	GameState.load_slot(card.slot)
	if is_new:
		# La ranura queda ocupada desde que se entra, aunque aún no se haya jugado.
		GameState.flush()
	# Todo menos la tarjeta elegida se apaga mientras ella destella.
	var fade: Tween = create_tween().set_parallel(true)
	fade.tween_property(%SlotsHeader, "modulate:a", 0.0, FADE_TIME)
	for i: int in _cards.size():
		for button: Button in [_delete_buttons[i], _transfer_buttons[i]]:
			fade.tween_property(button, "modulate:a", 0.0, FADE_TIME)
		if _cards[i] != card:
			fade.tween_property(_rows[i], "modulate:a", 0.0, FADE_TIME)
	var flash: Tween = create_tween()
	for i: int in ENTER_FLASHES:
		flash.tween_property(card, "flash", 1.0, ENTER_FLASH_TIME)
		flash.tween_property(card, "flash", 0.0, ENTER_FLASH_TIME)
	flash.tween_property(card, "flash", 1.0, ENTER_FLASH_TIME)
	await flash.finished
	var wipe: ScreenWipe = ScreenWipe.new()
	get_tree().root.add_child(wipe)
	# Tapa y destapa desde el centro de la pantalla.
	var center: Vector2 = get_viewport_rect().size / 2.0
	await wipe.cover(center, COVER_TIME)
	var is_new_game: bool = not GameState.tutorial_done
	await get_tree().create_timer(NEW_GAME_HOLD_TIME if is_new_game else HOLD_TIME).timeout
	_open_main_menu()
	if is_new_game:
		wipe.fade_out(NEW_GAME_FADE_TIME)
	else:
		wipe.uncover(center, UNCOVER_TIME)

func _open_main_menu() -> void:
	_open_scene(MAIN_MENU.instantiate())

func _open_scene(scene: Node) -> void:
	var tree: SceneTree = get_tree()
	tree.root.add_child(scene)
	tree.current_scene = scene
	queue_free()
