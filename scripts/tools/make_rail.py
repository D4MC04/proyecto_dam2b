"""Genera los sprites de la familia del Rail: Rail (nivel 1, cian) y Rail Gauss (nivel 2, carmesí), su
disparo y la animación de mejora del nivel 1 al 2 (en dos capas: placa y cañón, que en el juego gira).
El nivel 3 es provisional y usa los sprites del nivel 2.

Uso (desde la raíz del proyecto):
	python scripts/tools/make_rail.py

Los dos niveles comparten la placa octogonal (con un aro de luces del color del nivel) y el canal de 4 px
del cañón. El nivel 1 es un riel doble blindado con un depósito de energía a cada lado. En el nivel 2 cada
depósito se queda abajo, más corto, y encima lleva una compuerta que se abre al disparar y enseña los
radiadores. Las piezas se pintan con plantillas de texto de la mitad izquierda (un carácter por píxel),
que se reflejan con la luz cambiada.

fire_0 dispara en el frame 48 (1,6 s de carga, BeamData.fire_frame); si cambia, cambiar aquí CHARGE_FRAMES.
"""
import math
import os
from PIL import Image

T = 'assets/sprites/turrets/'
SF = 'resources/sprite_frames/'
SIZE = 32
IDLE_SPEED = 6.7
# Carga, disparo, enfriado y espera (hold) a 30 fps. El plasma sube medio píxel por frame y la onda mide 8 px,
# así que se repite cada 16 frames: el último de la carga enlaza con el primero de hold.
FPS = 30
CHARGE_FRAMES = 48
FIRE_FRAMES = 9
COOL_FRAMES = 42
HOLD_FRAMES = 16
WAVE = 8
# Arranque del haz: px que entra en el canal (Beam.MOUTH_INSIDE) y px que tarda en abrirse
MOUTH_INSIDE = 4
MOUTH_FLARE = 18
MOUTH_SCALE = 4
# Animación de mejora: 56 frames a 25 fps (2,24 s), en lienzo de 64 para que quepan chispas y vapor
TF_FRAMES = 56
TF_FPS = 25
TF_SIZE = 64
TF_OFF = 16


def rgb(code: str, alpha: int = 255) -> tuple:
	return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4)) + (alpha,)


OUT = rgb('0c0e16')
METAL = {'0': OUT, '1': rgb('343a4a'), '2': rgb('606a7c'), '3': rgb('96a2b6'), '4': rgb('d2dceb')}
RING_OFF = rgb('221e1a')
WHITE = rgb('f0faff')
# Acentos, de oscuro a claro
CYAN = [rgb('1c7496'), rgb('40e0f0'), rgb('bef6ff')]
RED = [rgb('961432'), rgb('ff3c5a'), rgb('ffaabe')]
# Planchas de las compuertas: izquierda y derecha
PAINT = [rgb('6e1230'), rgb('500e26')]
# Chispas de la mejora
SPARK = [rgb('ffe082'), rgb('ecb23c'), rgb('96641e')]
# El lado derecho es el reflejo del izquierdo con un tono menos de luz
MIRROR = {'4': '3', '3': '2', 'K': 'H'}

# Placa: marco de metal de una pieza, aro de luces (a encendido, n apagado) y fondo
BASE = [
	'................................',
	'..........000000000000..........',
	'.........03333333333330.........',
	'........0333333222222330........',
	'.......033300000000002330.......',
	'......03330nnaaaaaann02330......',
	'.....03330aannnnnnnnaa02320.....',
	'....03330aa0000000000aa02110....',
	'...03330aa011111111110aa02110...',
	'..03330aa01111111111110aa02110..',
	'.03330aa0111111111111110aa02110.',
	'.0330na011111111111111110an0210.',
	'.0330nn011111111111111110nn0210.',
	'.0330an011111111111111110na0210.',
	'.0330an011111111111111110na0210.',
	'.0320an011111111111111110na0210.',
	'.0320an011111111111111110na0210.',
	'.0320an011111111111111110na0110.',
	'.0320an011111111111111110na0110.',
	'.0320nn011111111111111110nn0110.',
	'.0320na011111111111111110an0110.',
	'.03320aa0111111111111110aa01110.',
	'..03320aa01111111111110aa01110..',
	'...03320aa011111111110aa01110...',
	'....03320aa0000000000aa01110....',
	'.....03120aannnnnnnnaa01110.....',
	'......01120nnaaaaaann01110......',
	'.......011100000000001110.......',
	'........0111111111111110........',
	'.........01111111111110.........',
	'..........000000000000..........',
	'................................',
]

# Cañón del nivel 1: g canal, h punta del canal, c luces fijas, p q r s celdas (de abajo arriba)
RAIL = [
	'................',
	'.........00000..',
	'.........04330..',
	'.........04330hh',
	'.........04330gg',
	'........004330gg',
	'.......0404p30gg',
	'.......0304330gg',
	'.......0204330gg',
	'........004330gg',
	'.........04330gg',
	'........004330gg',
	'.......0404q30gg',
	'.......0304330gg',
	'.......0204330gg',
	'........004330gg',
	'....0000004330gg',
	'...044440433330g',
	'...03cc304000000',
	'...03ss303333333',
	'...03rr3030c0c03',
	'...03qq303222222',
	'...03pp303000000',
	'...0222203211111',
	'...0111103222222',
	'....000003111111',
	'.........0000000',
]

# Cañón del nivel 2: K H I franja, m barra de carga, s t u celdas de los depósitos (de abajo arriba)
GAUSS = [
	'..........0000..',
	'..........0430..',
	'..........0430hh',
	*['..........0430gg'] * 14,
	'.........004300g',
	'.......004443300',
	'...000000KHHHHHH',
	'...0444400IIIIII',
	'...04uu304333333',
	'...04uu3030c0c03',
	'...04tt302222222',
	'...04tt304000000',
	'...03ss3030mmmmm',
	'...0222203000000',
	'....000002222222',
	'.........0000000',
]
# Compuerta izquierda cerrada, con su esquina en GATE_POS: P plancha pintada, L luz
GATE = [
	'....00', '...043', '..04P3', '.04PP3', '04PPP3', '04PLP3', '04PLP3', '04PLP3', '04PPP3',
	'04PLP3', '04PLP3', '04PLP3', '04PPP3', '04PPP3', '03PPP3', '032222', '00000.',
]
GATE_POS = (4, 3)


def blank(size: int = SIZE) -> Image.Image:
	return Image.new('RGBA', (size, size), (0, 0, 0, 0))


def make_base(accent: list) -> Image.Image:
	im = blank()
	px = im.load()
	colors = {**METAL, 'a': accent[1], 'n': RING_OFF}
	for y, row in enumerate(BASE):
		for x, key in enumerate(row):
			if key != '.':
				px[x, y] = colors[key]
	return im


def render(rows: list, color, recoil: int = 0) -> Image.Image:
	"""Pinta una mitad izquierda y su reflejo. `color(key, x, y)` da el color de lo que no es metal."""
	im = blank()
	px = im.load()
	for y, row in enumerate(rows):
		for x in range(SIZE):
			key = row[x] if x < 16 else MIRROR.get(row[SIZE - 1 - x], row[SIZE - 1 - x])
			if key != '.' and y + recoil < SIZE:
				px[x, y + recoil] = METAL[key] if key in METAL else color(key, x, y)
	return im


def ease(t: float) -> float:
	return t * t * (3 - 2 * t)


def clamp(v: float) -> float:
	return max(0.0, min(1.0, v))


def blend(a: tuple, b: tuple, t: float) -> tuple:
	t = clamp(t)
	return tuple(round(i + (j - i) * t) for i, j in zip(a, b))


def glow_color(accent: list, energy: float) -> tuple:
	"""De apagado a blanco pasando por los tonos del nivel, sin saltos."""
	stops = [(0.0, METAL['1']), (0.3, accent[0]), (0.6, accent[1]), (0.85, accent[2]), (1.0, WHITE)]
	for (e0, c0), (e1, c1) in zip(stops, stops[1:]):
		if energy <= e1:
			return blend(c0, c1, (energy - e0) / (e1 - e0))
	return WHITE


def plasma(accent: list, charge: float, flow: int, x: int, y: int, fade: float = 1.0, tip: bool = False) -> tuple:
	"""Canal con energía: se llena desde la recámara (charge de 0 a 1) y ondas de luz suben por él, adelantadas
	en el centro. fade: lo que le queda de brillo al enfriarse; tip: la punta, que nunca se apaga."""
	height = (18 - y) / 16
	energy = clamp(charge / 0.85 * 1.9 - 0.9 * height) * fade
	crest = 0.5 + 0.5 * math.cos(2 * math.pi * (y + flow / 2 + (0 if x in (14, 17) else 2)) / WAVE)
	return glow_color(accent, max(energy * (0.55 + 0.45 * crest), 0.6 if tip else 0.0))


def level1(charge: float = 0.0, flow: int = 0, light: int = -1, recoil: int = 0, shot: bool = False,
		fade: float = 1.0, cells: float = -1.0) -> Image.Image:
	"""charge: carga de 0 a 1; flow: paso del plasma; light: celda que destella en reposo; shot: canal en blanco;
	fade: brillo que queda al enfriarse; cells: llenado de los depósitos (si no se da, el de la carga)."""
	fill = charge if cells < 0 else cells

	def color(key: str, x: int, y: int) -> tuple:
		if key in 'gh':
			return WHITE if shot else plasma(CYAN, charge, flow, x, y, fade, key == 'h')
		if key == 'c':
			return CYAN[0]
		cell = 'pqrs'.index(key)
		return CYAN[2] if light == cell else blend(CYAN[0], CYAN[1], fill * 4 - cell)
	return render(RAIL, color, recoil)


def level2(charge: float = 0.0, flow: int = 0, light: int = -1, recoil: int = 0, shot: bool = False,
		fade: float = 1.0, cells: float = -1.0, opened: int = 0, glow: tuple = (RED[1], RED[2])) -> Image.Image:
	"""Como level1(), y además: opened, píxeles que se apartan las compuertas (0-3); glow, los dos colores de
	los radiadores."""
	fill = charge if cells < 0 else cells

	def color(key: str, x: int, y: int) -> tuple:
		if key in 'gh':
			return WHITE if shot else plasma(RED, charge, flow, x, y, fade, key == 'h')
		if key == 'm':      # la barra de carga se llena desde el centro
			return blend(RED[0], WHITE, fill * 6 - int(abs(x - 15.5)))
		if key in 'KHI':
			return RED['IHK'.index(key)]
		if key == 'c':
			return RED[0]
		cell = 'stu'.index(key)
		return RED[2] if light == cell else blend(RED[0], RED[2], fill * 3 - cell)

	im = blank()
	px = im.load()
	for y in range(6, 19):      # radiadores, debajo de las compuertas
		for x in range(10 - opened, 11):
			for xx in (x, SIZE - 1 - x):
				px[xx, y + recoil] = OUT if y in (6, 18) or y % 3 == 0 else glow[y % 3 - 1]
	for j, row in enumerate(GATE):
		for i, key in enumerate(row):
			if key == '.':
				continue
			x, y = GATE_POS[0] + i - opened, GATE_POS[1] + j + recoil
			for xx, side in ((x, 0), (SIZE - 1 - x, 1)):
				if key == 'P':
					px[xx, y] = PAINT[side]
				elif key == 'L':      # las luces se encienden de abajo arriba
					px[xx, y] = RED[2] if light == j % 4 else blend(RED[1], WHITE, fill * 3 - (11 - j) / 3)
				else:
					px[xx, y] = METAL[MIRROR.get(key, key) if side else key]
	im.alpha_composite(render(GAUSS, color, recoil))
	return im


def beam_tile(accent: list, spark: tuple, core: int, halo: float, height: int) -> Image.Image:
	"""Trozo de 32 px del haz (se repite a lo largo). core: ancho del centro blanco, al menos los 4 px del canal
	hasta que se apaga; halo: fuerza del borde (0-1). El alto es par: así el haz queda centrado en el canal."""
	im = Image.new('RGBA', (32, height), (0, 0, 0, 0))
	px = im.load()
	edge = [accent[2], accent[1], accent[1], accent[0][:3] + (200,)]
	for y in range(height):
		d = math.floor(abs(y - (height - 1) / 2) - core / 2)      # píxeles fuera del centro (negativo, dentro)
		for x in range(32):
			if d < 0:
				px[x, y] = WHITE
			elif d < len(edge) and halo > 0:
				px[x, y] = edge[d][:3] + (round(edge[d][3] * halo),)
	if halo > 0.5:      # chispas sobre el borde
		top = (height - core) // 2 - len(edge) - 1
		for i, x in enumerate((3, 4, 5, 8, 19, 20, 21, 24)):
			y = top if i % 4 < 3 else top + 1
			if y >= 0:
				px[x, y] = spark
				px[(x + 8) % 32, height - 1 - y] = spark
	return im


def beam_mouth(accent: list, core: int, halo: float, height: int) -> Image.Image:
	"""Arranque del haz (32 px): sale de dentro del canal con sus 4 px y se abre en curva hasta el ancho del haz,
	con el borde creciendo a la vez. Va a MOUTH_SCALE veces la resolución: el haz casi siempre sale girado, y los
	escalones de una curva en píxeles girados se ven como un serrucho."""
	im = Image.new('RGBA', (32 * MOUTH_SCALE, height * MOUTH_SCALE), (0, 0, 0, 0))
	px = im.load()
	edge = [accent[2], accent[1], accent[1], accent[0][:3] + (200,)]
	for x in range(im.width):
		opened = math.sin(clamp(((x + 0.5) / MOUTH_SCALE - MOUTH_INSIDE) / MOUTH_FLARE) * math.pi / 2)
		half = 2 + (core / 2 - 2) * opened
		for y in range(im.height):
			d = abs((y + 0.5) / MOUTH_SCALE - height / 2) - half      # px fuera del centro (negativo, dentro)
			if d < 0:
				px[x, y] = WHITE
			elif d < len(edge) * opened:
				color = edge[int(d / opened)]
				px[x, y] = color[:3] + (round(color[3] * halo),)
	return im


# ---------------------------------------------------------------- Mejora del nivel 1 al 2

def phase(f: int, start: int, end: int) -> float:
	return max(0.0, min(1.0, (f - start) / (end - start)))


def mirrored(r: tuple) -> tuple:
	return (SIZE - 1 - r[2], r[1], SIZE - 1 - r[0], r[3])


def crop(im: Image.Image, r: tuple) -> Image.Image:
	return im.crop((r[0], r[1], r[2] + 1, r[3] + 1))


def resize(im: Image.Image, w: int, h: int) -> Image.Image:
	"""Cambia el tamaño de una pieza sin deformar sus bordes (2 px por lado)."""
	def indices(n: int, m: int) -> list:
		if m == n:
			return list(range(n))
		edge = min(2, n // 2, m // 2)
		middle = max(1, n - 2 * edge)
		return [i if i < edge else n - (m - i) if i >= m - edge
				else edge + min(middle - 1, (i - edge) * middle // max(1, m - 2 * edge)) for i in range(m)]
	xs, ys = indices(im.width, w), indices(im.height, h)
	out = Image.new('RGBA', (w, h), (0, 0, 0, 0))
	src, dst = im.load(), out.load()
	for y in range(h):
		for x in range(w):
			dst[x, y] = src[xs[x], ys[y]]
	return out


def morph(canvas: Image.Image, a: Image.Image, ra: tuple, b: Image.Image, rb: tuple, move: float, weld: float,
		dy: int) -> None:
	"""La pieza `ra` de `a` se mueve y se estira hasta `rb` (move) y una línea de soldadura que sube la
	convierte en la de `b` (weld)."""
	r = tuple(round(i + (j - i) * move) for i, j in zip(ra, rb))
	w, h = r[2] - r[0] + 1, r[3] - r[1] + 1
	out, new = resize(crop(a, ra), w, h), resize(crop(b, rb), w, h)
	cut = round(h * (1 - weld))
	if cut < h:
		out.paste(new.crop((0, cut, w, h)), (0, cut))
	if 0 < weld < 1:
		px = out.load()
		y = min(h - 1, cut)
		for x in range(w):
			if px[x, y][3] and px[x, y] != OUT:
				px[x, y] = CYAN[2]
	canvas.alpha_composite(out, (r[0] + TF_OFF, r[1] + TF_OFF + dy))


def close_outline(im: Image.Image) -> None:
	px = im.load()
	todo = [(x, y) for y in range(1, TF_SIZE - 1) for x in range(1, TF_SIZE - 1) if px[x, y][3] == 0
			and any(px[x + i, y + j][3] and px[x + i, y + j] != OUT for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
	for x, y in todo:
		px[x, y] = OUT


def sparks(im: Image.Image, points: list, age: int) -> None:
	if not 0 <= age < 5:
		return
	px = im.load()
	for n, (x, y) in enumerate(points):
		for k in range(3):
			a, d = n * 2.1 + k * 2.2 + 0.4, 1 + age * 1.1
			px[round(x + TF_OFF + math.cos(a) * d), round(y + TF_OFF + math.sin(a) * d)] = SPARK[min(2, age // 2)]


def steam(im: Image.Image, points: list, age: int, life: int = 9) -> None:
	if not 0 <= age < life:
		return
	layer = blank(TF_SIZE)
	color = METAL['3'][:3] + (int(170 * (1 - age / life)),)
	r = 1 + age // 3
	for x, y, vx in points:
		cx, cy = x + TF_OFF + int(vx * age * 0.5), y + TF_OFF - age // 3
		layer.paste(color, (cx - r + 1, cy - r, cx + r, cy + r + 1))
		layer.paste(color, (cx - r, cy - r + 1, cx + r + 1, cy + r))
	im.alpha_composite(layer)


def transform_base(f: int, old: Image.Image, new: Image.Image) -> Image.Image:
	"""Las luces del aro cambian de color desde abajo, por los dos lados a la vez."""
	out = old.copy()
	dst, src = out.load(), new.load()
	done = phase(f, 1, 30) * 1.01
	for y in range(SIZE):
		for x in range(SIZE):
			if abs(math.degrees(math.atan2(x - 15.5, y - 15.5))) / 180 < done:
				dst[x, y] = src[x, y]
	return out


def transform_cannon(f: int, old: Image.Image, new: Image.Image) -> Image.Image:
	"""Cada depósito se parte en dos: la mitad de arriba sube y es la compuerta, la de abajo se queda. Los
	rieles y la recámara se sueldan en los nuevos; al final las compuertas se abren, sueltan calor y cierran."""
	c = blank(TF_SIZE)
	if f == 0 or f == TF_FRAMES - 1:
		c.alpha_composite(old if f == 0 else new, (TF_OFF, TF_OFF))
		return c
	dy = 1 if f in (5, 6, 36, 37, 53) else 0      # golpes ("clac")
	if f >= 36:
		opened = 0 if f < 40 else min(3, f - 39) if f < 48 else max(0, 3 - (f - 47) // 2)
		glow = (RED[1], RED[2]) if f < 46 else (RED[0], RED[1]) if f < 50 else (RED[0], RED[0])
		c.alpha_composite(level2(light=0, opened=opened, glow=glow), (TF_OFF, TF_OFF + dy))
		sparks(c, [(9, 5), (22, 5), (8, 19), (23, 19)], f - 36)
		steam(c, [(8, 8, -1), (23, 8, 1), (8, 15, -1), (23, 15, 1)], f - 42)
		sparks(c, [(9, 19), (22, 19)], f - 53)
		return c
	hidden = ease(phase(f, 4, 12))
	if hidden < 1:      # las placas de blindaje se meten bajo los rieles
		for side in (0, 1):
			r = mirrored((7, 5, 9, 15)) if side else (7, 5, 9, 15)
			c.alpha_composite(crop(old, r), (r[0] + TF_OFF + (-1 if side else 1) * round(3 * hidden), r[1] + TF_OFF + dy))
	gates = new.copy()      # solo las compuertas cerradas
	gates.paste((0, 0, 0, 0), (0, 20, SIZE, SIZE))
	gates.paste((0, 0, 0, 0), (10, 0, 22, SIZE))
	parts = [
		# (imagen de destino, de, a, moverse, soldarse), reflejado a la derecha
		(gates, (3, 16, 9, 25), (4, 3, 9, 19), (7, 26), (20, 33)),
		(new, (9, 1, 13, 16), (10, 0, 13, 17), (10, 24), (22, 34)),
	]
	for target, ra, rb, move, weld in parts:
		for side in (0, 1):
			morph(c, old, mirrored(ra) if side else ra, target, mirrored(rb) if side else rb,
					ease(phase(f, *move)), phase(f, *weld), dy)
	morph(c, old, (14, 1, 17, 17), new, (14, 0, 17, 18), ease(phase(f, 10, 24)), phase(f, 22, 34), dy)
	for side in (0, 1):
		ra, rb = (3, 16, 9, 25), (3, 19, 8, 27)
		morph(c, old, mirrored(ra) if side else ra, new, mirrored(rb) if side else rb,
				ease(phase(f, 8, 20)), phase(f, 20, 30), dy)
	morph(c, old, (8, 17, 23, 26), new, (8, 17, 23, 28), ease(phase(f, 12, 26)), phase(f, 24, 35), dy)
	close_outline(c)
	sparks(c, [(6, 16), (25, 16)], f - 5)
	return c


# ---------------------------------------------------------------- Hojas y SpriteFrames

def strip(images: list) -> Image.Image:
	w, h = images[0].size
	out = Image.new('RGBA', (w * len(images), h), (0, 0, 0, 0))
	for i, im in enumerate(images):
		out.paste(im, (i * w, 0))
	return out


def write_frames(path: str, sheets: list, size: int, anims: list) -> None:
	"""Reescribe un SpriteFrames conservando su cabecera (uid). `sheets`: [(ruta res://, frames)], con los
	frames numerados seguidos; `anims`: [(nombre, [(frame, duración)], fps, bucle)]."""
	header = ['[gd_resource type="SpriteFrames" format=3]']
	header += ['[ext_resource type="Texture2D" path="%s" id="%d"]' % (s[0], i + 1) for i, s in enumerate(sheets)]
	if os.path.exists(path):
		with open(path, encoding='utf-8') as f:
			old = [ln for ln in f.read().split('\n') if ln.startswith(('[gd_resource', '[ext_resource'))]
		header[:len(old)] = old      # las hojas nuevas van detrás de las que ya había
	out = [header[0], '', *header[1:], '']
	n = 0
	for sheet, (_, count) in enumerate(sheets):
		for i in range(count):
			out += ['[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]' % n, 'atlas = ExtResource("%d")' % (sheet + 1),
					'region = Rect2(%d, 0, %d, %d)' % (i * size, size, size), '']
			n += 1
	blocks = []
	for name, frames, fps, loop in anims:
		text = ', '.join('{\n"duration": %.1f,\n"texture": SubResource("AtlasTexture_%d")\n}' % (d, i) for i, d in frames)
		blocks.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}' % (
				text, 'true' if loop else 'false', name, fps))
	out += ['[resource]', 'animations = [' + ', '.join(blocks) + ']', '']
	with open(path, 'w', encoding='utf-8', newline='\n') as f:
		f.write('\n'.join(out))


def write_level(folder: str, tres: str, accent: list, groups: dict, ticks: float) -> None:
	"""groups: hoja -> [(imagen, duración en ticks)]. "idle" es `default`, "hold" es `hold` y las demás,
	seguidas, `fire_0`."""
	d = T + folder + '/'
	make_base(accent).save(d + 'rail_base.png')
	icon = make_base(accent)
	icon.alpha_composite(groups['idle'][0][0])
	icon.save(d + 'rail_full_up.png')
	sheets, default, hold, fire, n = [], [], [], [], 0
	for name, frames in groups.items():
		path = d + 'rail_cannon_%s_sheet.png' % name
		strip([im for im, _ in frames]).save(path)
		sheets.append(('res://' + path, len(frames)))
		for _, duration in frames:
			{'idle': default, 'hold': hold}.get(name, fire).append((n, duration))
			n += 1
	write_frames(SF + tres, sheets, SIZE, [('default', default, IDLE_SPEED, True), ('fire_0', fire, ticks, False),
			('hold', hold, float(FPS), True)])


def recolor(path: str, colors: dict) -> None:
	"""Cambia colores de un PNG sin tocar su transparencia (si ya están cambiados, no hace nada)."""
	im = Image.open(path).convert('RGBA')
	px = im.load()
	for y in range(im.height):
		for x in range(im.width):
			new = colors.get('%02x%02x%02x' % px[x, y][:3])
			if new and px[x, y][3]:
				px[x, y] = rgb(new, px[x, y][3])
	im.save(path)


def cooling(k: int) -> dict:
	"""El canal se apaga poco a poco tras el disparo, con el plasma aún subiendo; los depósitos ya están vacíos."""
	return {'charge': 1.0, 'flow': CHARGE_FRAMES + FIRE_FRAMES + k, 'fade': (1 - (k + 1) / (COOL_FRAMES + 1)) ** 1.3, 'cells': 0.0}


def gates(k: int) -> dict:
	"""Compuertas en el frame k desde el disparo: se abren de golpe, sus radiadores se enfrían y se cierran."""
	total = FIRE_FRAMES + COOL_FRAMES
	heat = clamp(1 - (k - FIRE_FRAMES) / (COOL_FRAMES - 12))
	return {'opened': min(3, k // 2 + 1, max(0, (total - 1 - k) // 3)),
			'glow': (blend(PAINT[0], RED[1], heat), blend(RED[0], RED[2], heat))}


def groups(draw, gated: bool) -> dict:
	extra = gates if gated else lambda _k: {}
	return {
		'idle': [(draw(light=i), 1) for i in range(4)],
		'charge': [(draw(k / CHARGE_FRAMES, k), 1) for k in range(CHARGE_FRAMES)],
		'fire': [(draw(1.0, shot=True, recoil=1 if k < 6 else 0, cells=clamp(1 - (k + 1) / FIRE_FRAMES), **extra(k)), 1)
				for k in range(FIRE_FRAMES)],
		'recover': [(draw(**cooling(k), **extra(FIRE_FRAMES + k)), 1) for k in range(COOL_FRAMES)],
		'hold': [(draw(1.0, k), 1) for k in range(HOLD_FRAMES)],
	}


# Haz de cada nivel: (centro blanco, fuerza del borde) en cada paso, y alto
BEAMS = {
	'rail': (CYAN, rgb('aa78ff'), [(6, 1), (6, 1), (6, 0.9), (4, 0.8), (4, 0.6), (2, 0.4)], 18),
	'rail_fusion': (RED, RED[2], [(10, 1), (10, 1), (8, 0.9), (6, 0.8), (4, 0.6), (2, 0.4)], 22),
}


def main() -> None:
	write_level('rail', 'rail_cannon.tres', CYAN, groups(level1, False), float(FPS))
	write_level('rail_fusion', 'rail_fusion_cannon.tres', RED, groups(level2, True), float(FPS))
	for folder, (accent, spark, steps, height) in BEAMS.items():
		for i, (core, halo) in enumerate(steps):
			beam_tile(accent, spark, core, halo, height).save(T + folder + '/rail_beam_%d.png' % i)
			beam_mouth(accent, core, halo, height).save(T + folder + '/rail_beam_mouth_%d.png' % i)
	# Mira e impacto del nivel 2: los de antes, de dorado a carmesí
	d = T + 'rail_fusion/'
	for name in ('laser', 'impact_sheet'):
		recolor(d + 'rail_%s.png' % name, {'ffb43c': 'ff3c5a', 'e5992e': 'dc2846', 'b46414': '961432', 'dc461e': 'ffaabe',
				'8c2a14': '6e1230', '43e0f0': 'ffaabe', '37c7db': 'ff3c5a'})
	# La mira del nivel 1, en su color
	recolor(T + 'rail/rail_laser.png', {'f0323c': '37c7db'})
	# Mejora: una hoja con los frames de la placa y detrás los del cañón
	old, new = level1(light=0), level2(light=0)
	bases = []
	for f in range(TF_FRAMES):
		canvas = blank(TF_SIZE)
		canvas.alpha_composite(transform_base(f, make_base(CYAN), make_base(RED)), (TF_OFF, TF_OFF))
		bases.append(canvas)
	cannons = [transform_cannon(f, old, new) for f in range(TF_FRAMES)]
	strip(bases + cannons).save(d + 'rail_transform_sheet.png')
	write_frames(SF + 'rail_fusion_transform.tres', [('res://' + d + 'rail_transform_sheet.png', TF_FRAMES * 2)], TF_SIZE, [
		('base', [(i, 1) for i in range(TF_FRAMES)], float(TF_FPS), False),
		('cannon', [(i + TF_FRAMES, 1) for i in range(TF_FRAMES)], float(TF_FPS), False)])


if __name__ == '__main__':
	main()
