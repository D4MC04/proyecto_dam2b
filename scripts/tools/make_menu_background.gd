extends SceneTree
## Genera las imágenes del fondo del menú principal y de la pantalla de inicio en
## assets/sprites/backgrounds/menu/, en las 3 paletas (ver BackgroundPalette):
##   menu_nebula.png, menu_nebula_violeta.png, menu_nebula_granate.png (960x540)
##       nebulosa con una banda de estrellas ondulada; casa consigo misma en horizontal, para
##       desplazarse como la de los niveles. La de nombre sin paleta es la Turquesa
##   menu_vignette.png, menu_vignette_violeta.png, menu_vignette_granate.png (960x540)
##       oscurecimiento de los bordes, en tramado
##   menu_planet.png        (320x240) gigante gaseoso ámbar con dos anillos (Turquesa)
##   menu_planet_hielo.png  (320x240) gigante de hielo con un anillo fino muy inclinado (Violeta)
##   menu_planet_rocoso.png (320x240) mundo rocoso con cráteres y casquete polar (Granate)
## Los planetas van iluminados desde arriba a la izquierda y con la esfera en el centro de la imagen.
##
## Uso: godot --headless --path . -s scripts/tools/make_menu_background.gd
##
## Mismo estilo que el fondo de los niveles (tonos planos muy oscuros y transiciones en tramado
## de píxeles, sin degradados ni antialiasing), pero con otra composición.

const OUTPUT_DIR: String = "res://assets/sprites/backgrounds/menu/"
const SEED: int = 2718

const NEBULA_SIZE: Vector2i = Vector2i(960, 540)
# Por paleta: sufijo de los archivos, tonos de la nebulosa (del fondo al más claro), estrellas
# apagadas (las dos primeras de las cinco) y color de la viñeta
const PALETTES: Array[Dictionary] = [
	{
		"suffix": "",
		"nebula": ["#050d14", "#08161d", "#0b2026", "#0f2c2f", "#143a39", "#1b4b45"],
		"dim_stars": ["#2c4a50", "#5a8a8c"],
		"vignette": "#02060a",
	},
	{
		"suffix": "_violeta",
		"nebula": ["#07081a", "#0c0c23", "#120f2d", "#1a143a", "#241b4a", "#30245e"],
		"dim_stars": ["#3a3458", "#776c9c"],
		"vignette": "#040309",
	},
	{
		"suffix": "_granate",
		"nebula": ["#100709", "#190a0f", "#240d15", "#31111c", "#401624", "#521c2e"],
		"dim_stars": ["#4e2e3a", "#8c6070"],
		"vignette": "#070205",
	},
]
# Banda de estrellas: centro, amplitud de la onda y anchura (px)
const BAND_CENTER: float = 0.52
const BAND_AMPLITUDE: float = 0.2
const BAND_WIDTH: float = 78.0
const STAR_COUNT: int = 900
# Las 3 estrellas brillantes, iguales en todas las paletas
const BRIGHT_STARS: Array[Color] = [Color("#befffa"), Color("#ffecc8"), Color("#ffffff")]

const PLANET_SIZE: Vector2i = Vector2i(320, 240)
const LIGHT: Vector3 = Vector3(-0.55, -0.6, 0.58)

# Gigante ámbar
const PLANET_RADIUS: float = 92.0
const PLANET_PALETTE: Array[Color] = [
	Color("#120b0a"), Color("#22150e"), Color("#352315"), Color("#4d331c"), Color("#684524"), Color("#865a2c"), Color("#a87438"),
]
# Anillos: semiejes, giro y tramo (fracción del radio) de cada anillo
const RING_RADII: Vector2 = Vector2(150.0, 30.0)
const RING_TILT: float = -0.22
const RING_BANDS: Array[Vector2] = [Vector2(0.66, 0.79), Vector2(0.82, 0.97)]
const RING_PALETTE: Array[Color] = [Color("#29221e"), Color("#43392e"), Color("#635442"), Color("#87725a")]

# Gigante de hielo: más pequeño, bandas suaves giradas con su único anillo, fino y muy inclinado
const ICE_RADIUS: float = 66.0
const ICE_PALETTE: Array[Color] = [
	Color("#0a1117"), Color("#0f1b24"), Color("#162832"), Color("#1e3641"), Color("#284853"), Color("#365e69"), Color("#4b7c86"),
]
const ICE_RING_RADII: Vector2 = Vector2(128.0, 26.0)
const ICE_RING_TILT: float = 0.42
const ICE_RING_BANDS: Array[Vector2] = [Vector2(0.84, 0.96)]
const ICE_RING_PALETTE: Array[Color] = [Color("#1a262c"), Color("#2c3e46"), Color("#46606a"), Color("#6a8a92")]

# Mundo rocoso: sin anillos, manchas de terreno, cráteres grandes y casquete polar arriba
const ROCK_RADIUS: float = 88.0
const ROCK_PALETTE: Array[Color] = [
	Color("#0c0f14"), Color("#141920"), Color("#1c232d"), Color("#262f3b"), Color("#323d4b"), Color("#46546a"), Color("#62728a"),
]
const ROCK_CAP: Color = Color("#8696a4")
# Cráteres: centro en la superficie (fracción del radio) y radio (px)
const CRATERS: Array[Vector3] = [
	Vector3(-0.38, -0.30, 20.0), Vector3(0.12, -0.52, 11.0), Vector3(-0.05, 0.08, 15.0),
	Vector3(0.42, 0.10, 24.0), Vector3(-0.55, 0.35, 10.0), Vector3(0.10, 0.55, 17.0),
]

const VIGNETTE_STEPS: Array[float] = [0.0, 0.22, 0.42, 0.6]

const BAYER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	for palette: Dictionary in PALETTES:
		# Misma semilla en cada paleta: las estrellas caen en los mismos sitios
		_rng.seed = SEED
		var suffix: String = palette["suffix"]
		_save(_make_nebula(_colors(palette["nebula"]), _colors(palette["dim_stars"])), "menu_nebula%s.png" % suffix)
		_save(_make_vignette(Color(palette["vignette"])), "menu_vignette%s.png" % suffix)
	_save(_make_planet(), "menu_planet.png")
	_save(_make_ice_planet(), "menu_planet_hielo.png")
	_save(_make_rock_planet(), "menu_planet_rocoso.png")
	quit()


func _colors(list: Array) -> Array[Color]:
	var result: Array[Color] = []
	for hex: String in list:
		result.append(Color(hex))
	return result


func _save(image: Image, file_name: String) -> void:
	var error: Error = image.save_png(ProjectSettings.globalize_path(OUTPUT_DIR + file_name))
	print("%s%s %s (%s)" % [OUTPUT_DIR, file_name, image.get_size(), error_string(error)])


## Umbral del tramado ordenado 4x4 en el píxel, de -0,5 a 0,5.
func _bayer(x: int, y: int) -> float:
	return (BAYER[(y % 4) * 4 + (x % 4)] + 0.5) / 16.0 - 0.5


## Índice de la paleta para un valor de 0 a 1 con tramado entre tonos vecinos.
func _step(value: float, steps: int, x: int, y: int) -> int:
	return clampi(floori(value * steps + 0.5 + _bayer(x, y)), 0, steps - 1)


func _make_noise(noise_seed: int, frequency: float, octaves: int) -> FastNoiseLite:
	var noise: FastNoiseLite = FastNoiseLite.new()
	noise.seed = noise_seed
	noise.frequency = frequency
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = octaves
	return noise


## Ruido de 0 a 1 que casa en horizontal: la x recorre un círculo en 3D.
func _tiling_noise(noise: FastNoiseLite, x: float, y: float) -> float:
	var angle: float = x / NEBULA_SIZE.x * TAU
	var radius: float = NEBULA_SIZE.x / TAU
	return noise.get_noise_3d(cos(angle) * radius, sin(angle) * radius, y) * 0.5 + 0.5


## Distancia vertical (px) de y al centro de la banda de estrellas en la columna x.
func _band_offset(noise: FastNoiseLite, x: float, y: float) -> float:
	var center: float = NEBULA_SIZE.y * (BAND_CENTER - BAND_AMPLITUDE * cos(x / NEBULA_SIZE.x * TAU))
	return y - center + (_tiling_noise(noise, x, y) - 0.5) * 90.0


func _band(noise: FastNoiseLite, x: float, y: float) -> float:
	var d: float = _band_offset(noise, x, y) / BAND_WIDTH
	return exp(-d * d)


func _make_nebula(palette: Array[Color], dim_stars: Array[Color]) -> Image:
	var clouds: FastNoiseLite = _make_noise(SEED, 0.006, 4)
	var detail: FastNoiseLite = _make_noise(SEED + 1, 0.02, 3)
	var warp: FastNoiseLite = _make_noise(SEED + 2, 0.004, 2)
	var image: Image = Image.create(NEBULA_SIZE.x, NEBULA_SIZE.y, false, Image.FORMAT_RGBA8)
	for y: int in NEBULA_SIZE.y:
		for x: int in NEBULA_SIZE.x:
			var band: float = _band(warp, x, y)
			var cloud: float = smoothstep(0.42, 0.78, _tiling_noise(clouds, x, y))
			var fine: float = _tiling_noise(detail, x, y)
			# Franja de polvo oscuro que recorre la banda por dentro, algo desplazada del centro
			var lane: float = (_band_offset(warp, x, y) - 14.0 + (fine - 0.5) * 30.0) / 15.0
			var dust: float = exp(-lane * lane) * band * smoothstep(0.3, 0.6, _tiling_noise(clouds, x * 3.0, y * 3.0))
			var value: float = (cloud * 0.4 + band * (0.4 + fine * 0.35) - dust * 0.45) * 0.92
			image.set_pixel(x, y, palette[_step(value, palette.size(), x, y)])
	var star_colors: Array[Color] = dim_stars.duplicate()
	star_colors.append_array(BRIGHT_STARS)
	_add_stars(image, warp, star_colors)
	return image


## Estrellas de 1 px, más juntas en la banda, y alguna cruz brillante. Ninguna toca el borde,
## para que la imagen siga casando en horizontal.
func _add_stars(image: Image, warp: FastNoiseLite, star_colors: Array[Color]) -> void:
	var placed: int = 0
	while placed < STAR_COUNT:
		var x: int = _rng.randi_range(2, NEBULA_SIZE.x - 3)
		var y: int = _rng.randi_range(2, NEBULA_SIZE.y - 3)
		var band: float = _band(warp, x, y)
		if _rng.randf() > 0.12 + band * 0.88:
			continue
		placed += 1
		var roll: float = _rng.randf()
		if roll < 0.55:
			image.set_pixel(x, y, star_colors[0])
		elif roll < 0.85:
			image.set_pixel(x, y, star_colors[1])
		elif roll < 0.985:
			image.set_pixel(x, y, star_colors[_rng.randi_range(2, 4)])
		else:
			var color: Color = star_colors[_rng.randi_range(2, 4)]
			image.set_pixel(x, y, Color.WHITE)
			for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				image.set_pixelv(Vector2i(x, y) + side, color)


## Normal de la esfera en un punto relativo a su centro.
func _sphere(offset: Vector2, radius: float) -> Vector3:
	var flat: Vector2 = offset / radius
	return Vector3(flat.x, flat.y, sqrt(maxf(0.0, 1.0 - flat.length_squared())))


## Distancia normalizada al centro en los ejes del anillo (1 en su borde exterior).
func _ring_radius(offset: Vector2, radii: Vector2, tilt: float) -> float:
	var local: Vector2 = offset.rotated(-tilt)
	return Vector2(local.x / radii.x, local.y / radii.y).length()


func _in_bands(ring: float, bands: Array[Vector2]) -> bool:
	for band: Vector2 in bands:
		if ring >= band.x and ring <= band.y:
			return true
	return false


func _make_planet() -> Image:
	var bands: FastNoiseLite = _make_noise(SEED + 3, 0.03, 2)
	var image: Image = Image.create(PLANET_SIZE.x, PLANET_SIZE.y, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(PLANET_SIZE) / 2.0
	var light: Vector3 = LIGHT.normalized()
	for y: int in PLANET_SIZE.y:
		for x: int in PLANET_SIZE.x:
			var offset: Vector2 = Vector2(x, y) + Vector2(0.5, 0.5) - center
			var ring: float = _ring_radius(offset, RING_RADII, RING_TILT)
			var in_ring: bool = _in_bands(ring, RING_BANDS)
			# Delante del planeta va la mitad de abajo del anillo (en sus ejes girados)
			var ring_in_front: bool = in_ring and offset.rotated(-RING_TILT).y > 0.0
			if offset.length() < PLANET_RADIUS and not ring_in_front:
				image.set_pixel(x, y, _planet_color(offset, light, bands, x, y))
			elif in_ring:
				image.set_pixel(x, y, _ring_color(offset, ring, x, y))
	return image


func _planet_color(offset: Vector2, light: Vector3, bands: FastNoiseLite, x: int, y: int) -> Color:
	var flat: Vector2 = offset / PLANET_RADIUS
	var normal: Vector3 = _sphere(offset, PLANET_RADIUS)
	var lit: float = clampf(normal.dot(light), 0.0, 1.0)
	# Bandas onduladas en horizontal, como las del planeta gigante de los niveles
	var latitude: float = offset.y + sin(offset.x / 21.0) * 4.0 + bands.get_noise_2d(offset.x, offset.y) * 6.0
	var stripe: float = 0.5 + 0.5 * sin(latitude / 9.0) * cos(latitude / 23.0)
	# La sombra del anillo cruza el planeta un poco por debajo del anillo
	var shadow: float = 1.0
	if _in_bands(_ring_radius(offset + Vector2(-6.0, -10.0), RING_RADII, RING_TILT), RING_BANDS) and offset.rotated(-RING_TILT).y < 0.0:
		shadow = 0.45
	var value: float = (lit * 0.62 + stripe * 0.3 - 0.05) * shadow
	# Borde iluminado de atmósfera en el lado de la luz
	if flat.length() > 0.93 and lit > 0.35:
		value += 0.15
	return PLANET_PALETTE[_step(value, PLANET_PALETTE.size(), x, y)]


func _ring_color(offset: Vector2, ring: float, x: int, y: int) -> Color:
	# Más claro hacia dentro de cada anillo y en el lado de la luz (izquierda)
	var band: Vector2 = RING_BANDS[0] if ring <= RING_BANDS[0].y else RING_BANDS[1]
	var inner: float = 1.0 - (ring - band.x) / (band.y - band.x)
	var side: float = 0.5 - offset.rotated(-RING_TILT).x / RING_RADII.x * 0.5
	var value: float = 0.25 + inner * 0.35 + side * 0.35
	return RING_PALETTE[_step(value, RING_PALETTE.size(), x, y)]


func _make_ice_planet() -> Image:
	var noise: FastNoiseLite = _make_noise(SEED + 5, 0.025, 2)
	var image: Image = Image.create(PLANET_SIZE.x, PLANET_SIZE.y, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(PLANET_SIZE) / 2.0
	var light: Vector3 = LIGHT.normalized()
	var band: Vector2 = ICE_RING_BANDS[0]
	for y: int in PLANET_SIZE.y:
		for x: int in PLANET_SIZE.x:
			var offset: Vector2 = Vector2(x, y) + Vector2(0.5, 0.5) - center
			var tilted: Vector2 = offset.rotated(-ICE_RING_TILT)
			var ring: float = _ring_radius(offset, ICE_RING_RADII, ICE_RING_TILT)
			var in_ring: bool = _in_bands(ring, ICE_RING_BANDS)
			if offset.length() < ICE_RADIUS and not (in_ring and tilted.y > 0.0):
				var normal: Vector3 = _sphere(offset, ICE_RADIUS)
				var lit: float = clampf(normal.dot(light), 0.0, 1.0)
				var latitude: float = tilted.y + noise.get_noise_2d(offset.x, offset.y) * 5.0
				var stripe: float = 0.5 + 0.5 * sin(latitude / 13.0)
				var shadow: float = 1.0
				if _in_bands(_ring_radius(offset + Vector2(-5.0, -8.0), ICE_RING_RADII, ICE_RING_TILT), ICE_RING_BANDS) and tilted.y < 0.0:
					shadow = 0.45
				var value: float = (lit * 0.7 + stripe * 0.18 - 0.02) * shadow
				if normal.z < 0.36 and lit > 0.3:
					value += 0.15
				image.set_pixel(x, y, ICE_PALETTE[_step(value, ICE_PALETTE.size(), x, y)])
			elif in_ring:
				var inner: float = 1.0 - (ring - band.x) / (band.y - band.x)
				var side: float = 0.5 - tilted.x / ICE_RING_RADII.x * 0.5
				var ring_value: float = 0.2 + inner * 0.3 + side * 0.45
				image.set_pixel(x, y, ICE_RING_PALETTE[_step(ring_value, ICE_RING_PALETTE.size(), x, y)])
	return image


func _make_rock_planet() -> Image:
	var noise: FastNoiseLite = _make_noise(SEED + 7, 0.02, 3)
	var image: Image = Image.create(PLANET_SIZE.x, PLANET_SIZE.y, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(PLANET_SIZE) / 2.0
	var light: Vector3 = LIGHT.normalized()
	var light_2d: Vector2 = Vector2(LIGHT.x, LIGHT.y).normalized()
	for y: int in PLANET_SIZE.y:
		for x: int in PLANET_SIZE.x:
			var offset: Vector2 = Vector2(x, y) + Vector2(0.5, 0.5) - center
			if offset.length() >= ROCK_RADIUS:
				continue
			var normal: Vector3 = _sphere(offset, ROCK_RADIUS)
			var lit: float = clampf(normal.dot(light), 0.0, 1.0)
			# Manchas grandes de terreno en vez de bandas
			var terrain: float = smoothstep(0.38, 0.62, noise.get_noise_2d(offset.x, offset.y) * 0.5 + 0.5)
			var value: float = lit * 0.76 + terrain * 0.22 - 0.08
			value += _crater_shade(offset, light_2d)
			# Casquete polar arriba, con el borde roto
			var cap: bool = normal.y < -0.86 + noise.get_noise_2d(offset.x * 2.0, 0.0) * 0.06
			if cap and lit > 0.2:
				image.set_pixel(x, y, ROCK_CAP if _bayer(x, y) < lit - 0.45 else ROCK_PALETTE[6])
				continue
			if normal.z < 0.3 and lit > 0.35:
				value += 0.12
			image.set_pixel(x, y, ROCK_PALETTE[_step(value, ROCK_PALETTE.size(), x, y)])
	return image


## Luz que suman o restan los cráteres en un punto: hondo oscuro del lado de la luz y borde claro
## del de la sombra, achatados hacia el borde de la esfera.
func _crater_shade(offset: Vector2, light_2d: Vector2) -> float:
	var shade: float = 0.0
	for crater: Vector3 in CRATERS:
		var surface: Vector2 = Vector2(crater.x, crater.y)
		var crater_center: Vector2 = surface * ROCK_RADIUS
		var crater_offset: Vector2 = offset - crater_center
		var squash: float = maxf(0.35, sqrt(maxf(0.0, 1.0 - surface.length_squared())))
		var radial: Vector2 = crater_center.normalized() if crater_center.length() > 0.1 else Vector2.RIGHT
		var along: float = crater_offset.dot(radial) / squash
		var across: float = crater_offset.dot(radial.orthogonal())
		var d: float = Vector2(along, across).length() / crater.z
		if d < 1.0:
			var toward_light: float = crater_offset.normalized().dot(light_2d)
			if d < 0.78:
				shade -= 0.16 + 0.12 * toward_light
			else:
				shade += 0.18 * -toward_light
	return shade


func _make_vignette(color: Color) -> Image:
	var image: Image = Image.create(NEBULA_SIZE.x, NEBULA_SIZE.y, false, Image.FORMAT_RGBA8)
	var half: Vector2 = Vector2(NEBULA_SIZE) / 2.0
	for y: int in NEBULA_SIZE.y:
		for x: int in NEBULA_SIZE.x:
			var offset: Vector2 = (Vector2(x, y) + Vector2(0.5, 0.5) - half) / half
			var edge: float = smoothstep(0.62, 1.25, Vector2(offset.x, offset.y * 0.9).length())
			var pixel: Color = color
			pixel.a = VIGNETTE_STEPS[_step(edge, VIGNETTE_STEPS.size(), x, y)]
			image.set_pixel(x, y, pixel)
	return image
