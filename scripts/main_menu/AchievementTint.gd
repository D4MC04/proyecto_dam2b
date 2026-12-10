class_name AchievementTint
extends RefCounted

# Pinta una medalla o un icono de logro en el metal de su fase (bronce, plata u oro). Cambia los
# colores de las familias ámbar, roja y cian de la paleta de la oficina (pixkit.py) por el tono del
# mismo brillo de la fase; el resto (contorno, esmalte, placa gris) se queda. En las filas de la cinta
# de una medalla también pasa la familia verde (la cinta del logro Hacker), que fuera de ella se queda
# (su símbolo verde de terminal). Un mismo PNG sirve para las tres fases. Las texturas se guardan
# para no repintarlas.

# Tonos de cada fase (GameState.PHASE_BRONZE, PHASE_SILVER y PHASE_GOLD), de oscuro a claro. El oro
# es la familia ámbar tal cual.
const RAMPS: Dictionary[int, Array] = {
	1: [Color("4a2412"), Color("8a4a24"), Color("c87a3e"), Color("eeaa70"), Color("ffe2c4")],
	2: [Color("3c4352"), Color("7a8496"), Color("bcc6d4"), Color("e4eaf2"), Color("ffffff")],
	3: [Color("523710"), Color("96641e"), Color("ecb23c"), Color("ffe082"), Color("fff8e6")],
}
# Color de la paleta (RGB en hexadecimal) -> tono de la rampa que le toca.
const SOURCE_TONES: Dictionary[String, int] = {
	"523710": 0, "96641e": 1, "ecb23c": 2, "ffe082": 3, "fff8e6": 4,
	"3a0a16": 0, "961432": 1, "ff3c5a": 2, "ffaabe": 3,
	"14304a": 0, "1c7496": 1, "40e0f0": 2, "befaff": 3,
}
# Familia verde: solo en las filas de la cinta.
const RIBBON_TONES: Dictionary[String, int] = {
	"0a2216": 0, "1c7440": 1, "3cb860": 2, "7ee89a": 3,
}

static var _cache: Dictionary[String, Texture2D] = {}

## `source` pintada en el metal de `phase`. En las filas de `ribbon_rows` (de x incluida a y sin
## incluir; en las medallas, la cinta) también pasa la familia verde.
static func tint(source: Texture2D, phase: int, ribbon_rows: Vector2i = Vector2i.ZERO) -> Texture2D:
	if not RAMPS.has(phase):
		return source
	var key: String = "%s:%d:%s" % [source.resource_path, phase, ribbon_rows]
	if _cache.has(key):
		return _cache[key]
	var image: Image = source.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var ramp: Array = RAMPS[phase]
	for y: int in image.get_height():
		var in_ribbon: bool = y >= ribbon_rows.x and y < ribbon_rows.y
		for x: int in image.get_width():
			var color: Color = image.get_pixel(x, y)
			if color.a8 == 0:
				continue
			var html: String = color.to_html(false)
			var tone: int = SOURCE_TONES.get(html, RIBBON_TONES.get(html, -1) if in_ribbon else -1)
			if tone >= 0:
				var new_color: Color = ramp[tone]
				new_color.a = color.a
				image.set_pixel(x, y, new_color)
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_cache[key] = texture
	return texture
