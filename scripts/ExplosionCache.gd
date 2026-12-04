extends RefCounted
class_name ExplosionCache
## Genera las explosiones circulares (como la del meteorito) al radio exacto del área, en píxeles
## enteros y sin escalar, y las guarda: cada estilo y radio se calcula una sola vez.
## Level las genera todas al cargar (warm_up) para que no haya tirones en plena partida. Se calculan en
## paralelo; el menú las adelanta durante el salto al hiperespacio (start_warm_up / finish_warm_up).
## La onda acaba justo en el radio: se ve hasta dónde llega el daño.

# Corta: que no se vean naves cruzando el fuego sin recibir daño.
const DURATION: float = 0.32
const FIRE: Array[Color] = [Color("#a8401a"), Color("#dc461e"), Color("#ff8c32"), Color("#ffe28c"), Color("#fff4e0")]
const SMOKE: Color = Color("#462c62")
# Bola de fuego respecto al radio del área
const CORE_RATIO: float = 0.75

static var _cache: Dictionary = {}
# Generación en curso: [clave, estilo, radio] de cada explosión que falta y sus imágenes.
static var _jobs: Array[Array] = []
static var _images: Array[Array] = []
static var _group: int = -1

## Animación de la explosión de `style` con onda de `radius` px (se redondea a píxeles enteros).
static func get_frames(style: ExplosionStyle, radius: float) -> SpriteFrames:
	var area: int = _area(radius)
	var key: String = _key(style, area)
	if not _cache.has(key):
		_cache[key] = _to_frames(style, _build(style, area))
	return _cache[key]

## Genera todas las explosiones que pueden salir con estas torretas (y sus mejoras), con y sin
## Amplificador. Bloquea hasta acabar.
static func warm_up(turrets: Array[TurretData]) -> void:
	start_warm_up(turrets)
	finish_warm_up()

## Empieza a generar en otros hilos las explosiones que faltan, sin bloquear. Hay que cerrar con
## finish_warm_up antes de pedir ninguna.
static func start_warm_up(turrets: Array[TurretData]) -> void:
	finish_warm_up()
	var queued: Dictionary = {}
	for turret: TurretData in turrets:
		var current: TurretData = turret
		while current != null:
			var bullet: BulletData = current.bullet_data
			if bullet != null and bullet.explosion != null and bullet.splash_radius > 0:
				var scales: Array[float] = [1.0]
				if current.amp_effect != null and current.amp_effect.kind == AmpEffect.Kind.SPLASH:
					for amp_level: int in range(1, 4):
						scales.append(1.0 + current.amp_effect.get_value(amp_level))
				for scale: float in scales:
					var area: int = _area(bullet.splash_radius * scale)
					var key: String = _key(bullet.explosion, area)
					if not _cache.has(key) and not queued.has(key):
						queued[key] = true
						_jobs.append([key, bullet.explosion, area])
			current = current.fusion
	if _jobs.is_empty():
		return
	_images.resize(_jobs.size())
	# Cada hilo escribe solo en su hueco, ya reservado.
	_group = WorkerThreadPool.add_group_task(func(i: int) -> void: _images[i] = _build(_jobs[i][1], _jobs[i][2]),
			_jobs.size())

## La generación empezada con start_warm_up ya no está calculando (finish_warm_up no esperará).
static func is_warm_up_done() -> bool:
	return _group == -1 or WorkerThreadPool.is_group_task_completed(_group)

## Espera a que acabe la generación y la guarda; las texturas se crean aquí, en el hilo principal.
static func finish_warm_up() -> void:
	if _group == -1:
		return
	WorkerThreadPool.wait_for_group_task_completion(_group)
	for i: int in _jobs.size():
		_cache[_jobs[i][0]] = _to_frames(_jobs[i][1], _images[i])
	_jobs.clear()
	_images.clear()
	_group = -1

static func _area(radius: float) -> int:
	return maxi(4, roundi(radius))

static func _key(style: ExplosionStyle, area: int) -> String:
	return "%d_%d_%d_%d_%s" % [area, style.lobes, style.sparks, style.frames, style.inner_wave]

static func _to_frames(style: ExplosionStyle, images: Array[Image]) -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.set_animation_loop(&"default", false)
	frames.set_animation_speed(&"default", style.frames / DURATION)
	for image: Image in images:
		frames.add_frame(&"default", ImageTexture.create_from_image(image))
	return frames

static func _build(style: ExplosionStyle, area: int) -> Array[Image]:
	# Cabe la onda y las chispas, que llegan hasta 1,2 veces el radio.
	var size: int = int(area * 2.5) + 4
	size += size % 2
	# Distancia, ángulo y ruido de cada píxel: iguales en todos los frames, se calculan una vez.
	var c: Vector2 = Vector2(size / 2.0, size / 2.0)
	var dist: PackedFloat32Array = PackedFloat32Array()
	var angle: PackedFloat32Array = PackedFloat32Array()
	var noise: PackedFloat32Array = PackedFloat32Array()
	dist.resize(size * size)
	angle.resize(size * size)
	noise.resize(size * size)
	for y: int in size:
		for x: int in size:
			var p: Vector2 = Vector2(x + 0.5, y + 0.5) - c
			var i: int = y * size + x
			dist[i] = p.length()
			angle[i] = p.angle()
			noise[i] = fposmod(sin(x * 12.9898 + y * 78.233) * 43758.5453, 1.0)
	var images: Array[Image] = []
	for i: int in style.frames:
		images.append(_frame(style, float(i) / (style.frames - 1), area, size, dist, angle, noise))
	return images

static func _put_color(data: PackedByteArray, i: int, color: Color) -> void:
	data[i * 4] = color.r8
	data[i * 4 + 1] = color.g8
	data[i * 4 + 2] = color.b8
	data[i * 4 + 3] = color.a8

# Destello, bola de fuego con lóbulos que se enfría hacia el humo, onda que llega al radio y chispas.
static func _frame(style: ExplosionStyle, t: float, area: int, size: int, dist: PackedFloat32Array,
		angle: PackedFloat32Array, noise: PackedFloat32Array) -> Image:
	var data: PackedByteArray = PackedByteArray()
	data.resize(size * size * 4)
	var c: Vector2 = Vector2(size / 2.0, size / 2.0)
	var fade: float = clampf((1.0 - t) / 0.45, 0.0, 1.0)
	var radius: float = area * CORE_RATIO * (1.0 - pow(1.0 - minf(t / 0.3, 1.0), 2.0)) if t < 0.85 else 0.0
	# Más allá de esto la bola de fuego no llega (lóbulos de +18 % y ruido de +12 %)
	var reach: float = radius * 1.31
	var cooled: float = clampf((t - 0.25) / 0.5, 0.0, 1.0)
	var flash: float = area * 0.4 * (1.0 - t / 0.12) + area * 0.15 if t < 0.12 else 0.0
	var wave: float = area * (1.0 - pow(1.0 - minf(t / 0.45, 1.0), 2.0)) if t > 0.04 else -10.0
	var wave_half: float = lerpf(3.0, 1.0, t) * 0.5 + 0.3
	var wave_color: Color = FIRE[3] if t < 0.5 else FIRE[2]
	wave_color.a = clampf((1.0 - t) * 1.6, 0.0, 1.0)
	var inner: float = -10.0
	var inner_color: Color = FIRE[4] if t < 0.45 else FIRE[3]
	if style.inner_wave and t > 0.15 and t < 0.9:
		inner = area * 0.6 * (1.0 - pow(1.0 - minf((t - 0.15) / 0.4, 1.0), 2.0))
		inner_color.a = clampf((0.9 - t) * 2.0, 0.0, 1.0)
	var spin: float = t * 9.0
	for i: int in size * size:
		var d: float = dist[i]
		if d <= reach:
			var edge: float = radius * (1.0 + 0.18 * sin(angle[i] * style.lobes + spin) + noise[i] * 0.12)
			if d <= edge:
				var ratio: float = d / maxf(edge, 1.0)
				var tone: int = clampi(int((1.0 - ratio) * 4.0 + 0.8 - cooled * 3.2), 0, 4)
				var color: Color = SMOKE if (cooled > 0.8 and ratio > 0.5) else FIRE[tone]
				color.a = fade if cooled > 0.5 else 1.0
				_put_color(data, i, color)
		if d <= flash:
			_put_color(data, i, FIRE[4])
		if absf(d - wave) < wave_half:
			_put_color(data, i, wave_color)
		if absf(d - inner) < 0.7:
			_put_color(data, i, inner_color)
	var image: Image = Image.create_from_data(size, size, false, Image.FORMAT_RGBA8, data)
	# Chispas: salen en línea recta y se apagan al final (las de 2x2 cada tres).
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	for k: int in style.sparks:
		var direction: float = TAU * k / style.sparks + rng.randf_range(-0.2, 0.2)
		var distance: float = rng.randf_range(area * 0.8, area * 1.2)
		var pos: Vector2i = Vector2i(c + Vector2.from_angle(direction) * distance * (1.0 - pow(1.0 - t, 3.0)))
		var color: Color = FIRE[3] if k % 2 == 1 else FIRE[2]
		color.a = clampf((1.0 - t) * 2.5, 0.0, 1.0)
		var dots: int = 2 if k % 3 == 0 else 1
		for dy: int in dots:
			for dx: int in dots:
				var x: int = pos.x + dx
				var y: int = pos.y + dy
				if x >= 0 and y >= 0 and x < size and y < size:
					image.set_pixel(x, y, color)
	return image
