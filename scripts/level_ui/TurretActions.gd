extends HBoxContainer
class_name TurretActions
## Recuadro con los botones de Mejorar (flecha verde) y Vender (papelera roja), uno al lado del otro,
## que sale encima de la torreta colocada seleccionada (debajo si arriba no cabe en el área de juego).
## Solo emite peticiones; LevelUI y LevelState deciden.

## El jugador pulsa "Vender" por segunda vez (la primera pide confirmar).
signal sell_requested
## El jugador pulsa "Mejorar"; la torreta y el dinero los gestiona BuildManager.
signal upgrade_requested

# Colores de cada botón por estado: [fondo normal, borde normal, fondo hover, borde hover,
# fondo pulsado, borde pulsado y texto]. Fondo oscuro con el color en el borde, el icono y el precio.
const UPGRADE_COLORS: Array[Color] = [Color("#0c2018"), Color("#1c7440"), Color("#123c26"), Color("#3cb860"), Color("#1c7440"), Color("#c4f5d0")]
const SELL_COLORS: Array[Color] = [Color("#240c18"), Color("#961432"), Color("#46102a"), Color("#ff3c5a"), Color("#961432"), Color("#ffaabe")]
# Esperando el segundo clic de Vender: el fondo del hover y el borde parpadeando entre estos dos rojos.
# Suave a propósito: con el botón relleno de rojo y la papelera blanca el cambio era demasiado brusco.
const CONFIRM_BG: Color = Color("#46102a")
const CONFIRM_BORDERS: Array[Color] = [Color("#ffaabe"), Color("#ff3c5a")]
const CONFIRM_BLINK_TIME: float = 0.35
const DISABLED_BG_COLOR: Color = Color("#0a0f1a")
const DISABLED_BORDER_COLOR: Color = Color("#262c3a")
const DISABLED_FONT_COLOR: Color = Color("#4c566a")
# Hueco en px entre el centro de la torreta y el borde del recuadro (media casilla, más lo que
# sobresalen los cañones y un respiro).
const TURRET_GAP: float = 22.0
# Margen del icono al borde de arriba y a los lados, en px.
const BUTTON_TOP_MARGIN: float = 4.0
const BUTTON_H_MARGIN: float = 4.0
# Las mayúsculas del precio se centran entre el pie del icono y el borde de abajo, por su alto (7/16 del
# tamaño en Monogram, como en PowerButton) y no por la caja del Label, que deja aire de más. El pie es la
# primera fila bajo el color del icono (4 de margen + 16): su contorno oscuro no se ve sobre el fondo.
const ICON_BOTTOM_Y: float = 20.0
const CAP_HEIGHT_EM: float = 7.0 / 16.0
const UPGRADE_ICON: Texture2D = preload("res://assets/ui/upgrade.png")
const UPGRADE_OFF_ICON: Texture2D = preload("res://assets/ui/upgrade_off.png")
const SELL_ICON: Texture2D = preload("res://assets/ui/sell_closed.png")
# Papelera con la tapa levantada: se ve mientras espera el segundo clic que confirma la venta.
const SELL_OPEN_ICON: Texture2D = preload("res://assets/ui/sell_open.png")

@onready var upgrade_button: Button = %UpgradeButton
@onready var sell_button: Button = %SellButton

## Lo pone LevelUI; con el tutorial en marcha decide si Mejorar y Vender responden.
var tutorial_hints: TutorialHints

var _turret: Turret
var _money: int = 0
var _confirming_sell: bool = false
var _blink_time: float = 0.0
var _blink_bright: bool = true

func _ready() -> void:
	for button: Button in [upgrade_button, sell_button]:
		button.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
		button.add_theme_color_override(&"icon_disabled_color", Color.WHITE)
		_price_label(button).add_theme_color_override(&"font_shadow_color", Color.TRANSPARENT)
	_price_label(sell_button).add_theme_color_override(&"font_color", SELL_COLORS[5])
	_paint(upgrade_button, UPGRADE_COLORS)
	upgrade_button.pressed.connect(_on_upgrade_pressed)
	sell_button.pressed.connect(_on_sell_pressed)
	hide()

## Se abre sobre `turret` con el dinero actual; con null se cierra.
func show_for(turret: Turret, money: int) -> void:
	_turret = turret
	_money = money
	_confirming_sell = false
	if turret == null:
		hide()
		return
	upgrade_button.visible = turret.data.fusion != null
	# En el nivel de emergencia no se vende: el botón ni se ve.
	sell_button.visible = tutorial_hints == null or tutorial_hints.allows(TutorialHints.Action.SELL)
	if not upgrade_button.visible and not sell_button.visible:
		hide()
		return
	reset_size()
	_refresh()
	show()

## El dinero ha cambiado: "Mejorar" se apaga o se enciende.
func set_money(amount: int) -> void:
	_money = amount
	if visible:
		_refresh_upgrade()

# Mientras espera el segundo clic, Vender parpadea.
func _process(delta: float) -> void:
	if not visible or not _confirming_sell:
		return
	_blink_time += delta
	if _blink_time >= CONFIRM_BLINK_TIME:
		_blink_time = 0.0
		_blink_bright = not _blink_bright
		_refresh_sell()

func _refresh() -> void:
	_set_price(sell_button, "+" + UiFormat.money(_turret.get_sell_value()))
	if _turret.data.fusion != null:
		_set_price(upgrade_button, "-" + UiFormat.money(_turret.data.fusion.cost))
	_blink_time = 0.0
	_blink_bright = true
	_refresh_sell()
	_refresh_upgrade()
	reset_size()
	_reposition()

func _refresh_upgrade() -> void:
	upgrade_button.disabled = _turret.data.fusion != null and _money < _turret.data.fusion.cost
	upgrade_button.icon = UPGRADE_OFF_ICON if upgrade_button.disabled else UPGRADE_ICON
	_price_label(upgrade_button).add_theme_color_override(&"font_color", DISABLED_FONT_COLOR if upgrade_button.disabled else UPGRADE_COLORS[5])

func _refresh_sell() -> void:
	sell_button.icon = SELL_OPEN_ICON if _confirming_sell else SELL_ICON
	if not _confirming_sell:
		_paint(sell_button, SELL_COLORS)
		return
	var border: Color = CONFIRM_BORDERS[0] if _blink_bright else CONFIRM_BORDERS[1]
	_paint(sell_button, [CONFIRM_BG, border, CONFIRM_BG, border, SELL_COLORS[4], SELL_COLORS[5]])

# El precio va en un Label propio bajo el icono: el texto del Button deja demasiado hueco debajo.
func _set_price(button: Button, text: String) -> void:
	var label: Label = _price_label(button)
	label.text = text
	label.size = Vector2(button.custom_minimum_size.x, 0.0)
	var font_size: int = label.get_theme_font_size(&"font_size")
	var baseline: float = (ICON_BOTTOM_Y + button.custom_minimum_size.y - 1.0 + font_size * CAP_HEIGHT_EM) / 2.0
	label.position = Vector2(0.0, roundf(baseline - label.get_theme_font(&"font").get_ascent(font_size)))

func _price_label(button: Button) -> Label:
	return button.get_node(^"PriceLabel")

func _on_upgrade_pressed() -> void:
	if tutorial_hints == null or tutorial_hints.allows(TutorialHints.Action.UPGRADE):
		upgrade_requested.emit()

# Vender siempre pide confirmar con un segundo clic.
func _on_sell_pressed() -> void:
	if tutorial_hints != null and not tutorial_hints.allows(TutorialHints.Action.SELL):
		return
	if _confirming_sell:
		sell_requested.emit()
		return
	_confirming_sell = true
	_refresh()

# Centrado encima de la torreta, sin salirse del área de juego (el padre); si arriba no cabe, debajo.
func _reposition() -> void:
	var area: Control = get_parent_control()
	var turret_pos: Vector2 = area.get_global_transform_with_canvas().affine_inverse() * _turret.get_global_transform_with_canvas().origin
	var x: float = clampf(turret_pos.x - size.x / 2.0, 0.0, maxf(area.size.x - size.x, 0.0))
	var y: float = turret_pos.y - TURRET_GAP - size.y
	if y < 0.0:
		y = turret_pos.y + TURRET_GAP
	position = Vector2(roundf(x), roundf(y))

func _paint(button: Button, colors: Array[Color]) -> void:
	button.add_theme_stylebox_override(&"normal", _create_style(colors[0], colors[1]))
	button.add_theme_stylebox_override(&"hover", _create_style(colors[2], colors[3]))
	button.add_theme_stylebox_override(&"pressed", _create_style(colors[4], colors[5]))
	button.add_theme_stylebox_override(&"hover_pressed", _create_style(colors[4], colors[5]))
	button.add_theme_stylebox_override(&"disabled", _create_style(DISABLED_BG_COLOR, DISABLED_BORDER_COLOR))

func _create_style(bg: Color, border: Color) -> ClippedBoxStyle:
	var style: ClippedBoxStyle = ClippedBoxStyle.create(bg, border)
	style.content_margin_left = BUTTON_H_MARGIN
	style.content_margin_right = BUTTON_H_MARGIN
	style.content_margin_top = BUTTON_TOP_MARGIN
	style.content_margin_bottom = 0.0
	return style
