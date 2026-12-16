"""Bocetos del nuevo nivel 1 de la Minigun (3 direcciones), partiendo de la Minigun pesada.
Uso: python minigun_sketch.py <raiz_proyecto> <carpeta_salida>
Caracteres: '.' vacío, 'O' contorno, '1'-'4' metal de sombra a luz, 'a' 'b' 'c' 'w' naranja de
oscuro a claro, 'k' 'l' 'm' latón."""
import math
import sys
from PIL import Image, ImageDraw, ImageFont

ROOT = sys.argv[1] if len(sys.argv) > 1 else '.'
OUT = sys.argv[2] if len(sys.argv) > 2 else '.'

PAL = {
	'O': '0c0e16', '1': '343a4a', '2': '606a7c', '3': '96a2b6', '4': 'd2dceb',
	'a': 'a8401a', 'b': 'ff7326', 'c': 'ffc890', 'w': 'fff4e0',
	'k': '96641e', 'l': 'ecb23c', 'm': 'ffe082',
}
TAU = math.tau

# Base de la Minigun actual (misma silueta y luz que la del Cañón de plasma)
BASE = [
	"................................",
	"..........OOOOOOOOOOOO..........",
	".........O111111111111O.........",
	"........O11333333333211O........",
	".......O1133333333322211O.......",
	"......O113333333332222211O......",
	".....O1133333333322222221O......",
	"....O11133333OOOOOOO222221O.....",
	"...O1133333OO111111OO2222211O...",
	"..O113333OO1111111111OO222211O..",
	".O1133333O111111111111O2222211O.",
	".O133333O11111111111111O222221O.",
	".O13333OO11111111111111OO22221O.",
	".O13333O1111111111111111O22221O.",
	".O13333O1111111111111111O22211O.",
	".O13333O1111111111111111O22111O.",
	".O13333O1111111111111111O21111O.",
	".O13332O1111111111111111O11111O.",
	".O13322O1111111111111111O11111O.",
	".O13222OO11111111111111OO11111O.",
	".O122222O11111111111111O111111O.",
	".O1122222O111111111111O1111111O.",
	"..O112222OO1111111111OO111111O..",
	"...O1122222OO111111OO1111111O...",
	"....O1122222OOOOOOOO1111111O....",
	".....O122222222211111111O.......",
	"......O12222222111111111O.......",
	".......O1122222111111111O.......",
	"........O11222111111111O........",
	".........O111111111111O.........",
	"..........OOOOOOOOOOOO..........",
	"................................",
]


def rgba(code: str, alpha: int = 255) -> tuple:
	return (int(code[0:2], 16), int(code[2:4], 16), int(code[4:6], 16), alpha)


class Grid:
	def __init__(self, w: int = 32, h: int = 32) -> None:
		self.w, self.h = w, h
		self.rows = [['.'] * w for _ in range(h)]

	def put(self, x: int, y: int, s: str) -> None:
		for i, ch in enumerate(s):
			if ch != '.' and 0 <= x + i < self.w and 0 <= y < self.h:
				self.rows[y][x + i] = ch

	def get(self, x: int, y: int) -> str:
		if 0 <= x < self.w and 0 <= y < self.h:
			return self.rows[y][x]
		return '.'

	def mirror_put(self, x: int, y: int, s: str) -> None:
		"""Pinta s en (x, y) y su reflejo a la derecha."""
		self.put(x, y, s)
		self.put(32 - x - len(s), y, s[::-1])

	def image(self) -> Image.Image:
		img = Image.new('RGBA', (self.w, self.h), (0, 0, 0, 0))
		px = img.load()
		for y in range(self.h):
			for x in range(self.w):
				ch = self.rows[y][x]
				if ch != '.':
					px[x, y] = rgba(PAL[ch])
		return img


def fix_base(g: Grid) -> None:
	# La plantilla de arriba tiene la fila 6/7 algo torcida: se rehace simétrica desde la de la Minigun
	pass


def base_grid() -> Grid:
	g = Grid()
	src = [
		"................................",
		"..........OOOOOOOOOOOO..........",
		".........O111111111111O.........",
		"........O11333333333211O........",
		".......O1133333333322211O.......",
		"......O113333333332222211O......",
		".....O11333333333222222211O.....",
		"....O1133333OOOOOOOO2222211O....",
		"...O1133333OO111111OO2222211O...",
		"..O113333OO1111111111OO222211O..",
		".O1133333O111111111111O2222211O.",
		".O133333O11111111111111O222221O.",
		".O13333OO11111111111111OO22221O.",
		".O13333O1111111111111111O22221O.",
		".O13333O1111111111111111O22211O.",
		".O13333O1111111111111111O22111O.",
		".O13333O1111111111111111O21111O.",
		".O13332O1111111111111111O11111O.",
		".O13322O1111111111111111O11111O.",
		".O13222OO11111111111111OO11111O.",
		".O122222O11111111111111O111111O.",
		".O1122222O111111111111O1111111O.",
		"..O112222OO1111111111OO111111O..",
		"...O1122222OO111111OO1111111O...",
		"....O1122222OOOOOOOO1111111O....",
		".....O1122222222211111111O......",
		"......O11222222211111111O.......",
		".......O1122222111111111O.......",
		"........O11222111111111O........",
		".........O111111111111O.........",
		"..........OOOOOOOOOOOO..........",
		"................................",
	]
	for y, row in enumerate(src):
		g.put(0, y, row)
	return g


def disc(cx: float, cy: float, r: float) -> set:
	return {(x, y) for y in range(32) for x in range(32) if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r}


def rect(x0: int, y0: int, x1: int, y1: int) -> set:
	return {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)}


def octagon(x0: int, y0: int, x1: int, y1: int, cut: int) -> set:
	return {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)
			if (x - x0) + (y - y0) >= cut and (x1 - x) + (y - y0) >= cut and (x - x0) + (y1 - y) >= cut
			and (x1 - x) + (y1 - y) >= cut}


def body(g: Grid, mask: set, light: str = '3', mid: str = '2', dark: str = '1', right_dark: bool = True) -> None:
	"""Pieza sólida: contorno, bisel claro arriba y a la izquierda, cara oscura abajo (y a la derecha)."""
	for (x, y) in mask:
		if not all((x + dx, y + dy) in mask for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
			ch = 'O'
		elif (x, y + 2) not in mask or (right_dark and (x + 2, y) not in mask):
			ch = dark
		elif (x - 2, y) not in mask or (x, y - 2) not in mask:
			ch = light
		else:
			ch = mid
		g.put(x, y, ch)


def tube_row(g: Grid, y: int, spin: float, bores: bool, left: int, right: int, count: int, gap: float) -> None:
	"""Fila de un haz de tubos visto de lado (como en make_minigun.gd), girado `spin` tubos."""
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


def close_outline(g: Grid) -> None:
	src = [r[:] for r in g.rows]
	for y in range(32):
		for x in range(32):
			if src[y][x] != '.':
				continue
			for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
				nx, ny = x + dx, y + dy
				if 0 <= nx < 32 and 0 <= ny < 32 and src[ny][nx] not in '.O':
					g.rows[y][x] = 'O'
					break


def rotor(g: Grid, cx: int, cy: int) -> None:
	"""Rotor redondo de la pesada con núcleo de acento (cx, cy: esquina de arriba a la izquierda del núcleo)."""
	tpl = [
		"..OOOO..",
		".O3322O.",
		"O32cb21O",
		"O22ba11O",
		".O2211O.",
		"..OOOO..",
	]
	for i, row in enumerate(tpl):
		g.put(cx - 3, cy - 2 + i, row)


def belt_window(g: Grid, x0: int, y0: int, w: int, h: int, frame: int, down: bool = True) -> None:
	"""Ventana con la cinta de balas de latón: cada bala 3 filas (luz, medio, sombra) y un eslabón
	oscuro; avanza 1 fila por frame (periodo 4 = los 4 frames del giro)."""
	for y in range(h):
		phase = (y - frame) % 4 if down else (y + frame) % 4
		ch = 'mlkO'[phase]
		row = ''
		for x in range(w):
			if ch == 'O':
				row += '1' if x in (0, w - 1) else 'O'
			else:
				row += ch
		g.put(x0, y0 + y, row)


# ------------------------------------------------------------------ Boceto 1: Alimentada
def s1_base() -> Grid:
	g = base_grid()
	# Anillo de giro elevado en el hueco: aro de metal con 8 tornillos y bisel
	ring = disc(16, 16, 9.5) - disc(16, 16, 6.5)
	inner = disc(16, 16, 6.5)
	for (x, y) in inner:
		g.put(x, y, '1')
	for (x, y) in ring:
		edge = not all((x + dx, y + dy) in ring for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
		if edge:
			g.put(x, y, 'O')
		else:
			g.put(x, y, '3' if (x + y) < 30 else '2')
	for k in range(8):
		a = TAU * k / 8 + TAU / 16
		bx = round(16 + math.cos(a) * 8 - 0.5)
		by = round(16 + math.sin(a) * 8 - 0.5)
		g.put(bx, by, '4')
		g.put(bx + 1, by + 1, '1') if g.get(bx + 1, by + 1) not in 'O' else None
	# Luces de las esquinas del aro de fuera (iguales en los cuatro cuartos)
	for (x, y) in ((6, 6), (24, 6), (6, 24), (24, 24)):
		g.put(x, y, 'bc' if y < 16 else 'ba')
		g.put(x, y + 1, 'ab' if y < 16 else 'aa')
	return g


def s1_cannon(frame: int) -> Grid:
	g = Grid()
	spin = frame / 4.0
	# Cajas de munición a los dos lados (columnas 2-8 y 23-29), con ventana de la cinta
	body(g, {(x, y) for (x, y) in rect(2, 14, 9, 24) if (x - 2) + (y - 14) >= 2})
	body(g, {(x, y) for (x, y) in rect(22, 14, 29, 24) if (29 - x) + (y - 14) >= 2})
	g.put(4, 15, 'bba')
	g.put(25, 15, 'bba')
	belt_window(g, 4, 17, 3, 5, frame)
	belt_window(g, 25, 17, 3, 5, frame)
	for x0 in (3, 24):
		g.put(x0, 16, 'OOOOO')
		g.put(x0, 22, 'OOOOO')
		for y in range(17, 22):
			g.put(x0, y, 'O')
			g.put(x0 + 4, y, 'O')
	# Rejillas bajo la ventana
	for x in (4, 6, 25, 27):
		g.put(x, 23, 'O')
	# Carcasa con rotor (de la pesada), columnas 9-22
	body(g, rect(9, 13, 22, 25))
	rotor(g, 15, 17)
	g.put(10, 22, 'abbbbbbbbbba')
	for x in range(11, 21, 2):
		g.put(x, 24, 'O')
	# Cinta entrando por los lados de la carcasa
	for y in range(18, 21):
		ph = (y - frame) % 4
		g.put(9, y, 'mlkO'[ph])
		g.put(22, y, 'mlkO'[ph])
	# Haz de seis tubos (columnas 9-22), bocas en la fila 3
	left, right = 10, 21
	tube_row(g, 3, spin, True, left, right, 6, 0.3)
	for y in range(4, 13):
		tube_row(g, y, spin, False, left, right, 6, 0.3)
	# Collarín de la boca (más ancho) y abrazadera naranja
	g.put(9, 5, 'O444444443321O'[:14])
	g.put(9, 6, 'O222222222111O'[:14])
	g.put(10, 9, 'cbbbbbbbbbbb'[:12])
	g.put(10, 10, 'baaaaaaaaaaa'[:12])
	close_outline(g)
	return g


# ------------------------------------------------------------------ Boceto 2: Refrigerada
def s2_base() -> Grid:
	g = base_grid()
	# Placa elevada octogonal con rejillas de ventilación en los cuatro lados y luces de calor en el chaflán
	mask = octagon(7, 7, 24, 24, 5)
	body(g, mask, '3', '2', '1')
	for k in range(3):
		g.put(13 + k * 2, 9, 'O')
		g.put(13 + k * 2, 10, 'O')
		g.put(13 + k * 2, 21, 'O')
		g.put(13 + k * 2, 22, 'O')
		g.put(9, 13 + k * 2, 'OO')
		g.put(21, 13 + k * 2, 'OO')
	for (x, y, s) in ((9, 11, 'b'), (10, 10, 'c'), (11, 9, 'b'), (20, 9, 'b'), (21, 10, 'b'), (22, 11, 'a'),
			(9, 20, 'b'), (10, 21, 'a'), (11, 22, 'a'), (22, 20, 'a'), (21, 21, 'a'), (20, 22, 'a')):
		g.put(x, y, s)
	return g


def s2_cannon(frame: int) -> Grid:
	g = Grid()
	spin = frame / 4.0
	# Radiadores en ala a los dos lados: aletas horizontales con la punta de dentro al rojo
	for side in (0, 1):
		mask = set()
		for y in range(14, 25):
			w = min(6, y - 11)
			for i in range(w + 1):
				x = 9 - i if side == 0 else 22 + i
				mask.add((x, y))
		body(g, mask)
		for y in range(16, 24, 2):
			xs = sorted(x for (x, yy) in mask if yy == y)
			for x in xs[1:-1]:
				g.put(x, y, 'O')
		for y in range(17, 24, 2):
			xs = sorted(x for (x, yy) in mask if yy == y)
			if side == 0:
				g.put(xs[-3], y, 'a')
				g.put(xs[-2], y, 'b')
			else:
				g.put(xs[1], y, 'b')
				g.put(xs[2], y, 'a')
	# Motor con ventilador de tres aspas (gira con los tubos)
	motor = octagon(9, 13, 22, 25, 3)
	body(g, motor)
	cy = 19.5
	for (x, y) in disc(16, cy, 4.7):
		d = math.hypot(x + 0.5 - 16, y + 0.5 - cy)
		if d > 3.9:
			g.put(x, y, 'O')
		elif d < 1.2:
			g.put(x, y, 'b')
		else:
			a = math.atan2(y + 0.5 - cy, x + 0.5 - 16)
			blade = ((a / TAU) * 3 - frame / 4.0 + d * 0.06) % 1.0
			g.put(x, y, ('3' if (x + y) < 35 else '2') if blade < 0.45 else '1')
	for x in range(11, 21, 2):
		g.put(x, 24, 'O')
	# Camisa ventilada sobre los tubos (columnas 10-21, filas 3-12) con tres ranuras donde se ven girar
	jl, jr = 10, 21
	for y in range(3, 13):
		for x in range(jl, jr + 1):
			if x in (jl, jr):
				g.put(x, y, 'O')
			else:
				u = (x + 0.5 - 16) / 5.5
				g.put(x, y, '4' if u < -0.6 else '3' if u < -0.1 else '2' if u < 0.5 else '1')
	for y in (6, 8, 10):
		tube_row(g, y, spin, False, 11, 20, 6, 0.3)
	# Boca: tubos asomando (bocas en la fila 1) y aro de calor naranja
	tube_row(g, 1, spin, True, 10, 21, 6, 0.3)
	tube_row(g, 2, spin, False, 10, 21, 6, 0.3)
	g.put(9, 3, 'OcccbbbbbbaO')
	g.put(9, 4, 'ObbbaaaaaaaO')
	g.put(10, 12, 'O1111111111O')
	close_outline(g)
	return g


# ------------------------------------------------------------------ Boceto 3: Afuste
def s3_base() -> Grid:
	g = base_grid()
	# Aro de franjas de aviso naranja alrededor del hueco
	for y in range(32):
		for x in range(32):
			d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
			if 7.4 <= d < 9.4 and g.get(x, y) == '1':
				a = math.atan2(y + 0.5 - 16, x + 0.5 - 16)
				seg = ((a / TAU) * 16 + d * 0.3) % 1.0
				g.put(x, y, ('b' if (x + y) < 31 else 'a') if seg < 0.5 else 'O')
	return g


def s3_cannon(frame: int) -> Grid:
	g = Grid()
	spin = frame / 4.0
	# Travesaño de atrás que une los dos brazos (forma de U)
	body(g, rect(3, 21, 28, 26))
	for x in range(5, 27, 2):
		if not 9 <= x <= 22:
			g.put(x, 24, 'O')
	# Brazos de la horquilla (columnas 3-8), con el canto de fuera de delante en chaflán
	for side in (0, 1):
		mask = set()
		for y in range(6, 23):
			for i in range(6):
				if y - 6 >= 3 - i:
					mask.add((3 + i if side == 0 else 28 - i, y))
		body(g, mask)
		# Ventana con la cinta de balas que baja por el brazo hasta el arma
		x0 = 5 if side == 0 else 24
		g.put(x0 - 1, 12, 'OOOO')
		g.put(x0 - 1, 20, 'OOOO')
		for y in range(13, 20):
			g.put(x0 - 1, y, 'O')
			g.put(x0 + 2, y, 'O')
		belt_window(g, x0, 13, 2, 7, frame)
	# Faro naranja en la punta de cada brazo
	g.mirror_put(6, 7, 'c')
	g.mirror_put(5, 8, 'cb')
	g.mirror_put(5, 9, 'ba')
	# Arma: carcasa (columnas 10-21, filas 12-23) y haz de tubos
	body(g, rect(10, 12, 21, 23))
	rotor(g, 15, 16)
	g.put(11, 21, 'abbbbbbbba')
	# Muñones: el eje que une el arma a los brazos
	for x0 in (8, 20):
		g.put(x0, 15, 'OOOO')
		g.put(x0, 16, 'O44O' if x0 < 16 else 'O32O')
		g.put(x0, 17, 'O32O' if x0 < 16 else 'O21O')
		g.put(x0, 18, 'OOOO')
	left, right = 10, 21
	tube_row(g, 1, spin, True, left, right, 6, 0.3)
	for y in range(2, 12):
		tube_row(g, y, spin, False, left, right, 6, 0.3)
	g.put(10, 4, 'O3333332211O')
	g.put(10, 5, 'O2222221111O')
	g.put(10, 8, 'OcbbbbbbbbaO')
	g.put(10, 9, 'ObaaaaaaaaaO')
	close_outline(g)
	return g


SKETCHES = [
	(1, 'Alimentada', s1_base, s1_cannon),
	(2, 'Refrigerada', s2_base, s2_cannon),
	(3, 'Afuste', s3_base, s3_cannon),
]


def compose(base: Image.Image, cannon: Image.Image) -> Image.Image:
	im = base.copy()
	im.alpha_composite(cannon)
	return im


if __name__ == '__main__':
	sc = 10
	tiles = []
	for n, name, fb, fc in SKETCHES:
		b = fb().image()
		cs = [fc(f).image() for f in range(4)]
		tiles.append(compose(b, cs[0]))
		tiles.append(b)
		tiles.extend(cs)
	cols = 6
	im = Image.new('RGBA', (cols * (32 * sc + 6), 3 * (32 * sc + 6)), (20, 18, 40, 255))
	for i, t in enumerate(tiles):
		im.alpha_composite(t.resize((32 * sc, 32 * sc), Image.NEAREST), ((i % cols) * (32 * sc + 6), (i // cols) * (32 * sc + 6)))
	im.save(OUT + '/draft.png')
