"""Décima ronda: dos placas propias para la Minigun (no copiadas de las otras), sencillas y simétricas,
con el centro elevado. Mismo cañón que la ronda 9."""
from PIL import Image
from sk2 import Grid, octo
import sk9

N4 = ((1, 0), (-1, 0), (0, 1), (0, -1))


def layer(g: Grid, mask: set, face: str, light: str, dark: str, shadow: str = '') -> None:
	"""Pieza octogonal en relieve: contorno, canto claro arriba y a la izquierda, canto oscuro abajo y a
	la derecha (las caras en diagonal de arriba a la derecha y de abajo a la izquierda, en la cara media)
	y, si se pide, sombra de 1 px abajo y a la derecha sobre lo de debajo."""
	if shadow:
		for (x, y) in mask:
			for q in ((x + 1, y + 1), (x + 1, y), (x, y + 1)):
				if q not in mask and g.get(*q) not in '.O':
					g.put(q[0], q[1], shadow)
	for (x, y) in mask:
		if not all((x + dx, y + dy) in mask for dx, dy in N4):
			g.put(x, y, 'O')
			continue
		lit = (x - 1, y) not in mask or (x, y - 1) not in mask or (x - 2, y) not in mask and False
		up = any((x + dx, y + dy) not in mask for dx, dy in ((-1, 0), (0, -1), (-1, -1)))
		down = any((x + dx, y + dy) not in mask for dx, dy in ((1, 0), (0, 1), (1, 1)))
		if up and not down:
			ch = light
		elif down and not up:
			ch = dark
		elif up and down:
			ch = face
		else:
			ch = face
		g.put(x, y, ch)


def symmetric(g: Grid) -> bool:
	"""Comprueba que los detalles (contornos y rojos) son simétricos a izquierda y derecha y arriba y abajo."""
	for y in range(32):
		for x in range(32):
			a = g.rows[y][x] in 'Oabcw'
			if a != (g.rows[y][31 - x] in 'Oabcw') or a != (g.rows[31 - y][x] in 'Oabcw'):
				return False
	return True


OUT = octo(1, 1, 30, 30, 9)


def bolt(g: Grid, x: int, y: int) -> None:
	"""Tornillo de 2x2: luz arriba a la izquierda, sombra abajo a la derecha."""
	g.put(x, y, '43')
	g.put(x, y + 1, '31')


def plate_arcos() -> Grid:
	"""Arcos: octógono de metal y placa elevada; en cada esquina, en el anillo de fuera, una barra de luz
	roja en 45° paralela al chaflán con las puntas redondeadas, y un tornillo en el centro de cada lado
	del borde de la placa elevada."""
	g = Grid()
	layer(g, OUT, '2', '3', '1')
	layer(g, octo(5, 5, 26, 26, 8), '2', '4', '1', shadow='1')
	# Barra de luz de cada esquina: dos diagonales de luz (x + y = 14 clara y 15 media) de |x - y| <= 5,
	# cerrada por un contorno que la rodea entera (también en las puntas)
	bar = {(x, y) for x in range(16) for y in range(16) if x + y in (14, 15) and abs(x - y) <= 4}
	ring = set()
	for (x, y) in bar:
		for ox, oy in N4:
			q = (x + ox, y + oy)
			if q not in bar:
				ring.add(q)
	# Puntas: cerrar en diagonal para que el contorno rodee la barra también por los lados cortos
	for (x, y) in list(bar):
		if abs(x - y) >= 3:
			for ox, oy in ((1, -1), (-1, 1)):
				q = (x + ox, y + oy)
				if q not in bar and abs(q[0] - q[1]) > abs(x - y):
					ring.add(q)
	for sx in (0, 1):
		for sy in (0, 1):
			def P(x, y, ch):
				g.put(x if sx == 0 else 31 - x, y if sy == 0 else 31 - y, ch)
			for (x, y) in ring:
				P(x, y, 'O')
			for (x, y) in bar:
				P(x, y, 'c' if x + y == 14 else 'b')
	for (x, y) in ((15, 7), (15, 23), (7, 15), (23, 15)):
		bolt(g, x, y)
	return g


def plate_corona() -> Grid:
	"""Corona: octógono de metal y placa elevada como un rodamiento, con una muesca en cada una de sus
	ocho esquinas y la luz roja asomando por ellas."""
	g = Grid()
	layer(g, OUT, '2', '3', '1')
	inner = octo(5, 5, 26, 26, 7)
	layer(g, inner, '2', '4', '1', shadow='1')
	# Muescas: en cada vértice del octógono de dentro, un hueco de 2 px con la luz dentro
	verts = [(12, 5), (19, 5), (5, 12), (26, 12), (5, 19), (26, 19), (12, 26), (19, 26)]
	for (vx, vy) in verts:
		# hueco de 2x2 hacia dentro de la placa, en el lado recto que toca el vértice
		dx = 0 if vy in (5, 26) else (1 if vx == 5 else -1)
		dy = 0 if vx in (5, 26) else (1 if vy == 5 else -1)
		cells = [(vx, vy), (vx + dx, vy + dy)]
		side = [(vx + (1 if vx < 16 else -1) * (dy != 0), vy + (1 if vy < 16 else -1) * (dx != 0))]
		for (x, y) in cells:
			g.put(x, y, 'b' if (x + y) < 31 else 'a')
		for (x, y) in cells:
			for ox, oy in N4:
				q = (x + ox, y + oy)
				if q not in cells and q in inner and g.get(*q) not in 'O':
					g.put(q[0], q[1], 'O')
	return g


SKETCHES = [('A', 'Arcos', plate_arcos, sk9.cannon), ('B', 'Corona', plate_corona, sk9.cannon)]

if __name__ == '__main__':
	sc = 10
	tiles = []
	for _, name, fb, fc in SKETCHES:
		b = fb()
		print(name, 'simétrica:', symmetric(b))
		bi = b.image()
		t = bi.copy()
		t.alpha_composite(fc(0).image())
		tiles += [t, bi]
	im = Image.new('RGBA', (4 * (32 * sc + 6), 32 * sc), (20, 18, 40, 255))
	for i, t in enumerate(tiles):
		im.alpha_composite(t.resize((32 * sc, 32 * sc), Image.NEAREST), (i * (32 * sc + 6), 0))
	im.save('draft10.png')
