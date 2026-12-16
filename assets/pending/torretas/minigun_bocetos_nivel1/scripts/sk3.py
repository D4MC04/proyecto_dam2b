"""Tercera ronda: concepto "guitarra" (cuello largo con el haz de tubos y tres aros, cuerpo ancho en
arco detrás), en el rojo de la pesada. Dos bocetos."""
import math
from PIL import Image
from sk2 import Grid, tube_row, close_outline, base_pesada, plate_ring, shade, octo, TAU

CX = 15.5


def in_circle(x: int, y: int, cx: float, cy: float, r: float) -> bool:
	return (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r


def neck(g: Grid, spin: float, top: int, bottom: int, left: int = 11, right: int = 20) -> None:
	"""Haz de seis tubos de grosor medio (8 px por dentro), con fila de contorno sobre las bocas."""
	g.put(left, top - 1, 'O' * (right - left + 1))
	for y in range(top, bottom + 1):
		tube_row(g, y, spin, y == top, left, right, 6, 0.3)


def band(g: Grid, y: int, left: int = 10, right: int = 21, mid: str = '') -> None:
	"""Aro de 2 filas que abraza el haz, 1 px más ancho a cada lado: luz arriba, sombra abajo.
	mid: tramo central opcional (luz roja) en la fila de arriba."""
	g.put(left, y, 'O43333333' + '21O')
	g.put(left, y + 1, 'O2111111111O')
	if mid:
		g.put(left + (12 - len(mid)) // 2, y, mid)


def chase(frame: int, i: int) -> str:
	"""Luz de un tramo de una tira que se enciende en cadena con el giro (4 frames)."""
	k = (i - frame) % 4
	return 'c' if k == 0 else 'b' if k in (1, 3) else 'a'


def neck_full(g: Grid, spin: float, frame: int) -> None:
	"""Cuello: bocas en la fila 1, aro de boca, dos aros más (el de abajo con luz roja) y tubos entre ellos."""
	neck(g, spin, 1, 14)
	band(g, 2)
	band(g, 7)
	band(g, 11, mid='zabbaz')


# ------------------------------------------------------------------ 1: Media luna
def m_cannon(frame: int) -> Grid:
	g = Grid()
	spin = frame / 4.0
	# Caja de munición detrás, bajo el arco, con tapa y cierre
	shade(g, octo(10, 21, 21, 28, 1), '43221')
	g.put(11, 25, 'OOOOOOOOOO')
	g.put(14, 26, 'OabO')
	# Cuerpo en media luna: dentro del círculo grande y fuera del pequeño de debajo
	ca, ra = 31.0, 15.0
	cb, rb = 35.0, 9.6
	mask = set()
	for y in range(12, 28):
		for x in range(1, 31):
			if in_circle(x, y, CX, ca, ra) and not in_circle(x, y, CX, cb, rb):
				mask.add((x, y))
	shade(g, mask, '43221')
	# Ranura curva con la luz roja, en tramos que se encienden en cadena al girar
	for (x, y) in mask:
		d = math.hypot(x + 0.5 - CX, y + 0.5 - ca)
		a = math.atan2(y + 0.5 - ca, x + 0.5 - CX)
		if ra - 5.4 <= d <= ra - 2.0 and -2.62 < a < -0.52:
			if d < ra - 4.4 or d > ra - 2.9 or a < -2.5 or a > -0.64:
				g.put(x, y, 'O')
			else:
				seg = int((a + 2.62) / (2.1 / 8))
				g.put(x, y, chase(frame, seg))
	# Bidones en las puntas de las alas
	for x0 in (1, 26):
		g.tpl(x0, 22, [
			".OOO.",
			"O443O",
			"O4b2O",
			"O321O",
			".OOO.",
		])
	# Motor en la base del cuello, con rejillas de ventilación a los lados
	shade(g, octo(9, 12, 22, 19, 2), '43221')
	for x in (11, 13, 18, 20):
		g.put(x, 15, 'O')
		g.put(x, 16, 'O')
	neck_full(g, spin, frame)
	close_outline(g)
	return g


# ------------------------------------------------------------------ 2: Alas
def w_cannon(frame: int) -> Grid:
	g = Grid()
	spin = frame / 4.0
	# Dos capas de blindaje en cuña (pendiente 1:2): la de abajo, más ancha y oscura; la de arriba, clara
	low = set()
	for y in range(14, 28):
		for x in range(2, 30):
			dx = abs(x + 0.5 - CX)
			if y >= 14 + dx // 2 and y <= 23 + dx // 3 and dx < 14:
				low.add((x, y))
	shade(g, low, '32211')
	high = set()
	for y in range(12, 26):
		for x in range(4, 28):
			dx = abs(x + 0.5 - CX)
			if y >= 12 + dx // 2 and y <= 19 + dx // 3 and dx < 11:
				high.add((x, y))
	shade(g, high, '43221')
	# Tira de luz roja seguida en la capa de abajo, justo bajo la de arriba, en cadena con el giro
	for x in range(2, 30):
		dx = abs(x + 0.5 - CX)
		if dx < 5:
			continue
		y = 19 + int(dx) // 3 + 1 if dx < 11 else 14 + int(dx) // 2 + 1
		if (x, y) in low and g.get(x, y) != 'O':
			g.put(x, y, chase(frame, int(dx) // 3))
	# Escapes al rojo detrás
	for x0 in (8, 20):
		g.put(x0, 24, 'OOOO')
		g.put(x0, 25, 'OabO' if x0 < 16 else 'ObaO')
		g.put(x0, 26, 'OOOO')
	# Espina central (motor) con ventana redonda del rotor
	shade(g, octo(11, 12, 20, 24, 2), '43221')
	for y in range(15, 22):
		for x in range(12, 20):
			d = math.hypot(x + 0.5 - 16, y + 0.5 - 18.5)
			if d < 3.3:
				if d > 2.5:
					g.put(x, y, 'O')
				else:
					a = math.atan2(y + 0.5 - 18.5, x + 0.5 - 16)
					blade = ((a / TAU) * 3 - frame / 4.0) % 1.0
					g.put(x, y, 'w' if d < 0.8 else ('b' if blade < 0.5 else 'a'))
	neck_full(g, spin, frame)
	close_outline(g)
	return g


def base() -> Grid:
	g = base_pesada()
	plate_ring(g)
	return g


SKETCHES = [('1', 'Media luna', base, m_cannon), ('2', 'Alas', base, w_cannon)]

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
	im.save('draft3.png')
