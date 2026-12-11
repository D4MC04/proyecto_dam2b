"""Segunda ronda de bocetos del nivel 1 de la Minigun, en el rojo de la pesada."""
import math
import sys
sys.path.insert(0, '../sk')
from PIL import Image

PAL = {
	'O': '0c0e16', '1': '343a4a', '2': '606a7c', '3': '96a2b6', '4': 'd2dceb',
	# Rojo de la Minigun pesada, de oscuro a claro, y un tono de fondo más oscuro para las ventanas
	'z': '4a0a1c', 'a': '961432', 'b': 'ff3c5a', 'c': 'ffaabe', 'w': 'fff0f4',
}
TAU = math.tau
LIGHT = (-0.55, -0.65, 0.52)


def rgba(code: str) -> tuple:
	return (int(code[0:2], 16), int(code[2:4], 16), int(code[4:6], 16), 255)


class Grid:
	def __init__(self) -> None:
		self.rows = [['.'] * 32 for _ in range(32)]

	def put(self, x: int, y: int, s: str) -> None:
		for i, ch in enumerate(s):
			if ch != '.' and 0 <= x + i < 32 and 0 <= y < 32:
				self.rows[y][x + i] = ch

	def get(self, x: int, y: int) -> str:
		return self.rows[y][x] if 0 <= x < 32 and 0 <= y < 32 else '.'

	def sym(self, x: int, y: int, s: str) -> None:
		"""Pinta s en (x, y) y su reflejo (la luz no se refleja: eso lo hace quien llama)."""
		self.put(x, y, s)
		self.put(32 - x - len(s), y, s[::-1])

	def tpl(self, x: int, y: int, rows: list) -> None:
		for i, r in enumerate(rows):
			self.put(x, y + i, r)

	def image(self) -> Image.Image:
		img = Image.new('RGBA', (32, 32), (0, 0, 0, 0))
		px = img.load()
		for y in range(32):
			for x in range(32):
				if self.rows[y][x] != '.':
					px[x, y] = rgba(PAL[self.rows[y][x]])
		return img


def half(rows: list) -> list:
	"""Plantilla de la mitad izquierda (16 columnas) reflejada; en la mitad derecha la luz pasa a
	sombra: 4->3, 3->2, 2->1 en las caras que miran a la izquierda se dejan igual."""
	out = []
	shade = {'4': '3', '3': '2', '2': '2', '1': '1', 'c': 'b', 'w': 'c'}
	for r in rows:
		right = ''.join(shade.get(ch, ch) for ch in r[::-1])
		out.append(r + right)
	return out


def tube_row(g: Grid, y: int, spin: float, bores: bool, left: int, right: int, count: int, gap: float) -> None:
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


def glow_disc(g: Grid, cx: float, cy: float, r: float, spin: float, spokes: int = 3) -> None:
	"""Ventana redonda con el rotor al rojo: borde oscuro, brasa y centro blanco, con aspas oscuras
	que giran (spin 0-1 = una vuelta entre aspas)."""
	for y in range(32):
		for x in range(32):
			dx, dy = x + 0.5 - cx, y + 0.5 - cy
			d = math.hypot(dx, dy)
			if d > r:
				continue
			k = d / r
			a = math.atan2(dy, dx)
			blade = ((a / TAU) * spokes - spin + k * 0.25) % 1.0
			if k > 0.82:
				ch = 'z'
			elif k < 0.3:
				ch = 'w' if (dx + dy) < 0 else 'c'
			elif blade < 0.28 and k > 0.38:
				ch = 'z' if k > 0.6 else 'a'
			else:
				ch = 'c' if k < 0.5 and (dx + dy) < 0 else 'b' if k < 0.7 else 'a'
			g.put(x, y, ch)


def ring(g: Grid, cx: float, cy: float, r0: float, r1: float, ramp: str = '4321') -> None:
	"""Aro con volumen (luz arriba a la izquierda), contorno por fuera y por dentro."""
	for y in range(32):
		for x in range(32):
			dx, dy = x + 0.5 - cx, y + 0.5 - cy
			d = math.hypot(dx, dy)
			if r0 <= d <= r1:
				if d > r1 - 1 or d < r0 + 1:
					g.put(x, y, 'O')
					continue
				n = (dx / d, dy / d)
				l = -(n[0] * 0.6 + n[1] * 0.8)
				g.put(x, y, ramp[0] if l > 0.55 else ramp[1] if l > 0.0 else ramp[2] if l > -0.6 else ramp[3])


# ------------------------------------------------------------------ Base (la de la pesada, refinada)
BASE_HALF = [
	"..........OOOOOO",
	".........O111111",
	"........O1133333",
	".......O11333333",
	"......O113333333",
	".....O1133333333",
	"....O11333333OOO",
	"...O1133333OO111",
	"..O113333OO11111",
	".O1133333O111111",
	".O133333O1111111",
	".O13333OO1111111",
	".O13333O11111111",
	".O13333O11111111",
	".O13333O11111111",
	".O13333O11111111",
]


def base_pesada() -> Grid:
	"""La base de la pesada: octógono con aro discontinuo rojo alrededor del hueco y luces en las esquinas."""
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
	for y, r in enumerate(src):
		g.put(0, y, r)
	return g


def plate_ring(g: Grid) -> None:
	"""Aro de luz roja en ocho tramos alrededor del hueco (el de la pesada) y faros en las esquinas."""
	for y in range(32):
		for x in range(32):
			dx, dy = x + 0.5 - 16, y + 0.5 - 16
			d = math.hypot(dx, dy)
			if 9.6 <= d < 10.6 and g.get(x, y) not in 'O.':
				seg = ((math.atan2(dy, dx) / TAU) * 8 + 0.5) % 1.0
				if seg > 0.2:
					g.put(x, y, 'b' if dx + dy < 0 else 'a')
	for (x, y) in ((6, 6), (24, 6), (6, 24), (24, 24)):
		g.put(x, y, 'cb' if y < 16 else 'ba')
		g.put(x, y + 1, 'ba' if y < 16 else 'aa')


def octo(x0: int, y0: int, x1: int, y1: int, cut: int) -> set:
	return {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)
			if (x - x0) + (y - y0) >= cut and (x1 - x) + (y - y0) >= cut and (x - x0) + (y1 - y) >= cut
			and (x1 - x) + (y1 - y) >= cut}


def shade(g: Grid, mask: set, tones: str = '43210') -> None:
	"""Pieza con volumen: contorno, canto claro arriba y a la izquierda (2 px: tones[0], tones[1]),
	canto oscuro abajo y a la derecha (tones[3]) y cara en tones[2]."""
	def inside(p):
		return p in mask
	for (x, y) in mask:
		n = [(x + dx, y + dy) in mask for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
		if not all(n):
			ch = 'O'
		else:
			up1 = (x, y - 2) not in mask or (x - 2, y) not in mask or (x - 2, y - 2) not in mask
			dn1 = (x, y + 2) not in mask or (x + 2, y) not in mask or (x + 2, y + 2) not in mask
			up2 = (x, y - 3) not in mask or (x - 3, y) not in mask
			if up1 and not dn1:
				ch = tones[0]
			elif dn1 and not up1:
				ch = tones[3]
			elif up1 and dn1:
				ch = tones[1]
			elif up2:
				ch = tones[1]
			else:
				ch = tones[2]
		g.put(x, y, ch)


def barrels(g: Grid, spin: float, top: int, bottom: int, left: int = 10, right: int = 21, hot: int = 0) -> None:
	"""Haz de seis tubos de top (bocas) a bottom. hot: filas de debajo de la boca al rojo."""
	hot_map = {'4': 'w', '3': 'c', '2': 'b', '1': 'a'}
	warm_map = {'4': 'c', '3': 'b', '2': 'a', '1': '1'}
	g.put(left, top - 1, 'O' * (right - left + 1))
	for y in range(top, bottom + 1):
		tube_row(g, y, spin, y == top, left, right, 6, 0.3)
		k = y - top
		if hot and k <= hot:
			m = hot_map if k < hot - 1 else warm_map
			for x in range(left + 1, right):
				ch = g.get(x, y)
				if y == top:
					if ch == '1':
						g.put(x, y, 'b')
				elif ch in m:
					g.put(x, y, m[ch])


# ------------------------------------------------------------------ A: Núcleo
def a_base() -> Grid:
	g = base_pesada()
	plate_ring(g)
	return g


def a_cannon(frame: int) -> Grid:
	g = Grid()
	spin = frame / 4.0
	# Mejillas a los lados del cuerpo con dos rejillas
	for side in (0, 1):
		m = {(x, y) for (x, y) in octo(3, 13, 10, 25, 2)}
		if side:
			m = {(31 - x, y) for (x, y) in m}
		shade(g, m, '43221' if not side else '32211')
		for y in (17, 19, 21):
			g.put(5 if not side else 24, y, 'OOO')
	# Cuerpo octogonal y la ventana redonda del rotor al rojo
	shade(g, octo(7, 11, 24, 27, 4), '43221')
	ring(g, 16, 19.5, 4.5, 6.6, '4321')
	glow_disc(g, 16, 19.5, 4.5, spin)
	# Haz de tubos con collarín en la boca y abrazadera
	barrels(g, spin, 1, 11)
	shade(g, set((x, y) for x in range(9, 23) for y in range(3, 7)), '43221')
	g.put(11, 4, 'zabbbbbbaz')
	g.put(11, 5, 'OOOOOOOOOO')
	close_outline(g)
	return g


# ------------------------------------------------------------------ B: Al rojo
def b_base() -> Grid:
	g = base_pesada()
	plate_ring(g)
	return g


def b_cannon(frame: int) -> Grid:
	g = Grid()
	spin = frame / 4.0
	# Placas de blindaje en ángulo a los lados, con una rejilla de calor al rojo
	for side in (0, 1):
		m = set()
		for y in range(12, 27):
			w = min(7, (y - 10))
			for i in range(w):
				m.add((9 - i, y))
		m = {(x, y) for (x, y) in m if not (y > 24 and x < 3 + (y - 24))}
		if side:
			m = {(31 - x, y) for (x, y) in m}
		shade(g, m, '43221' if not side else '32211')
		xs = (5, 6) if not side else (25, 26)
		for y in range(17, 24):
			g.put(xs[0] - (0 if not side else 0), y, 'O' if y % 2 == 0 else 'b')
			g.put(xs[1], y, 'O' if y % 2 == 0 else ('c' if not side else 'a'))
		g.put(xs[0], 16, 'OO')
		g.put(xs[0], 24, 'OO')
	# Cuerpo alto con la recámara y una ranura que brilla
	shade(g, octo(9, 11, 22, 28, 2), '43221')
	g.tpl(13, 13, [
		"OOOOOO",
		"OzaaaO",
		"OabbaO",
		"ObccbO",
		"ObcwbO",
		"ObccbO",
		"OabbaO",
		"OabbaO",
		"OzaaaO",
		"OOOOOO",
	])
	g.put(11, 25, 'OOOOOOOOOO')
	# Tubos largos con las bocas al rojo
	barrels(g, spin, 1, 11, hot=4)
	shade(g, set((x, y) for x in range(9, 23) for y in range(6, 9)), '43221')
	close_outline(g)
	return g


# ------------------------------------------------------------------ C: Tambor
def c_base() -> Grid:
	g = base_pesada()
	plate_ring(g)
	return g


def c_cannon(frame: int) -> Grid:
	g = Grid()
	spin = frame / 4.0
	cx, cy, r = 16, 20, 9.4
	# Tambor de munición: disco con volumen, ranura con las balas al rojo que giran y tapa central
	for y in range(32):
		for x in range(32):
			dx, dy = x + 0.5 - cx, y + 0.5 - cy
			d = math.hypot(dx, dy)
			if d > r:
				continue
			if d > r - 1:
				g.put(x, y, 'O')
				continue
			l = -(dx * 0.6 + dy * 0.8) / r
			if d > r - 2.2:
				g.put(x, y, '4' if l > 0.35 else '3' if l > -0.1 else '2' if l > -0.5 else '1')
			elif d > r - 4.2:
				a = math.atan2(dy, dx)
				seg = ((a / TAU) * 12 - spin) % 1.0
				if d > r - 2.6 or d < r - 3.8:
					g.put(x, y, 'O')
				else:
					g.put(x, y, ('c' if l > 0 else 'b') if seg < 0.6 else 'z')
			else:
				g.put(x, y, '3' if l > 0.25 else '2' if l > -0.25 else '1')
	g.tpl(12, 16, [
		"..OOOO..",
		".O4443O.",
		"O444332O",
		"O443322O",
		"O433221O",
		"O332211O",
		".O2211O.",
		"..OOOO..",
	])
	# Recámara sobre el tambor y haz de tubos
	shade(g, octo(9, 7, 22, 13, 2), '43221')
	g.put(12, 9, 'zabbaz'[:0] + 'OzabbazO'[:0])
	g.put(11, 9, 'OOOOOOOOOO')
	g.put(11, 10, 'OabbbbbbaO')
	g.put(11, 11, 'OOOOOOOOOO')
	barrels(g, spin, 1, 7, 10, 21)
	shade(g, set((x, y) for x in range(9, 23) for y in range(2, 5)), '43221')
	close_outline(g)
	return g


SKETCHES = [('A', 'Núcleo', a_base, a_cannon), ('B', 'Al rojo', b_base, b_cannon), ('C', 'Tambor', c_base, c_cannon)]

if __name__ == '__main__':
	sc = 10
	tiles = []
	for _, _, fb, fc in SKETCHES:
		b = fb().image()
		cs = [fc(f).image() for f in range(4)]
		full = b.copy()
		full.alpha_composite(cs[0])
		tiles += [full, cs[0], cs[1], cs[2]]
	im = Image.new('RGBA', (4 * (32 * sc + 6), len(SKETCHES) * (32 * sc + 6)), (20, 18, 40, 255))
	for i, t in enumerate(tiles):
		im.alpha_composite(t.resize((32 * sc, 32 * sc), Image.NEAREST), ((i % 4) * (32 * sc + 6), (i // 4) * (32 * sc + 6)))
	im.save('draft.png')
