"""Quinta ronda: Media luna con el arco y su luz como reclamo, cuello que nace del arco y placa propia.
Curvas por tablas de bordes (escalones regulares), sin círculos calculados. Dos bocetos."""
from PIL import Image
from sk2 import Grid, tube_row, close_outline, octo

# Tonos del lado derecho (la luz viene de arriba a la izquierda); el rojo emite y no se oscurece
RIGHT = {'4': '3', '3': '2', 'w': 'c'}


def mirror(g: Grid) -> None:
	"""Copia la mitad izquierda (columnas 0-15) a la derecha, con los tonos de sombra."""
	for y in range(32):
		for x in range(16):
			ch = g.rows[y][x]
			g.rows[y][31 - x] = RIGHT.get(ch, ch)


def mask_from(top: dict, bot: dict) -> set:
	return {(x, y) for x in top for y in range(top[x], bot[x] + 1)}


def fill_body(g: Grid, top: dict, bot: dict, edge_col: int) -> None:
	"""Cuerpo de la mitad izquierda: contorno, canto claro arriba (2 filas), cara media, fila oscura
	abajo y el lado de fuera un tono claro."""
	m = mask_from(top, bot)
	for (x, y) in m:
		if not all(((x + dx, y + dy) in m) or (x + dx >= 16) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
			g.put(x, y, 'O')
			continue
		t, b = y - top[x], bot[x] - y
		if t == 1:
			ch = '4'
		elif t == 2:
			ch = '3'
		elif b == 1:
			ch = '1'
		elif x == edge_col + 1:
			ch = '3'
		else:
			ch = '2'
		g.put(x, y, ch)


def neck(g: Grid, spin: float, collar_mid: str) -> None:
	"""Haz de seis tubos (columnas 11-20), bocas en la fila 1; aro de boca, aro de en medio y collar
	ancho en la base que se apoya en el arco."""
	g.put(11, 0, 'O' * 10)
	for y in range(1, 14):
		tube_row(g, y, spin, y == 1, 11, 20, 6, 0.3)
	for y in (2, 6):
		g.put(10, y, 'O433333332' + '1O')
		g.put(10, y + 1, 'O2111111111O')
	# Tercer aro, con la luz roja: justo encima de los hombros del arco
	g.put(10, 9, 'O4' + '3' * 2 + collar_mid + '3' + '21O')
	g.put(10, 10, 'O2111111111O')


# ------------------------------------------------------------------ 1: Media luna
# Bordes del arco (mitad izquierda): fila del contorno de arriba y de abajo por columna
M_TOP = {15: 13, 14: 13, 13: 13, 12: 13, 11: 11, 10: 11, 9: 12, 8: 13, 7: 14, 6: 15, 5: 15, 4: 16, 3: 17, 2: 18}
M_BOT = {15: 21, 14: 21, 13: 21, 12: 22, 11: 22, 10: 23, 9: 23, 8: 24, 7: 24, 6: 25, 5: 25, 4: 25, 3: 24, 2: 23}
# Ranura de luz: fila de su contorno de arriba por columna (glow en las dos siguientes, contorno debajo)
M_SLOT = {15: 15, 14: 15, 13: 15, 12: 15, 11: 15, 10: 16, 9: 16, 8: 17, 7: 17, 6: 18, 5: 19}


def light_slot(g: Grid, slot: dict, frame: int, cap: int) -> None:
	"""Ranura gruesa con la luz roja: fila de arriba clara, de abajo media; un destello blanco corre del
	centro hacia las puntas con el giro (simétrico)."""
	cols = sorted(slot)
	for x in cols:
		y = slot[x]
		g.put(x, y, 'O')
		g.put(x, y + 3, 'O')
		dist = 15 - x
		hot = (dist // 2 - frame) % 4 == 0
		g.put(x, y + 1, 'w' if hot else 'c')
		g.put(x, y + 2, 'c' if hot else 'b')
	# Tapa de la punta y uniones en los escalones
	y = slot[min(cols)]
	for k in range(4):
		g.put(cap, y + k, 'O')
	for x in cols:
		if x - 1 in slot and slot[x - 1] != slot[x]:
			for k in range(slot[x], slot[x - 1] + 1):
				pass


def m_cannon(frame: int) -> Grid:
	g = Grid()
	fill_body(g, M_TOP, M_BOT, 2)
	light_slot(g, M_SLOT, frame, 4)
	# Puntas de las alas: tapa blindada separada por una junta
	g.put(3, 20, 'OO')
	g.put(4, 21, 'O')
	mirror(g)
	neck(g, frame / 4.0, 'zbbz')
	close_outline(g)
	return g


# ------------------------------------------------------------------ 2: Alas
# Dos alas en flecha que nacen de un cubo octogonal bajo el collar; la luz va por el canto de atrás
A_TOP = {15: 12, 14: 12, 13: 12, 12: 12, 11: 11, 10: 11, 9: 12, 8: 14, 7: 15, 6: 16, 5: 18, 4: 19, 3: 20, 2: 21}
A_BOT = {15: 22, 14: 22, 13: 22, 12: 22, 11: 22, 10: 22, 9: 22, 8: 23, 7: 24, 6: 25, 5: 26, 4: 27, 3: 27, 2: 26}


def a_cannon(frame: int) -> Grid:
	g = Grid()
	fill_body(g, A_TOP, A_BOT, 2)
	# Luz en el canto de atrás de cada ala: tira gruesa que sigue el borde de abajo
	for x in range(3, 11):
		yb = A_BOT[x]
		g.put(x, yb - 3, 'O')
		hot = ((10 - x) // 2 - frame) % 4 == 0
		g.put(x, yb - 2, 'w' if hot else 'c')
		g.put(x, yb - 1, 'c' if hot else 'b')
	g.put(11, A_BOT[11] - 3, 'O')
	for k in range(1, 3):
		g.put(11, A_BOT[11] - k, 'O')
	# Nervio del ala (junta en diagonal) y cubo central con el rotor
	for x, y in ((9, 17), (8, 18), (7, 19), (6, 20)):
		g.put(x, y, 'O')
		g.put(x + 1, y, '4')
	g.tpl(12, 14, [
		"OOOO",
		"O3Oz",
		"O3Ob",
		"O3Oc",
		"O3Ow",
		"O3Oc",
		"O3Ob",
		"O2Oz",
		"OOOO",
	])
	mirror(g)
	neck(g, frame / 4.0, 'abbaa'[:4])
	close_outline(g)
	return g


# ------------------------------------------------------------------ Placas
OCT = octo(1, 1, 30, 30, 9)


def inset(x: int, y: int) -> int:
	"""Anillo del octógono en el que cae el píxel (0 = contorno de fuera), con caras rectas y en 45°."""
	return min(x - 1, 30 - x, y - 1, 30 - y, (x + y - 11) // 1, ((30 - x) + y - 11), (x + (30 - y) - 11),
			((30 - x) + (30 - y) - 11)) if False else min(
		x - 1, 30 - x, y - 1, 30 - y, int((x + y - 11) / 1.5), int(((30 - x) + y - 11) / 1.5),
		int((x + (30 - y) - 11) / 1.5), int(((30 - x) + (30 - y) - 11) / 1.5))


def side_light(x: int, y: int) -> int:
	"""1 si la cara mira arriba o a la izquierda, -1 abajo o a la derecha, 0 en las de transición
	(cambia a mitad de las caras en diagonal de arriba a la derecha y de abajo a la izquierda)."""
	dx, dy = x - 15.5, y - 15.5
	s = -(dx + dy)
	if s > 4:
		return 1
	if s < -4:
		return -1
	return 0


def plate_1() -> Grid:
	"""Placa 1: marco de 3 px de una pieza y cubierta con cuatro paneles separados por juntas en cruz,
	cada uno con un faro rojo pequeño hacia el centro del lado; cubo central."""
	g = Grid()
	for (x, y) in OCT:
		i = inset(x, y)
		s = side_light(x, y)
		if i == 0:
			ch = 'O'
		elif i == 1:
			ch = '4' if s > 0 else '3' if s == 0 else '2'
		elif i <= 3:
			ch = '3' if s > 0 else '2' if s == 0 else '1'
		elif i == 4:
			ch = 'O'
		else:
			ch = '2' if s >= 0 else '1'
		g.put(x, y, ch)
	# Juntas en cruz que parten la cubierta en cuatro paneles, con canto claro
	for k in range(6, 26):
		if g.get(15, k) != 'O':
			g.put(15, k, 'O')
			g.put(16, k, '3' if k < 16 else '2')
		if g.get(k, 15) != 'O':
			g.put(k, 15, 'O')
			g.put(k, 16, '3' if k < 16 else '2')
	# Faros rojos empotrados en cada panel, en la diagonal (iguales en los cuatro cuartos)
	for (x, y) in ((8, 8), (20, 8), (8, 20), (20, 20)):
		lit_q = x < 16 and y < 16
		g.put(x, y, 'OOOO')
		g.put(x, y + 1, 'Ocb' + 'O' if lit_q else 'ObaO')
		g.put(x, y + 2, 'Oba' + 'O' if lit_q else 'OaaO')
		g.put(x, y + 3, 'OOOO')
	# Cubo central octogonal en relieve
	for (x, y) in octo(12, 12, 19, 19, 2):
		e = not all((x + dx, y + dy) in octo(12, 12, 19, 19, 2) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
		g.put(x, y, 'O' if e else ('3' if x + y < 31 else '1'))
	return g


def plate_2() -> Grid:
	"""Placa 2: marco de 2 px con una tira roja empotrada en el centro de cada lado y placa elevada
	octogonal partida en cuatro por juntas en diagonal, con un remache en cada esquina."""
	g = Grid()
	for (x, y) in OCT:
		i = inset(x, y)
		s = side_light(x, y)
		if i == 0:
			ch = 'O'
		elif i == 1:
			ch = '3' if s > 0 else '2' if s == 0 else '1'
		elif i == 2:
			ch = '2' if s > 0 else '1'
		elif i == 3:
			ch = 'O'
		elif i == 4:
			ch = '4' if s > 0 else '3' if s == 0 else '1'
		else:
			ch = '3' if s > 0 else '2'
		g.put(x, y, ch)
	# Anillo de giro grabado en la placa elevada: surco octogonal con su canto de luz debajo
	ring = octo(8, 8, 23, 23, 5)
	for (x, y) in ring:
		if not all((x + dx, y + dy) in ring for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
			g.put(x, y, 'O')
		elif g.get(x, y) != 'O':
			g.put(x, y, '2' if x + y < 31 else '1')
	# Remaches en las cuatro esquinas de la placa elevada
	for (x, y) in ((8, 6), (23, 6), (6, 8), (25, 8), (6, 23), (25, 23), (8, 25), (23, 25)):
		g.put(x, y, '4' if x + y < 31 else '1')
	# Tiras rojas empotradas en el centro de cada lado del marco (4 px, iguales en los cuatro lados)
	g.put(14, 1, 'OOOO')
	g.put(14, 2, 'abba')
	g.put(14, 29, 'abba')
	g.put(14, 30, 'OOOO')
	for k, ch in enumerate('abba'):
		g.put(2, 14 + k, ch)
		g.put(1, 14 + k, 'O')
		g.put(29, 14 + k, ch)
		g.put(30, 14 + k, 'O')
	return g


SKETCHES = [('1', 'Media luna', plate_1, m_cannon), ('2', 'Alas', plate_2, a_cannon)]

if __name__ == '__main__':
	sc = 10
	tiles = []
	for _, _, fb, fc in SKETCHES:
		b = fb().image()
		c = fc(0).image()
		full = b.copy()
		full.alpha_composite(c)
		tiles += [full, b, c]
	im = Image.new('RGBA', (3 * (32 * sc + 6), 2 * (32 * sc + 6)), (20, 18, 40, 255))
	for i, t in enumerate(tiles):
		im.alpha_composite(t.resize((32 * sc, 32 * sc), Image.NEAREST), ((i % 3) * (32 * sc + 6), (i // 3) * (32 * sc + 6)))
	im.save('draft5.png')
