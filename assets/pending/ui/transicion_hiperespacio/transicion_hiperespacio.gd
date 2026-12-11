# Boceto descartado (ticket transiciones-nivel-oficina): hiperespacio de ida y vuelta entre la oficina
# y los niveles. Era código de MainMenu.gd y Game.gd; se guarda de referencia, no se usa.
#
# Ida: Sectores se cierra en 0,5 s y la vista entra en el ventanal (WINDOW_ZOOM, centrado) mientras las
# estrellas se estiran desde su centro (0,7 s); después, el destello blanco de siempre.
# Vuelta: Game funde a blanco en 0,15 s, cambia a MainMenu con from_hyperspace = true y la oficina
# sale del hiperespacio: empieza pegada al ventanal con las estrellas en líneas y en 1 s se aleja hasta
# su sitio mientras las líneas se recogen (el blanco se va en 0,25 s). El tween va en pausa y lo avanza
# _process con el paso limitado a 1/30 s, porque los primeros fotogramas de la oficina son lentos.
# Necesita en Starfield.gd `warp_center` y `set_warp(progress)` (warp_progress a mano, warping = > 0).

const WINDOW_CENTER: Vector2 = Vector2(480.0, 141.0)
const SECTORS_LEAVE_TIME: float = 0.5
const WINDOW_ZOOM: Vector2 = Vector2(2.6, 2.6)
const WINDOW_PUSH_TIME: float = 0.7
const ARRIVE_TIME: float = 1.0
const ARRIVE_FLASH_TIME: float = 0.25
const ARRIVE_MAX_STEP: float = 1.0 / 30.0

# En _hyperspace_jump, en vez de `await star_field.warp(WARP_TIME)`:
#	star_field.warp(WINDOW_PUSH_TIME)
#	var push: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
#	push.tween_method(_set_window_zoom, 0.0, 1.0, WINDOW_PUSH_TIME)
#	await push.finished

func _set_window_zoom(amount: float) -> void:
	_zoom_office(WINDOW_CENTER, WINDOW_ZOOM, VIEW_SIZE / 2.0, amount, true)

func _arrive_from_hyperspace() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	var white: ColorRect = ColorRect.new()
	white.color = Color.WHITE
	white.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(white)
	add_child(layer)
	white.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	star_field.warp_center = WINDOW_CENTER
	_set_arrival(1.0)
	_arrival_tween = create_tween().set_parallel()
	_arrival_tween.pause()
	_arrival_tween.tween_property(white, "color:a", 0.0, ARRIVE_FLASH_TIME)
	_arrival_tween.tween_method(_set_arrival, 1.0, 0.0, ARRIVE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await _arrival_tween.finished
	_set_arrival(0.0)
	layer.queue_free()

func _set_arrival(amount: float) -> void:
	_set_window_zoom(amount)
	star_field.set_warp(amount)

func _process(delta: float) -> void:
	if _arrival_tween != null and not _arrival_tween.custom_step(minf(delta, ARRIVE_MAX_STEP)):
		_arrival_tween = null
