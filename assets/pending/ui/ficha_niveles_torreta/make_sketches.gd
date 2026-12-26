extends Node
## Bocetos de las flechas de nivel en la ficha: monta el juego de verdad y guarda capturas de 960x540.

const CYAN: Color = Color("#40e0f0")
const DIM: Color = Color("#1c4a60")
const LINE: Color = Color("#1c7496")

var _view: SubViewport
var _game: Game
var _panel: InfoPanel
var _extras: Array[Node] = []
var _versions: Array[TurretData] = []

func _ready() -> void:
	var window: Window = get_window()
	window.mode = Window.MODE_WINDOWED
	window.size = Vector2i(64, 64)
	TranslationServer.set_locale("es")
	GameState.tutorial_done = true
	GameState.tutorial_won = true
	GameState.office_tutorial_done = true
	GameState.powers_tutorial_done = true
	GameState.current_level = 7
	_view = SubViewport.new()
	_view.size = Vector2i(960, 540)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)
	_game = (load("res://scenes/Game.tscn") as PackedScene).instantiate()
	_game.level_data = GameData.levels[2]
	_view.add_child(_game)
	await _frames(10)
	var level: Level = _game.level
	_panel = _game.ui.info_panel
	var data: TurretData = GameData.turret_order[0]
	while data != null:
		_versions.append(data)
		data = data.fusion
	# Una torreta de nivel 2 colocada, con bajas, cerca del centro del mapa.
	var best: Vector2i = Vector2i(-1, -1)
	for y: int in 34:
		for x: int in 44:
			var cell: Vector2i = Vector2i(x, y)
			if level.grid.can_build(cell) and (best.x < 0 or cell.distance_to(Vector2i(20, 16)) < best.distance_to(Vector2i(20, 16))):
				best = cell
	level.game_state.money = 5000
	level.game_state.selected_turret = _versions[1]
	level.build_manager._try_place(level.grid.center(best))
	level.game_state.selected_turret = null
	level.game_state.money = 850
	await get_tree().create_timer(1.5).timeout
	var turret: Turret = level.grid.turrets[best] as Turret
	turret.kills = 14
	turret.damage_dealt = 1260
	for design: String in ["A", "B", "C"]:
		for index: int in 3:
			_game.ui.set_state(LevelUI.UiState.PLAYING)
			level.game_state.sellable_turret = turret if index != 0 else null
			_panel.show_inspected(_versions[index])
			_panel.show_sellable(turret if index == 1 else null)
			_dress(design, index, index < 2)
			await _frames(4)
			var image: Image = _view.get_texture().get_image()
			image.save_png(DevLaunch.get_arg("out") + "/%s%d.png" % [design, index + 1])
	print("BOCETOS OK")
	get_tree().quit()

func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw

func _dress(design: String, index: int, known: bool) -> void:
	for node: Node in _extras:
		node.get_parent().remove_child(node)
		node.queue_free()
	_extras.clear()
	var pad: Control = _panel.icon_pad
	pad.custom_minimum_size.y = 42 if design == "B" else 46
	# La torreta, siempre a 4 px del borde de arriba, mida lo que mida el marco.
	_panel.icon_rect.anchor_top = 0.0
	_panel.icon_rect.anchor_bottom = 0.0
	_panel.icon_rect.offset_top = 4.0
	_panel.icon_rect.offset_bottom = 38.0
	pad.clip_contents = design == "C"
	_panel.icon_rect.visible = known
	# El nombre va en la franja, en el sitio del tipo de ataque, y se quita su hueco de dos líneas.
	_panel.name_label.hide()
	_panel.type_label.text = _versions[index].get_inspect_name().to_upper()
	if not known:
		_hide_data(design)
	match design:
		"A":
			for side: int in 2:
				_add_box_arrow(pad, side, _has_side(index, side))
			_add_pips(pad, index)
			if not known:
				_add_picture(pad, _silhouette(_versions[index], Color("#12324a"), Color("#2f7f9c")), 55, 1.0, -2)
		"B":
			for side: int in 2:
				_add_glyph(pad, side, _has_side(index, side), 8)
			_add_level_strip(index)
			if not known:
				_add_picture(pad, _lock_image(), 55)
		"C":
			for side: int in 2:
				if _has_side(index, side):
					var next: int = index + (1 if side == 1 else -1)
					var ghost: Image = _composite(_versions[next]) if next < 2 else _silhouette(_versions[next], Color("#12324a"), Color("#2f7f9c"))
					_add_picture(pad, ghost, 12 if side == 0 else 98, 0.4, -2)
			if not known:
				_add_picture(pad, _hologram(_versions[index]), 55, 1.0, -2)
			for side: int in 2:
				_add_glyph(pad, side, _has_side(index, side), 4)
			_add_pips(pad, index)

func _has_side(index: int, side: int) -> bool:
	return index > 0 if side == 0 else index < 2

# Nivel sin ver: sin nombre, stats ni descripción (en C, con datos cifrados como las naves de la Navedex).
func _hide_data(design: String) -> void:
	_panel.name_label.text = "???"
	_panel.type_label.text = "???"
	for row: Node in _panel.stat_rows.get_children():
		_panel.stat_rows.remove_child(row)
		row.queue_free()
	_panel.description_label.text = ""
	_panel.description_label.hide()
	_panel.description_divider.hide()
	if design == "C":
		for i: int in 5:
			var row: PanelContainer = StatRow.create(StatEntry.new("", NavedexCipher.scramble(7, i, 3.0), NavedexCipher.scramble(4, i + 10, 3.0)), i)
			row.modulate = Color(1, 1, 1, 0.75)
			_panel.stat_rows.add_child(row)

func _add(parent: Node, node: Control) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	_extras.append(node)

# A: botón de caja recortada a cada lado, dentro de la altura de la imagen.
func _add_box_arrow(pad: Control, side: int, on: bool) -> void:
	var box: Control = Control.new()
	box.size = Vector2(17, 32)
	box.position = Vector2(6 if side == 0 else 87, 5)
	var style: ClippedBoxStyle = ClippedBoxStyle.create(Color("#081626") if on else Color("#060b14"), LINE if on else Color("#12303f"))
	box.draw.connect(func() -> void:
		box.draw_style_box(style, Rect2(Vector2.ZERO, box.size))
		_triangle(box, Vector2i(6, 11), side, CYAN if on else DIM.darkened(0.25), 5))
	_add(pad, box)

func _add_glyph(pad: Control, side: int, on: bool, margin: int) -> void:
	var glyph: Control = Control.new()
	glyph.size = Vector2(6, 11)
	glyph.position = Vector2(margin if side == 0 else 110 - margin - 6, 15)
	glyph.draw.connect(func() -> void:
		# Contorno oscuro para que se lea sobre lo que tenga debajo.
		for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			_triangle(glyph, offset, side, Color("#060b14"), 6)
		_triangle(glyph, Vector2i.ZERO, side, CYAN if on else DIM.darkened(0.25), 6))
	_add(pad, glyph)

# Triángulo de `half` columnas y 2*half-1 filas, con escalones de 1 px.
func _triangle(item: CanvasItem, origin: Vector2i, side: int, color: Color, half: int) -> void:
	for column: int in half:
		var x: int = half - 1 - column if side == 1 else column
		var height: int = column * 2 + 1
		item.draw_rect(Rect2(origin.x + x, origin.y + half - 1 - column, 1, height), color)

# B: tira de niveles bajo la imagen: el que se ve, encendido; los no vistos, con candado.
func _add_level_strip(index: int) -> void:
	var strip: Control = Control.new()
	strip.custom_minimum_size = Vector2(0, 15)
	_add(_panel.icon_pad.get_parent(), strip)
	strip.get_parent().move_child(strip, 1)
	for i: int in 3:
		var on: bool = i == index
		var tab: PanelContainer = PanelContainer.new()
		var style: ClippedBoxStyle = ClippedBoxStyle.create(Color("#144252") if on else Color("#081626"), CYAN if on else DIM)
		style.content_margin_top = 0
		style.content_margin_bottom = 0
		tab.add_theme_stylebox_override("panel", style)
		tab.position = Vector2(i * 37, 0)
		tab.custom_minimum_size = Vector2(36, 15)
		var label: Label = Label.new()
		label.text = "NV %d" % (i + 1)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 16)
		label.add_theme_color_override("font_color", Color("#befaff") if on else (Color("#7fa6b8") if i < 2 else Color("#35566c")))
		tab.add_child(label)
		strip.add_child(tab)

# C: tres marcas bajo la torreta: la del nivel que se ve, encendida; la no vista, hueca.
func _add_pips(pad: Control, index: int) -> void:
	var pips: Control = Control.new()
	pips.position = Vector2(42, 40)
	pips.size = Vector2(26, 3)
	pips.draw.connect(func() -> void:
		for i: int in 3:
			var color: Color = CYAN if i == index else LINE
			pips.draw_rect(Rect2(i * 9, 0, 8, 3), color)
			if i == 2 and i != index:
				pips.draw_rect(Rect2(i * 9 + 1, 1, 6, 1), Color("#060b14")))
	_add(pad, pips)

func _add_picture(pad: Control, image: Image, center_x: int, alpha: float = 1.0, shift_y: int = 0) -> void:
	var rect: TextureRect = TextureRect.new()
	rect.texture = ImageTexture.create_from_image(image)
	rect.modulate.a = alpha
	@warning_ignore("integer_division")
	rect.position = Vector2(center_x - image.get_width() / 2, (int(pad.custom_minimum_size.y) - image.get_height()) / 2 + shift_y)
	_add(pad, rect)

# Base y cañón en reposo en una sola imagen.
func _composite(data: TurretData) -> Image:
	var side: int = 0
	var frames: Array[Image] = []
	for layer: SpriteFrames in data.get_inspect_frames():
		var image: Image = layer.get_frame_texture(IdlePreview.idle_animation(layer), 0).get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		frames.append(image)
		side = maxi(side, maxi(image.get_width(), image.get_height()))
	var result: Image = Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	for image: Image in frames:
		@warning_ignore("integer_division")
		result.blend_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), (Vector2i(side, side) - image.get_size()) / 2)
	return result

func _silhouette(data: TurretData, fill: Color, edge: Color) -> Image:
	var source: Image = _composite(data)
	var size: Vector2i = source.get_size()
	var result: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y: int in size.y:
		for x: int in size.x:
			if source.get_pixel(x, y).a < 0.5:
				continue
			var border: bool = false
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var next: Vector2i = Vector2i(x, y) + step
				if not Rect2i(Vector2i.ZERO, size).has_point(next) or source.get_pixelv(next).a < 0.5:
					border = true
			result.set_pixel(x, y, edge if border else fill)
	return result

# Silueta con líneas de barrido alternas, como un holograma.
func _hologram(data: TurretData) -> Image:
	var image: Image = _silhouette(data, Color("#16506a"), CYAN)
	for y: int in range(1, image.get_height(), 2):
		for x: int in image.get_width():
			var color: Color = image.get_pixel(x, y)
			if color.a > 0.5 and color.is_equal_approx(Color("#16506a")):
				image.set_pixel(x, y, Color("#0c2c40"))
	return image

# El candado de la tienda sin su rejilla de fondo, que se mezclaba con la de la ficha.
func _lock_image() -> Image:
	var image: Image = TurretButton.get_locked_texture(Vector2i(42, 42)).get_image().duplicate()
	image.convert(Image.FORMAT_RGBA8)
	var rect: Rect2i = Rect2i((Vector2i(42, 42) - TurretButton.LOCKED_SILHOUETTE_SIZE) / 2, TurretButton.LOCKED_SILHOUETTE_SIZE)
	for y: int in 42:
		for x: int in 42:
			if not TurretButton._in_silhouette(rect, x, y) and not TurretButton._touches_silhouette(rect, x, y):
				image.set_pixel(x, y, Color.TRANSPARENT)
	return image
