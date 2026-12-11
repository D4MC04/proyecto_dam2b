"""Genera los sprites de la Minigun (nivel 1) en assets/sprites/turrets/minigun/.

Uso (desde la raíz del proyecto):
	python scripts/tools/make_minigun.py              # escribe los PNG
	python scripts/tools/make_minigun.py --preview D  # solo una lámina ampliada en D

Archivos: minigun_base.png (placa, 32x32), minigun_cannon_sheet.png (4 frames de 32x32 del giro: el
primero es también el reposo), minigun_full_up.png (icono: placa y cañón en reposo),
minigun_flash_sheet.png (3 frames de 16x16), minigun_bullet_sheet.png (2 frames de 4x8) y
minigun_impact_sheet.png (4 frames de 16x16). La Minigun pesada (minigun_fusion/) la sigue generando
make_minigun.gd.

Diseño "media luna": un cuello largo con el haz de seis tubos y tres aros que entra en una campana, y la
campana se abre en curva hacia un cuerpo en arco, todo de una pieza. En el arco va una ranura de luz roja
de 3 filas por la que corren las balas de energía (punto blanco con halo) de las puntas al centro, un
píxel por frame y una cada cuatro: como el giro de los tubos, va más deprisa cuanto más rápido dispara.
La placa es el octógono de metal con una placa elevada (centro alto, sin pozo), cuatro tornillos y una
barra de luz roja en 45° en cada esquina.

Se dibuja la mitad izquierda del cuerpo (columnas 0-15) y se refleja con los tonos de sombra; las
curvas salen de tablas de bordes con escalones regulares. Caracteres: '.' vacío, 'O' contorno, '1' a
'4' metal de sombra a luz, 'z' 'a' 'b' 'c' 'w' rojo de oscuro a casi blanco.
"""
import math
import os
import sys
from PIL import Image

OUT_DIR = 'assets/sprites/turrets/minigun/'
SIZE = 32
FRAMES = 4

PAL = {
	'O': '0c0e16', '1': '343a4a', '2': '606a7c', '3': '96a2b6', '4': 'd2dceb',
	# Rojo de la Minigun (el de la pesada) y un tono más oscuro para el fondo de la luz
	'z': '4a0a1c', 'a': '961432', 'b': 'ff3c5a', 'c': 'ffaabe', 'w': 'fff0f4',
}
RED = ['961432', 'ff3c5a', 'ffaabe', 'fff0f4']
TAU = math.tau
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

# Bordes del cuerpo en la mitad izquierda: fila del contorno de arriba y de abajo por columna. Las
# columnas 10-15 de arriba son la campana bajo el cuello; de ahí el borde baja en curva a los hombros y
# a las puntas de las alas.
BODY_TOP = {15: 11, 14: 11, 13: 11, 12: 11, 11: 11, 10: 11, 9: 13, 8: 14, 7: 14, 6: 15, 5: 15, 4: 16, 3: 17, 2: 18}
BODY_BOTTOM = {15: 22, 14: 22, 13: 22, 12: 23, 11: 23, 10: 24, 9: 24, 8: 25, 7: 25, 6: 26, 5: 26, 4: 26, 3: 25, 2: 24}
# Ranura de luz: fila de su contorno de arriba por columna (la luz en las tres siguientes y el contorno
# de abajo en la cuarta), con los mismos escalones que los bordes del cuerpo. En la última columna (la 6)
# la luz baja solo dos filas, para que su borde de abajo no sobresalga, y la tapa va en la columna 5.
SLOT_TOP = {15: 15, 14: 15, 13: 15, 12: 15, 11: 15, 10: 16, 9: 16, 8: 17, 7: 17, 6: 18}
SLOT_CAP = 5
# Tonos de la mitad derecha (la luz viene de arriba a la izquierda); el rojo emite y no cambia
RIGHT = {'4': '3', '3': '2'}


def rgba(code: str, alpha: int = 255) -> tuple:
	return (int(code[0:2], 16), int(code[2:4], 16), int(code[4:6], 16), alpha)


class Grid:
	"""Lienzo de caracteres de PAL ('.' = transparente)."""

	def __init__(self) -> None:
		self.rows = [['.'] * SIZE for _ in range(SIZE)]

	def put(self, x: int, y: int, s: str) -> None:
		for i, ch in enumerate(s):
			if ch != '.' and 0 <= x + i < SIZE and 0 <= y < SIZE:
				self.rows[y][x + i] = ch

	def get(self, x: int, y: int) -> str:
		return self.rows[y][x] if 0 <= x < SIZE and 0 <= y < SIZE else '.'

	def image(self) -> Image.Image:
		img = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
		px = img.load()
		for y in range(SIZE):
			for x in range(SIZE):
				if self.rows[y][x] != '.':
					px[x, y] = rgba(PAL[self.rows[y][x]])
		return img


def octagon(x0: int, y0: int, x1: int, y1: int, cut: int) -> set:
	return {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)
			if (x - x0) + (y - y0) >= cut and (x1 - x) + (y - y0) >= cut and (x - x0) + (y1 - y) >= cut
			and (x1 - x) + (y1 - y) >= cut}


def close_outline(g: Grid) -> None:
	"""Pinta de contorno los píxeles vacíos que tocan (en cruz) uno opaco que no sea contorno."""
	src = [r[:] for r in g.rows]
	for y in range(SIZE):
		for x in range(SIZE):
			if src[y][x] != '.':
				continue
			for dx, dy in N4:
				nx, ny = x + dx, y + dy
				if 0 <= nx < SIZE and 0 <= ny < SIZE and src[ny][nx] not in '.O':
					g.rows[y][x] = 'O'
					break


# ---------------------------------------------------------------- Cañón

def tube_row(g: Grid, y: int, spin: float, bores: bool, left: int, right: int, count: int, gap: float) -> None:
	"""Una fila del haz de `count` tubos entre `left` y `right` (bordes de contorno), visto de lado y
	girado `spin` tubos: cada columna mira qué parte del cilindro se ve en ella (hueco entre tubos o tubo,
	con luz arriba a la izquierda). En la fila de las bocas el centro del tubo es hueco."""
	g.put(left, y, 'O')
	g.put(right, y, 'O')
	center = (left + right + 1) / 2.0
	radius = (right - left - 1) / 2.0
	for x in range(left + 1, right):
		u = (x + 0.5 - center) / radius
		angle = math.asin(max(-1.0, min(1.0, u)))
		local = (angle / TAU * count + spin) % 1.0
		if local < gap:
			g.put(x, y, 'O')
			continue
		t = (local - gap) / (1.0 - gap)
		if bores:
			g.put(x, y, 'O' if abs(t - 0.5) < 0.3 else '1')
			continue
		light = 0.85 - 2.2 * abs(t - 0.35) - 0.7 * u
		g.put(x, y, '4' if light > 0.8 else '3' if light > 0.35 else '2' if light > -0.1 else '1')


def fill_body(g: Grid) -> None:
	"""Mitad izquierda del cuerpo: contorno, canto claro arriba (2 filas), cara media, fila oscura abajo y
	el lado de fuera un tono claro."""
	mask = {(x, y) for x in BODY_TOP for y in range(BODY_TOP[x], BODY_BOTTOM[x] + 1)}
	for (x, y) in mask:
		if not all(((x + dx, y + dy) in mask) or (x + dx >= 16) for dx, dy in N4):
			g.put(x, y, 'O')
			continue
		t, b = y - BODY_TOP[x], BODY_BOTTOM[x] - y
		if t == 1:
			ch = '4'
		elif t == 2:
			ch = '3'
		elif b == 1:
			ch = '1'
		elif x == 3:
			ch = '3'
		else:
			ch = '2'
		g.put(x, y, ch)


def light_slot(g: Grid, frame: int) -> None:
	"""Ranura de 3 filas de luz con las balas: punto blanco en la fila del medio con halo arriba y abajo y
	estela detrás, corriendo de la punta hacia el centro (1 px por frame, una cada 4)."""
	for x, y in SLOT_TOP.items():
		g.put(x, y, 'O')
		g.put(x, y + 4, 'O')
		k = (x - frame) % 4
		if k == 0:
			column = 'cwc'
		elif k == 3:
			column = 'bcb'
		else:
			column = 'aba'
		for i, ch in enumerate(column):
			g.put(x, y + 1 + i, ch)
	# Junto a la punta, el ala lleva el tono claro de su canto de fuera
	for x in (4, 5):
		for y in range(19, 24):
			g.put(x, y, '3')
	# Punta: en la última columna la fila de abajo de la luz es contorno (el borde de abajo sigue recto) y
	# la tapa cierra las filas de la luz
	last = SLOT_CAP + 1
	top = SLOT_TOP[last]
	g.put(last, top + 3, 'O')
	g.put(last, top + 4, '2')
	for k in range(1, 4):
		g.put(SLOT_CAP, top + k, 'O')


def mirror(g: Grid) -> None:
	"""Copia la mitad izquierda a la derecha con los tonos de sombra del metal."""
	for y in range(SIZE):
		for x in range(16):
			ch = g.rows[y][x]
			g.rows[y][31 - x] = RIGHT.get(ch, ch)


def neck(g: Grid, spin: float) -> None:
	"""Haz de seis tubos (columnas 11-20) con las bocas en la fila 1, aro de boca, aro de en medio y el
	aro rojo de la boca de la campana."""
	g.put(11, 0, 'O' * 10)
	for y in range(1, 12):
		tube_row(g, y, spin, y == 1, 11, 20, 6, 0.3)
	for y in (2, 5):
		g.put(10, y, 'O4333333321O')
		g.put(10, y + 1, 'O2111111111O')
	g.put(10, 9, 'O43abbbba21O')
	g.put(10, 10, 'O2111111111O')


def cannon(frame: int) -> Grid:
	g = Grid()
	fill_body(g)
	# Costado de la campana: la luz baja por su lado
	g.put(11, 12, '4')
	g.put(11, 13, '3')
	light_slot(g, frame)
	mirror(g)
	neck(g, frame / FRAMES)
	close_outline(g)
	return g


# ---------------------------------------------------------------- Placa

def raised(g: Grid, mask: set, face: str, light: str, dark: str, shadow: str = '') -> None:
	"""Pieza octogonal en relieve: contorno, canto claro arriba y a la izquierda, canto oscuro abajo y a
	la derecha (las caras en diagonal de arriba a la derecha y de abajo a la izquierda, en la cara) y, si
	se pide, sombra de 1 px abajo y a la derecha sobre lo de debajo."""
	if shadow:
		for (x, y) in mask:
			for q in ((x + 1, y + 1), (x + 1, y), (x, y + 1)):
				if q not in mask and g.get(*q) not in '.O':
					g.put(q[0], q[1], shadow)
	for (x, y) in mask:
		if not all((x + dx, y + dy) in mask for dx, dy in N4):
			g.put(x, y, 'O')
			continue
		up = any((x + dx, y + dy) not in mask for dx, dy in ((-1, 0), (0, -1), (-1, -1)))
		down = any((x + dx, y + dy) not in mask for dx, dy in ((1, 0), (0, 1), (1, 1)))
		g.put(x, y, light if up and not down else dark if down and not up else face)


def plate() -> Grid:
	g = Grid()
	raised(g, octagon(1, 1, 30, 30, 9), '2', '3', '1')
	raised(g, octagon(5, 5, 26, 26, 8), '2', '4', '1', shadow='1')
	# Barra de luz de cada esquina, en el anillo de fuera y paralela al chaflán: dos diagonales de luz
	# (x + y = 14 clara y 15 media) de |x - y| <= 4, rodeada entera de contorno (también en las puntas)
	bar = {(x, y) for x in range(16) for y in range(16) if x + y in (14, 15) and abs(x - y) <= 4}
	ring = set()
	for (x, y) in bar:
		for dx, dy in N4:
			q = (x + dx, y + dy)
			if q not in bar:
				ring.add(q)
		if abs(x - y) >= 3:
			for dx, dy in ((1, -1), (-1, 1)):
				q = (x + dx, y + dy)
				if q not in bar and abs(q[0] - q[1]) > abs(x - y):
					ring.add(q)
	for sx in (0, 1):
		for sy in (0, 1):
			def put(x: int, y: int, ch: str) -> None:
				g.put(x if sx == 0 else 31 - x, y if sy == 0 else 31 - y, ch)
			for (x, y) in ring:
				put(x, y, 'O')
			for (x, y) in bar:
				put(x, y, 'c' if x + y == 14 else 'b')
	# Un tornillo en el centro de cada lado del borde de la placa elevada
	for (x, y) in ((15, 7), (15, 23), (7, 15), (23, 15)):
		g.put(x, y, '43')
		g.put(x, y + 1, '31')
	return g


# ---------------------------------------------------------------- Efectos (sin contorno)

def effect_frames(count: int, draw, w: int, h: int) -> list:
	frames = []
	for frame in range(count):
		img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
		draw(img.load(), frame, w, h)
		frames.append(img)
	return frames


def _put(px, x: int, y: int, color: tuple, w: int, h: int) -> None:
	if 0 <= x < w and 0 <= y < h:
		px[x, y] = color


def draw_flash(px, frame: int, w: int, h: int) -> None:
	"""Fogonazo hacia arriba: grande, mediano y unas chispas."""
	length = [6, 4, 2][frame]
	cx = 7
	for i in range(length):
		y = 10 - i
		color = rgba(RED[3] if i < length // 2 else RED[2])
		_put(px, cx, y, color, w, h)
		_put(px, cx + 1, y, color, w, h)
		if i < length - 1 and frame < 2:
			_put(px, cx - 1, y, rgba(RED[1]), w, h)
			_put(px, cx + 2, y, rgba(RED[1]), w, h)
	if frame == 0:
		for (x, y) in ((4, 9), (11, 9), (5, 7), (10, 7)):
			_put(px, x, y, rgba(RED[1]), w, h)
	elif frame == 2:
		for (x, y) in ((5, 8), (10, 8), (7, 6)):
			_put(px, x, y, rgba(RED[0], 178), w, h)


def draw_bullet(px, frame: int, w: int, h: int) -> None:
	"""Trazadora corta: punta clara arriba y cola que se apaga."""
	tail = [(RED[3], 255), (RED[2], 255), (RED[1], 255), (RED[1], 255), (RED[0], 255), (RED[0], 127)]
	for i, (code, alpha) in enumerate(tail):
		if frame == 1 and i == 1:
			code, alpha = RED[3], 255
		_put(px, 1, 1 + i, rgba(code, alpha), w, h)
		_put(px, 2, 1 + i, rgba(code, alpha if i < 2 else int(alpha * 0.6)), w, h)


def draw_impact(px, frame: int, w: int, h: int) -> None:
	"""Impacto: chispazo central que se abre en un anillo de chispas."""
	cx, cy = 7.5, 7.5

	def fill_circle(r: float, code: str) -> None:
		for y in range(math.floor(cy - r), math.ceil(cy + r) + 1):
			for x in range(math.floor(cx - r), math.ceil(cx + r) + 1):
				if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
					_put(px, x, y, rgba(code), w, h)
	if frame == 0:
		fill_circle(2.5, RED[3])
		for (x, y) in ((7, 3), (8, 12), (3, 8), (12, 7)):
			_put(px, x, y, rgba(RED[2]), w, h)
		return
	radius = 2.0 + frame * 2.0
	alpha = 1.0 - (frame - 1) * 0.3
	for i in range(8):
		angle = TAU * i / 8.0 + frame * 0.3
		x = round(cx + math.cos(angle) * radius)
		y = round(cy + math.sin(angle) * radius)
		_put(px, x, y, rgba(RED[1] if frame < 3 else RED[0], round(alpha * 255)), w, h)
	if frame == 1:
		fill_circle(1.5, RED[2])


# ---------------------------------------------------------------- Salida

def strip(images: list) -> Image.Image:
	w, h = images[0].size
	out = Image.new('RGBA', (w * len(images), h), (0, 0, 0, 0))
	for i, img in enumerate(images):
		out.paste(img, (i * w, 0))
	return out


def build() -> dict:
	base = plate().image()
	cannons = [cannon(f).image() for f in range(FRAMES)]
	icon = base.copy()
	icon.alpha_composite(cannons[0])
	return {
		'minigun_base.png': base,
		'minigun_cannon_sheet.png': strip(cannons),
		'minigun_full_up.png': icon,
		'minigun_flash_sheet.png': strip(effect_frames(3, draw_flash, 16, 16)),
		'minigun_bullet_sheet.png': strip(effect_frames(2, draw_bullet, 4, 8)),
		'minigun_impact_sheet.png': strip(effect_frames(4, draw_impact, 16, 16)),
	}


def preview(out_dir: str) -> None:
	"""Lámina ampliada ×8: la placa, el icono y los cuatro frames del giro con la placa."""
	os.makedirs(out_dir, exist_ok=True)
	base = plate().image()
	tiles = [base]
	for f in range(FRAMES):
		t = base.copy()
		t.alpha_composite(cannon(f).image())
		tiles.append(t)
	sheet = Image.new('RGBA', (len(tiles) * (SIZE * 8 + 8), SIZE * 8), (20, 18, 40, 255))
	for i, t in enumerate(tiles):
		sheet.alpha_composite(t.resize((SIZE * 8, SIZE * 8), Image.NEAREST), (i * (SIZE * 8 + 8), 0))
	sheet.save(os.path.join(out_dir, 'minigun_lamina.png'))


def main() -> None:
	if len(sys.argv) > 2 and sys.argv[1] == '--preview':
		preview(sys.argv[2])
		return
	os.makedirs(OUT_DIR, exist_ok=True)
	for name, img in build().items():
		img.save(OUT_DIR + name)
		print('Guardado ' + OUT_DIR + name)


if __name__ == '__main__':
	main()
