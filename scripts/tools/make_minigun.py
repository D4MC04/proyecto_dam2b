"""Genera los sprites de la Minigun (nivel 1) en assets/sprites/turrets/minigun/.

Uso (desde la raíz del proyecto):
	python scripts/tools/make_minigun.py              # escribe los PNG
	python scripts/tools/make_minigun.py --preview D  # solo una lámina ampliada en D

Archivos: minigun_base.png (placa, 32x32), minigun_cannon_sheet.png (4 frames de 32x34 del giro),
minigun_cannon_off_sheet.png (los mismos frames con la luz apagada: el primero es el reposo, y el juego los
funde encima cuando los tubos se paran), minigun_cannon_neck_sheet.png (de esos frames, solo el cuello: el juego lo
pone al rojo al calentarse, ver HotCannon.gd), minigun_full_up.png (icono: placa y cañón en reposo, apagado),
minigun_flash_sheet.png (3 frames de 16x16), minigun_bullet_sheet.png (2 frames de 4x8) y
minigun_impact_sheet.png (4 frames de 16x16), y su SpriteFrames (minigun_cannon.tres). La Minigun pesada (minigun_fusion/) la genera
make_minigun_heavy.py, que parte de las piezas de aquí: si se cambian, volver a lanzarlo también.

Diseño "media luna": un cuello largo con el haz de seis tubos y tres aros que entra en una campana, y la
campana se abre hacia un cuerpo en arco, todo de una pieza. El arco es de tramos rectos (plano en el
centro, 45° en los hombros y alas verticales) para que no se vea dentado al girar. En su centro va una
ranura de luz roja por la que corren las balas de energía (punto blanco con halo) de las puntas al centro,
un píxel por frame y una cada cuatro: como el giro de los tubos, va más deprisa cuanto más rápido dispara.
A los lados del cuello, tres cartuchos con la punta roja; debajo del arco, el tambor de munición, de una
pieza, con una luz pequeña centrada que se enciende y se apaga con la del arco. El cañón va 1 px más
arriba que el centro de la placa.
La placa es una base de metal con la luz alrededor, una corona roja seguida (asoma igual con cualquier
giro) y la plataforma elevada donde se apoya la torreta.

Se dibuja la mitad izquierda del cuerpo (columnas 0-15) y se refleja con los tonos de sombra; los
bordes salen de tablas por columna. Caracteres: '.' vacío, 'O' contorno, '1' a '4' metal de sombra a luz,
'v' 'z' 'P' 'a' 'b' 'c' 'w' rojo de oscuro a casi blanco.
"""
import math
import os
import sys
from PIL import Image

OUT_DIR = 'assets/sprites/turrets/minigun/'
SIZE = 32
# Alto de los frames del cañón: los de 32 no caben subidos 1 px sobre el centro de la placa (ver raise_cannon)
CANNON_HEIGHT = 34
FRAMES = 4

PAL = {
	'O': '0c0e16', '1': '343a4a', '2': '606a7c', '3': '96a2b6', '4': 'd2dceb',
	# Rojo de la Minigun y tonos más oscuros para la luz apagada y la corona de la placa
	'v': '24060f', 'z': '4a0a1c', 'P': '7c1430', 'a': '961432', 'b': 'ff3c5a', 'c': 'ffaabe', 'w': 'fff0f4',
}
RED = ['961432', 'ff3c5a', 'ffaabe', 'fff0f4']
TAU = math.tau
N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))

# Bordes del cuerpo en la mitad izquierda: fila del contorno de arriba y de abajo por columna. Plano en el
# centro (bajo el cuello), 45° en el hombro y ala vertical con la esquina de fuera en chaflán, como la de la luz.
BODY_TOP = {**{x: 11 for x in range(10, 16)}, **{x: 21 - x for x in range(3, 10)}, 2: 19}
BODY_BOTTOM = {**{x: 21 for x in range(13, 16)}, **{x: 34 - x for x in range(8, 13)}, **{x: 26 for x in range(5, 8)}, 4: 25, 3: 24, 2: 23}
# Ranura de luz: primera y última fila de la luz por columna, a media altura del cuerpo (el mismo metal por
# arriba que por abajo). En el tramo plano mide 3 filas y en el de 45°, 4 (el mismo grosor a la vista): el
# borde de abajo dobla una columna antes que el de arriba, así los dos bajan de fila en fila, sin escalones
# de 2. Las puntas acaban en plano, como las alas del cuerpo.
SLOT_END = 22
SLOT = {x: (15 if x >= 11 else 26 - x, min(17 if x >= 12 else 29 - x, SLOT_END)) for x in range(6, 16)}
# Fase del giro (en tubos) en el primer frame, el del reposo: la que deja el haz simétrico
TUBE_GAP = 0.3
REST_SPIN = TUBE_GAP / 2.0
# Filas de arriba de los tres cartuchos de cada lado del cuello (cada uno de 3x2 px)
CARTRIDGES = (4, 7, 10)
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
	con luz arriba a la izquierda). En la fila de las bocas solo se pinta el agujero de cada tubo, sobre la
	tapa que ya hay y sin llegar a sus bordes, para que la punta no parezca mellada."""
	g.put(left, y, 'O')
	g.put(right, y, 'O')
	center = (left + right + 1) / 2.0
	radius = (right - left - 1) / 2.0
	for x in range(left + 1, right):
		u = (x + 0.5 - center) / radius
		angle = math.asin(max(-1.0, min(1.0, u)))
		local = (angle / TAU * count + spin) % 1.0
		t = (local - gap) / (1.0 - gap)
		if bores:
			if left + 1 < x < right - 1 and abs(t - 0.5) < 0.3:
				g.put(x, y, 'O')
			continue
		if local < gap:
			g.put(x, y, 'O')
			continue
		light = 0.85 - 2.2 * abs(t - 0.35) - 0.7 * u
		g.put(x, y, '4' if light > 0.8 else '3' if light > 0.35 else '2' if light > -0.1 else '1')


def drum(g: Grid, lit: bool) -> None:
	"""Tambor de munición bajo el arco (mitad izquierda): una sola pieza con una luz de 4x1 px en el centro,
	de puntas oscuras, con borde recto. Queda metal por los cuatro lados (2 filas arriba y 2 abajo)."""
	for x in range(9, 16):
		for i, ch in enumerate('3222221'):
			g.put(x, 22 + i, 'O' if x == 9 else ch)
		if x > 9:
			g.put(x, 29, 'O')
	for y in (24, 25, 26):
		g.put(13, y, 'OOO')
	g.put(14, 25, 'ab' if lit else 'vz')


def cartridges(g: Grid) -> None:
	"""Cartuchos tumbados a un lado del cuello, con la punta roja hacia fuera."""
	for y in CARTRIDGES:
		for k in range(-1, 3):
			g.put(6, y + k, 'OOOOO')
	for y in CARTRIDGES:
		g.put(7, y, 'a43')
		g.put(7, y + 1, 'a32')


def fill_body(g: Grid) -> None:
	"""Mitad izquierda del cuerpo: contorno, canto claro arriba (más ancho en el tramo de 45°, para que se
	vea igual de grueso), cara media, fila oscura bajo las alas y el plano y el lado de fuera claro."""
	mask = {(x, y) for x in BODY_TOP for y in range(BODY_TOP[x], BODY_BOTTOM[x] + 1)}
	for (x, y) in mask:
		if not all(((x + dx, y + dy) in mask) or (x + dx >= 16) for dx, dy in N4):
			g.put(x, y, 'O')
			continue
		t, b = y - BODY_TOP[x], BODY_BOTTOM[x] - y
		edge = 2 if 3 < x < 10 else 1
		if t <= edge:
			ch = '4'
		elif x == 3 or t <= edge + 1:
			ch = '3'
		elif b == 1 and not 7 < x < 12:
			ch = '1'
		else:
			ch = '2'
		g.put(x, y, ch)


def light_slot(g: Grid, frame: int, lit: bool) -> None:
	"""Ranura de luz con las balas: punto blanco en el centro con halo arriba y abajo y estela detrás,
	corriendo de la punta hacia el centro (1 px por frame, una cada 4). Apagada, solo el fondo oscuro."""
	slot = {(x, y) for x, (top, bottom) in SLOT.items() for y in range(top, bottom + 1)}
	for (x, y) in slot:
		for dx, dy in N4:
			if (x + dx, y + dy) not in slot and x + dx < 16:
				g.put(x + dx, y + dy, 'O')
	for (x, y) in slot:
		k = (x - frame) % 4
		top, bottom = SLOT[x]
		if not lit:
			g.put(x, y, 'v' if y == top else 'z')
		else:
			g.put(x, y, {0: 'cw', 3: 'bc'}.get(k, 'ab')[int(top < y < bottom)])


def mirror(g: Grid) -> None:
	"""Copia la mitad izquierda a la derecha con los tonos de sombra del metal."""
	for y in range(SIZE):
		for x in range(16):
			ch = g.rows[y][x]
			g.rows[y][31 - x] = RIGHT.get(ch, ch)


def neck(g: Grid, spin: float, lit: bool) -> None:
	"""Haz de seis tubos (columnas 11-20) con la tapa de las bocas en la punta (tres filas macizas, con los
	agujeros en la de en medio: la punta queda recta), aro de en medio y el aro rojo de la boca de la campana."""
	g.put(11, 0, 'O' * 10)
	spin += REST_SPIN
	for y in range(4, 12):
		tube_row(g, y, spin, False, 11, 20, 6, TUBE_GAP)
	g.put(10, 1, 'O4333333321O')
	g.put(10, 2, 'O3222222221O')
	tube_row(g, 2, spin, True, 10, 21, 6, TUBE_GAP)
	g.put(10, 3, 'O2111111111O')
	g.put(10, 5, 'O4333333321O')
	g.put(10, 6, 'O2111111111O')
	g.put(10, 9, 'O43abbbba21O' if lit else 'O43vzzzzv21O')
	g.put(10, 10, 'O2111111111O')


def cannon(frame: int, lit: bool = True) -> Grid:
	g = Grid()
	drum(g, lit)
	cartridges(g)
	fill_body(g)
	light_slot(g, frame, lit)
	mirror(g)
	neck(g, frame / FRAMES, lit)
	close_outline(g)
	return g


def neck_frame(frame: int) -> Image.Image:
	"""Frame apagado del cañón con solo el cuello (lo que pinta neck()), para el calor del juego."""
	alone = Grid()
	neck(alone, frame / FRAMES, False)
	img = raise_cannon(cannon(frame, False))
	px = img.load()
	for y in range(CANNON_HEIGHT):
		for x in range(SIZE):
			if y >= SIZE or alone.rows[y][x] == '.':
				px[x, y] = (0, 0, 0, 0)
	return img


def raise_cannon(grid: Grid) -> Image.Image:
	"""Frame del cañón: el dibujo 1 px por encima del centro (2 filas vacías debajo, con el frame centrado)."""
	img = Image.new('RGBA', (SIZE, CANNON_HEIGHT), (0, 0, 0, 0))
	img.paste(grid.image(), (0, 0))
	return img


def assemble(base: Image.Image, cannon_frame: Image.Image) -> Image.Image:
	"""Placa y cañón centrados en el mismo punto, como en el juego."""
	img = Image.new('RGBA', (SIZE, CANNON_HEIGHT), (0, 0, 0, 0))
	img.paste(base, (0, (CANNON_HEIGHT - SIZE) // 2))
	img.alpha_composite(cannon_frame)
	return img


# ---------------------------------------------------------------- Placa

def raised(g: Grid, mask: set, face: str, light: str, dark: str) -> None:
	"""Pieza octogonal en relieve: contorno, canto claro arriba y a la izquierda y canto oscuro abajo y a
	la derecha (las caras en diagonal de arriba a la derecha y de abajo a la izquierda, en la cara)."""
	for (x, y) in mask:
		if not all((x + dx, y + dy) in mask for dx, dy in N4):
			g.put(x, y, 'O')
			continue
		up = any((x + dx, y + dy) not in mask for dx, dy in ((-1, 0), (0, -1), (-1, -1)))
		down = any((x + dx, y + dy) not in mask for dx, dy in ((1, 0), (0, 1), (1, 1)))
		g.put(x, y, light if up and not down else dark if down and not up else face)


def plate() -> Grid:
	g = Grid()
	# Base: anillo de metal con la luz alrededor en tres tonos, por diagonales
	base = octagon(1, 1, 30, 30, 9)
	for (x, y) in base:
		if not all((x + dx, y + dy) in base for dx, dy in N4):
			g.put(x, y, 'O')
			continue
		s = x + y - 31
		g.put(x, y, '3' if s < -9 else '1' if s > 9 else '2')
	# Corona: un anillo rojo seguido de 2 px, más oscuro por dentro
	# (hundida: 1 px de sombra en la base, abajo y a la derecha)
	pit = octagon(4, 4, 27, 27, 8)
	for (x, y) in pit:
		for q in ((x + 1, y + 1), (x + 1, y), (x, y + 1)):
			if q not in pit and g.get(*q) not in '.O':
				g.put(q[0], q[1], '1')
	for (x, y) in pit:
		g.put(x, y, 'O')
	outer, inner, platform = octagon(5, 5, 26, 26, 8), octagon(6, 6, 25, 25, 8), octagon(7, 7, 24, 24, 7)
	for (x, y) in outer - platform:
		g.put(x, y, 'P' if (x, y) in inner else 'a')
	raised(g, platform, '2', '3', '1')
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
	"""Fogonazo hacia arriba: grande, mediano y unas chispas. Nace en el borde de la punta (la fila 8, con el centro
	del frame en muzzle_offset)."""
	length = [6, 4, 2][frame]
	cx = 7
	for i in range(length):
		y = 8 - i
		color = rgba(RED[3] if i < length // 2 else RED[2])
		_put(px, cx, y, color, w, h)
		_put(px, cx + 1, y, color, w, h)
		if i < length - 1 and frame < 2:
			_put(px, cx - 1, y, rgba(RED[1]), w, h)
			_put(px, cx + 2, y, rgba(RED[1]), w, h)
	if frame == 0:
		for (x, y) in ((4, 7), (11, 7), (5, 5), (10, 5)):
			_put(px, x, y, rgba(RED[1]), w, h)
	elif frame == 2:
		for (x, y) in ((5, 6), (10, 6), (7, 4)):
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
	cannons = [raise_cannon(cannon(f)) for f in range(FRAMES)]
	cannons_off = [raise_cannon(cannon(f, False)) for f in range(FRAMES)]
	icon = assemble(base, cannons_off[0])
	return {
		'minigun_base.png': base,
		'minigun_cannon_sheet.png': strip(cannons),
		'minigun_cannon_off_sheet.png': strip(cannons_off),
		'minigun_cannon_neck_sheet.png': strip([neck_frame(f) for f in range(FRAMES)]),
		'minigun_full_up.png': icon,
		'minigun_flash_sheet.png': strip(effect_frames(3, draw_flash, 16, 16)),
		'minigun_bullet_sheet.png': strip(effect_frames(2, draw_bullet, 4, 8)),
		'minigun_impact_sheet.png': strip(effect_frames(4, draw_impact, 16, 16)),
	}


def preview(out_dir: str) -> None:
	"""Lámina ampliada ×8: la placa, los cuatro frames del giro con la placa y la luz apagada."""
	os.makedirs(out_dir, exist_ok=True)
	base = plate().image()
	tiles = [base]
	for grid in [cannon(f) for f in range(FRAMES)] + [cannon(0, False)]:
		tiles.append(assemble(base, raise_cannon(grid)))
	sheet = Image.new('RGBA', (len(tiles) * (SIZE * 8 + 8), CANNON_HEIGHT * 8), (20, 18, 40, 255))
	for i, t in enumerate(tiles):
		sheet.alpha_composite(t.resize((t.width * 8, t.height * 8), Image.NEAREST), (i * (SIZE * 8 + 8), 0))
	sheet.save(os.path.join(out_dir, 'minigun_lamina.png'))


def main() -> None:
	if len(sys.argv) > 2 and sys.argv[1] == '--preview':
		preview(sys.argv[2])
		return
	os.makedirs(OUT_DIR, exist_ok=True)
	for name, img in build().items():
		img.save(OUT_DIR + name)
		print('Guardado ' + OUT_DIR + name)
	# Importado aquí: make_minigun_heavy parte de este archivo
	import make_minigun_heavy
	make_minigun_heavy.write_cannon_frames(make_minigun_heavy.FRAMES_DIR + 'minigun_cannon.tres', OUT_DIR, CANNON_HEIGHT)


if __name__ == '__main__':
	main()
