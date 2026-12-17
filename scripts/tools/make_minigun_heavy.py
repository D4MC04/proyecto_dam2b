"""Genera los sprites de la Minigun pesada (nivel 2; el 3 usa los mismos) en assets/sprites/turrets/minigun_fusion/
y sus SpriteFrames, con la animación de mejora desde la Minigun.

Uso (desde la raíz del proyecto):
	python scripts/tools/make_minigun_heavy.py              # escribe los PNG y los .tres
	python scripts/tools/make_minigun_heavy.py --preview D  # solo una lámina y el GIF de la mejora en D

Archivos: minigun_base.png (placa, 32x32), minigun_cannon_sheet.png (4 frames de 34x48 del giro, con la luz
encendida), minigun_cannon_off_sheet.png (los mismos sin luz: el primero es el reposo), minigun_full_up.png (icono),
minigun_flash_sheet.png (3 de 16x16), minigun_bullet_sheet.png (2 de 6x12), minigun_impact_sheet.png (4 de 16x16) y
minigun_transform_sheet.png (la mejora: 56 frames de la placa y 56 del cañón, de 64x64).

Diseño "cargadores": la Minigun de nivel 1 crecida. Mismo esqueleto y medidas (cuello con tres aros, media luna con
su ranura de luz y tambor), y además: los cartuchos de los lados pasan a dos cargadores blindados con balas grandes
que bajan hacia la media luna, los tubos son cuatro, más gordos y largos y asoman por delante del primer aro, la
media luna y los aros van en carmesí y la luz es marfil.

Se dibuja en coordenadas (u, v) desde el centro de la placa (el píxel 0 queda a la derecha y debajo del centro), la
mitad izquierda (u < 0) y se refleja. Las piezas del nivel 1 salen de make_minigun.py. Caracteres: los de allí y
'k' fondo del cargador, 'p' 'q' 'r' 's' pintura de oscura a clara y 'e' 'f' 'g' 'h' 'i' 'j' luz de apagada a blanca.
"""
import math
import os
import random
import sys
from PIL import Image

import make_minigun as light
from make_cannon_turrets import write_sprite_frames

OUT_DIR = 'assets/sprites/turrets/minigun_fusion/'
FRAMES_DIR = 'resources/sprite_frames/'
FRAMES = 4
# Lienzo de trabajo y dónde cae en él el centro de la placa
WIDTH, HEIGHT = 44, 52
CENTER_X, CENTER_Y = 22, 27
# Frame del cañón, con el centro de la placa en su centro
CANNON_WIDTH, CANNON_HEIGHT = 34, 48

PAL = {
	**light.PAL,
	'k': '1c202c',
	'p': '3c0a18', 'q': '6e1226', 'r': 'a81e38', 's': 'e0485a',
	'e': '22101a', 'f': '48222e', 'g': 'd08a48', 'h': 'ffdc8c', 'i': 'fff3cc', 'j': 'ffffff',
}
N4 = light.N4
METAL = '1234'
PAINT = 'pqrs'
# Tonos de la mitad derecha (la luz viene de arriba a la izquierda)
RIGHT = {'4': '3', '3': '2', 's': 'r'}

# Cuello: fila de las bocas, semiancho de los tubos y aros (desde las bocas, semiancho y alto)
BARREL_TOP = -22
BARREL_HALF = 5
# Parte de cada tubo que es hueco oscuro entre tubos
TUBE_GAP = 0.26
RINGS = ((3, 7, 3), (9, 6, 2), (14, 7, 2))
# Última fila del cuello: debajo empieza la media luna
NECK_BOTTOM = -6
# Balas del cargador, una cada 4 filas: el dibujo de sus tres filas de la punta (fuera) al culote
ROUND_LIT = ('kihhg2', 'jjiih3', 'khggg1')
ROUND_OFF = ('kff332', 'fff443', 'kee221')
ROUND_LEFT = -14


class Grid:
	"""Lienzo de caracteres de PAL en coordenadas (u, v) desde el centro de la placa ('.' = transparente)."""

	def __init__(self) -> None:
		self.rows = [['.'] * WIDTH for _ in range(HEIGHT)]

	def set(self, u: int, v: int, ch: str) -> None:
		if ch != '.' and 0 <= u + CENTER_X < WIDTH and 0 <= v + CENTER_Y < HEIGHT:
			self.rows[v + CENTER_Y][u + CENTER_X] = ch

	def put(self, u: int, v: int, s: str) -> None:
		for i, ch in enumerate(s):
			self.set(u + i, v, ch)

	def get(self, u: int, v: int) -> str:
		if 0 <= u + CENTER_X < WIDTH and 0 <= v + CENTER_Y < HEIGHT:
			return self.rows[v + CENTER_Y][u + CENTER_X]
		return '.'

	def mirror(self) -> None:
		for row in self.rows:
			for x in range(CENTER_X):
				row[WIDTH - 1 - x] = RIGHT.get(row[x], row[x])

	def close_outline(self) -> None:
		"""Pinta de contorno los píxeles vacíos que tocan (en cruz) uno opaco que no sea contorno."""
		src = [r[:] for r in self.rows]
		for y in range(HEIGHT):
			for x in range(WIDTH):
				if src[y][x] == '.' and any(0 <= x + dx < WIDTH and 0 <= y + dy < HEIGHT
						and src[y + dy][x + dx] not in '.O' for dx, dy in N4):
					self.rows[y][x] = 'O'

	def image(self) -> Image.Image:
		img = Image.new('RGBA', (WIDTH, HEIGHT), (0, 0, 0, 0))
		px = img.load()
		for y in range(HEIGHT):
			for x in range(WIDTH):
				if self.rows[y][x] != '.':
					px[x, y] = light.rgba(PAL[self.rows[y][x]])
		return img


def region(test) -> set:
	"""Píxeles de la mitad izquierda que cumplen test(a, v), con a = distancia al eje (1 en la columna central)."""
	return {(-a, v) for a in range(1, CENTER_X + 1) for v in range(-CENTER_Y, HEIGHT - CENTER_Y) if test(a, v)}


def relief(mask: set, ramp: str, top: int = 1, half: bool = True) -> dict:
	"""Tonos de una pieza en relieve: contorno, canto claro arriba, lado de fuera claro, cara y canto oscuro abajo.
	Con `half`, la pieza sigue al otro lado del eje."""
	def inside(u: int, v: int) -> bool:
		return (u, v) in mask or (half and u >= 0 and (-1 - u, v) in mask)

	def depth(u: int, v: int, du: int, dv: int) -> int:
		return min((k for k in range(1, 6) if not inside(u + du * k, v + dv * k)), default=9) - 1

	out = {}
	for (u, v) in mask:
		if not all(inside(u + dx, v + dy) for dx, dy in N4):
			out[(u, v)] = 'O'
			continue
		up = depth(u, v, 0, -1)
		if up <= top:
			out[(u, v)] = ramp[3]
		elif depth(u, v, -1, 0) <= 0 or up <= top + 1:
			out[(u, v)] = ramp[2]
		else:
			out[(u, v)] = ramp[0] if depth(u, v, 0, 1) <= 1 else ramp[1]
	return out


# ---------------------------------------------------------------- Piezas (mitad izquierda)

def moon_mask() -> set:
	"""La media luna, con las mismas medidas que en el nivel 1."""
	def test(a: int, v: int) -> bool:
		top = NECK_BOTTOM if a <= 6 else a - 12 if a <= 13 else 2
		bottom = 4 if a <= 3 else a + 1 if a <= 8 else 9 if a <= 13 else 8
		return a <= 14 and top <= v <= bottom
	return region(test)


def light_tone(k: int, edge: bool, lit: bool) -> str:
	"""Luz con balas: una cada 4 píxeles, con el centro blanco y la estela detrás."""
	if not lit:
		return 'e' if edge else 'f'
	return {0: 'ji', 3: 'ih'}.get(k % 4, 'hg')[int(edge)]


def moon(g: Grid, frame: int, lit: bool) -> None:
	"""Media luna carmesí con su ranura de luz: las balas corren de las puntas al centro."""
	for (u, v), ch in relief(moon_mask(), PAINT).items():
		g.set(u, v, ch)
	slot = {}
	for a in range(1, 11):
		rows = [-2, -1, 0] if a <= 5 else [a - 7 + i for i in range(4)]
		for v in rows:
			slot[(-a, v)] = light_tone(-a - frame, v in (rows[0], rows[-1]), lit)
	for (u, v) in slot:
		for dx, dy in N4:
			if (u + dx, v + dy) not in slot and u + dx < 0:
				g.set(u + dx, v + dy, 'O')
	for (u, v), ch in slot.items():
		g.set(u, v, ch)


def drum(g: Grid, lit: bool, half: int = 8, bottom: int = 14, lamp: int = 5) -> None:
	"""Tambor bajo la media luna, de semiancho `half`, con una luz alargada en el centro."""
	cut = half + bottom - 2
	for (u, v), ch in relief(region(lambda a, v: a <= half and 5 <= v <= bottom and a + v <= cut), METAL, 0).items():
		g.set(u, v, ch)
	row = 10 if bottom >= 13 else 8
	for dy in (-1, 1):
		g.put(-lamp - 1, row + dy, 'O' * (lamp + 1))
	g.put(-lamp - 1, row, 'O' + (('g' + 'h' * (lamp - 2) + 'i') if lit else 'e' + 'f' * (lamp - 1)))


def magazine_window() -> set:
	return region(lambda a, v: 9 <= a <= 14 and -14 <= v <= 0 and a - v <= 26)


def magazine(g: Grid, drop: int = 0) -> None:
	"""Caja del cargador, vacía. Con `drop`, aún no ha subido del todo: sale del hombro de la media luna."""
	case = region(lambda a, v: 7 <= a <= 17 and -17 <= v <= 3 and a - v <= 30)
	tones = relief(case, METAL, half=False)
	window = magazine_window()
	for (u, v) in window:
		for dx, dy in N4:
			tones[(u + dx, v + dy)] = 'O'
	for p in window:
		tones[p] = 'k'
	for (u, v), ch in tones.items():
		if v + drop <= 3:
			g.set(u, v + drop, ch)


def rounds(g: Grid, frame: int, lit: bool) -> None:
	"""Balas del cargador, con la punta hacia fuera: bajan 1 px por frame hacia la media luna."""
	for (u, v) in magazine_window():
		k = (v - frame) % 4
		if k < 3:
			g.set(u, v, (ROUND_LIT if lit else ROUND_OFF)[k][u - ROUND_LEFT])


def ring(g: Grid, v: int, half: int, ramp: str, height: int) -> None:
	"""Aro que rodea el haz de tubos: canto claro, cara y sombra. Donde no hay tubo, cierra con contorno."""
	n = 2 * half - 2
	lines = [ramp[3] * (n // 2 - 1) + ramp[2] * (n - (n // 2 - 1) - 2) + ramp[1] * 2,
			ramp[2] + ramp[1] * (n - 3) + ramp[0] * 2, ramp[1] + ramp[0] * (n - 1)]
	if height == 2:
		lines = [lines[0], lines[2]]
	for i, line in enumerate(lines):
		g.put(-half, v + i, 'O' + line + 'O')
	for u in range(-half, half):
		for row in (v - 1, v + height):
			if g.get(u, row) == '.':
				g.set(u, row, 'O')


def tube_row(g: Grid, v: int, spin: float, mouths: bool) -> None:
	"""Una fila del haz de cuatro tubos visto de lado y girado `spin` tubos, como light.tube_row() pero con tubos
	más anchos y brillantes. En la fila de las bocas, el centro de cada tubo es hueco."""
	g.set(-BARREL_HALF - 1, v, 'O')
	g.set(BARREL_HALF, v, 'O')
	for u in range(-BARREL_HALF, BARREL_HALF):
		side = (u + 0.5) / BARREL_HALF
		local = (math.asin(side) / light.TAU * 4 + spin) % 1
		if local < TUBE_GAP:
			g.set(u, v, 'O')
			continue
		t = (local - TUBE_GAP) / (1 - TUBE_GAP)
		if mouths:
			g.set(u, v, 'O' if abs(t - 0.5) < 0.34 else '2')
			continue
		tone = 0.9 - 2 * abs(t - 0.35) - 0.6 * side
		g.set(u, v, '4' if tone > 0.75 else '3' if tone > 0.3 else '2' if tone > -0.15 else '1')


def barrel(g: Grid, spin: float, drop: int = 0) -> None:
	"""Haz de cuatro tubos gordos con las bocas por delante del primer aro. Con `drop`, aún no ha salido del todo."""
	top = BARREL_TOP + drop
	neck = Grid()
	for v in range(top, NECK_BOTTOM):
		tube_row(neck, v, spin, v == top)
	neck.put(-BARREL_HALF, top - 1, 'O' * (2 * BARREL_HALF))
	for offset, half, height in RINGS:
		ring(neck, top + offset, half, PAINT, height)
	_stamp(g, neck, 0, NECK_BOTTOM - 1 if drop else NECK_BOTTOM)


def _stamp(g: Grid, piece: Grid, dv: int, last: int) -> None:
	"""Copia `piece` sobre g bajada dv filas, hasta la fila `last` incluida."""
	for y, row in enumerate(piece.rows):
		for x, ch in enumerate(row):
			if y - CENTER_Y + dv <= last:
				g.set(x - CENTER_X, y - CENTER_Y + dv, ch)


def cannon(frame: int, lit: bool = True) -> Grid:
	g = Grid()
	drum(g, lit)
	magazine(g)
	rounds(g, frame, lit)
	moon(g, frame, lit)
	g.mirror()
	barrel(g, frame / FRAMES)
	g.close_outline()
	return g


# ---------------------------------------------------------------- Placa

def _octagon(half: float, cut: float) -> set:
	return {(u, v) for u in range(-16, 16) for v in range(-16, 16)
			if max(abs(u + 0.5), abs(v + 0.5)) <= half and abs(u + 0.5) + abs(v + 0.5) <= cut}


def plate() -> Grid:
	"""La placa del nivel 1 con la corona en ocho tramos carmesí, iguales en toda la vuelta."""
	g = Grid()
	inner = _octagon(13.5, 19.5)
	for (u, v) in _octagon(14.5, 20.5):
		s = u + v + 1
		g.set(u, v, 'O' if (u, v) not in inner else '3' if s < -9 else '1' if s > 9 else '2')
	for p in _octagon(11.5, 15.5):
		g.set(*p, 'O')
	for (u, v) in _octagon(10.5, 14.5):
		a, b = abs(u + 0.5), abs(v + 0.5)
		g.set(u, v, 'r' if min(a, b) < 3.6 or abs(a - b) < 3.2 else 'p')
	for p in _octagon(8.5, 12.5):
		g.set(*p, 'O')
	for p in _octagon(7.5, 11.5):
		g.set(*p, '2')
	return g


# ---------------------------------------------------------------- Efectos (sin contorno)

BULLET = (('.hiih.', 'hijjih', 'hijjih', 'hijjih', '.hiih.', '.hiih.', '.ghhg.', '.ghhg.', '..gg..', '..tt..'),
	('.hiih.', 'hijjih', 'hjjjjh', 'hijjih', 'hiiiih', '.hiih.', '.ghhg.', '..hh..', '..gg..', '..tt..'))
FLASH = (('.....hh.....', '.....ii.....', '..h..ii..h..', '...hijjih...', '...hjjjjh...', '..hijjjjih..', '..hijjjjih..', '...ijjjji...'),
	('.....hh.....', '....hiih....', '...hijjih...', '...ijjjji...'),
	('...h....h...', '.....hh.....', '....hiih....'))
# Fila del fogonazo que queda sobre las bocas, con el centro del frame en muzzle_offset
FLASH_BOTTOM = 10


def from_rows(rows: tuple, w: int, h: int, x0: int, y0: int) -> Image.Image:
	"""Dibujo de caracteres; 't' es el tono oscuro de la luz a medio desvanecer."""
	img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
	for y, row in enumerate(rows):
		for x, ch in enumerate(row):
			if ch != '.':
				img.putpixel((x0 + x, y0 + y), light.rgba(PAL['g'], 120) if ch == 't' else light.rgba(PAL[ch]))
	return img


def impact_frames() -> list:
	"""El impacto del nivel 1 en el color de la luz."""
	ramp = dict(zip(light.RED, 'ghij'))
	frames = light.effect_frames(4, light.draw_impact, 16, 16)
	for img in frames:
		px = img.load()
		for y in range(16):
			for x in range(16):
				if px[x, y][3]:
					px[x, y] = light.rgba(PAL[ramp['%02x%02x%02x' % px[x, y][:3]]], px[x, y][3])
	return frames


# ---------------------------------------------------------------- Mejora desde la Minigun (placa y cañón)

TF_FPS = 25
TF_FRAMES = 56
TF_SIZE = 64
SPARK_LIFE = 0.3
STEAM_LIFE = 0.24
# Tiempos (s) de cada paso de la mejora; ver transform_state()
PAINT_START, PAINT_END = 0.12, 0.52
NECK_IN, NECK_GONE = 0.40, 0.68
BARREL_OUT, BARREL_SET = 0.72, 1.16
CASE_OUT, CASE_SET = 0.88, 1.28
ROUNDS_GROW = (1.32, 1.40, 1.48)
LAST_ROUND = 1.60
DRUM_OPEN = 1.68
LIGHT_ON, LIGHT_OFF = 1.80, 2.12
# Chispas y vapor en los encajes: momento, u, v (se repiten al otro lado) y tipo
TF_EVENTS = (
	(NECK_GONE, 5, -8, 'steam'), (BARREL_SET, 6, -8, 'spark'), (BARREL_SET, 8, -9, 'steam'),
	(CASE_SET, 15, 1, 'spark'), (CASE_SET, 13, -2, 'steam'), (LAST_ROUND, 11, -15, 'spark'), (DRUM_OPEN, 9, 11, 'steam'),
)


def _ease(t: float, start: float, end: float) -> float:
	p = max(0.0, min(1.0, (t - start) / (end - start)))
	return p * p * (3 - 2 * p)


def _level1_body(g: Grid) -> None:
	piece = light.Grid()
	light.fill_body(piece)
	light.light_slot(piece, 0, False)
	_copy_half(piece, g)


def _copy_half(piece: light.Grid, g: Grid) -> None:
	for y in range(light.SIZE):
		for x in range(16):
			g.set(x - 16, y - 17, piece.rows[y][x])


def _round_piece(g: Grid, u: int, v: int, p: float, row: int) -> None:
	"""Un cartucho del nivel 1 (p = 0) que se estira hasta ser una bala del cargador (p = 1), dentro de la ventana."""
	if p <= 0.0:
		for k in range(-1, 3):
			g.put(u - 1, v + k, 'OOOOO')
		g.put(u, v, 'a43')
		g.put(u, v + 1, 'a32')
		return
	width = 3 + round(3 * p)
	for k in range(3):
		line = ROUND_OFF[k]
		g.put(ROUND_LEFT, row + k, line[:2] + line[6 - (width - 2):])


def transform_state(t: float) -> tuple:
	"""Placa y cañón (todo lo que va sobre la placa) a los t segundos de la mejora: cada pieza del nivel 1 pasa a
	una del 2. Primero la pintura carmesí corre del centro a las puntas de la media luna y la corona de la placa se
	parte en tramos; el cuello viejo baja dentro de la campana y sale el haz gordo con sus aros; los cargadores suben
	desde los hombros mientras los cartuchos se apartan hasta su sitio, donde se estiran uno a uno y entra el cuarto
	por arriba; el tambor se ensancha; y al final la luz marfil se enciende entera y se apaga en el reposo."""
	# Placa: cambia en círculo, desde arriba y en el sentido del reloj
	old, new = light.plate(), plate()
	base = Grid()
	_stamp(base, new, 0, 99)
	sweep = _ease(t, PAINT_START, PAINT_END) * 1.001
	for y in range(light.SIZE):
		for x in range(light.SIZE):
			turn = (math.atan2(x - 15.5, 15.5 - y) / light.TAU) % 1.0
			if turn >= sweep:
				base.set(x - 16, y - 16, old.rows[y][x])

	g = Grid()
	# Tambor
	if t < DRUM_OPEN - 0.12:
		piece = light.Grid()
		light.drum(piece, False)
		_copy_half(piece, g)
	elif t < DRUM_OPEN:
		drum(g, False, 8, 13, 4)
	else:
		drum(g, False)
	# Cargadores: la caja sube desde el hombro; los cartuchos se apartan y se estiran dentro
	rise = _ease(t, CASE_OUT, CASE_SET)
	if rise > 0.0:
		magazine(g, round(21 * (1 - rise)))
	for i, row in enumerate((-12, -8, -4)):
		grow = _ease(t, ROUNDS_GROW[i], ROUNDS_GROW[i] + 0.12)
		start = -13 + 3 * i
		_round_piece(g, round(-9 + (ROUND_LEFT + 9) * rise), round(start + (row - start) * rise), grow, row)
	if t >= LAST_ROUND - 0.12:
		# La última bala entra por arriba y empuja: la columna queda como en el reposo
		window = magazine_window()
		for (u, v) in window:
			if v in (-14, 0) and (t >= LAST_ROUND or v == -14):
				g.set(u, v, ROUND_OFF[2 if v == -14 else 0][u - ROUND_LEFT])
	# Media luna: la pintura avanza del centro a las puntas
	_level1_body(g)
	painted = Grid()
	moon(painted, 0, False)
	reach = _ease(t, PAINT_START, PAINT_END) * 15
	for (u, v) in moon_mask():
		if -u <= reach:
			g.set(u, v, painted.get(u, v))
	g.mirror()
	# Cuello: el viejo entra en la campana y sale el nuevo
	if t < NECK_GONE:
		piece = light.Grid()
		light.neck(piece, 0.0, False)
		neck = Grid()
		for y in range(light.SIZE):
			for x in range(light.SIZE):
				neck.set(x - 16, y - 17, piece.rows[y][x])
		drop = round(12 * _ease(t, NECK_IN, NECK_GONE))
		_stamp(g, neck, drop, NECK_BOTTOM if drop == 0 else NECK_BOTTOM - 1)
	elif t >= BARREL_OUT:
		drop = round(16 * (1 - _ease(t, BARREL_OUT, BARREL_SET)))
		# Gira al salir y se para en el encaje
		barrel(g, (drop / 4.0) % 1.0, drop)
	g.close_outline()
	return base, g


def _particles() -> list:
	rnd = random.Random(7)
	parts = []
	for (start, u, v, kind) in TF_EVENTS:
		for side in (-1, 1):
			for _ in range(5 if kind == 'spark' else 3):
				angle = rnd.uniform(0, light.TAU) if kind == 'spark' else rnd.uniform(-2.4, -0.7)
				speed = rnd.uniform(30, 60) if kind == 'spark' else rnd.uniform(10, 22)
				parts.append((start, u * side, v, kind, math.cos(angle) * speed, math.sin(angle) * speed))
	return parts


def _framed(img: Image.Image) -> Image.Image:
	frame = Image.new('RGBA', (TF_SIZE, TF_SIZE), (0, 0, 0, 0))
	frame.alpha_composite(img, (TF_SIZE // 2 - CENTER_X, TF_SIZE // 2 - CENTER_Y))
	return frame


def transform_frames() -> tuple:
	"""Las dos capas de la mejora: (placa, cañón). En el juego la del cañón gira hacia donde apuntaba la torreta."""
	parts = _particles()
	rest, lit = cannon(0, False).image(), cannon(0).image()
	bases, cannons = [], []
	for f in range(TF_FRAMES):
		t = f / TF_FPS
		base, g = transform_state(t)
		bases.append(_framed(base.image()))
		# La luz se enciende y se apaga fundida, como en el juego al arrancar y parar los tubos
		glow = _ease(t, LIGHT_ON, LIGHT_ON + 0.12) - _ease(t, LIGHT_ON + 0.16, LIGHT_OFF)
		frame = _framed(g.image() if glow <= 0.0 else Image.blend(rest, lit, glow))
		for (start, u, v, kind, vx, vy) in parts:
			age = t - start
			life = SPARK_LIFE if kind == 'spark' else STEAM_LIFE
			if not 0 <= age < life:
				continue
			x, y = round(TF_SIZE / 2 + u + vx * age), round(TF_SIZE / 2 + v + vy * age)
			color = light.rgba(PAL['j' if age < life / 2 else 'h'])
			size = 1
			if kind == 'steam':
				color, size = (150, 158, 176, round(128 * (1 - age / life))), 2
			frame.alpha_composite(Image.new('RGBA', (size, size), color), (x, y))
		cannons.append(frame)
	# El último frame es la torreta nueva en reposo
	bases[-1], cannons[-1] = _framed(plate().image()), _framed(rest)
	return bases, cannons


# ---------------------------------------------------------------- Salida

def crop(img: Image.Image, w: int, h: int) -> Image.Image:
	"""Recorta a w x h con el centro de la placa en el centro; avisa si algo se queda fuera."""
	box = (CENTER_X - w // 2, CENTER_Y - h // 2, CENTER_X + w // 2, CENTER_Y + h // 2)
	inside = img.crop(box)
	assert sum(inside.getchannel('A').histogram()[1:]) == sum(img.getchannel('A').histogram()[1:]), 'No cabe en el frame'
	return inside


def build() -> dict:
	base = plate().image()
	on = [cannon(f).image() for f in range(FRAMES)]
	off = [cannon(f, False).image() for f in range(FRAMES)]
	icon = base.copy()
	icon.alpha_composite(off[0])
	bases, cannons = transform_frames()
	return {
		'minigun_base.png': crop(base, 32, 32),
		'minigun_cannon_sheet.png': light.strip([crop(i, CANNON_WIDTH, CANNON_HEIGHT) for i in on]),
		'minigun_cannon_off_sheet.png': light.strip([crop(i, CANNON_WIDTH, CANNON_HEIGHT) for i in off]),
		'minigun_full_up.png': crop(icon, CANNON_WIDTH, CANNON_HEIGHT),
		'minigun_flash_sheet.png': light.strip([from_rows(r, 16, 16, 2, FLASH_BOTTOM - len(r)) for r in FLASH]),
		'minigun_bullet_sheet.png': light.strip([from_rows(r, 6, 12, 0, 1) for r in BULLET]),
		'minigun_impact_sheet.png': light.strip(impact_frames()),
		'minigun_transform_sheet.png': light.strip(bases + cannons),
	}


def write_cannon_frames() -> None:
	"""SpriteFrames del cañón: default (reposo, sin luz), off (los 4 frames sin luz) y spin (encendido, en bucle)."""
	path = FRAMES_DIR + 'minigun_fusion_cannon.tres'
	with open(path, encoding='utf-8') as f:
		header = [ln for ln in f.read().split('\n') if ln.startswith(('[gd_resource', '[ext_resource'))]
	if len(header) == 2:
		header.append('[ext_resource type="Texture2D" path="res://%sminigun_cannon_off_sheet.png" id="2"]' % OUT_DIR)
	out = [header[0], '', *header[1:], '']
	for sheet, name in (('1', ''), ('2', 'off_')):
		for i in range(FRAMES):
			out += ['[sub_resource type="AtlasTexture" id="AtlasTexture_%s%d"]' % (name, i), 'atlas = ExtResource("%s")' % sheet,
					'region = Rect2(%d, 0, %d, %d)' % (i * CANNON_WIDTH, CANNON_WIDTH, CANNON_HEIGHT), '']
	blocks = []
	for name, ids, loop, fps in (('default', ['off_0'], 'false', 5.0), ('off', ['off_%d' % i for i in range(FRAMES)], 'false', 12.0),
			('spin', [str(i) for i in range(FRAMES)], 'true', 12.0)):
		frames = ', '.join('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%s")\n}' % i for i in ids)
		blocks.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}' % (frames, loop, name, fps))
	out += ['[resource]', 'animations = [' + ', '.join(blocks) + ']', '']
	with open(path, 'w', encoding='utf-8', newline='\n') as f:
		f.write('\n'.join(out))


def preview(out_dir: str) -> None:
	"""Lámina ×8 (placa, los cuatro frames y el reposo) y GIF de la mejora."""
	os.makedirs(out_dir, exist_ok=True)
	base = plate().image()
	tiles = [base]
	for g in [cannon(f) for f in range(FRAMES)] + [cannon(0, False)]:
		tile = base.copy()
		tile.alpha_composite(g.image())
		tiles.append(tile)
	sheet = Image.new('RGBA', (len(tiles) * WIDTH * 8, HEIGHT * 8), (20, 18, 40, 255))
	for i, tile in enumerate(tiles):
		sheet.alpha_composite(tile.resize((WIDTH * 8, HEIGHT * 8), Image.NEAREST), (i * WIDTH * 8, 0))
	sheet.save(os.path.join(out_dir, 'minigun_pesada_lamina.png'))
	frames = []
	for back, front in zip(*transform_frames()):
		img = Image.new('RGBA', (TF_SIZE, TF_SIZE), (20, 18, 40, 255))
		img.alpha_composite(back)
		img.alpha_composite(front)
		frames.append(img.resize((TF_SIZE * 8, TF_SIZE * 8), Image.NEAREST).convert('RGB'))
	frames[0].save(os.path.join(out_dir, 'minigun_pesada_mejora.gif'), save_all=True, append_images=frames[1:],
			duration=[500] + [40] * (TF_FRAMES - 2) + [900], loop=0)


def main() -> None:
	if len(sys.argv) > 2 and sys.argv[1] == '--preview':
		preview(sys.argv[2])
		return
	os.makedirs(OUT_DIR, exist_ok=True)
	for name, img in build().items():
		img.save(OUT_DIR + name)
		print('Guardado ' + OUT_DIR + name)
	write_cannon_frames()
	write_sprite_frames(FRAMES_DIR + 'minigun_fusion_transform.tres', TF_FRAMES * 2, TF_SIZE,
			[('base', list(range(TF_FRAMES)), float(TF_FPS)), ('cannon', list(range(TF_FRAMES, TF_FRAMES * 2)), float(TF_FPS))],
			'res://' + OUT_DIR + 'minigun_transform_sheet.png')


if __name__ == '__main__':
	main()
