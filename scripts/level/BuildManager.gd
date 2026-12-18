extends Node
class_name BuildManager

## Se ha comprado una torreta nueva y está puesta en la casilla `cell`.
signal turret_built(turret: Turret, cell: Vector2i)
## Una torreta se ha mejorado: `turret` es la nueva, ya en el sitio de la de antes.
signal turret_upgraded(turret: Turret)

@export var grid: Grid
@export var turret_scene: PackedScene
# Mientras se apunta el meteorito no se coloca ni se selecciona nada.
@export var powers: Powers

const RANGE_BORDER_COLOR: Color = Color("40e0f0")
const RANGE_FILL_COLOR: Color = Color(0.25, 0.88, 0.94, 0.08)
# Ninguna casilla: _tutorial_allows sin casilla concreta.
const NO_CELL: Vector2i = Vector2i(-9999, -9999)

var state: LevelState
## Lo pone Game; con el tutorial en marcha decide si se puede construir o seleccionar.
var tutorial_hints: TutorialHints

var _preview: Node2D
var _range: Node2D
# La torreta de la vista previa en reposo (base y cañón), semitransparente como un todo.
var _ghost: CanvasGroup
var _base_sprite: AnimatedSprite2D
var _cannon_sprite: AnimatedSprite2D
var _last_cell: Vector2i = Vector2i(-9999, -9999)
var _last_data: TurretData
# A false cuando el nivel ha acabado: no se coloca nada ni se enseña la vista previa.
var _building: bool = true

## Deja de colocar torretas y oculta la vista previa para el resto de la partida.
func stop_building() -> void:
	_building = false
	_hide_preview()

## Dónde se pinta la vista previa: en el mundo (null, lo normal) o bajo `parent`, que tiene que llevar la
## transformación del mundo. El tutorial la sube encima de su oscurecido para que no salga oscurecida.
func set_preview_parent(parent: Node2D) -> void:
	var target: Node = parent if parent != null else self
	if _preview.get_parent() == target:
		return
	_preview.reparent(target, false)
	_preview.reset_physics_interpolation()

func _notification(what: int) -> void:
	# Si la vista previa está fuera (subida por el tutorial), se va con este nodo.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_preview) and _preview.get_parent() != self:
		_preview.visible = false
		_preview.queue_free()

func _ready() -> void:

	_preview = Node2D.new()
	add_child(_preview)
	_preview.visible = false

	_range = Node2D.new()
	_preview.add_child(_range)
	_range.draw.connect(_draw_range)

	# CanvasGroup: la transparencia se aplica a la torreta entera, sin que la base se vea a través del cañón.
	_ghost = CanvasGroup.new()
	_ghost.self_modulate = Color(1, 1, 1, 0.6)
	_preview.add_child(_ghost)
	_base_sprite = AnimatedSprite2D.new()
	_ghost.add_child(_base_sprite)
	_cannon_sprite = AnimatedSprite2D.new()
	_ghost.add_child(_cannon_sprite)

func _unhandled_input(event: InputEvent) -> void:

	if state == null or not _building or powers.is_aiming():
		return

	if event is InputEventMouseMotion:
		_update_preview(get_viewport().get_mouse_position())

	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_try_place(get_viewport().get_mouse_position())
		elif event.button_index == MOUSE_BUTTON_RIGHT and _tutorial_allows(TutorialHints.Action.RELEASE_TURRET):
			state.selected_turret = null
			_hide_preview()

func _try_place(mouse_pos: Vector2) -> void:

	var cell: Vector2i = grid.slot_at(mouse_pos)
	var data: TurretData = state.selected_turret
	if grid.turrets.has(cell):
		# Clic en una torreta ya colocada: se selecciona (ficha, vender y mejorar);
		# si ya lo estaba, se suelta todo.
		if _tutorial_allows(TutorialHints.Action.SELECT_PLACED, cell):
			if grid.turrets[cell] == state.sellable_turret:
				_deselect_all()
				return
			state.inspect_placed(grid.turrets[cell])
			# Solo una seleccionada a la vez: se suelta la de la tienda.
			if _tutorial_allows(TutorialHints.Action.RELEASE_TURRET):
				state.selected_turret = null
				_hide_preview()
		return

	# Clic donde no se puede construir (el espacio, o cualquier sitio sin torreta de la tienda elegida):
	# se suelta todo, la torreta de la tienda y la colocada (ficha, botones y alcance).
	if data == null or not grid.can_build(cell):
		if _tutorial_allows(TutorialHints.Action.RELEASE_TURRET):
			_deselect_all()
		return

	if not _tutorial_allows(TutorialHints.Action.BUILD, cell):
		return

	if not state.spend_money(data.cost):
		return

	var turret: Node = turret_scene.instantiate()
	turret.data = data
	_add_turret(turret, cell)
	turret.play_build()

	grid.register_turret(cell, turret)
	state.turret_placed.emit()
	turret_built.emit(turret, cell)
	GameState.add_stat("built_" + data.resource_path.get_file().get_basename())

	_hide_preview()

# Cuelgan siempre ordenadas por casilla: así atacan en el mismo orden se construyan en el que se construyan.
func _add_turret(turret: Turret, cell: Vector2i) -> void:
	turret.position = grid.center(cell)
	add_child(turret)
	for child: Node in get_children():
		var other: Turret = child as Turret
		if other != null and (other.position.y > turret.position.y
				or (other.position.y == turret.position.y and other.position.x > turret.position.x)):
			move_child(turret, other.get_index())
			return

# Sin tutorial en marcha (o fuera del nivel de emergencia) todo está permitido. Con `cell`, además, el
# tutorial puede pedir un hueco o una torreta concretos (ver TutorialHints.allows_at).
func _tutorial_allows(action: TutorialHints.Action, cell: Vector2i = NO_CELL) -> bool:
	if tutorial_hints == null:
		return true
	return tutorial_hints.allows(action) if cell == NO_CELL else tutorial_hints.allows_at(action, cell)

func _deselect_all() -> void:
	state.selected_turret = null
	state.inspected = null
	_hide_preview()

## Mejora la torreta colocada seleccionada: la sustituye por su versión mejorada en la misma casilla.
## Sin torreta seleccionada, sin mejora o sin dinero no hace nada.
func upgrade_selected() -> void:
	var old: Turret = state.sellable_turret
	if not _building or not is_instance_valid(old) or old.data.fusion == null:
		return
	var fused: TurretData = old.data.fusion
	if not state.spend_money(fused.cost):
		return
	var cell: Vector2i = grid.cell(old.global_position)
	var turret: Turret = turret_scene.instantiate()
	turret.data = fused
	turret.kills = old.kills
	turret.damage_dealt = old.damage_dealt
	turret.damage_record = old.damage_record
	var old_aims: bool = old.aims_cannon()
	var cannon_rotation: float = old.cannon.rotation
	# Se saca del árbol ya (tree_exiting libera la casilla) para que no borre el registro de la nueva.
	remove_child(old)
	old.queue_free()
	_add_turret(turret, cell)
	# El cañón sigue apuntando a donde apuntaba, también durante la animación de mejora.
	if old_aims and turret.aims_cannon():
		turret.cannon.rotation = cannon_rotation
		turret.cannon.reset_physics_interpolation()
	turret.play_upgrade()
	# Aparte de `built_`, para no cambiar la torreta favorita.
	GameState.add_stat("upgraded_" + fused.resource_path.get_file().get_basename())
	GameState.register_fusion(fused)
	grid.register_turret(cell, turret)
	turret_upgraded.emit(turret)
	state.inspect_placed(turret)
	_update_preview(get_viewport().get_mouse_position())

func _update_preview(mouse_pos: Vector2) -> void:

	var data: TurretData = state.selected_turret
	if data == null:
		_hide_preview()
		return
	var cell: Vector2i = grid.slot_at(mouse_pos)
	# La vista previa solo se enseña en casillas libres.
	if not grid.can_build(cell):
		_hide_preview()
		return

	if data != _last_data:
		# Solo al cambiar de torreta: al moverse de casilla el reposo sigue sin reiniciarse.
		_base_sprite.sprite_frames = data.sprite_frames
		_cannon_sprite.sprite_frames = data.cannon
		IdlePreview.play_idle(_base_sprite)
		IdlePreview.play_idle(_cannon_sprite)
	if cell != _last_cell or data != _last_data:
		_last_cell = cell
		_last_data = data
		# position y no global_position: vale igual en el mundo y subida por el tutorial (set_preview_parent).
		_preview.position = grid.center(cell)
		_range.queue_redraw()
	grid.set_preview_cell(cell)
	_preview.visible = true

func _hide_preview() -> void:

	_preview.visible = false
	# La vitrina de la Navedex usa un BuildManager sin Grid.
	if grid != null:
		grid.set_preview_cell(Vector2i(-9999, -9999))
	_last_cell = Vector2i(-9999, -9999)
	_last_data = null

func _draw_range() -> void:
	if _last_data == null:
		return
	# El Amplificador no ataca: enseña su aura en ámbar.
	if _last_data.is_amplifier():
		AmpAura.draw_circle_aura(_range, _last_data.attack_range)
	elif _last_data.orbit and _last_data.attack_range is CircleShape2D:
		# Torretas de órbita: los anillos por los que giran las cargas.
		_last_data.orbit.draw_rings(_range, (_last_data.attack_range as CircleShape2D).radius, RANGE_FILL_COLOR, RANGE_BORDER_COLOR)
	else:
		draw_range_circle(_range, _last_data.attack_range, _last_data.min_range)

# Pinta el alcance en "canvas" (solo dentro de su _draw): relleno tenue y borde cian pixelado de 1 px.
# Con min_range > 0 es un anillo: relleno solo entre los dos radios y borde también por dentro.
static func draw_range_circle(canvas: CanvasItem, shape: Shape2D, min_range: float = 0.0) -> void:
	var circle: CircleShape2D = shape as CircleShape2D
	if circle == null:
		return
	if min_range > 0.0:
		var width: float = circle.radius - min_range
		canvas.draw_arc(Vector2.ZERO, min_range + width / 2.0, 0.0, TAU, 96, RANGE_FILL_COLOR, width, false)
		canvas.draw_arc(Vector2.ZERO, min_range, 0.0, TAU, 96, RANGE_BORDER_COLOR, 1.0, false)
	else:
		canvas.draw_circle(Vector2.ZERO, circle.radius, RANGE_FILL_COLOR)
	canvas.draw_arc(Vector2.ZERO, circle.radius, 0.0, TAU, 96, RANGE_BORDER_COLOR, 1.0, false)
