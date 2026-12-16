"""Octava ronda: la Recámara ajustada. Sin la franja de la campana; arco de luz de 3 filas con la bala
centrada; cuerpo más bajo de metal y cuello más largo."""
from PIL import Image
from sk2 import Grid, tube_row, close_outline
from sk5 import fill_body
from sk6 import plate

# Cuerpo una fila más abajo que en la ronda 7 y con una fila menos de metal; ranura de 3 filas de luz
# La media luna de la ronda 7 (mismos escalones en los tres bordes), bajada una fila entera
from sk6 import B_TOP, B_BOT, B_SLOT
C_TOP = {x: y + 1 for x, y in B_TOP.items()}
C_BOT = {x: y + 1 for x, y in B_BOT.items()}
# Fila del contorno de arriba de la ranura; la luz va en las tres siguientes y el contorno de abajo en la cuarta
# La ranura crece una fila hacia arriba (gana luz y quita metal): su contorno de arriba se queda donde estaba
C_SLOT = dict(B_SLOT)
RIGHT = {'4': '3', '3': '2'}


def mirror(g: Grid) -> None:
	"""Copia la mitad izquierda a la derecha con los tonos de sombra del metal (la luz roja no cambia)."""
	for y in range(32):
		for x in range(16):
			ch = g.rows[y][x]
			g.rows[y][31 - x] = RIGHT.get(ch, ch)


def neck(g: Grid, spin: float) -> None:
	"""Tubos (columnas 11-20) de la fila 1 a la 12: aro de boca, aro de en medio y el aro rojo de la
	boca de la campana."""
	g.put(11, 0, 'O' * 10)
	for y in range(1, 12):
		tube_row(g, y, spin, y == 1, 11, 20, 6, 0.3)
	g.put(10, 2, 'O4333333321O')
	g.put(10, 3, 'O2111111111O')
	g.put(10, 5, 'O4333333321O')
	g.put(10, 6, 'O2111111111O')
	g.put(10, 9, 'O43abbbba21O')
	g.put(10, 10, 'O2111111111O')


def cannon(frame: int) -> Grid:
	g = Grid()
	fill_body(g, C_TOP, C_BOT, 2)
	# Costado de la campana: la luz baja por su lado
	g.put(11, 12, '4')
	g.put(11, 13, '3')
	# Ranura: tres filas de luz; las balas (punto blanco en la fila del medio, con halo arriba y abajo y
	# estela detrás) corren de las puntas al centro, 1 px por frame, una cada 4
	for x, y in C_SLOT.items():
		g.put(x, y, 'O')
		g.put(x, y + 4, 'O')
		k = (x - frame) % 4
		if k == 0:
			col = ('c', 'w', 'c')
		elif k == 3:
			col = ('b', 'c', 'b')
		else:
			col = ('a', 'b', 'a')
		for i, ch in enumerate(col):
			g.put(x, y + 1 + i, ch)
	for k in range(5):
		g.put(4, C_SLOT[5] + k, 'O')
	# Junta de la tapa de la punta del ala
	g.put(3, 21, 'OO')
	g.put(4, 22, 'O')
	mirror(g)
	neck(g, frame / 4.0)
	close_outline(g)
	return g


SKETCHES = [('3', 'Recámara', plate, cannon)]

if __name__ == '__main__':
	sc = 10
	b = plate().image()
	tiles = []
	for f in (0, 1):
		t = b.copy()
		t.alpha_composite(cannon(f).image())
		tiles.append(t)
	tiles.append(cannon(0).image())
	im = Image.new('RGBA', (3 * (32 * sc + 6), 32 * sc), (20, 18, 40, 255))
	for i, t in enumerate(tiles):
		im.alpha_composite(t.resize((32 * sc, 32 * sc), Image.NEAREST), (i * (32 * sc + 6), 0))
	im.save('draft8.png')
