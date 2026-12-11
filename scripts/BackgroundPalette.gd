class_name BackgroundPalette
## Las 3 paletas de los fondos, compartidas por el inicio, la oficina y los niveles. Las texturas de
## cada una están en MenuBackground y SpaceBackground, en el orden de Palette.
## Inicio, oficina y nivel de emergencia: una al azar al abrir el juego, la misma toda la sesión.
## Niveles: según el sector.

enum Palette { TURQUOISE, VIOLET, CRIMSON }

## Paleta de cada sector, que se repite de tres en tres: 1, 4 y 7 Violeta; 2, 5 y 8 Turquesa;
## 3, 6 y 9 Granate.
const SECTOR_ORDER: Array[Palette] = [Palette.VIOLET, Palette.TURQUOISE, Palette.CRIMSON]
## Los mapas que no son sectores (los de la Navedex) se quedan en la de siempre.
const DEFAULT: Palette = Palette.VIOLET

static var _session: int = -1


## Paleta del inicio y la oficina en esta sesión. Se elige la primera vez que se pide; con su propio
## generador, para no depender de la semilla global.
static func session() -> Palette:
	if _session < 0:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.randomize()
		_session = rng.randi_range(0, Palette.size() - 1)
	return _session as Palette


## Paleta del fondo de un nivel.
static func for_level(data: LevelData) -> Palette:
	# El nivel de emergencia sigue a la llamada de socorro: con el fondo de la sesión.
	if data == GameData.emergency_level:
		return session()
	var index: int = GameData.levels.find(data)
	if index < 0:
		return DEFAULT
	return SECTOR_ORDER[index % SECTOR_ORDER.size()]
