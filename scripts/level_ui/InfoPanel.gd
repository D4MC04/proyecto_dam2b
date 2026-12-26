extends PanelContainer
class_name InfoPanel
## Ficha de la barra izquierda. Enseña lo inspeccionado en LevelState (lo recibe por
## show_inspected) y pinta las filas que le dan, sin saber qué stats existen. En una torreta, las flechas a
## los lados de la imagen pasan por sus niveles sin cambiar lo inspeccionado ni lo seleccionado.

const NAME_BG_COLOR: Color = Color("#0e1626")
const PAD_BG_COLOR: Color = Color("#060b14")
const PAD_GRID_COLOR: Color = Color("#14304a")
# Largo de cada brazo de las esquinas del marco del icono.
const PAD_CORNER: int = 4
const PAD_GRID_STEP: int = 4
const PAD_GRID_OFFSET: int = 2
# Flechas de nivel: triángulo de ARROW_COLUMNS px de ancho a ARROW_MARGIN px del borde de la imagen, con
# contorno del color del fondo para que se lea encima del nivel vecino.
const ARROW_COLUMNS: int = 6
const ARROW_MARGIN: int = 4
const ARROW_TOP: int = 15
const ARROW_COLOR: Color = Color("#40e0f0")
const ARROW_HOVER_COLOR: Color = Color("#befaff")
const ARROW_OFF_COLOR: Color = Color("#153848")
# Una marca por nivel bajo la torreta: encendida la del que se ve y hueca la del que no se ha visto.
const PIP_SIZE: Vector2i = Vector2i(8, 3)
const PIP_STEP: int = 9
const PIP_TOP: int = 41
const PIP_ON_COLOR: Color = Color("#40e0f0")
const PIP_COLOR: Color = Color("#1c7496")
# Niveles sin ver: nombre y filas de datos cifrados (ver NavedexCipher).
const UNKNOWN_TEXT: String = "???"
const CIPHER_ROWS: int = 5
const CIPHER_ALPHA: float = 0.75

const HINT_COLOR: Color = Color("#40e0f0")
# Tolerancia en px para dar el scroll por llegado al final.
const HINT_END_MARGIN: float = 1.0

@onready var idle_view: Control = %IdleView
@onready var detail_view: Control = %DetailView
@onready var icon_pad: Control = %IconPad
@onready var icon_rect: IdlePreview = %IconRect
@onready var previous_preview: IdlePreview = %PreviousPreview
@onready var next_preview: IdlePreview = %NextPreview
@onready var previous_arrow: Button = %PreviousArrow
@onready var next_arrow: Button = %NextArrow
@onready var name_tag: PanelContainer = %NameTag
@onready var name_label: Label = %NameLabel
@onready var stat_scroll: ScrollContainer = %StatScroll
@onready var stat_rows: VBoxContainer = %StatRows
@onready var description_divider: Control = %DescriptionDivider
@onready var description_label: Label = %DescriptionLabel
@onready var scroll_hint: Control = %ScrollHint
@onready var powers_header: Control = $Content/PowersHeader
@onready var meteor_button: PowerButton = %MeteorButton
@onready var freeze_button: PowerButton = %FreezeButton
@onready var orbital_button: PowerButton = %OrbitalButton

var _accent: Color = Color.WHITE
# Filas de bajas, daño y amplificación de la torreta seleccionada; se rehacen en cada selección.
var _turret_rows: Array[Node] = []
# Torreta colocada que enseña la ficha; sus bajas y daño se actualizan en vivo y, si cambia su
# amplificación, se rehacen sus filas.
var _shown_turret: Turret
# Niveles de la torreta inspeccionada, del 1 al último, y el que se ve; vacío si no es una torreta.
var _versions: Array[TurretData] = []
var _version_index: int = 0
# Textos de las filas cifradas: nombre y valor de cada una.
var _cipher_labels: Array[Label] = []

func _ready() -> void:
	icon_pad.draw.connect(_draw_icon_pad)
	previous_arrow.draw.connect(_draw_arrow.bind(previous_arrow, false))
	next_arrow.draw.connect(_draw_arrow.bind(next_arrow, true))
	previous_arrow.pressed.connect(_step_version.bind(-1))
	next_arrow.pressed.connect(_step_version.bind(1))
	set_process(false)
	scroll_hint.draw.connect(_draw_scroll_hint)
	scroll_hint.modulate.a = 0.0
	var scroll_bar: VScrollBar = stat_scroll.get_v_scroll_bar()
	scroll_bar.value_changed.connect(_update_scroll_hint.unbind(1))
	scroll_bar.changed.connect(_update_scroll_hint)
	show_sellable(null)
	_show_idle()

# Los símbolos de los datos cifrados van cambiando (solo con un nivel sin ver en la ficha).
func _process(_delta: float) -> void:
	_update_cipher()

## Enseña una torreta colocada: la ficha pasa a su nivel, con sus filas BAJAS, HECHO y amplificación; con
## null las quita.
func show_sellable(turret: Turret) -> void:
	if is_instance_valid(_shown_turret) and _shown_turret.amplification_changed.is_connected(_on_amplification_changed):
		_shown_turret.amplification_changed.disconnect(_on_amplification_changed)
		_shown_turret.combat_stats_changed.disconnect(_on_combat_stats_changed)
	_shown_turret = turret
	if turret != null:
		turret.amplification_changed.connect(_on_amplification_changed)
		turret.combat_stats_changed.connect(_on_combat_stats_changed)
		var index: int = _versions.find(turret.data)
		if index >= 0 and index != _version_index:
			_show_version(index)
			return
	_update_turret_rows()

# Las filas de la torreta colocada, solo con la ficha en su nivel.
func _update_turret_rows() -> void:
	for row: Node in _turret_rows:
		if is_instance_valid(row):
			# Fuera ya, para que las filas nuevas cuenten bien su posición (fondos alternos).
			if row.get_parent() == stat_rows:
				stat_rows.remove_child(row)
			row.queue_free()
	_turret_rows.clear()
	var turret: Turret = _shown_turret
	if is_instance_valid(turret) and (_versions.is_empty() or turret.data == _versions[_version_index]):
		var entries: Array[StatEntry] = [
			StatEntry.new("kills", "STAT_KILLS", _kills_text(turret)),
			StatEntry.new("damage", "STAT_DEALT", _damage_text(turret)),
		]
		# Lo que gana dentro del aura de un Amplificador.
		if turret.amp_level > 0:
			entries.append(turret.data.amp_effect.get_stat(turret.amp_level))
		for entry: StatEntry in entries:
			var row: PanelContainer = StatRow.create(entry, stat_rows.get_child_count())
			stat_rows.add_child(row)
			_turret_rows.append(row)

# El aura de la torreta enseñada ha cambiado con la ficha abierta.
func _on_amplification_changed() -> void:
	_update_turret_rows()

# Solo cambia los valores de BAJAS y HECHO (las dos primeras filas), sin rehacerlas ni parpadear.
func _on_combat_stats_changed() -> void:
	if _turret_rows.is_empty():
		return
	StatRow.set_value(_turret_rows[0], _kills_text(_shown_turret))
	StatRow.set_value(_turret_rows[1], _damage_text(_shown_turret))

func _kills_text(turret: Turret) -> String:
	return UiFormat.abbreviate(turret.kills)

func _damage_text(turret: Turret) -> String:
	return UiFormat.abbreviate(roundi(turret.damage_dealt))

## Enseña `data` en la ficha (una torreta, en su nivel); con null vuelve al estado de reposo.
func show_inspected(data: Resource) -> void:
	var info: InspectableData = data as InspectableData
	var turret: TurretData = data as TurretData
	_versions = _versions_of(turret)
	previous_arrow.visible = _versions.size() > 1
	next_arrow.visible = previous_arrow.visible
	previous_preview.hide()
	next_preview.hide()
	if turret != null:
		_show_version(_versions.find(turret))
	elif info != null:
		_show_info(info)
	else:
		_show_idle()

## Si `control` es una de las flechas de nivel (pulsarlas no suelta la torreta colocada).
func is_level_arrow(control: Control) -> bool:
	return control == previous_arrow or control == next_arrow

# Todos los niveles de la torreta a la que pertenece `data`, sea cual sea el suyo.
func _versions_of(data: TurretData) -> Array[TurretData]:
	if data == null:
		return []
	for base: TurretData in GameData.turret_order:
		var versions: Array[TurretData] = []
		var version: TurretData = base
		while version != null:
			versions.append(version)
			version = version.fusion
		if data in versions:
			return versions
	return [data]

func _step_version(step: int) -> void:
	_show_version(clampi(_version_index + step, 0, _versions.size() - 1))

# Enseña el nivel `index` (0 es el 1) de la torreta: la ficha entera, los vecinos que asoman y las flechas.
func _show_version(index: int) -> void:
	_version_index = index
	var version: TurretData = _versions[index]
	if GameState.knows_turret(version):
		_show_info(version)
	else:
		_show_unknown(version)
	_show_neighbor(previous_preview, index - 1)
	_show_neighbor(next_preview, index + 1)
	previous_arrow.disabled = index == 0
	next_arrow.disabled = index == _versions.size() - 1
	_update_turret_rows()

# El nivel de al lado asoma apagado; si no se ha visto, su silueta.
func _show_neighbor(preview: IdlePreview, index: int) -> void:
	preview.visible = index >= 0 and index < _versions.size()
	if not preview.visible:
		return
	var version: TurretData = _versions[index]
	if GameState.knows_turret(version):
		preview.show_frames(version.get_inspect_frames(), version.get_inspect_icon())
	else:
		preview.show_frames([], TurretSilhouette.get_texture(version, true, int(preview.size.y)))

func _show_info(info: InspectableData) -> void:
	icon_rect.show_frames(info.get_inspect_frames(), info.get_inspect_icon())
	_show_detail(info.get_inspect_name(), info.get_inspect_accent(), info.get_stats(), info.get_inspect_description())

# Nivel sin ver: silueta, "???" y datos cifrados, que no dicen nada del real.
func _show_unknown(version: TurretData) -> void:
	icon_rect.show_frames([], TurretSilhouette.get_texture(version, false, int(icon_rect.size.y)))
	_show_detail(UNKNOWN_TEXT, version.get_inspect_accent(), [], "")
	for i: int in CIPHER_ROWS:
		var row: PanelContainer = StatRow.create(StatEntry.new("", UNKNOWN_TEXT, UNKNOWN_TEXT), i)
		row.modulate.a = CIPHER_ALPHA
		stat_rows.add_child(row)
		for label: Node in row.find_children("*", "Label", true, false):
			_cipher_labels.append(label as Label)
	_update_cipher()
	set_process(true)

func _update_cipher() -> void:
	var t: float = Time.get_ticks_msec() / 1000.0
	for i: int in CIPHER_ROWS:
		_cipher_labels[i * 2].text = NavedexCipher.scramble(NavedexCipher.LABEL_CHARS, i, t)
		_cipher_labels[i * 2 + 1].text = NavedexCipher.scramble(NavedexCipher.VALUE_CHARS, i + 10, t)

func _clear_cipher() -> void:
	set_process(false)
	_cipher_labels.clear()

func _show_idle() -> void:
	_clear_cipher()
	detail_view.hide()
	idle_view.show()

func _show_detail(title: String, accent: Color, stats: Array[StatEntry], description: String) -> void:
	_clear_cipher()
	idle_view.hide()
	detail_view.show()
	_accent = accent
	icon_pad.queue_redraw()
	name_label.text = title.to_upper()
	name_label.add_theme_color_override("font_color", accent)
	name_tag.add_theme_stylebox_override("panel", _make_name_style(accent))

	for row: Node in stat_rows.get_children():
		stat_rows.remove_child(row)
		row.queue_free()
	for i: int in stats.size():
		stat_rows.add_child(StatRow.create(stats[i], i))
	description_label.text = description
	description_label.visible = description != ""
	description_divider.visible = description != ""
	stat_scroll.scroll_vertical = 0

func _make_name_style(accent: Color) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = NAME_BG_COLOR.lerp(accent, 0.2)
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_color = accent.darkened(0.4)
	style.anti_aliasing = false
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	return style

# Marco del icono: fondo oscuro con rejilla de puntos y esquinas en el color de acento.
func _draw_icon_pad() -> void:
	var size_i: Vector2i = Vector2i(icon_pad.size)
	icon_pad.draw_rect(Rect2(Vector2.ZERO, Vector2(size_i)), PAD_BG_COLOR)
	for x: int in range(PAD_GRID_OFFSET, size_i.x, PAD_GRID_STEP):
		for y: int in range(PAD_GRID_OFFSET, size_i.y, PAD_GRID_STEP):
			icon_pad.draw_rect(Rect2(x, y, 1, 1), PAD_GRID_COLOR)
	var right: int = size_i.x - 1
	var bottom: int = size_i.y - 1
	for corner: Vector2i in [Vector2i(0, 0), Vector2i(right, 0), Vector2i(0, bottom), Vector2i(right, bottom)]:
		# Los brazos salen de la esquina hacia dentro.
		var x_start: int = corner.x if corner.x == 0 else corner.x - PAD_CORNER + 1
		var y_start: int = corner.y if corner.y == 0 else corner.y - PAD_CORNER + 1
		icon_pad.draw_rect(Rect2(x_start, corner.y, PAD_CORNER, 1), _accent)
		icon_pad.draw_rect(Rect2(corner.x, y_start, 1, PAD_CORNER), _accent)
	if _versions.size() > 1:
		_draw_pips(size_i.x)

func _draw_pips(width: int) -> void:
	@warning_ignore("integer_division")
	var left: int = (width - _versions.size() * PIP_STEP + PIP_STEP - PIP_SIZE.x) / 2
	for i: int in _versions.size():
		var pip: Rect2i = Rect2i(Vector2i(left + i * PIP_STEP, PIP_TOP), PIP_SIZE)
		icon_pad.draw_rect(pip, PIP_ON_COLOR if i == _version_index else PIP_COLOR)
		if i != _version_index and not GameState.knows_turret(_versions[i]):
			icon_pad.draw_rect(pip.grow(-1), PAD_BG_COLOR)

# Triángulo con escalones de 1 px, apagado si no lleva a ningún nivel y claro con el ratón encima.
func _draw_arrow(arrow: Button, forward: bool) -> void:
	var color: Color = ARROW_COLOR
	if arrow.disabled:
		color = ARROW_OFF_COLOR
	elif arrow.is_hovered():
		color = ARROW_HOVER_COLOR
	var left: int = int(arrow.size.x) - ARROW_MARGIN - ARROW_COLUMNS if forward else ARROW_MARGIN
	for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN, Vector2i.ZERO]:
		for column: int in ARROW_COLUMNS:
			var x: int = ARROW_COLUMNS - 1 - column if forward else column
			arrow.draw_rect(Rect2(left + offset.x + x, ARROW_TOP + offset.y + ARROW_COLUMNS - 1 - column, 1, column * 2 + 1),
					color if offset == Vector2i.ZERO else PAD_BG_COLOR)

# La pista ▼ solo se ve si queda contenido por debajo del scroll.
func _update_scroll_hint() -> void:
	var scroll_bar: VScrollBar = stat_scroll.get_v_scroll_bar()
	# Se oculta con la transparencia (no con visible) para que su hueco no cambie el alto del scroll.
	var has_more: bool = scroll_bar.value + scroll_bar.page < scroll_bar.max_value - HINT_END_MARGIN
	scroll_hint.modulate.a = 1.0 if has_more else 0.0

# Triángulo de 7x4 px centrado (no se usa el glifo ▼ porque Monogram no lo trae seguro).
func _draw_scroll_hint() -> void:
	var center_x: int = floori(scroll_hint.size.x / 2.0)
	for row: int in 4:
		scroll_hint.draw_rect(Rect2(center_x - 3 + row, row, 7 - row * 2, 1), HINT_COLOR)
