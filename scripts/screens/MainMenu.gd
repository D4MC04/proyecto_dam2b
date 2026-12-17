extends Control
class_name MainMenu

# Menú principal: la oficina del comandante. Tres vistas (izquierda, centro y derecha) que se
# cambian girando la silla con el ratón en los bordes (TurnEdges) o las teclas; cada objeto de la oficina
# abre su panel holograma encima, con la oficina oscurecida detrás. Escape cierra el panel abierto
# o, en la oficina, pregunta si volver a la pantalla de inicio. La pantalla de la mesa del radar enseña la pantalla
# de Sectores (que, mientras está cerrada, se pinta en RadarViewport); al pulsarla, la vista se
# acerca a la mesa y al final aparece encima la mesa de cerca (SectorsCloseUp), con la pantalla de
# Sectores dentro. La consola de opciones se acerca igual y al final aparece encima de cerca (OptionsCloseUp),
# donde se tocan. El monitor de stats y el panel de acceso de junto a la puerta (con códigos secretos) se
# acercan sin cambiar de pantalla: de cerca se sigue viendo la oficina y StatsCloseUp y AccessCloseUp
# solo llevan el ratón y el teclado.

enum View { LEFT, CENTER, RIGHT }

# Ruta y no preload: StartScreen ya precarga MainMenu y sería una referencia circular.
const START_SCREEN_PATH: String = "res://scenes/StartScreen.tscn"
const FADE_TIME: float = 0.25
# Volver a la pantalla de inicio: tapado y destapado desde el centro, como al entrar.
const START_COVER_TIME: float = 0.7
const START_UNCOVER_TIME: float = 0.6
const WARP_TIME: float = 0.5
const FLASH_TIME: float = 0.1
# Centro del ventanal grande de la vista central: punto de fuga del salto al hiperespacio.
const WINDOW_CENTER: Vector2 = Vector2(480.0, 141.0)
# Vuelta de un nivel: el barrido que tapó el nivel se destapa desde el centro, después de los primeros
# fotogramas de la oficina, que son lentos.
const ARRIVE_UNCOVER_TIME: float = 0.6
const ARRIVE_SLOW_FRAMES: int = 2
# Segundos que se ve el espacio (mientras lo destapa con un fundido la pantalla de inicio) antes de la llamada de socorro.
const EMERGENCY_DELAY: float = 1.6
# Giro de la silla: duración del paso a la vista de al lado y ancho de cada vista.
const TURN_TIME: float = 0.45
const VIEW_WIDTH: float = 960.0
const VIEW_SIZE: Vector2 = Vector2(960.0, 540.0)
# Margen alrededor del contenido de Sectores en la pantalla de la mesa.
const SCREEN_MARGIN: Vector2 = Vector2(40.0, 32.0)
# Acercamiento a un objeto de la oficina (la mesa del radar, la tablet o la consola de opciones) y alejamiento.
const ZOOM_TIME: float = 0.7
# Parte del zoom a la mesa del radar, la tablet o la consola de opciones en la que el objeto de la
# oficina se cambia por el de cerca (que entonces tiene su misma forma) y desde la que este se endereza
# hasta verse de frente al final.
const CLOSE_UP_SWAP_AT: float = 0.25
# Parte del zoom al panel de acceso desde la que se van viendo los rótulos de las teclas.
const ACCESS_LABELS_FADE_START: float = 0.5
# Hueco entre la ficha del sector y la pista "ESC para volver" de debajo.
const SECTORS_HINT_MARGIN: float = 16.0
# Modo fiesta (código de las luces del panel de acceso): cuánto dura, cuántas vueltas da el tinte al
# arcoíris y cuánto hay que esperar para volver a ponerlo.
const LIGHT_SHOW_TIME: float = 5.0
const LIGHT_SHOW_TURNS: float = 3.0
const LIGHT_SHOW_COOLDOWN: float = 60.0
# Dinero extra del código de ventaja, al empezar el siguiente nivel.
const CODE_BONUS_MONEY: int = 100

@onready var office: Control = $Office
@onready var views: Control = $Office/Views
@onready var center_view: Control = $Office/Views/CenterView
@onready var right_view: Control = $Office/Views/RightView
# Continuación falsa de la vista izquierda y de la central por la derecha (ver _show_continuation()).
@onready var left_continuation: TextureRect = $Office/Views/LeftView/RoomContinuation
@onready var center_continuation: TextureRect = $Office/Views/CenterView/RoomContinuation
@onready var center_lights: OfficeLights = $Office/Views/CenterView/Lights
@onready var medal_case: MedalCase = $Office/Views/RightView/MedalCase
@onready var radar_console: RadarConsole = $Office/Views/CenterView/RadarConsole
@onready var radar_viewport: SubViewport = $RadarViewport
@onready var close_up_viewport: SubViewport = $CloseUpViewport
@onready var navedex_viewport: SubViewport = $NavedexViewport
@onready var close_up_tilt: TiltedScreen = $CloseUpTilt
@onready var space: Node2D = $Space
@onready var turn_edges: TurnEdges = $TurnEdges
@onready var exit_door: OfficeDoor = $Office/Views/LeftView/ExitDoor
@onready var panel_dim: ColorRect = $PanelDim
@onready var sectors_close_up: SectorsCloseUp = $SectorsCloseUp
@onready var level_selection_panel: VBoxContainer = $LevelSelectionScreen
@onready var levels_panel: Control = $LevelSelectionScreen/LevelsPanel
@onready var sector_radar: SectorRadar = %SectorRadar
@onready var sector_card: SectorCard = %SectorCard
# Pista "ESC para volver" de Sectores: va fuera de la pantalla de la mesa (no se ve desde la oficina)
# y solo sale de cerca.
@onready var sectors_esc_hint: Label = $SectorsEscHint
@onready var combat_scoreboard: CombatScoreboard = $Office/Views/LeftView/CombatScoreboard
@onready var stats_close_up: StatsCloseUp = $StatsCloseUp
@onready var access_panel: AccessPanel = $Office/Views/LeftView/AccessPanel
@onready var access_close_up: AccessCloseUp = $AccessCloseUp
@onready var disco_ball: DiscoBall = $Office/DiscoBall
@onready var navedex: Navedex = $Navedex
@onready var archive_tablet: ArchiveTablet = $Office/Views/CenterView/ArchiveTablet
@onready var options_console: OptionsConsole = $Office/Views/CenterView/OptionsConsole
@onready var options_close_up: OptionsCloseUp = $OptionsCloseUp
@onready var quit_confirm: Control = $QuitConfirm
@onready var intro_dialog: IntroDialog = $IntroDialog
@onready var office_tutorial: OfficeTutorial = $OfficeTutorial
@onready var star_field: Node2D = $Space/StarField
@onready var menu_background: MenuBackground = $Space/MenuBackground

## Se llega de un nivel con la pantalla tapada por este barrido: la oficina lo destapa al abrirse.
var arrival_wipe: ScreenWipe = null

var _view: View = View.CENTER
var _turn_tween: Tween
# Panel abierto encima de la oficina; null si se ve la oficina.
var _panel: Control
var _panel_tween: Tween
var _jumping: bool = false
var _leaving: bool = false
# Zoom a un objeto de la oficina: mientras dura no se gira ni se pulsa nada.
var _zooming: bool = false
var _zoom_tween: Tween
var _light_tween: Tween
# El modo fiesta está puesto y empieza al alejarse del panel de acceso.
var _party_pending: bool = false
# Hasta este Time.get_ticks_msec() el modo fiesta no se puede volver a poner.
var _party_ready_msec: int = 0
# Sitio de la pantalla de Sectores entre los hijos del menú (para volver a ponerla en su capa).
var _sectors_index: int
# Sitio en MainMenu de cada panel de cerca que se pinta en un SubViewport, para devolverlo ahí.
var _close_up_indexes: Dictionary[Control, int] = {}
# Parte de la pantalla de Sectores que enseña la mesa: su contenido más SCREEN_MARGIN (en píxeles
# del menú). Al final del zoom la pantalla de la mesa ocupa justo este rectángulo.
var _screen_rect: Rect2 = Rect2(Vector2.ZERO, VIEW_SIZE)

func _ready() -> void:
	_set_pan(0.0)
	turn_edges.can_turn = _can_turn
	turn_edges.turn_requested.connect(_turn)
	stats_close_up.painter = combat_scoreboard.painter
	access_panel.close_up = access_close_up
	archive_tablet.navedex = navedex
	sectors_close_up.lights = $Office/Views/CenterView/Lights
	var quit_button: Button = %QuitButton
	quit_button.add_theme_stylebox_override(&"hover_pressed", quit_button.get_theme_stylebox(&"hover"))
	quit_button.add_theme_color_override(&"font_hover_pressed_color", quit_button.get_theme_color(&"font_hover_color"))
	_sectors_index = level_selection_panel.get_index()
	_fit_viewports()
	# La Navedex vive en NavedexViewport (la enseña la pantalla de la tablet) y solo sale de cerca.
	# (Nunca están fuera los dos a la vez: el sitio de la consola se apunta ya sin la Navedex.)
	_close_up_indexes[navedex] = navedex.get_index()
	navedex.show()
	_move_close_up(navedex, navedex_viewport, true)
	_close_up_indexes[options_close_up] = options_close_up.get_index()
	archive_tablet.set_screen_texture(navedex_viewport.get_texture())
	# item_rect_changed y no resized: el contenedor también lo mueve al centrarlo.
	levels_panel.item_rect_changed.connect(_update_screen_rect)
	sector_card.item_rect_changed.connect(_place_sectors_hint)
	_update_screen_rect()
	get_viewport().size_changed.connect(_fit_viewports)
	level_selection_panel.show()
	_move_sectors(true)
	sector_radar.sector_selected.connect(_on_sector_selected)
	sector_radar.sector_launched.connect(_on_sector_launched)
	sector_card.deploy_pressed.connect(_on_deploy_pressed)
	GameState.progress_reset.connect(_refresh_sectors)
	_refresh_sectors()
	# Una partida que aún no ha pasado por el nivel de emergencia empieza por él, sin pisar la oficina:
	# hasta el salto solo se ve el espacio.
	if not GameState.tutorial_done:
		$Office.hide()
		turn_edges.hide()
		# Sin la oficina, el planeta va donde en la pantalla de inicio (no en la ventana).
		menu_background.in_office = false
		await get_tree().create_timer(EMERGENCY_DELAY).timeout
		open_emergency()
		return
	# Al volver de un nivel, primero se destapa la oficina.
	await _arrive()
	# La primera vez en la oficina después del nivel de emergencia, NOVA la enseña.
	if not GameState.office_tutorial_done:
		office_tutorial.start(GameState.tutorial_won, {
			OfficeTutorial.Step.RADAR: radar_console,
			OfficeTutorial.Step.NAVEDEX: archive_tablet,
			OfficeTutorial.Step.OPTIONS: options_console,
			OfficeTutorial.Step.STATS: combat_scoreboard,
			OfficeTutorial.Step.DOOR: exit_door,
			OfficeTutorial.Step.MEDALS: medal_case,
		})

# Con la mesa del radar acercada, un clic izquierdo fuera de ella cierra Sectores (como Escape). Los clics
# dentro de la mesa siguen a la pantalla. No cierra con el zoom o un salto en marcha ni con el tutorial.
func _input(event: InputEvent) -> void:
	if _panel != level_selection_panel or _jumping or _leaving or _zooming or office_tutorial.is_running():
		return
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if not sectors_close_up.get_body_rect().has_point(click.position):
		get_viewport().set_input_as_handled()
		_close_panel()

func _unhandled_input(event: InputEvent) -> void:
	if _jumping or _leaving or _zooming:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if quit_confirm.visible:
			_close_quit_confirm()
		elif _panel:
			_close_panel()
		else:
			quit_confirm.show()
			exit_door.held = true
		return
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_LEFT and _can_turn(-1):
		get_viewport().set_input_as_handled()
		_turn(-1)
	elif key.physical_keycode == KEY_RIGHT and _can_turn(1):
		get_viewport().set_input_as_handled()
		_turn(1)

# --- Giro de la silla ----------------------------------------------------------------------

# Gira a la vista de al lado (-1 izquierda, 1 derecha), si la hay.
func _turn(step: int) -> void:
	var target: View = clampi(_view + step, View.LEFT, View.RIGHT) as View
	if target == _view:
		return
	_view = target
	if _turn_tween:
		_turn_tween.kill()
	_turn_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_turn_tween.tween_method(_set_pan, views.position.x, (View.CENTER - _view) * VIEW_WIDTH, TURN_TIME)
	_turn_tween.finished.connect(_on_turned)
	office_tutorial.on_turn_started(TURN_TIME)

func _on_turned() -> void:
	office_tutorial.on_turned(_view - View.CENTER)
	# De un lado al otro en el tutorial, dejar el ratón en el borde sigue girando al pasar por el centro.
	if office_tutorial.allows_turn(-1) or office_tutorial.allows_turn(1):
		turn_edges.rearm()

# Desplaza las vistas y el espacio de detrás del ventanal, en píxeles enteros.
func _set_pan(offset: float) -> void:
	views.position.x = roundf(offset)
	space.position.x = roundf(offset)

# Se puede girar hacia `step` (-1 izquierda, 1 derecha) si hay una vista detrás y no hay panel, zoom, salto
# ni pregunta de salir. Con el tutorial de la oficina, solo cuando y hacia donde NOVA lo pide.
func _can_turn(step: int) -> bool:
	if _view == (View.LEFT if step < 0 else View.RIGHT):
		return false
	if office_tutorial.is_running() and not office_tutorial.allows_turn(step):
		return false
	return not (_panel or quit_confirm.visible or _zooming or _jumping or _leaving)

# --- Paneles -------------------------------------------------------------------------------

# Abre un panel encima de la oficina, con la oficina oscurecida detrás.
func _open_panel(panel: Control) -> void:
	if _panel or _jumping or _leaving:
		return
	_panel = panel
	_fade_panel(panel, true)

func _close_panel() -> void:
	if _panel == null or _zooming:
		return
	if _panel == level_selection_panel:
		_close_sectors()
		return
	if _panel == options_close_up:
		_zoom_out(_set_options_zoom)
		return
	if _panel == stats_close_up:
		_zoom_out(_set_stats_zoom)
		return
	if _panel == access_close_up:
		_close_access()
		return
	if _panel == navedex:
		archive_tablet.held = false
		await _zoom_out(_set_tablet_zoom)
		navedex.set_live(false)
		return
	var panel: Control = _panel
	_panel = null
	_fade_panel(panel, false)

func _fade_panel(panel: Control, show_it: bool) -> void:
	if _panel_tween:
		_panel_tween.kill()
	var target: float = 1.0 if show_it else 0.0
	if show_it:
		for item: Control in [panel_dim, panel]:
			item.modulate.a = 0.0
			item.show()
	_panel_tween = create_tween().set_parallel()
	_panel_tween.tween_property(panel_dim, "modulate:a", target, FADE_TIME)
	_panel_tween.tween_property(panel, "modulate:a", target, FADE_TIME)
	if not show_it:
		_panel_tween.chain().tween_callback(func() -> void:
			panel_dim.hide()
			panel.hide())

func _on_radar_console_pressed() -> void:
	_open_sectors()

func _on_archive_tablet_pressed() -> void:
	if _panel or _jumping or _leaving:
		return
	archive_tablet.held = true
	navedex.set_live(true)
	_zoom_in(navedex, _set_tablet_zoom)

func _on_options_console_pressed() -> void:
	if _panel or _jumping or _leaving:
		return
	_zoom_in(options_close_up, _set_options_zoom)

func _on_combat_scoreboard_pressed() -> void:
	if _panel or _jumping or _leaving:
		return
	_zoom_in(stats_close_up, _set_stats_zoom)

func _on_access_panel_pressed() -> void:
	if _panel or _jumping or _leaving:
		return
	_zoom_in(access_close_up, _set_access_zoom)

# --- Zoom a un objeto de la oficina --------------------------------------------------------

# La vista se acerca a un objeto de la vista que se ve y `panel` queda abierto. `step(amount)` (de 0, la
# oficina normal, a 1) coloca la oficina con _zoom_office() y hace lo propio del objeto.
func _zoom_in(panel: Control, step: Callable) -> void:
	_panel = panel
	_zooming = true
	# PanelDim, transparente, solo tapa la oficina para que no se pulse nada.
	panel_dim.modulate.a = 0.0
	panel_dim.show()
	await _tween_zoom(1.0, step)
	_zooming = false

# Lo inverso: la vista se aleja y se cierra el panel.
func _zoom_out(step: Callable) -> void:
	_zooming = true
	await _tween_zoom(0.0, step)
	panel_dim.hide()
	_panel = null
	_zooming = false

func _tween_zoom(target: float, step: Callable) -> void:
	_zoom_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_zoom_tween.tween_method(step, 1.0 - target, target, ZOOM_TIME)
	await _zoom_tween.finished
	# Siempre acaba justo en el final, que es donde se cambia de la oficina a lo de cerca.
	step.call(target)

# Acerca la oficina y el espacio de detrás: con `amount` 1, el punto `focus` de la vista que se ve
# (sus objetos ya están en esas coordenadas: la vista girada tiene Views + su vista en 0) queda en
# `target` (en píxeles del menú) con la escala `final_scale` (distinta en x e y si al acercarse la
# vista se inclina hacia el objeto). El espacio sigue desplazado con Views, como al girar.
# La escala va en lineal o, con `uniform`, en exponencial: así se acerca al mismo ritmo de principio a
# fin y no frena de más al final. En los dos casos el zoom es hacia un punto fijo de la pantalla.
func _zoom_office(focus: Vector2, final_scale: Vector2, target: Vector2, amount: float, uniform: bool = false) -> void:
	var zoom: Vector2 = Vector2.ONE.lerp(final_scale, amount)
	# Parte del desplazamiento final que toca con esta escala (en lineal, `amount`).
	var travel: Vector2 = Vector2.ONE * amount
	if uniform:
		zoom = Vector2(pow(final_scale.x, amount), pow(final_scale.y, amount))
		for axis: int in 2:
			if not is_equal_approx(final_scale[axis], 1.0):
				travel[axis] = (zoom[axis] - 1.0) / (final_scale[axis] - 1.0)
	var offset: Vector2 = (target - focus * final_scale) * travel
	office.scale = zoom
	office.position = offset
	space.scale = zoom
	space.position = offset + Vector2(views.position.x, 0.0) * zoom

# Al acercarse a un objeto pegado al borde derecho de su vista (el monitor de stats, la consola de
# opciones) se ve un poco más allá del borde: mientras dura el zoom (`amount` > 0) la vista de al lado
# se oculta y en su lugar se ve `continuation`, la habitación de la vista que sigue (pared, techo, suelo,
# consola), dibujada por los generadores de la oficina como si la vista fuera más ancha.
func _show_continuation(continuation: TextureRect, neighbor: Control, amount: float) -> void:
	continuation.visible = amount > 0.0
	neighbor.visible = not continuation.visible

# --- Mesa del radar ------------------------------------------------------------------------

# La vista se acerca a la mesa (la oficina tal cual, sin enderezar nada) y hacia el final la mesa de
# cerca (SectorsCloseUp) la sustituye, en marcha; enseña RadarViewport, así que la pantalla de
# Sectores ya se ve dentro. Al acabar, la pantalla de Sectores sale de RadarViewport y queda encima de
# la mesa de cerca, igual (sin salto).
func _open_sectors() -> void:
	if _panel or _jumping or _leaving:
		return
	_refresh_sectors()
	await _zoom_in(level_selection_panel, _set_radar_zoom)
	_move_sectors(false)
	_show_sectors_hint()

# Lo inverso: la pantalla vuelve a RadarViewport (la mesa de cerca la sigue enseñando) y la vista se
# aleja; por el camino la mesa de cerca vuelve a ser la de la oficina.
func _close_sectors() -> void:
	sectors_esc_hint.hide()
	_move_sectors(true)
	_zoom_out(_set_radar_zoom)

# Zoom de 0 a 1: la oficina se acerca tal cual hasta que la caja de la mesa ocupa justo la de la mesa de
# cerca. La mesa está tumbada y se ve chafada, así que al acercarse la vista también se inclina hacia ella
# (se estira más en vertical). La mesa de la oficina va en trapecio y con su canto delante; para que se
# vea girar hacia ella, en CLOSE_UP_SWAP_AT la sustituye la de cerca dibujada con esa misma forma
# (`tilt` 1), que desde ahí se endereza (`tilt` a 0) hasta verse de frente al acabar. La de cerca va pegada
# a la oficina: con su misma escala y desplazamiento, así que acompaña el movimiento.
func _set_radar_zoom(amount: float) -> void:
	var table: Rect2 = RadarConsole.get_table_rect()
	var body: Rect2 = sectors_close_up.get_body_rect()
	var final_scale: Vector2 = body.size / table.size
	var final_offset: Vector2 = body.position - table.position * final_scale
	_zoom_office(table.position, final_scale, body.position, amount, true)
	sectors_close_up.set_tilt(1.0 - smoothstep(CLOSE_UP_SWAP_AT, 1.0, amount), final_scale, final_offset)
	# La de cerca está dibujada en su sitio final: se le aplica la transformación de la oficina sin la del
	# final (con `amount` 1 queda tal cual).
	var ratio: Vector2 = office.scale / final_scale
	sectors_close_up.scale = ratio
	sectors_close_up.position = office.position - final_offset * ratio
	sectors_close_up.visible = amount >= CLOSE_UP_SWAP_AT

# La mesa enseña solo el contenido de Sectores (con un margen), para que se lea mejor.
func _update_screen_rect() -> void:
	_screen_rect = levels_panel.get_rect().grow_individual(SCREEN_MARGIN.x, SCREEN_MARGIN.y, SCREEN_MARGIN.x, SCREEN_MARGIN.y) 			.intersection(Rect2(Vector2.ZERO, VIEW_SIZE))
	radar_console.set_screen_texture(radar_viewport.get_texture(),
			Rect2(_screen_rect.position / VIEW_SIZE, _screen_rect.size / VIEW_SIZE))
	sectors_close_up.set_screen(_screen_rect, radar_viewport.get_texture(), VIEW_SIZE)
	if _panel == level_selection_panel and not _zooming:
		_set_radar_zoom(1.0)

# La pista va centrada debajo de la ficha. La pantalla de Sectores ocupa la vista entera tanto en
# RadarViewport como encima del menú, así que la posición de la ficha vale en los dos sitios.
func _place_sectors_hint() -> void:
	var card: Rect2 = Rect2(sector_card.get_global_rect().position, sector_card.size)
	sectors_esc_hint.size.x = card.size.x
	sectors_esc_hint.position = Vector2(card.position.x, roundf(card.end.y + SECTORS_HINT_MARGIN))

# La pista aparece con un fundido al acabar de acercarse a la mesa.
func _show_sectors_hint() -> void:
	_place_sectors_hint()
	sectors_esc_hint.modulate.a = 0.0
	sectors_esc_hint.show()
	create_tween().tween_property(sectors_esc_hint, "modulate:a", 1.0, FADE_TIME)

# La pantalla de Sectores se pinta en RadarViewport (la enseña la mesa) o encima de la oficina.
func _move_sectors(into_viewport: bool) -> void:
	level_selection_panel.reparent(radar_viewport if into_viewport else self, false)
	if not into_viewport:
		move_child(level_selection_panel, _sectors_index)

# RadarViewport y CloseUpViewport a la resolución real de la pantalla, para que su textura se vea igual que el menú.
func _fit_viewports() -> void:
	var stretch: float = maxf(get_viewport().get_final_transform().x.x, 1.0)
	for viewport: SubViewport in [radar_viewport, close_up_viewport, navedex_viewport]:
		viewport.size = Vector2i((VIEW_SIZE * stretch).ceil())
		viewport.size_2d_override = Vector2i(VIEW_SIZE)

# Zoom con cambio en marcha a un panel de cerca que no se pinta solo en trapecio (la Navedex, la consola
# de opciones): como la mesa del radar, la oficina se acerca hasta que la caja de `face` (el objeto en la
# vista, en trapecio) ocupa la de `body` (el panel de frente, en el menú), y en CLOSE_UP_SWAP_AT el
# panel sustituye al objeto con su misma forma y se endereza hasta verse de frente al acabar. Con
# `inner`, la parte `body_inner` del panel (la pantalla de la Navedex) cae justo en ese trapecio del
# objeto (la pantalla de la tablet), así que coinciden el contorno y la pantalla a la vez. Mientras,
# `panel` se pinta en `viewport` y CloseUpTilt lo lleva al trapecio, pegado a la oficina como la mesa
# de cerca; con `amount` 1 sale a MainMenu y queda encima, igual.
func _set_tilted_zoom(face: SectorsCloseUp.Trapezoid, body: Rect2, panel: Control, viewport: SubViewport, amount: float,
		inner: SectorsCloseUp.Trapezoid = null, body_inner: Rect2 = Rect2()) -> void:
	var left: float = minf(face.tl, face.bl)
	var bounds: Rect2 = Rect2(left, face.top, maxf(face.tr, face.br) - left, face.bottom - face.top)
	var final_scale: Vector2 = body.size / bounds.size
	var final_offset: Vector2 = body.position - bounds.position * final_scale
	_zoom_office(bounds.position, final_scale, body.position, amount, true)
	var tilting: bool = amount >= CLOSE_UP_SWAP_AT and amount < 1.0
	_move_close_up(panel, viewport, amount < 1.0)
	close_up_tilt.visible = tilting
	if not tilting:
		return
	var tilt: float = 1.0 - smoothstep(CLOSE_UP_SWAP_AT, 1.0, amount)
	# Como la mesa de cerca: el trapecio en su sitio final y luego con la transformación de la oficina
	# sin la del final.
	var ratio: Vector2 = office.scale / final_scale
	var to_screen: Vector2 = office.position - final_offset * ratio
	var shape: SectorsCloseUp.Trapezoid = SectorsCloseUp.Trapezoid.from_rect(body).lerp_to(
			face.transformed(final_scale, final_offset), tilt).transformed(ratio, to_screen)
	var inner_shape: SectorsCloseUp.Trapezoid = null
	if inner != null:
		inner_shape = SectorsCloseUp.Trapezoid.from_rect(body_inner).lerp_to(
				inner.transformed(final_scale, final_offset), tilt).transformed(ratio, to_screen)
	close_up_tilt.texture = viewport.get_texture()
	close_up_tilt.place(shape, body, inner_shape, body_inner)

# El panel de cerca se pinta en `viewport` (lo enseñan CloseUpTilt y, la Navedex, la tablet) o en su
# sitio de MainMenu.
func _move_close_up(panel: Control, viewport: SubViewport, into_viewport: bool) -> void:
	if (panel.get_parent() == viewport) == into_viewport:
		return
	if into_viewport:
		panel.reparent(viewport, false)
	else:
		panel.reparent(self, false)
		move_child(panel, _close_up_indexes[panel])

# --- Consola de opciones -------------------------------------------------------------------

# Zoom de 0 a 1 con cambio en marcha (_set_tilted_zoom): la consola de la oficina (su trapecio
# OfficeLayout.CENTER.opt.quad) se cambia por la de cerca, que se endereza. La de cerca es opaca y su
# trapecio siempre cubre el de la oficina, así que no hace falta ocultar la de la oficina.
func _set_options_zoom(amount: float) -> void:
	var quad: Array = OfficeLayout.CENTER.opt.quad
	var face: SectorsCloseUp.Trapezoid = SectorsCloseUp.Trapezoid.new(quad[0][1], quad[2][1] + 1, quad[0][0], quad[1][0],
			quad[3][0], quad[2][0])
	_set_tilted_zoom(face, options_close_up.get_body_rect(), options_close_up, close_up_viewport, amount)
	options_close_up.visible = amount >= CLOSE_UP_SWAP_AT
	_show_continuation(center_continuation, right_view, amount)
	# El destello del tubo de la barra de luz sigue por la continuación en vez de cortarse en el borde.
	center_lights.overflow_right = int(center_continuation.size.x) if center_continuation.visible else 0

# --- Monitor de stats ----------------------------------------------------------------------

# Zoom de 0 a 1: el monitor de la vista izquierda se acerca, a StatsCloseUp.BODY_SCALE, hasta que su
# pantalla ocupa la de StatsCloseUp (en píxeles enteros, como de cerca). No cambia de pantalla: lo que se
# ve de cerca es la oficina acercada, y StatsCloseUp, que no pinta nada, solo aparece al final para el ratón.
func _set_stats_zoom(amount: float) -> void:
	var screen: Array = OfficeLayout.LEFT.stats.screen
	_zoom_office(Vector2(screen[0], screen[1]), Vector2.ONE * StatsCloseUp.BODY_SCALE,
			stats_close_up.get_screen_rect().position, amount, true)
	stats_close_up.visible = amount >= 1.0
	_show_continuation(left_continuation, center_view, amount)

# --- Panel de acceso -----------------------------------------------------------------------

# Zoom de 0 a 1: el panel de acceso de la vista izquierda se acerca, a AccessCloseUp.BODY_SCALE, hasta
# ocupar el sitio de AccessCloseUp. No cambia de pantalla: lo que se ve de cerca es la oficina acercada
# (AccessPanel pinta la pantallita y las teclas), y AccessCloseUp, que no pinta nada, solo aparece al
# final para el ratón y el teclado. Los rótulos de las teclas se van viendo al acercarse.
func _set_access_zoom(amount: float) -> void:
	var panel: Array = OfficeLayout.LEFT.access.rect
	_zoom_office(Vector2(panel[0], panel[1]), Vector2.ONE * AccessCloseUp.BODY_SCALE,
			access_close_up.get_body_rect().position, amount, true)
	access_panel.labels_alpha = smoothstep(ACCESS_LABELS_FADE_START, 1.0, amount)
	access_close_up.visible = amount >= 1.0

# Efecto de cada código, y la pantallita del panel dice cuál ha sido. Las luces se repiten cada vez; el
# dinero, una sola vez por partida; el logro solo avisa la primera.
func _on_access_code_accepted(code: String) -> void:
	match code:
		AccessCloseUp.CODE_LIGHTS:
			# No se puede repetir seguido: hay que esperar LIGHT_SHOW_COOLDOWN.
			if Time.get_ticks_msec() < _party_ready_msec:
				access_close_up.show_result("ACCESS_RESULT_COOLDOWN")
			else:
				_party_ready_msec = Time.get_ticks_msec() + roundi(LIGHT_SHOW_COOLDOWN * 1000.0)
				_party_pending = true
				access_close_up.show_result("ACCESS_RESULT_LIGHTS")
		AccessCloseUp.CODE_MONEY:
			if GameState.use_code(code):
				GameState.add_bonus_money(CODE_BONUS_MONEY)
				access_close_up.show_result("ACCESS_RESULT_MONEY")
			else:
				access_close_up.show_result("ACCESS_RESULT_USED")
		AccessCloseUp.CODE_HACKER:
			GameState.unlock_hacker()
			access_close_up.show_result("ACCESS_RESULT_HACKER")

# Se aleja del panel de acceso y, si se ha puesto el modo fiesta, empieza ahora, que ya se ve la oficina.
func _close_access() -> void:
	await _zoom_out(_set_access_zoom)
	if _party_pending:
		_party_pending = false
		_light_show()

# Modo fiesta: baja la bola de discoteca, los pilotos pasan por el arcoíris y la oficina entera se
# tiñe; al acabar todo vuelve a su color.
func _light_show() -> void:
	OfficeLights.party_until_msec = Time.get_ticks_msec() + roundi(LIGHT_SHOW_TIME * 1000.0)
	disco_ball.play(LIGHT_SHOW_TIME)
	if _light_tween:
		_light_tween.kill()
	_light_tween = create_tween()
	_light_tween.tween_method(_tint_office, 0.0, 1.0, LIGHT_SHOW_TIME)

# Tinte de la oficina en el modo fiesta (t de 0 a 1): da vueltas al arcoíris; entra y sale en el
# primer y el último 10 %.
func _tint_office(t: float) -> void:
	var hue: Color = Color.from_hsv(fmod(t * LIGHT_SHOW_TURNS, 1.0), 0.6, 1.0)
	office.modulate = Color.WHITE.lerp(hue, minf(smoothstep(0.0, 0.1, t), smoothstep(1.0, 0.9, t)) * 0.6)

# --- Tablet del archivo --------------------------------------------------------------------

# Zoom de 0 a 1 con cambio en marcha (_set_tilted_zoom): la tablet de la oficina se cambia por el
# terminal de la Navedex con su contorno y su pantalla sobre los de la tablet (la pantalla ya es la
# misma: la tablet enseña la de la Navedex), y se endereza. El terminal tiene huecos (asas, esquinas
# cortadas), así que la tablet de la oficina se oculta mientras se ve el de cerca.
func _set_tablet_zoom(amount: float) -> void:
	_set_tilted_zoom(archive_tablet.get_face(), navedex.get_body_rect(), navedex, navedex_viewport, amount,
			archive_tablet.get_screen_face(), navedex.get_screen_rect())
	archive_tablet.visible = amount < CLOSE_UP_SWAP_AT

# --- Selección de sector (radar) -----------------------------------------------------------

# Vuelve a leer el progreso en el radar y la ficha (el radar ya lo lee al crearse).
func _refresh_sectors() -> void:
	sector_radar.refresh()
	_on_sector_selected(sector_radar.selected_index)

func _on_sector_selected(index: int) -> void:
	sector_card.show_level(index, sector_radar.get_level_state(index) if index >= 0 else SectorRadar.ContactState.LOCKED)

func _on_sector_launched(index: int) -> void:
	# El sector del jefe aún no tiene nivel.
	if index >= GameData.levels.size():
		return
	_open_level(GameData.levels[index])

func _on_deploy_pressed() -> void:
	if sector_radar.selected_index >= 0:
		_on_sector_launched(sector_radar.selected_index)

# --- Salir ---------------------------------------------------------------------------------

func _close_quit_confirm() -> void:
	quit_confirm.hide()
	exit_door.held = false

# La puerta abre la misma confirmación que Escape.
func _on_exit_door_pressed() -> void:
	if _leaving or _jumping or _zooming or _panel or quit_confirm.visible:
		return
	quit_confirm.show()
	exit_door.held = true

# "Salir" de la confirmación: vuelve a la pantalla de inicio sin esperar a la puerta.
func _on_quit_button_pressed() -> void:
	if _leaving:
		return
	_leaving = true
	_go_to_start_screen()

# Tapa la pantalla desde el centro, cambia a StartScreen (a mano, como en "Cambio de escena") y la destapa.
func _go_to_start_screen() -> void:
	var wipe: ScreenWipe = ScreenWipe.new()
	get_tree().root.add_child(wipe)
	var center: Vector2 = get_viewport_rect().size / 2.0
	await wipe.cover(center, START_COVER_TIME)
	var tree: SceneTree = get_tree()
	var start: Node = load(START_SCREEN_PATH).instantiate()
	tree.root.add_child(start)
	tree.current_scene = start
	queue_free()
	wipe.uncover(center, START_UNCOVER_TIME)

# --- Salto al hiperespacio -----------------------------------------------------------------

## Lanza el nivel de emergencia (el nivel de prueba del tutorial) con el salto al hiperespacio de siempre.
## Antes suena la llamada de socorro de NOVA (IntroDialog); mientras, el menú no responde (_jumping).
func open_emergency() -> void:
	if _jumping:
		return
	_jumping = true
	await intro_dialog.play()
	_jumping = false
	_open_level(GameData.emergency_level)

func _open_level(data: LevelData) -> void:
	if _jumping or _zooming:
		return
	_jumping = true
	# Las explosiones del nivel (lo más lento de cargar) se generan en otros hilos mientras dura el salto.
	ExplosionCache.start_warm_up(GameState.available_turrets(data))
	# Desde Sectores, primero se cierra la mesa para que el salto se vea por el ventanal.
	if _panel == level_selection_panel:
		await _leave_sectors()
	await _hyperspace_jump()
	var game: Game = preload("res://scenes/Game.tscn").instantiate()
	game.level_data = data
	game.from_hyperspace = true
	var tree: SceneTree = get_tree()
	tree.root.add_child(game)
	tree.current_scene.queue_free()
	tree.current_scene = game

# El zoom inverso de la mesa del radar, sin soltar el panel: PanelDim sigue tapando la oficina al ratón
# hasta que se cambia de escena.
func _leave_sectors() -> void:
	sectors_esc_hint.hide()
	_move_sectors(true)
	_zoom_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_zoom_tween.tween_method(_set_radar_zoom, 1.0, 0.0, ZOOM_TIME)
	await _zoom_tween.finished
	_set_radar_zoom(0.0)

# Estrellas en líneas desde el ventanal y destello blanco que cubre el menú antes de cargar el nivel.
# Sin la oficina (el nivel de emergencia, que solo enseña el espacio) las líneas salen del centro de la
# pantalla.
func _hyperspace_jump() -> void:
	var flash: ColorRect = ColorRect.new()
	flash.color = Color(1, 1, 1, 0)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(flash)
	star_field.warp_center = WINDOW_CENTER if office.visible else VIEW_SIZE / 2.0
	await star_field.warp(WARP_TIME)
	# Si aún queda por generar, se espera con las estrellas a la vista y no con la pantalla en blanco.
	while not ExplosionCache.is_warm_up_done():
		await get_tree().process_frame
	ExplosionCache.finish_warm_up()
	var tween: Tween = create_tween()
	tween.tween_property(flash, "color:a", 1.0, FLASH_TIME)
	await tween.finished

# --- Vuelta de un nivel --------------------------------------------------------------------

# Al llegar de un nivel la pantalla está tapada por el barrido: se destapa y mientras no responde nada.
func _arrive() -> void:
	if arrival_wipe == null:
		return
	_jumping = true
	# Los dos primeros fotogramas de la oficina son lentos (~0,2 s y ~0,08 s): pasan aún tapados.
	for i: int in ARRIVE_SLOW_FRAMES:
		await get_tree().process_frame
	await arrival_wipe.uncover(get_viewport_rect().size / 2.0, ARRIVE_UNCOVER_TIME)
	arrival_wipe = null
	_jumping = false
