class_name DialogText
extends RefCounted
## Texto de un diálogo de NOVA (llamada de socorro, tutorial del nivel de emergencia y de la oficina)
## partido por las marcas que lleva en textos.csv. Solo cortan las marcas: no hay paginación automática,
## así que cada página tiene que caber en el recuadro (la pestaña Diálogos del panel de balanceo avisa).
## - PAGE_BREAK: tras el clic, borra y empieza página nueva.
## - PAUSE: NOVA para con la flecha y, tras el clic, sigue escribiendo en la misma página, a continuación.

const PAGE_BREAK: String = "|"
const PAUSE: String = "*"

# Cada página, con sus trozos entre pausas (sin espacios a los lados).
var _pages: Array[PackedStringArray] = []
var _page: int = 0
# Último trozo de la página que se ve (los anteriores ya están escritos).
var _part: int = 0

func _init(text: String = "") -> void:
	for page_text: String in text.split(PAGE_BREAK, false):
		var parts: PackedStringArray = []
		for part: String in page_text.split(PAUSE, false):
			if not part.strip_edges().is_empty():
				parts.append(part.strip_edges())
		if not parts.is_empty():
			_pages.append(parts)
	if _pages.is_empty():
		_pages.append(PackedStringArray([text.strip_edges()]))

## Lo que se ve en el recuadro: la página actual hasta el trozo actual, con un espacio en cada pausa.
func visible_text() -> String:
	return " ".join(_pages[_page].slice(0, _part + 1))

## Caracteres de visible_text() que ya estaban escritos antes de la última pausa: se sigue desde ahí.
func typed_before() -> int:
	if _part == 0:
		return 0
	return " ".join(_pages[_page].slice(0, _part)).length() + 1

## Queda algo que pasar con un clic: un trozo tras una pausa o una página.
func has_more() -> bool:
	return _part < _pages[_page].size() - 1 or not is_last_page()

func is_last_page() -> bool:
	return _page >= _pages.size() - 1

## Pasa al trozo tras la pausa o, al acabar la página, a la siguiente.
func advance() -> void:
	if _part < _pages[_page].size() - 1:
		_part += 1
	elif not is_last_page():
		_page += 1
		_part = 0

## Pone en `label` lo que toca y lo escribe letra a letra con `tween` (recién creado), desde lo que ya
## estaba escrito. Al acabar se llama a `on_typed`.
func type_into(label: Label, tween: Tween, time_per_char: float, on_typed: Callable) -> void:
	# Las líneas se parten con el texto entero y solo se dibujan las letras ya escritas: una palabra que
	# no cabe empieza a escribirse ya en la línea siguiente, en vez de saltar a ella a medias.
	label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	var from: int = typed_before()
	label.text = visible_text()
	label.visible_characters = from
	tween.tween_property(label, "visible_characters", label.text.length(), (label.text.length() - from) * time_per_char)
	tween.tween_callback(on_typed)
