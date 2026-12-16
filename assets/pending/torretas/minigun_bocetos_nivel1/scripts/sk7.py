"""Séptima ronda: la Media luna con balas de energía que se mueven dentro al ritmo del giro. Tres bocetos."""
import math
from PIL import Image
from sk2 import Grid, tube_row, close_outline
from sk5 import mirror, fill_body
from sk6 import B_TOP, B_BOT, B_SLOT, neck, plate

RED = {'4': 'w', '3': 'c', '2': 'b', '1': 'a'}


def slot_frame(g: Grid, cap: int = 4) -> None:
	"""Contorno de la ranura (arriba y abajo) y su tapa en la punta."""
	for x, y in B_SLOT.items():
		g.put(x, y, 'O')
		g.put(x, y + 3, 'O')
	y = B_SLOT[min(B_SLOT)]
	for k in range(4):
		g.put(cap, y + k, 'O')


def body(g: Grid) -> None:
	fill_body(g, B_TOP, B_BOT, 2)
	for y in range(11, 13):
		g.put(11, y, '4')
		g.put(12, y, '3')
	g.put(3, 20, 'OO')
	g.put(4, 21, 'O')


# ------------------------------------------------------------------ 1: Cinta
def cinta(frame: int) -> Grid:
	"""Proyectiles de 2x2 sobre fondo rojo oscuro que corren por la ranura de las puntas al centro
	(1 px por frame, uno cada 4) y suben por una ventana de la campana hacia los tubos."""
	g = Grid()
	body(g)
	slot_frame(g)
	for x, y in B_SLOT.items():
		k = (x - frame) % 4
		if k in (1, 2):
			g.put(x, y + 1, 'w' if k == 2 else 'c')
			g.put(x, y + 2, 'c' if k == 2 else 'b')
		else:
			g.put(x, y + 1, 'z')
			g.put(x, y + 2, 'z')
	# Ventana de subida en la campana (columnas 14-17, filas 10-14): los proyectiles suben hacia el cuello
	for y in range(10, 15):
		g.put(13, y, 'O')
		k = (y + frame) % 4
		g.put(14, y, ('c' if k == 1 else 'b') if k in (1, 2) else 'z')
		g.put(15, y, ('w' if k == 1 else 'c') if k in (1, 2) else 'z')
	mirror(g)
	neck(g, frame / 4.0)
	g.put(14, 9, 'zz')
	g.put(16, 9, 'zz')
	close_outline(g)
	return g


# ------------------------------------------------------------------ 2: Carrusel
def carrusel(frame: int) -> Grid:
	"""La ranura es un carrusel cerrado de proyectiles: los de arriba van hacia el centro y los de abajo
	vuelven hacia las puntas (1 px por frame, uno cada 4), como una cadena que da vueltas."""
	g = Grid()
	body(g)
	slot_frame(g)
	for x, y in B_SLOT.items():
		up = (x - frame) % 4
		down = (x + frame + 2) % 4
		g.put(x, y + 1, ('w' if up == 2 else 'c') if up in (1, 2) else 'z')
		g.put(x, y + 2, ('c' if down == 1 else 'b') if down in (1, 2) else 'z')
	# Las puntas de la ranura giran la cadena: el proyectil pasa de una fila a la otra
	y = B_SLOT[5]
	g.put(5, y + 1, 'b' if frame % 2 == 0 else 'z')
	g.put(5, y + 2, 'b' if frame % 2 == 1 else 'z')
	mirror(g)
	neck(g, frame / 4.0)
	close_outline(g)
	return g


# ------------------------------------------------------------------ 3: Recámara
def recamara(frame: int) -> Grid:
	"""Ventana en la campana con el tambor de seis recámaras cargadas, que gira a la vez que los tubos;
	la ranura del arco lleva un flujo de energía hacia el centro."""
	g = Grid()
	body(g)
	slot_frame(g)
	for x, y in B_SLOT.items():
		k = (x - frame) % 4
		g.put(x, y + 1, 'c' if k == 0 else 'b' if k in (1, 3) else 'a')
		g.put(x, y + 2, 'b' if k == 3 else 'a' if k in (0, 2) else 'b')
	mirror(g)
	neck(g, frame / 4.0)
	# Tambor (columnas 11-20, filas 10-13): mismo cilindro que los tubos, con la carga roja en cada recámara
	g.put(10, 10, 'O' * 12)
	for y in range(11, 13):
		tube_row(g, y, frame / 4.0, False, 11, 20, 8, 0.25)
		for x in range(12, 20):
			ch = g.get(x, y)
			if ch in RED:
				g.put(x, y, RED[ch] if y == 11 else {'w': 'c', 'c': 'b', 'b': 'a', 'a': 'z'}[RED[ch]])
	g.put(10, 13, 'O' * 12)
	for y in range(11, 13):
		g.put(10, y, 'O')
		g.put(21, y, 'O')
	close_outline(g)
	return g


SKETCHES = [('1', 'Cinta', plate, cinta), ('2', 'Carrusel', plate, carrusel), ('3', 'Recámara', plate, recamara)]

if __name__ == '__main__':
	sc = 8
	b = plate().image()
	im = Image.new('RGBA', (5 * (32 * sc + 6), 3 * (32 * sc + 6)), (20, 18, 40, 255))
	for r, (_, _, fb, fc) in enumerate(SKETCHES):
		tiles = []
		for f in range(4):
			c = fc(f).image()
			t = b.copy()
			t.alpha_composite(c)
			tiles.append(t)
		tiles.append(fc(0).image())
		for i, t in enumerate(tiles):
			im.alpha_composite(t.resize((32 * sc, 32 * sc), Image.NEAREST), (i * (32 * sc + 6), r * (32 * sc + 6)))
	im.save('draft7.png')
