"""Sexta ronda: Media luna con campana (el cuello se abre en curva hacia el arco, una sola pieza) y
placa más decorada."""
from PIL import Image
from sk2 import Grid, tube_row, close_outline, octo
from sk5 import mirror, fill_body, light_slot, OCT, inset, side_light

# Silueta de una pieza (mitad izquierda): campana bajo el cuello (columnas 10-15 desde la fila 10) que
# se abre en curva hacia los hombros y las alas
B_TOP = {15: 10, 14: 10, 13: 10, 12: 10, 11: 10, 10: 10, 9: 12, 8: 13, 7: 13, 6: 14, 5: 14, 4: 15, 3: 16, 2: 17}
B_BOT = {15: 21, 14: 21, 13: 21, 12: 22, 11: 22, 10: 23, 9: 23, 8: 24, 7: 24, 6: 25, 5: 25, 4: 25, 3: 24, 2: 23}
B_SLOT = {15: 15, 14: 15, 13: 15, 12: 15, 11: 15, 10: 16, 9: 16, 8: 17, 7: 17, 6: 18, 5: 19}


def neck(g: Grid, spin: float) -> None:
	"""Tubos (columnas 11-20) de la fila 1 a la 10; aro de boca, aro de en medio y el aro rojo de la
	boca de la campana."""
	g.put(11, 0, 'O' * 10)
	for y in range(1, 11):
		tube_row(g, y, spin, y == 1, 11, 20, 6, 0.3)
	g.put(10, 2, 'O433333332' + '1O')
	g.put(10, 3, 'O2111111111O')
	g.put(10, 5, 'O433333332' + '1O')
	g.put(10, 6, 'O2111111111O')
	g.put(10, 8, 'O4' + '3' + 'zbbz'.replace('z', 'a') + '3' + '321O'[:2] + 'O')
	g.put(10, 8, 'O43abbbba21O')
	g.put(10, 9, 'O2111111111O')


def cannon(frame: int) -> Grid:
	g = Grid()
	fill_body(g, B_TOP, B_BOT, 2)
	# El borde de la campana sigue con el bisel: en sus costados (columna 10) la luz baja por el lado
	for y in range(11, 13):
		g.put(11, y, '4')
		g.put(12, y, '3')
	light_slot(g, B_SLOT, frame, 4)
	g.put(3, 20, 'OO')
	g.put(4, 21, 'O')
	mirror(g)
	neck(g, frame / 4.0)
	close_outline(g)
	return g


def plate() -> Grid:
	"""Marco de una pieza con un canal de luz roja en ocho tramos, cubierta de cuatro paneles con bisel
	y una rejilla en diagonal cada uno, y cubo central con cuatro tornillos."""
	g = Grid()
	for (x, y) in OCT:
		i = inset(x, y)
		s = side_light(x, y)
		if i == 0:
			ch = 'O'
		elif i == 1:
			ch = '4' if s > 0 else '3' if s == 0 else '2'
		elif i == 2:
			ch = '3' if s > 0 else '2' if s == 0 else '1'
		elif i == 3:
			ch = 'c' if s > 0 else 'b' if s == 0 else 'a'
		elif i == 4:
			ch = 'O'
		else:
			ch = '2' if s >= 0 else '1'
		g.put(x, y, ch)
	# Juntas en cruz que parten la cubierta en cuatro paneles; cada panel con bisel claro arriba a la izquierda
	for k in range(5, 27):
		if inset(15, k) >= 5:
			g.put(15, k, 'O')
		if inset(k, 15) >= 5:
			g.put(k, 15, 'O')
	for (x, y) in OCT:
		if inset(x, y) >= 5 and g.get(x, y) not in 'O':
			lit_edge = g.get(x - 1, y) == 'O' or g.get(x, y - 1) == 'O'
			dark_edge = g.get(x + 1, y) == 'O' or g.get(x, y + 1) == 'O'
			if lit_edge and not dark_edge:
				g.put(x, y, '3' if side_light(x, y) >= 0 else '2')
	# Rejilla de tres ranuras en diagonal en cada panel, paralelas a la cara en 45° del marco
	for sx in (0, 1):
		for sy in (0, 1):
			for k in range(3):
				for j in range(3):
					x, y = 7 + k + j, 10 + k - j
					g.put(x if sx == 0 else 31 - x, y if sy == 0 else 31 - y, 'O')
	# Cubo central octogonal con cuatro tornillos
	hub = octo(11, 11, 20, 20, 3)
	for (x, y) in hub:
		e = not all((x + dx, y + dy) in hub for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
		g.put(x, y, 'O' if e else ('3' if x + y < 29 else '2' if x + y < 34 else '1'))
	for (x, y) in ((13, 13), (18, 13), (13, 18), (18, 18)):
		g.put(x, y, 'O')
	return g


SKETCHES = [('1', 'Media luna', plate, cannon)]
DESC = 'campana que une cuello y arco; placa con canal rojo'

if __name__ == '__main__':
	sc = 10
	b = plate().image()
	c = cannon(0).image()
	full = b.copy()
	full.alpha_composite(c)
	im = Image.new('RGBA', (3 * (32 * sc + 6), 32 * sc), (20, 18, 40, 255))
	for i, t in enumerate([full, b, c]):
		im.alpha_composite(t.resize((32 * sc, 32 * sc), Image.NEAREST), (i * (32 * sc + 6), 0))
	im.save('draft6.png')
