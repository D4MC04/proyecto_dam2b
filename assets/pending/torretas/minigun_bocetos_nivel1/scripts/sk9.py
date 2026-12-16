"""Novena ronda: Recámara con la punta de la luz limpia y dos placas sencillas en la línea de las torretas
acabadas (placa elevada, nada de pozo), simétricas."""
import sys
from PIL import Image
sys.path.insert(0, 'C:/Users/David/Documents/Astro Artillery/.claude/worktrees/admiring-panini-2c35c1/scripts/tools')
import make_cannon_turrets as mct
from sk2 import Grid, PAL as MY_PAL
import sk8

# Rojo de la Minigun en la paleta del generador del cañón: oscuro, medio, claro
mct.PAL.update({'x': '961432', 'y': 'ff3c5a', 'z': 'ffaabe'})
mct.PLATE_RAMP[9] = 'xyz'
TO_MINE = {'#': 'O', 'a': '1', 'c': '2', 'b': '3', 'x': 'a', 'y': 'b', 'z': 'c'}


def from_mct(gm) -> Grid:
	g = Grid()
	for y in range(32):
		for x in range(32):
			ch = gm.rows[y][x]
			if ch != ' ':
				g.rows[y][x] = TO_MINE.get(ch, ch)
	return g


def cannon(frame: int) -> Grid:
	g = sk8.cannon(frame)
	# Punta de la luz cerrada en plano: la última columna (5 y 26) es contorno entero, sin píxel que
	# sobresalga, y la tapa de antes (columnas 4 y 27) vuelve a ser metal del ala
	y = sk8.C_SLOT[5]
	for x, metal in ((5, None), (26, None)):
		for k in range(1, 4):
			g.put(x, y + k, 'O')
	for x in (4, 27):
		for k in range(5):
			g.put(x, y + k, '3' if x == 4 else '2')
	# Sin la junta vieja de la punta del ala
	g.put(3, 21, '3')
	g.put(28, 21, '2')
	return g


def plate_a() -> Grid:
	"""A: la placa de la familia del cañón (octógono de metal y placa elevada con bisel) con sus luces en
	rojo: un faro en cada esquina siguiendo el chaflán y una franja en el centro de cada lado."""
	return from_mct(mct.plate(9))


def plate_b() -> Grid:
	"""B: octógono de metal con cuatro tacos en las esquinas (como el Lanzacohetes), placa elevada sin
	luces en el centro y una luz roja de 4 px en el centro de cada lado del octógono."""
	gm = mct.plate(9)
	# quitar las luces de la placa elevada
	for y in range(32):
		for x in range(32):
			if gm.rows[y][x] in 'xyz':
				gm.rows[y][x] = 'c'
	g = from_mct(gm)
	# Tacos en las cuatro esquinas, dentro del anillo de fuera, sobre su cara en diagonal: una losa
	# a lo largo del chaflán (12 <= x + y <= 15, |x - y| <= 3), con contorno, canto claro y sombra
	slab = {(x, y) for x in range(16) for y in range(16) if 12 <= x + y <= 15 and abs(x - y) <= 3}
	for sx in (0, 1):
		for sy in (0, 1):
			for (x, y) in slab:
				edge = not all((x + dx, y + dy) in slab for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
				if edge:
					ch = 'O'
				elif x + y == 13:
					ch = '4' if not (sx and sy) else '3'
				else:
					ch = '3' if not (sx or sy) else '2' if not (sx and sy) else '1'
				g.rows[y if sy == 0 else 31 - y][x if sx == 0 else 31 - x] = ch
	# Luces rojas en el centro de cada lado del octógono de fuera
	g.put(14, 2, 'abba')
	g.put(14, 29, 'abba')
	for k, ch in enumerate('abba'):
		g.rows[14 + k][2] = ch
		g.rows[14 + k][29] = ch
	return g


SKETCHES = [('A', 'Placa elevada', plate_a, cannon), ('B', 'Tacos', plate_b, cannon)]

if __name__ == '__main__':
	sc = 10
	tiles = []
	for _, _, fb, fc in SKETCHES:
		b = fb().image()
		t = b.copy()
		t.alpha_composite(fc(0).image())
		tiles += [t, b]
	im = Image.new('RGBA', (4 * (32 * sc + 6), 32 * sc), (20, 18, 40, 255))
	for i, t in enumerate(tiles):
		im.alpha_composite(t.resize((32 * sc, 32 * sc), Image.NEAREST), (i * (32 * sc + 6), 0))
	im.save('draft9.png')
	g = cannon(0)
	for y in range(15, 26):
		print('%2d ' % y + ''.join(g.rows[y]))
