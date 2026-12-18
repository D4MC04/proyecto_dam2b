extends Node
class_name Game

const ENTER_FADE_TIME: float = 0.2
# Vuelta a la oficina: el barrido tapa desde el centro, como al salir de la pantalla de inicio.
const MENU_COVER_TIME: float = 0.7
const MAIN_MENU_PATH: String = "res://scenes/MainMenu.tscn"

@export var level_data: LevelData
var from_hyperspace: bool = false

@onready var level: Level = $Level
@onready var ui: LevelUI = $LevelUI

var _level_scene: PackedScene
var _transitioning: bool = false
# El nivel es el nivel de emergencia (el nivel de prueba del tutorial), no un sector.
var _is_emergency: bool = false
# El nivel de emergencia se ha ganado (salió su pantalla de victoria): NOVA felicita en la oficina.
var _emergency_won: bool = false

func _ready() -> void:
	_level_scene = load(level.scene_file_path)
	ui.action_requested.connect(_on_action_requested)
	_setup_level()
	if from_hyperspace:
		_fade_in_from_white()

# Al perder el foco de la ventana (Alt+Tab) se abre la pausa, salvo que la opción esté desactivada.
func _notification(what: int) -> void:
	if what != NOTIFICATION_APPLICATION_FOCUS_OUT:
		return
	if _transitioning or not Settings.get_value(&"pause_on_focus_loss"):
		return
	ui.pause_if_playing()

# Fundido desde blanco al llegar del salto al hiperespacio.
func _fade_in_from_white() -> void:
	await _fade_white(1.0, 0.0)

# Cubre la pantalla de blanco con alfa inicial y la lleva a alfa final; al llegar a 0 se libera.
# El tween sigue corriendo con el árbol en pausa (pantallas de victoria y derrota).
func _fade_white(from_alpha: float, to_alpha: float, layer: CanvasLayer = null) -> CanvasLayer:
	var white: ColorRect
	if layer == null:
		layer = CanvasLayer.new()
		layer.layer = 100
		white = ColorRect.new()
		white.set_anchors_preset(Control.PRESET_FULL_RECT)
		white.mouse_filter = Control.MOUSE_FILTER_STOP
		layer.add_child(white)
		add_child(layer)
	else:
		white = layer.get_child(0)
	white.color = Color(1, 1, 1, from_alpha)
	var tween: Tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(white, "color:a", to_alpha, ENTER_FADE_TIME)
	await tween.finished
	if to_alpha == 0.0:
		layer.queue_free()
	return layer

func _setup_level() -> void:
	level.setup(level_data)
	# Solo en depuración con argumentos de prueba: dinero y oleada de partida (antes de preparar la UI).
	DevLaunch.apply_to_level(level, level_data)
	level.lost.connect(_on_level_lost)
	level.won.connect(_on_level_won)
	# Posición del nivel en la lista + 1; 0 si no está (no se muestra número)
	var level_number: int = GameData.levels.find(level_data) + 1
	level.build_manager.tutorial_hints = ui.tutorial_hints
	ui.setup_powers(level.get_node(^"Powers"))
	ui.setup(level.game_state, level.turrets, level_number, level_data.sector_name, level.spawner, level.base)
	_is_emergency = level_data == GameData.emergency_level
	_emergency_won = false
	# Las partidas de prueba no se apuntan.
	if GameState.run_log != null and not DevLaunch.is_active():
		level.start_recording(GameState.run_log, level_number)
	if _is_emergency:
		ui.start_emergency(level)
	else:
		ui.start_powers_tutorial(level)
	DevLaunch.apply_to_ui(ui, level_data)

func _on_level_lost() -> void:
	GameState.flush()
	# La UI recibe el resumen ya hecho; no lee el nivel por su cuenta.
	ui.show_run_stats(level.get_run_stats())
	ui.set_state(LevelUI.UiState.LOST)

func _on_level_won() -> void:
	# Si no está en la lista (el nivel de emergencia), find devuelve -1 y el número es 0.
	var number: int = GameData.levels.find(level_data) + 1
	# Lo que se desbloquea se enseña en la propia pantalla de victoria, después de las estrellas.
	var unlocks: Array[UnlockInfo] = GameState.complete_emergency() if _is_emergency else GameState.complete_level(number)
	var stars: int = GameState.stars_for_health(level.base.health, level.base.max_health)
	GameState.record_level_stars(number, stars)
	ui.show_victory(stars, unlocks)
	# El nivel de emergencia sale con su pantalla de victoria, pero no cuenta como victoria ni da logros.
	if _is_emergency:
		_emergency_won = true
	else:
		GameState.register_win(number, level.base.health == level.base.max_health)
	ui.set_state(LevelUI.UiState.WON)

func _on_action_requested(action: LevelUI.Action) -> void:
	match action:
		LevelUI.Action.RESTART:
			_restart_level()
		LevelUI.Action.QUIT:
			# Solo en depuración con --retry: rendirse repite la prueba.
			if DevLaunch.surrender_restarts(level_data):
				_restart_level()
			else:
				_quit_to_menu()

# Barrido a blanco, cambio de nivel con la pantalla tapada y fundido de vuelta.
func _restart_level() -> void:
	if _transitioning:
		return
	_transitioning = true
	level.finish_recording(RunRecorder.Result.RESTARTED)
	var layer: CanvasLayer = await _fade_white(0.0, 1.0)
	var index: int = level.get_index()
	remove_child(level)
	level.queue_free()
	level = _level_scene.instantiate()
	add_child(level)
	move_child(level, index)
	_setup_level()
	_transitioning = false
	await _fade_white(1.0, 0.0, layer)

# Salir del nivel de emergencia (ganado, perdido, desde la pausa o con "Saltar") lo da por hecho: no se repite.
# Se vuelve siempre a la oficina, del nivel de emergencia y de cualquier sector. El nivel se congela (que no
# se pierda ni se gane mientras se tapa) y se cambia por una foto suya, que cuesta mucho menos de dibujar:
# así el barrido va fluido. El barrido la tapa desde el centro y la oficina lo destapa al llegar. No se
# pausa el árbol: en pausa Settings baja los fps y el barrido iría a saltos.
func _quit_to_menu() -> void:
	if _transitioning:
		return
	_transitioning = true
	if _is_emergency:
		GameState.complete_tutorial(_emergency_won)
	level.finish_recording(RunRecorder.Result.SURRENDERED)
	level.process_mode = Node.PROCESS_MODE_DISABLED
	await _freeze_to_snapshot()
	var wipe: ScreenWipe = ScreenWipe.new()
	var tree: SceneTree = get_tree()
	tree.root.add_child(wipe)
	await wipe.cover(get_viewport().get_visible_rect().size / 2.0, MENU_COVER_TIME)
	var menu: MainMenu = load(MAIN_MENU_PATH).instantiate()
	menu.arrival_wipe = wipe
	var old_scene: Node = tree.current_scene
	tree.root.remove_child(old_scene)
	old_scene.queue_free()
	tree.root.add_child(menu)
	tree.current_scene = menu

# Espera a que se dibuje el nivel sin la pantalla de pausa, victoria o derrota, lo fotografía y lo
# quita: desde aquí se ve la foto (en la capa de debajo del barrido), que cuesta mucho menos de dibujar.
func _freeze_to_snapshot() -> void:
	await RenderingServer.frame_post_draw
	var viewport: Viewport = get_viewport()
	var shot: TextureRect = TextureRect.new()
	shot.texture = ImageTexture.create_from_image(viewport.get_texture().get_image())
	shot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shot.mouse_filter = Control.MOUSE_FILTER_STOP
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = ScreenWipe.LAYER - 1
	# La foto es de la ventana entera, en píxeles de pantalla: se deshace el escalado de la ventana.
	layer.transform = viewport.get_final_transform().affine_inverse()
	layer.add_child(shot)
	add_child(layer)
	for node: Node in [level, ui]:
		remove_child(node)
		node.queue_free()
