extends SceneTree
## Bocetos del ticket fondos-variantes: nebulosas del menú en las paletas Violeta y Granate y los
## dos planetas nuevos del inicio. Copia la forma de construir de make_menu_background.gd.
## Uso: godot --headless --path . -s scripts/dev_preview/make_bg_variants.gd -- --out=<carpeta>

const SEED: int = 2718
const NEBULA_SIZE: Vector2i = Vector2i(960, 540)
const BAND_CENTER: float = 0.52
const BAND_AMPLITUDE: float = 0.2
const BAND_WIDTH: float = 78.0
const STAR_COUNT: int = 900
const BAYER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

# Paletas de la nebulosa del menú (6 tonos), estrellas apagadas y color de la viñeta
const PALETTES: Dictionary = {
	"violeta": {
		"nebula": ["#07081a", "#0c0c23", "#120f2d", "#1a143a", "#241b4a", "#30245e"],
		"dim_stars": ["#3a3458", "#776c9c"],
		"vignette": "#040309",
	},
	"granate": {
		"nebula": ["#100709", "#190a0f", "#240d15", "#31111c", "#401624", "#521c2e"],
		"dim_stars": ["#4e2e3a", "#8c6070"],
		"vignette": "#070205",
	},
}

const PLANET_SIZE: Vector2i = Vector2i(320, 240)
const LIGHT: Vector3 = Vector3(-0.55, -0.6, 0.58)

# Gigante de hielo (paleta Violeta): más pequeño, un anillo fino muy inclinado
const ICE_RADIUS: float = 66.0
const ICE_PALETTE: Array[Color] = [
	Color("#0a1117"), Color("#0f1b24"), Color("#162832"), Color("#1e3641"), Color("#284853"), Color("#365e69"), Color("#4b7c86"),
]
const ICE_RING_RADII: Vector2 = Vector2(128.0, 26.0)
const ICE_RING_TILT: float = 0.42
const ICE_RING_BANDS: Array[Vector2] = [Vector2(0.84, 0.96)]
const ICE_RING_PALETTE: Array[Color] = [Color("#1a262c"), Color("#2c3e46"), Color("#46606a"), Color("#6a8a92")]

# Mundo rocoso (paleta Granate): grande, sin anillos, con cráteres grandes y casquete polar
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

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _out: String = ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(_out)
	for key: String in PALETTES:
		_rng.seed = SEED
		var palette: Dictionary = PALETTES[key]
		_save(_make_nebula(_colors(palette["nebula"]), _colors(palette["dim_stars"])), "menu_nebula_%s.png" % key)
		_save(_make_vignette(Color(palette["vignette"])), "menu_vignette_%s.png" % key)
	_save(_make_ice_planet(), "menu_planet_hielo.png")
	_save(_make_rock_planet(), "menu_planet_rocoso.png")
	quit()


func _colors(list: Array) -> Array[Color]:
	var result: Array[Color] = []
	for hex: String in list:
		result.append(Color(hex))
	return result


func _save(image: Image, file_name: String) -> void:
	var error: Error = image.save_png(_out.path_join(file_name))
	print("%s %s (%s)" % [file_name, image.get_size(), error_string(error)])


func _bayer(x: int, y: int) -> float:
	return (BAYER[(y % 4) * 4 + (x % 4)] + 0.5) / 16.0 - 0.5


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


func _tiling_noise(noise: FastNoiseLite, x: float, y: float) -> float:
	var angle: float = x / NEBULA_SIZE.x * TAU
	var radius: float = NEBULA_SIZE.x / TAU
	return noise.get_noise_3d(cos(angle) * radius, sin(angle) * radius, y) * 0.5 + 0.5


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
			var lane: float = (_band_offset(warp, x, y) - 14.0 + (fine - 0.5) * 30.0) / 15.0
			var dust: float = exp(-lane * lane) * band * smoothstep(0.3, 0.6, _tiling_noise(clouds, x * 3.0, y * 3.0))
			var value: float = (cloud * 0.4 + band * (0.4 + fine * 0.35) - dust * 0.45) * 0.92
			image.set_pixel(x, y, palette[_step(value, palette.size(), x, y)])
	var star_colors: Array[Color] = [dim_stars[0], dim_stars[1], Color("#befffa"), Color("#ffecc8"), Color("#ffffff")]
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
	return image


func _make_vignette(vignette_color: Color) -> Image:
	var steps: Array[float] = [0.0, 0.22, 0.42, 0.6]
	var image: Image = Image.create(NEBULA_SIZE.x, NEBULA_SIZE.y, false, Image.FORMAT_RGBA8)
	var half: Vector2 = Vector2(NEBULA_SIZE) / 2.0
	for y: int in NEBULA_SIZE.y:
		for x: int in NEBULA_SIZE.x:
			var offset: Vector2 = (Vector2(x, y) + Vector2(0.5, 0.5) - half) / half
			var edge: float = smoothstep(0.62, 1.25, Vector2(offset.x, offset.y * 0.9).length())
			var color: Color = vignette_color
			color.a = steps[_step(edge, steps.size(), x, y)]
			image.set_pixel(x, y, color)
	return image


## Normal de la esfera y luz (0 a 1) en un punto relativo al centro.
func _sphere(offset: Vector2, radius: float) -> Vector3:
	var flat: Vector2 = offset / radius
	return Vector3(flat.x, flat.y, sqrt(maxf(0.0, 1.0 - flat.length_squared())))


func _ring_radius(offset: Vector2, radii: Vector2, tilt: float) -> float:
	var local: Vector2 = offset.rotated(-tilt)
	return Vector2(local.x / radii.x, local.y / radii.y).length()


func _in_bands(ring: float, bands: Array[Vector2]) -> bool:
	for band: Vector2 in bands:
		if ring >= band.x and ring <= band.y:
			return true
	return false


func _make_ice_planet() -> Image:
	var noise: FastNoiseLite = _make_noise(SEED + 5, 0.025, 2)
	var image: Image = Image.create(PLANET_SIZE.x, PLANET_SIZE.y, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(PLANET_SIZE) / 2.0
	var light: Vector3 = LIGHT.normalized()
	for y: int in PLANET_SIZE.y:
		for x: int in PLANET_SIZE.x:
			var offset: Vector2 = Vector2(x, y) + Vector2(0.5, 0.5) - center
			var ring: float = _ring_radius(offset, ICE_RING_RADII, ICE_RING_TILT)
			var in_ring: bool = _in_bands(ring, ICE_RING_BANDS)
			var ring_in_front: bool = in_ring and offset.rotated(-ICE_RING_TILT).y > 0.0
			if offset.length() < ICE_RADIUS and not ring_in_front:
				var normal: Vector3 = _sphere(offset, ICE_RADIUS)
				var lit: float = clampf(normal.dot(light), 0.0, 1.0)
				# Bandas suaves y anchas, giradas con el anillo
				var tilted: Vector2 = offset.rotated(-ICE_RING_TILT)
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
				var inner: float = 1.0 - (ring - ICE_RING_BANDS[0].x) / (ICE_RING_BANDS[0].y - ICE_RING_BANDS[0].x)
				var side: float = 0.5 - offset.rotated(-ICE_RING_TILT).x / ICE_RING_RADII.x * 0.5
				var ring_value: float = 0.2 + inner * 0.3 + side * 0.45
				image.set_pixel(x, y, ICE_RING_PALETTE[_step(ring_value, ICE_RING_PALETTE.size(), x, y)])
	return image


func _make_rock_planet() -> Image:
	var noise: FastNoiseLite = _make_noise(SEED + 7, 0.02, 3)
	var image: Image = Image.create(PLANET_SIZE.x, PLANET_SIZE.y, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(PLANET_SIZE) / 2.0
	var light: Vector3 = LIGHT.normalized()
	for y: int in PLANET_SIZE.y:
		for x: int in PLANET_SIZE.x:
			var offset: Vector2 = Vector2(x, y) + Vector2(0.5, 0.5) - center
			if offset.length() >= ROCK_RADIUS:
				continue
			var normal: Vector3 = _sphere(offset, ROCK_RADIUS)
			var lit: float = clampf(normal.dot(light), 0.0, 1.0)
			# Manchas grandes de terreno (mares oscuros) en vez de bandas
			var terrain: float = smoothstep(0.38, 0.62, noise.get_noise_2d(offset.x, offset.y) * 0.5 + 0.5)
			var value: float = lit * 0.76 + terrain * 0.22 - 0.08
			# Cráteres: hondo oscuro en el lado de la luz, borde claro en el de la sombra
			for crater: Vector3 in CRATERS:
				var crater_center: Vector2 = Vector2(crater.x, crater.y) * ROCK_RADIUS
				var crater_offset: Vector2 = offset - crater_center
				# Achatados hacia el borde de la esfera
				var squash: float = maxf(0.35, sqrt(maxf(0.0, 1.0 - Vector2(crater.x, crater.y).length_squared())))
				var radial: Vector2 = crater_center.normalized() if crater_center.length() > 0.1 else Vector2.RIGHT
				var along: float = crater_offset.dot(radial) / squash
				var across: float = crater_offset.dot(radial.orthogonal())
				var d: float = Vector2(along, across).length() / crater.z
				if d < 1.0:
					var toward_light: float = crater_offset.normalized().dot(Vector2(LIGHT.x, LIGHT.y).normalized())
					if d < 0.78:
						value -= 0.16 + 0.12 * toward_light
					else:
						value += 0.18 * -toward_light
			# Casquete polar arriba
			var cap: bool = normal.y < -0.86 + noise.get_noise_2d(offset.x * 2.0, 0.0) * 0.06
			if cap and lit > 0.2:
				image.set_pixel(x, y, ROCK_CAP if _bayer(x, y) < lit - 0.45 else ROCK_PALETTE[6])
				continue
			if normal.z < 0.3 and lit > 0.35:
				value += 0.12
			image.set_pixel(x, y, ROCK_PALETTE[_step(value, ROCK_PALETTE.size(), x, y)])
	return image
