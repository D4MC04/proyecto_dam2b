class_name Navedex
extends Control
## Archivo del menú, dentro de la tablet de la oficina (MainMenu se acerca a ella y esto aparece encima):
## el terminal de frente con sus botones físicos NAVES / TORRETAS / Volver. En la pantalla, lo elegido
## manda: arriba la vitrina con su escena en vivo (NavedexShowcase), debajo nombre, una pestaña por
## versión (torretas), descripción y stats con barra en una columna, y abajo un carrusel para elegir. Las
## naves no vistas se ven en silueta, y las torretas sin desbloquear y las mejoras nunca construidas, con
## el candado de la tienda; todas con "???".

signal back_pressed

const ENEMY_DIR: String = "res://resources/enemy_data/"
const ENEMY_FILES: Array[String] = [
	"dart_rojo", "wasp", "streak", "vanguard", "nave_normal", "nave_agresiva", "cruiser", "shell",
	"ariete", "acorazado", "nodriza", "reparadora",
	"damper",
	"espectro", "divisora", "fragmento_divisora_central",
	"saboteadora",
]
const TURRET_DIR: String = "res://resources/turret_data/"
# Solo las torretas base; sus mejoras (si las hay) se ven en sus pestañas.
const TURRET_FILES: Array[String] = [
	"turret", "minigun", "rocket_launcher", "cryo", "disintegrator", "rail", "tesla", "amplifier", "orbiter", "miner",
]
const TAB_ENEMIES: int = 0
const TAB_TURRETS: int = 1
const CELL_SCENE: PackedScene = preload("res://scenes/level_ui/EnemyCell.tscn")
const UNKNOWN_TEXT: String = "???"
# Carrusel: celdas a la vista (la del medio es la elegida) y su lado.
const SLIDE_TIME: float = 0.18
const CAROUSEL_CELLS: int = 5
const CELL_SIZE: int = 40
const ARROW_SIZE: int = 28
# Aumento del terminal dibujado y sus piezas en píxeles del terminal (como tablet.png, de frente).
# MainMenu acerca la oficina hasta ese aumento, así que queda encima de la tablet de la oficina.
const SCALE: int = 3
# Alto de la vitrina: mínimo en las naves y fijo en las torretas (cabe con la que más texto lleva).
const TURRET_SHOWCASE_HEIGHT: float = 112.0
const FRAME_SIZE: Vector2i = Vector2i(147, 178)
# Carcasa (con las esquinas de arriba a la izquierda y abajo a la derecha cortadas), asas y pantalla.
const BODY_RECT: Rect2i = Rect2i(8, 0, 131, 178)
const BODY_CUT: int = 8
const BODY_COLOR: Color = Color("#3a4256")
const HANDLES: Array[Rect2i] = [Rect2i(0, 54, 11, 70), Rect2i(136, 54, 11, 70)]
const SCREEN_RECT: Rect2i = Rect2i(15, 17, 117, 132)
# Pilotos encima de los botones físicos (centro en x) y fila de la tira de luz bajo la pantalla.
const BUTTON_LEDS: Array[int] = [32, 74, 115]
const LIGHT_STRIP_Y: int = 153
# Márgenes de cada fila de stat (horizontal, vertical).
const STAT_MARGIN: Vector2i = Vector2i(3, 0)
# Lo que tarda una barra de stat en ir de su largo anterior al nuevo.
const BAR_TIME: float = 0.25
# Grosor de la línea cian de abajo de cada barra, en píxeles del juego.
const BAR_LINE: float = 2.0
# Hueco que gana cada fila por abajo para que esa línea no pise las letras. Con más no caben las 8 filas.
const BAR_ROOM: int = 1
# Grupo de los rellenos de las barras, para repintar sus líneas.
const BAR_GROUP: StringName = &"navedex_bars"
# Ficha de la habilidad de una nave: color de su borde y su título, y relleno.
const ABILITY_COLOR: Color = Color("#ecb23c")
const ABILITY_BG_COLOR: Color = Color("#241a08")
# Pestañas de versión de torreta: alto, lado del mini icono y su margen izquierdo.
const VERSION_TAB_HEIGHT: int = 34
const VERSION_ICON_SIZE: int = 32
const VERSION_ICON_MARGIN: int = 4
const VERSION_TEXT_COLOR: Color = Color(0.7450981, 0.98039216, 1.0)

@onready var tablet: Control = %Tablet
@onready var showcase: NavedexShowcase = %Showcase
@onready var ships_button: Button = %ShipsButton
@onready var turrets_button: Button = %TurretsButton
@onready var version_tabs: HBoxContainer = %VersionTabs
@onready var name_label: Label = %NameLabel
@onready var description_label: Label = %DescriptionLabel
@onready var stat_rows: VBoxContainer = %StatRows
@onready var carousel: HBoxContainer = %Carousel
@onready var carousel_prev: Button = %CarouselPrev
@onready var carousel_next: Button = %CarouselNext

# Lo de la pestaña abierta y cuál está elegido.
var _entries: Array[InspectableData] = []
var _selected: int = 0
# Si estaba visible la última vez que emitió visibility_changed.
var _was_visible: bool = false
# Desplazamiento del carrusel al pasar de una entrada a otra (puestos que faltan por deslizar).
var _slide: float = 0.0
var _slide_tween: Tween
var _cells: Array[EnemyCell] = []
# El candado de cada celda, encima de ella.
var _locks: Array[TextureRect] = []
# Cadena de versiones de la torreta mostrada (base, mejora...) y cuál se ve.
var _versions: Array[TurretData] = []
var _version_index: int = 0
# Valor más alto de cada stat entre los de la pestaña, para escalar las barras.
var _stat_max: Dictionary[String, float] = {}
# Largo (0-1) que tiene ahora la barra de cada stat a la vista: de ahí sale la animación al cambiar.
var _bar_ratios: Dictionary[String, float] = {}
# Ficha de la habilidad: sale en lugar de la descripción en las naves vistas que tienen una.
var _ability_card: PanelContainer
var _ability_name: Label
var _ability_text: Label
# Ficha cifrada de una nave sin ver: sus barras y los textos de cada fila (etiqueta y valor, por fila).
var _cipher_bars: Array[ColorRect] = []
var _cipher_labels: Array[Label] = []

func _ready() -> void:
	%VolverButton.pressed.connect(back_pressed.emit)
	var group: ButtonGroup = ButtonGroup.new()
	ships_button.button_group = group
	turrets_button.button_group = group
	ships_button.pressed.connect(_open_tab.bind(TAB_ENEMIES))
	turrets_button.pressed.connect(_open_tab.bind(TAB_TURRETS))
	tablet.resized.connect(queue_redraw)
	for button: Button in [ships_button, turrets_button, %VolverButton]:
		_style_physical(button)
	for button: Button in [carousel_prev, carousel_next]:
		_style_arrow(button)
	carousel_prev.pressed.connect(_step.bind(-1))
	carousel_next.pressed.connect(_step.bind(1))
	# Las celdas del carrusel se crean una vez; al moverse solo cambia lo que enseñan.
	for i: int in CAROUSEL_CELLS:
		var cell: EnemyCell = CELL_SCENE.instantiate()
		cell.custom_minimum_size = Vector2(CELL_SIZE, CELL_SIZE)
		cell.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		cell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cell.toggle_mode = true
		carousel.add_child(cell)
		carousel.move_child(cell, carousel_next.get_index())
		cell.count_label.hide()
		@warning_ignore("integer_division")
		cell.pressed.connect(_step.bind(i - CAROUSEL_CELLS / 2))
		_cells.append(cell)
		var lock: TextureRect = TextureRect.new()
		lock.texture = TurretButton.get_locked_texture(Vector2i(CELL_SIZE, CELL_SIZE))
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(lock)
		_locks.append(lock)
	_build_ability_card()
	_open_tab(TAB_TURRETS)
	visibility_changed.connect(_on_visibility_changed)

# Un clic izquierdo fuera del terminal (el marco que pinta `_draw`) cierra la Navedex, como Volver.
func _gui_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	var frame: Rect2 = Rect2(tablet.position, Vector2(FRAME_SIZE) * SCALE)
	if not frame.has_point(click.position):
		accept_event()
		back_pressed.emit()

func _process(_delta: float) -> void:
	if is_visible_in_tree():
		if not _cipher_bars.is_empty():
			_update_cipher()
		# Los pilotos de los botones siguen a la pestaña.
		queue_redraw()
		# La línea de cada barra depende de dónde caiga en pantalla, y al moverse una fila no se repinta sola.
		get_tree().call_group(BAR_GROUP, &"queue_redraw")

# El terminal de frente, como tablet.png: asas, carcasa de metal con las esquinas cortadas y tornillos,
# pantalla con su aro, tira de luz y el piloto de cada botón (encendido el de la pestaña elegida).
# Los botones son ShipsButton, TurretsButton y VolverButton.
func _draw() -> void:
	draw_set_transform(tablet.position, 0.0, Vector2(SCALE, SCALE))
	for handle: Rect2i in HANDLES:
		OfficePaint.metal_box(self, handle)
		OfficePaint.rect(self, Rect2i(handle.position.x + (3 if handle.position.x == 0 else 5), handle.position.y + 4, 3, handle.size.y - 8), OfficePaint.OUTLINE)
	_cut_box(BODY_RECT, BODY_CUT, OfficePaint.OUTLINE)
	_cut_box(BODY_RECT.grow(-1), BODY_CUT - 1, OfficePaint.METAL)
	_cut_box(Rect2i(BODY_RECT.position + Vector2i(2, 2), BODY_RECT.size - Vector2i(3, 3)), BODY_CUT - 1, BODY_COLOR)
	for x: int in [BODY_RECT.position.x + 7, BODY_RECT.end.x - 10]:
		OfficePaint.screw(self, Vector2i(x, BODY_RECT.position.y + 6))
	OfficePaint.rect(self, SCREEN_RECT.grow(2), OfficePaint.WALL_LIGHT)
	OfficePaint.screen(self, SCREEN_RECT.grow(1))
	OfficePaint.rect(self, Rect2i(SCREEN_RECT.position.x + 2, LIGHT_STRIP_Y - 1, SCREEN_RECT.size.x - 4, 3), OfficePaint.OUTLINE)
	OfficePaint.rect(self, Rect2i(SCREEN_RECT.position.x + 3, LIGHT_STRIP_Y, SCREEN_RECT.size.x - 6, 1), OfficePaint.CYAN)
	for i: int in BUTTON_LEDS.size():
		var lit: bool = (ships_button.button_pressed if i == 0 else turrets_button.button_pressed if i == 1 else false)
		OfficePaint.rect(self, Rect2i(BUTTON_LEDS[i] - 4, LIGHT_STRIP_Y + 4, 8, 3), OfficePaint.OUTLINE)
		OfficePaint.rect(self, Rect2i(BUTTON_LEDS[i] - 3, LIGHT_STRIP_Y + 5, 6, 1), OfficePaint.CYAN if lit else OfficePaint.WALL_LIGHT)

# Caja con las esquinas de arriba a la izquierda y abajo a la derecha cortadas `cut` px en escalera, fila a fila.
func _cut_box(r: Rect2i, cut: int, color: Color) -> void:
	for y: int in r.size.y:
		var left: int = maxi(0, cut - y)
		var right: int = maxi(0, cut - (r.size.y - 1 - y))
		OfficePaint.rect(self, Rect2i(r.position.x + left, r.position.y + y, r.size.x - left - right, 1), color)

# Botón físico de la carcasa: metal con contorno grueso; el de la pestaña elegida, cian encendido.
func _style_physical(button: Button) -> void:
	var looks: Dictionary[String, Color] = {
		"normal": OfficePaint.METAL, "hover": OfficePaint.METAL_LIGHT,
		"pressed": OfficePaint.CYAN, "hover_pressed": OfficePaint.CYAN_LIGHT, "disabled": OfficePaint.METAL_DARK,
	}
	for state: String in looks:
		var style: StyleBoxFlat = StyleBoxFlat.new()
		style.bg_color = looks[state]
		style.set_border_width_all(SCALE)
		style.border_color = OfficePaint.OUTLINE
		style.anti_aliasing = false
		button.add_theme_stylebox_override(state, style)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(color_name, OfficePaint.OUTLINE)

# Flecha pequeña con el mismo borde cian fino y relleno tenue que las celdas.
func _style_arrow(button: Button) -> void:
	button.custom_minimum_size = Vector2(ARROW_SIZE, ARROW_SIZE)
	var normal: ClippedBoxStyle = ClippedBoxStyle.create(TurretButton.BG_COLOR, TurretButton.BORDER_COLOR)
	var hover: ClippedBoxStyle = ClippedBoxStyle.create(TurretButton.HOVER_BG_COLOR, TurretButton.HOVER_BORDER_COLOR)
	var disabled: ClippedBoxStyle = ClippedBoxStyle.create(TurretButton.BG_COLOR, TurretButton.BORDER_COLOR.darkened(0.6))
	for style: ClippedBoxStyle in [normal, hover, disabled]:
		style.content_margin_left = 0
		style.content_margin_right = 0
		style.content_margin_top = 0
		style.content_margin_bottom = 0
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

# Carga las naves o las torretas y elige la primera.
func _open_tab(tab: int) -> void:
	_entries.clear()
	_stat_max.clear()
	_bar_ratios.clear()
	var enemies: bool = tab == TAB_ENEMIES
	# Vitrina de alto fijo en las dos pestañas; en torretas los stats se reparten el hueco (la lista queda abajo del todo).
	showcase.custom_minimum_size.y = TURRET_SHOWCASE_HEIGHT
	showcase.size_flags_vertical = Control.SIZE_FILL
	# Las naves no tienen versiones: su hueco va a la vitrina.
	stat_rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	version_tabs.visible = not enemies
	if enemies:
		for file: String in ENEMY_FILES:
			_entries.append(load(ENEMY_DIR + file + ".tres") as InspectableData)
	else:
		# En el orden en que se desbloquean.
		_entries.append_array(GameData.turret_order)
	for data: InspectableData in _entries:
		_collect_stat_max(data)
	_select(0)

# Anota el valor más alto de cada stat (de la torreta y de sus mejoras) para escalar las barras.
func _collect_stat_max(data: InspectableData) -> void:
	var entry_data: InspectableData = data
	while entry_data != null:
		for entry: StatEntry in entry_data.get_stats():
			_stat_max[entry.label] = maxf(_stat_max.get(entry.label, 0.0), entry.value.to_float())
		var turret: TurretData = entry_data as TurretData
		entry_data = turret.fusion if turret != null else null

# Al abrirse se refresca lo visto, por si se jugó una partida desde la última vez.
# Solo al pasar de oculta a visible: MainMenu la cambia de sitio durante el zoom (CloseUpViewport), lo
# que también emite visibility_changed, y ahí no debe reiniciarse.
func _on_visibility_changed() -> void:
	if visible == _was_visible:
		return
	_was_visible = visible
	if visible:
		_bar_ratios.clear()
		_select(_selected)

# Mueve el carrusel `step` puestos (da la vuelta en los extremos).
func _step(step: int) -> void:
	_select(posmod(_selected + step, _entries.size()))
	# Lo nuevo entra deslizándose desde el lado al que se mueve el carrusel.
	if _slide_tween != null:
		_slide_tween.kill()
	_set_slide(float(step))
	_slide_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_method(_set_slide, float(step), 0.0, SLIDE_TIME)

## Cuánto falta para que el carrusel termine de deslizarse, en puestos (0 = quieto).
## Caja del terminal de frente, para que MainMenu sepa adónde acercarse.
func get_body_rect() -> Rect2:
	return Rect2(tablet.position, Vector2(FRAME_SIZE * SCALE))

func get_slide() -> float:
	return _slide

# Desplaza las celdas `slide` puestos de su sitio, a píxeles enteros.
func _set_slide(slide: float) -> void:
	var pitch: int = CELL_SIZE + carousel.get_theme_constant("separation")
	var delta: float = roundf(slide * pitch) - roundf(_slide * pitch)
	for cell: EnemyCell in _cells:
		cell.position.x += delta
	_slide = slide

# Elige la entrada `index`: el carrusel la pone en medio y se enseña.
func _select(index: int) -> void:
	_selected = index
	for i: int in _cells.size():
		@warning_ignore("integer_division")
		var data: InspectableData = _entries[posmod(index + i - CAROUSEL_CELLS / 2, _entries.size())]
		var cell: EnemyCell = _cells[i]
		cell.setup(data, 0)
		var known: bool = is_known(data)
		_locks[i].visible = not known
		cell.icon_rect.modulate = Color.WHITE if known else Color.TRANSPARENT
		@warning_ignore("integer_division")
		cell.set_pressed_no_signal(i == CAROUSEL_CELLS / 2)
	_versions.clear()
	_version_index = 0
	var turret: TurretData = _entries[index] as TurretData
	while turret != null:
		_versions.append(turret)
		turret = turret.fusion
	_build_version_tabs()
	_show_entry(_entries[index])

## Pasa a la siguiente entrada conocida (la tablet de la oficina lo hace sola con la Navedex cerrada).
func show_next() -> void:
	var index: int = _selected
	for i: int in _entries.size():
		index = posmod(index + 1, _entries.size())
		if is_known(_entries[index]):
			break
	_select(index)

## Lo que enseña ahora, para que la tablet de la oficina enseñe lo mismo: si está en la pestaña de
## torretas, la entrada (o versión) que se ve, las del carrusel, el número de versiones y la elegida.
func is_turret_tab() -> bool:
	return not _entries.is_empty() and _entries[0] is TurretData

func get_shown() -> InspectableData:
	return _versions[_version_index] if not _versions.is_empty() else _entries[_selected]

func get_carousel() -> Array[InspectableData]:
	var cells: Array[InspectableData] = []
	for i: int in CAROUSEL_CELLS:
		@warning_ignore("integer_division")
		cells.append(_entries[posmod(_selected + i - CAROUSEL_CELLS / 2, _entries.size())])
	return cells

func get_version_count() -> int:
	return _versions.size()

func get_version_index() -> int:
	return _version_index

## Largo de la barra de un stat (de 0 a 1), como lo pinta la Navedex; -1 si no lleva barra.
func get_bar_ratio(entry: StatEntry) -> float:
	var top: float = _stat_max.get(entry.label, 0.0)
	return clampf(entry.value.to_float() / top, 0.0, 1.0) if top > 0.0 else -1.0

## Naves: si ya han salido en una partida. Torretas: ver GameState.knows_turret().
func is_known(data: InspectableData) -> bool:
	if data is TurretData:
		return GameState.knows_turret(data as TurretData)
	return GameState.has_seen_enemy(data as EnemyData)

# Enseña la versión `index` de la torreta (0 es la base).
func _show_version(index: int) -> void:
	_version_index = index
	_show_entry(_versions[index])

# Una pestaña por versión de la torreta, a partes iguales: su mini icono en reposo (o el candado si
# aún no se conoce) y "NV n". La de la versión que se ve, en cian.
func _build_version_tabs() -> void:
	for tab: Node in version_tabs.get_children():
		version_tabs.remove_child(tab)
		tab.queue_free()
	for i: int in _versions.size():
		var version: TurretData = _versions[i]
		var known: bool = is_known(version)
		var tab: Button = Button.new()
		tab.custom_minimum_size.y = VERSION_TAB_HEIGHT
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.focus_mode = Control.FOCUS_NONE
		tab.toggle_mode = true
		tab.add_theme_font_size_override("font_size", 16)
		tab.text = tr("NAVEDEX_LEVEL") % (i + 1) + ("" if known else " " + UNKNOWN_TEXT)
		var normal: ClippedBoxStyle = ClippedBoxStyle.create(TurretButton.BG_COLOR, TurretButton.BORDER_COLOR.darkened(0.5))
		var hover: ClippedBoxStyle = ClippedBoxStyle.create(TurretButton.HOVER_BG_COLOR, TurretButton.HOVER_BORDER_COLOR)
		var selected: ClippedBoxStyle = ClippedBoxStyle.create(TurretButton.HOVER_BG_COLOR, OfficePaint.CYAN)
		# El texto se centra en el hueco que deja el icono.
		for style: ClippedBoxStyle in [normal, hover, selected]:
			style.content_margin_left = VERSION_ICON_MARGIN * 2 + VERSION_ICON_SIZE
			style.content_margin_right = VERSION_ICON_MARGIN
		tab.add_theme_stylebox_override("normal", normal)
		tab.add_theme_stylebox_override("hover", hover)
		tab.add_theme_stylebox_override("pressed", selected)
		tab.add_theme_stylebox_override("hover_pressed", selected)
		tab.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var text_color: Color = VERSION_TEXT_COLOR.darkened(0.35) if known else OfficePaint.SCREEN_LINE.lightened(0.3)
		tab.add_theme_color_override("font_color", text_color)
		tab.add_theme_color_override("font_hover_color", VERSION_TEXT_COLOR)
		tab.add_theme_color_override("font_pressed_color", OfficePaint.CYAN)
		tab.add_theme_color_override("font_hover_pressed_color", OfficePaint.CYAN)
		# A ×1, como en el mapa: el sitio se fija antes de enseñar los frames para que queden centrados.
		var icon: Control = IdlePreview.new() if known else TextureRect.new()
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		@warning_ignore("integer_division")
		icon.position = Vector2(VERSION_ICON_MARGIN, (VERSION_TAB_HEIGHT - VERSION_ICON_SIZE) / 2)
		icon.size = Vector2(VERSION_ICON_SIZE, VERSION_ICON_SIZE)
		if known:
			(icon as IdlePreview).show_frames(version.get_inspect_frames(), version.get_inspect_icon())
		else:
			(icon as TextureRect).texture = TurretButton.get_locked_texture(Vector2i(VERSION_ICON_SIZE, VERSION_ICON_SIZE))
		tab.add_child(icon)
		tab.pressed.connect(_show_version.bind(i))
		version_tabs.add_child(tab)

func _show_entry(data: InspectableData) -> void:
	var seen: bool = is_known(data)
	var turret: TurretData = data as TurretData
	if turret != null:
		for i: int in version_tabs.get_child_count():
			(version_tabs.get_child(i) as Button).set_pressed_no_signal(i == _version_index)
	showcase.show_data(data, seen)
	name_label.text = data.get_inspect_name().to_upper() if seen else UNKNOWN_TEXT
	description_label.text = data.get_inspect_description() if seen else ""
	var enemy: EnemyData = data as EnemyData
	var ability: PackedStringArray = enemy.get_ability() if seen and enemy != null else PackedStringArray()
	# En las naves la ficha de la habilidad ocupa el sitio de las pestañas de versión de las torretas.
	_ability_card.visible = enemy != null
	if not ability.is_empty():
		_ability_name.text = ability[0] + "_NAME"
		_ability_text.text = ability[1]
	elif seen:
		_ability_name.text = "NAVEDEX_NO_ABILITY"
		_ability_text.text = ""
	_ability_text.visible = not _ability_text.text.is_empty() or not seen
	for row: Node in stat_rows.get_children():
		stat_rows.remove_child(row)
		row.queue_free()
	var previous: Dictionary[String, float] = _bar_ratios.duplicate()
	_bar_ratios.clear()
	_cipher_bars.clear()
	_cipher_labels.clear()
	if not seen and enemy != null:
		# Nave sin ver: la ficha montada igual, pero cifrada (ver NavedexCipher).
		for i: int in NavedexCipher.ROWS:
			stat_rows.add_child(_make_cipher_row(i))
		_update_cipher()
	if seen:
		var stats: Array[StatEntry] = data.get_stats()
		for i: int in stats.size():
			stat_rows.add_child(_make_stat_row(stats[i], i, previous.get(stats[i].label, 0.0)))

# La ficha de la habilidad, donde las pestañas de versión: nombre en ámbar y una frase debajo.
func _build_ability_card() -> void:
	_ability_card = PanelContainer.new()
	_ability_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style: ClippedBoxStyle = ClippedBoxStyle.create(ABILITY_BG_COLOR, ABILITY_COLOR)
	# Monogram deja más aire sobre las mayúsculas que bajo la línea base: se compensa por abajo.
	style.content_margin_bottom += 3.0
	_ability_card.add_theme_stylebox_override("panel", style)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	_ability_card.add_child(box)
	_ability_name = _make_ability_label(box, ABILITY_COLOR)
	_ability_text = _make_ability_label(box, StatRow.VALUE_COLOR)
	_ability_card.custom_minimum_size.y = VERSION_TAB_HEIGHT
	version_tabs.add_sibling(_ability_card)

func _make_ability_label(parent: Control, color: Color) -> Label:
	var label: Label = Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

# Fila del stat con su barra dentro, de fondo: su valor frente al más alto de la pestaña, en un tono más
# claro con una línea cian abajo (si no es un número, sin barra). La barra se anima desde el largo `from`.
func _make_stat_row(entry: StatEntry, index: int, from: float) -> Control:
	var row: PanelContainer = StatRow.create(entry, index, STAT_MARGIN.x, STAT_MARGIN.y)
	# Cada fila se queda en el centro de su parte del hueco, así que se reparten por igual.
	row.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
	(row.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_bottom = STAT_MARGIN.y + BAR_ROOM
	var top: float = _stat_max.get(entry.label, 0.0)
	if top > 0.0:
		var ratio: float = clampf(entry.value.to_float() / top, 0.0, 1.0)
		var fill: ColorRect = _add_bar_fill(row)
		var holder: Control = fill.get_parent() as Control
		var label: String = entry.label
		_set_bar_ratio(from, fill, label)
		# El ancho de la fila no se sabe hasta que se coloca.
		holder.resized.connect(func() -> void: _set_bar_ratio(_bar_ratios[label], fill, label))
		# Ligado a la barra: al cambiar de entrada se borra y el tween se corta solo.
		var tween: Tween = create_tween().bind_node(fill).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_method(_set_bar_ratio.bind(fill, label), from, ratio, BAR_TIME)
	return row

# La barra de fondo de una fila (en un contenedor del hueco del texto): sale por los márgenes hasta el
# borde de la fila y lleva la línea cian de abajo. Devuelve el relleno.
func _add_bar_fill(row: PanelContainer) -> ColorRect:
	var holder: Control = Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(holder)
	row.move_child(holder, 0)
	var fill: ColorRect = ColorRect.new()
	fill.color = OfficePaint.SCREEN_LINE
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	fill.offset_left = -STAT_MARGIN.x
	fill.offset_top = -STAT_MARGIN.y
	fill.offset_bottom = STAT_MARGIN.y + BAR_ROOM
	holder.add_child(fill)
	fill.add_to_group(BAR_GROUP)
	fill.draw.connect(_draw_bar_line.bind(fill))
	return fill

# Fila cifrada: como las de stats, con barra, pero con etiqueta y valor de largo fijo y símbolos.
func _make_cipher_row(index: int) -> Control:
	var row: PanelContainer = StatRow.create(StatEntry.new("", "x", "x"), index, STAT_MARGIN.x, STAT_MARGIN.y)
	row.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
	(row.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_bottom = STAT_MARGIN.y + BAR_ROOM
	_cipher_bars.append(_add_bar_fill(row))
	for label: Node in row.find_children("*", "Label", true, false):
		_cipher_labels.append(label as Label)
	return row

# Cambia los símbolos y el largo de las barras de la ficha cifrada.
func _update_cipher() -> void:
	var t: float = Time.get_ticks_msec() / 1000.0
	description_label.text = NavedexCipher.description(t)
	_ability_name.text = NavedexCipher.scramble(NavedexCipher.LABEL_CHARS + 5, 20, t)
	_ability_text.text = NavedexCipher.scramble(NavedexCipher.LABEL_CHARS * 3, 30, t)
	for i: int in _cipher_bars.size():
		var holder: Control = _cipher_bars[i].get_parent() as Control
		_cipher_bars[i].offset_right = roundf((holder.size.x + 2 * STAT_MARGIN.x) * NavedexCipher.bar_ratio(i, t)) - STAT_MARGIN.x
		_cipher_labels[i * 2].text = NavedexCipher.scramble(NavedexCipher.LABEL_CHARS, i, t)
		_cipher_labels[i * 2 + 1].text = NavedexCipher.scramble(NavedexCipher.VALUE_CHARS, i + 10, t)

# Pone la barra a `ratio` del ancho de la fila, redondeado a píxel entero.
func _set_bar_ratio(ratio: float, fill: ColorRect, label: String) -> void:
	_bar_ratios[label] = ratio
	var holder: Control = fill.get_parent() as Control
	fill.offset_right = roundf((holder.size.x + 2 * STAT_MARGIN.x) * ratio) - STAT_MARGIN.x

# Línea cian de abajo de la barra, ajustada a los píxeles de la pantalla: con la ventana a una escala no
# entera (1366x768...), una línea fina salía con distinto grosor según la fila.
func _draw_bar_line(fill: ColorRect) -> void:
	var to_screen: Transform2D = fill.get_viewport().get_final_transform() * fill.get_global_transform_with_canvas()
	var scale_y: float = to_screen.get_scale().y
	var thickness: float = maxf(1.0, roundf(BAR_LINE * scale_y))
	var top: float = roundf((to_screen * Vector2(0.0, fill.size.y)).y) - thickness
	fill.draw_rect(Rect2(0.0, (top - to_screen.origin.y) / scale_y, fill.size.x, thickness / scale_y), OfficePaint.CYAN)
