class_name NavedexCipher
## Datos cifrados de las naves sin descubrir en la Navedex y en la tablet: una descripción y unas filas de
## stats de largo fijo (no dicen nada de la nave real) llenas de símbolos que van cambiando poco a poco, y
## barras que parpadean con un largo al azar.

const GLYPHS: String = "#%&$@*+=<>/\\|~^?!0123456789"
const ROWS: int = 4
const LABEL_CHARS: int = 7
const VALUE_CHARS: int = 4
## Largos de las "palabras" de la descripción cifrada.
const WORDS: Array[int] = [5, 3, 6, 2, 7, 4, 5, 3, 6, 4, 5, 3]
## Cambios por segundo de cada símbolo (cada uno va con su desfase) y de las barras.
const GLYPH_RATE: float = 2.5
const BAR_RATE: float = 1.2

## Símbolo número `index` de la tira `key` en el instante `t`.
static func glyph(index: int, key: int, t: float) -> String:
	var step: int = int(t * GLYPH_RATE + (index * 7 % 5) * 0.4)
	return GLYPHS[posmod(hash(Vector3i(index, key, step)), GLYPHS.length())]

## Tira de `length` símbolos.
static func scramble(length: int, key: int, t: float) -> String:
	var text: String = ""
	for i: int in length:
		text += glyph(i, key, t)
	return text

## Descripción cifrada: palabras de largo fijo separadas por espacios.
static func description(t: float) -> String:
	var text: String = ""
	var index: int = 0
	for word: int in WORDS:
		text += scramble(word, index, t) + " "
		index += 1
	return text.strip_edges()

## Largo (0-1) de la barra de la fila `row`: va a un valor al azar nuevo cada 1/BAR_RATE s, suave entre uno
## y otro, y nunca casi vacía.
static func bar_ratio(row: int, t: float) -> float:
	var step: float = t * BAR_RATE + row * 0.37
	var from: float = _bar_target(row, int(step))
	var to: float = _bar_target(row, int(step) + 1)
	return lerpf(from, to, smoothstep(0.0, 1.0, step - floorf(step)))

static func _bar_target(row: int, step: int) -> float:
	return 0.15 + 0.85 * posmod(hash(Vector2i(row, step)), 100) / 100.0
