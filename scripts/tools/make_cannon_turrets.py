"""Genera los sprites de la familia del cañón: Cañón de plasma (nivel 1, dos cañones en cian), Cañón
doble (nivel 2, tres lanzas en verde) y Lanza dorada (nivel 3, de momento las tres lanzas en oro),
sus animaciones de disparo, la bala de plasma y las animaciones de mejora del nivel 1 al 2 y del 2
al 3 (en dos capas: placa y cañón, que en el juego gira).

Uso (desde la raíz del proyecto):
	python scripts/tools/make_cannon_turrets.py              # escribe assets y resources
	python scripts/tools/make_cannon_turrets.py --preview D  # solo láminas y GIF ampliados en D

Los tres niveles comparten la misma placa (la octogonal de metal y, encima, una placa elevada con
luces del color del nivel) y el mismo chasis: un bloque central de 10 px
(columnas 11-20) con una lente, y una cápsula a cada lado. Lo que crece de nivel a nivel son las
cápsulas, los cañones (2 y 3) y el detalle. Los dibujos se hacen con sus colores de origen (twin()
en verde, lances() en oro) y cada nivel los recolorea a su paleta. Las piezas se pintan con plantillas de texto (un
carácter por píxel) o con rectángulos que se sombrean solos (contorno, bisel claro arriba y a la
izquierda y cara oscura abajo). Los detalles son simétricos a izquierda y derecha y, en la placa, en
los cuatro cuartos. Todo lo que va sobre la placa se dibuja aquí con el chasis en las filas 12-23 y
luego sube LIFT px (ver lift()).
"""
import math
import os
import random
import sys
from PIL import Image

T = 'assets/sprites/turrets/'
SF = 'resources/sprite_frames/'

PAL = {
	'#': '0c0e16', 'a': '343a4a', 'c': '606a7c', 'b': '96a2b6',
	# Cian del Cañón de plasma, de oscuro a claro
	'0': '0e3a4c', '1': '1c7496', '2': '40e0f0', '3': 'befaff',
	# Verde del Cañón doble
	'j': '0e3a24', 'g': '1c7440', 'h': '3cb860', 'v': '7ee89a', 'i': 'c4f5d0',
	# Oro de la Lanza dorada
	'o': '4a3210', 'k': '96641e', 'l': 'ecb23c', 'm': 'ffe082', 'n': 'fff8e6', 'p': 'ffffff',
}
# Verde -> oro (luces de la placa y lente al mejorar al nivel 3)
GREEN_TO_GOLD = {'j': 'o', 'g': 'k', 'h': 'l', 'v': 'm', 'i': 'n'}
# Verde -> cian: los dos cañones (twin()) se dibujan en verde y el nivel 1 los pasa a cian
GREEN_TO_CYAN = {'j': '0', 'g': '1', 'h': '2', 'v': '3', 'i': '3'}
# Oro -> verde: las tres lanzas (lances()) se dibujan en oro y el nivel 2 las pasa a verde
GOLD_TO_GREEN = {'o': 'j', 'k': 'g', 'l': 'h', 'm': 'v', 'n': 'i', 'p': 'i'}
# Rampa del fogonazo de cada nivel: oscuro, medio, claro, blanco
FLASH = {1: '1233', 2: 'ghvi', 3: 'klmn'}

# Placa de fuera, igual en los tres niveles: metal con luz arriba a la izquierda. El hueco del centro
# lo tapa la placa elevada (ver plate()).
BASE = [
	'                                ',
	'          ############          ',
	'         #aaaaaaaaaaaa#         ',
	'        #aabbbbbbbbbcaa#        ',
	'       #aabbbbbbbbbcccaa#       ',
	'      #aabbbbbbbbbcccccaa#      ',
	'     #aabbbbbbbbbcccccccaa#     ',
	'    #aabbbbb########cccccaa#    ',
	'   #aabbbbb##aaaaaa##cccccaa#   ',
	'  #aabbbb##aaaaaaaaaa##ccccaa#  ',
	' #aabbbbb#aaaaaaaaaaaa#cccccaa# ',
	' #abbbbb#aaaaaaaaaaaaaa#ccccca# ',
	' #abbbb##aaaaaaaaaaaaaa##cccca# ',
	' #abbbb#aaaaaaaaaaaaaaaa#cccca# ',
	' #abbbb#aaaaaaaaaaaaaaaa#cccaa# ',
	' #abbbb#aaaaaaaaaaaaaaaa#ccaaa# ',
	' #abbbb#aaaaaaaaaaaaaaaa#caaaa# ',
	' #abbbc#aaaaaaaaaaaaaaaa#aaaaa# ',
	' #abbcc#aaaaaaaaaaaaaaaa#aaaaa# ',
	' #abccc##aaaaaaaaaaaaaa##aaaaa# ',
	' #accccc#aaaaaaaaaaaaaa#aaaaaa# ',
	' #aaccccc#aaaaaaaaaaaa#aaaaaaa# ',
	'  #aacccc##aaaaaaaaaa##aaaaaa#  ',
	'   #aaccccc##aaaaaa##aaaaaaa#   ',
	'    #aaccccc########aaaaaaa#    ',
	'     #aacccccccccaaaaaaaaa#     ',
	'      #aaccccccccaaaaaaaa#      ',
	'       #aacccccaaaaaaaaa#       ',
	'        #aacccaaaaaaaaa#        ',
	'         #aaaaaaaaaaaa#         ',
	'          ############          ',
	'                                ',
]
# Placa elevada del centro: octógono de las columnas y filas 6-25 con chaflán de 4 px
RAISED = (6, 6, 25, 25)
RAISED_CUT = 4
# Luces de la placa elevada de cada nivel: oscuro, medio, claro
PLATE_RAMP = {1: '123', 2: 'ghv', 3: 'klm'}
# Faro de cada esquina de la placa elevada: (columna, fila) desde la esquina de arriba a la izquierda
# de RAISED y tono (0 oscuro, 1 medio, 2 claro). Sigue el chaflán y sale 1 px por cada canto recto;
# se refleja en las cuatro esquinas.
CORNER_LAMP = [(1, 3, 0), (2, 2, 1), (3, 1, 0), (1, 4, 0), (2, 3, 2), (3, 2, 2), (4, 1, 0), (2, 4, 0), (4, 2, 0),
		(5, 1, 0), (1, 5, 0)]
# Cian -> verde (luces de la placa al mejorar al nivel 2)
CYAN_TO_GREEN = {'1': 'g', '2': 'h', '3': 'v'}
# La torreta (todo lo que va sobre la placa) está LIFT px más arriba que como se dibuja, para que el
# chasis quede centrado en la placa elevada y en el eje sobre el que gira el cañón.
LIFT = 1
# Última fila (contorno) del chasis en los tres niveles, antes de subir LIFT
CHASSIS_BOTTOM = 23
# Cargadores de la Lanza: asoman bajo el chasis (su fila de arriba queda tapada por él)
LOADER = ['#bkkc#', '#bkkc#', '######']


def rgba(code: str) -> tuple:
	return (int(code[0:2], 16), int(code[2:4], 16), int(code[4:6], 16), 255)


class Grid:
	"""Lienzo de caracteres de la paleta (' ' = transparente)."""

	def __init__(self, w: int = 32, h: int = 32) -> None:
		self.w = w
		self.h = h
		self.rows = [[' '] * w for _ in range(h)]

	def put(self, y: int, x: int, s: str) -> None:
		# '.' y ' ' no pintan; lo que cae fuera del lienzo se recorta
		for i, ch in enumerate(s):
			if ch not in '. ' and 0 <= x + i < self.w and 0 <= y < self.h:
				self.rows[y][x + i] = ch

	def get(self, x: int, y: int) -> str:
		return self.rows[y][x]

	def recolor(self, mapping: dict, area=None) -> None:
		for y in range(self.h):
			for x in range(self.w):
				if area and not (area[0] <= x <= area[2] and area[1] <= y <= area[3]):
					continue
				self.rows[y][x] = mapping.get(self.rows[y][x], self.rows[y][x])

	def image(self) -> Image.Image:
		img = Image.new('RGBA', (self.w, self.h), (0, 0, 0, 0))
		px = img.load()
		for y in range(self.h):
			for x in range(self.w):
				ch = self.rows[y][x]
				if ch != ' ':
					px[x, y] = rgba(PAL[ch])
		return img


def rect(x0: int, y0: int, x1: int, y1: int) -> set:
	return {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)}


def body(g: Grid, mask: set) -> None:
	"""Pieza sólida: contorno, bisel claro arriba y a la izquierda, cara oscura abajo y metal medio."""
	for (x, y) in mask:
		if not all((x + dx, y + dy) in mask for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
			ch = '#'
		elif (x, y + 2) not in mask:
			ch = 'a'
		elif (x - 2, y) not in mask or (x, y - 2) not in mask:
			ch = 'b'
		else:
			ch = 'c'
		if 0 <= x < g.w and 0 <= y < g.h:
			g.rows[y][x] = ch


def lift(g: Grid) -> Grid:
	"""Sube LIFT px todo lo dibujado (las filas de arriba se pierden)."""
	g.rows = g.rows[LIFT:] + [[' '] * g.w for _ in range(LIFT)]
	return g


def _octagon(x0: int, y0: int, x1: int, y1: int, cut: int) -> set:
	return {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)
			if (x - x0) + (y - y0) >= cut and (x1 - x) + (y - y0) >= cut and (x - x0) + (y1 - y) >= cut
			and (x1 - x) + (y1 - y) >= cut}


def _edge(mask: set) -> set:
	return {(x, y) for (x, y) in mask if any((x + dx, y + dy) not in mask for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))}


def _facing(p: tuple, mask: set) -> str:
	"""'L' si el borde da arriba o a la izquierda (luz), 'D' abajo o a la derecha (sombra), 'M' ambos."""
	x, y = p
	lit = (x - 1, y) not in mask or (x, y - 1) not in mask
	dark = (x + 1, y) not in mask or (x, y + 1) not in mask
	if lit and dark:
		return 'M'
	return 'L' if lit else 'D'


def plate(level: int) -> Grid:
	"""Placa de un nivel: la de fuera (BASE) y, encima, la placa elevada con contorno, bisel claro de
	2 px arriba y a la izquierda, 1 px oscuro abajo y a la derecha y sombra de 1 px sobre la de fuera.
	Luces del color del nivel: un faro en cada esquina y una franja en el centro de cada lado."""
	g = Grid()
	for y, row in enumerate(BASE):
		g.put(y, 0, row)
	mask = _octagon(*RAISED, RAISED_CUT)
	for (x, y) in mask:
		for dx, dy in ((1, 1), (1, 0), (0, 1)):
			q = (x + dx, y + dy)
			if q not in mask and g.get(*q) not in ' #':
				g.put(q[1], q[0], 'a')
	for (x, y) in mask:
		g.put(y, x, 'c')
	rest = set(mask)
	for layer in range(3):
		edge = _edge(rest)
		for p in edge:
			f = _facing(p, rest)
			if layer == 0:
				g.put(p[1], p[0], '#')
			elif layer == 1:
				g.put(p[1], p[0], {'L': 'b', 'D': 'a', 'M': 'c'}[f])
			elif f == 'L':
				g.put(p[1], p[0], 'b')
		rest -= edge
	ramp = PLATE_RAMP[level]
	x0, y0, x1, y1 = RAISED
	for rx, ry, tone in CORNER_LAMP:
		for x in (x0 + rx, x1 - rx):
			for y in (y0 + ry, y1 - ry):
				g.put(y, x, ramp[tone])
	mid = ramp[0] + ramp[1] + ramp[1] + ramp[0]
	c = (x0 + x1) // 2 - 1
	for i, ch in enumerate(mid):
		g.put(y0 + 1, c + i, ch)
		g.put(y1 - 1, c + i, ch)
		g.put(c + i, x0 + 1, ch)
		g.put(c + i, x1 - 1, ch)
	return g


def flash(g: Grid, cx: int, top: int, ramp: str, big: bool) -> None:
	"""Fogonazo encima de una boca cuya fila de arriba es `top`; cx es la columna de la derecha del
	par central del tubo. Sin contorno (es un efecto)."""
	d, m, light, white = ramp
	if big:
		g.put(top - 3, cx - 1, m + m)
		g.put(top - 2, cx - 2, m + light + light + m)
		g.put(top - 1, cx - 3, d + m + white + white + m + d)
	else:
		g.put(top - 2, cx - 1, d + d)
		g.put(top - 1, cx - 2, d + m + m + d)


# ---------------------------------------------------------------- Dos cañones (nivel 1, en cian)

L2_BARRELS = (7, 19)  # columna izquierda del freno de boca de cada cañón


def twin(fire_side: int = -1, state: str = 'idle') -> Grid:
	"""Dos cañones, en verde. fire_side: 0 izquierda, 1 derecha, -1 ninguno. state: 'idle', 'fire'
	(retroceso 1 px y fogonazo grande) o 'after' (fogonazo pequeño)."""
	g = Grid()
	for side, x in enumerate(L2_BARRELS):
		firing = side == fire_side
		recoil = 1 if firing and state == 'fire' else 0
		top = 3 + recoil
		g.put(top, x, '######')
		g.put(top + 1, x, '#iiih#' if firing and state == 'fire' else '#hihg#')
		g.put(top + 2, x, '#gggj#')
		for y in range(top + 3, 12):
			g.put(y, x + 1, '#bc#')
		g.put(9, x, '#ghhg#')
		if firing and state in ('fire', 'after'):
			flash(g, x + 3, top, FLASH[2], state == 'fire')
	body(g, rect(L2_POD_LEFT, 12, 11, CHASSIS_BOTTOM))
	body(g, rect(20, 12, 31 - L2_POD_LEFT, CHASSIS_BOTTOM))
	body(g, rect(11, 12, 20, CHASSIS_BOTTOM))
	for x in L2_BARRELS:
		g.put(12, x + 2, 'bc')
	l2_details(g)
	# La franja de la cápsula que dispara se vacía y se vuelve a llenar (como la ventana del nivel 3)
	if fire_side >= 0 and state in ('fire', 'after'):
		empty = 'jj' if state == 'fire' else 'gg'
		pod_details(g, 4, (empty, 'gh') if fire_side == 0 else ('gh', empty))
	return lift(g)


# Cápsulas de los dos cañones: de 9 px (columnas 3-11 y 20-28), entre las de 7 del nivel 1 y las de 11 del 3
L2_POD_LEFT = 3


def pod_details(g: Grid, inner: int, ramps: tuple, dy: int = 0) -> None:
	"""Franja de luz (fila 16) y dos rejillas (fila 20) de las dos cápsulas laterales. inner es la
	primera columna de dentro del bisel de la cápsula izquierda (su borde de fuera); la franja va de
	inner + 1 a la columna 9 y las rejillas en inner + 1 e inner + 3. La derecha es su reflejo. Así
	franja y rejillas se estiran con la cápsula cuando se ensancha en las mejoras.
	ramps: (oscuro, medio) de la izquierda y de la derecha, p. ej. ('gh', 'gh')."""
	for side, ramp in enumerate(ramps):
		dark, mid = ramp
		n = 9 - inner
		stripe = dark + mid * (n - 2) + dark
		x0 = inner + 1 if side == 0 else 31 - 9
		g.put(16 + dy, x0, stripe)
		for vx in (inner + 1, inner + 3):
			g.put(20 + dy, vx if side == 0 else 31 - vx, '#')


def l2_details(g: Grid, dy: int = 0, inner: int = 4) -> None:
	"""Lente del bloque central y, en cada cápsula, franja verde y rejillas. dy baja todo."""
	for y, s in enumerate(['####', '#ih#', '#hg#', '####']):
		g.put(14 + y + dy, 14, s)
	pod_details(g, inner, ('gh', 'gh'), dy)


# ---------------------------------------------------------------- Tres lanzas (nivel 2 en verde, nivel 3 en oro)

BRAKE_L = ['#mnnm#', '#lolo#', '#k##k#', '#llll#']
BRAKE_R = ['#mnnm#', '#olol#', '#k##k#', '#llll#']
BRAKE_HOT = ['#pnnp#', '#nmnm#', '#k##k#', '#mmmm#']
# Cápsulas (interior de 9 px) y bloque central (8 px), filas 13-22, con el bisel arriba
L3_LEFT = ['bbbbbbbbb', 'bcccccccc', 'bpnmmllk#', 'bnmlllko#', 'bcccccccc', 'bkllllllk', 'bcccccccc', 'bcccccccc',
		'b#c#c#ccc', 'baaaaaaaa']
L3_CENTER = ['bbbbbbbc', 'bb####cc', 'bb#ml#cc', 'bb#lk#cc', 'bb####cc', 'bccccccc', 'bcccccca', 'bcccccca', 'bc#cc#ca',
		'baaaaaaa']
L3_RIGHT = ['bbbbbbbbc', 'bbbbbbbbc', '#kllmmnpc', '#oklllmnc', 'bbbbbbbbc', 'kllllllkc', 'bbbbbbbbc', 'bbbbbbbbc',
		'bbb#b#b#c', 'aaaaaaaac']
# Ventana de cada cápsula: columnas del dardo (filas 15 y 16)
WINDOW_L = (3, 9)
WINDOW_R = (22, 28)
LANCES = ('left', 'center', 'right')


def l3_lance_side(g: Grid, x: int, top: int, brake: list) -> None:
	for y, s in enumerate(brake):
		g.put(top + y, x - 1, s)
	for y in range(top + 4, 12):
		g.put(y, x, '#bc#')


def l3_lance_center(g: Grid, top: int, hot: bool = False) -> None:
	for y, s in enumerate(BRAKE_HOT if hot else BRAKE_L):
		g.put(top + y, 13, s)
	for y in range(top + 4, 12):
		g.put(y, 14, '#bc#')
	# Dos aros de oro a lo largo de la lanza central
	for ring in (8, 10):
		if top + 4 <= top + ring <= 11:
			g.put(top + ring, 13, '#mllk#')


def l3_chassis(g: Grid, window_l: str = 'full', window_r: str = 'full', core: str = 'full',
		clamp_l: bool = False, clamp_r: bool = False) -> None:
	"""Cápsulas, bloque central y cargadores. window_*: 'full', 'empty' o 'half' (el dardo entrando
	por el lado de dentro). core: 'full', 'empty', 'half' o 'hot'."""
	g.put(12, 1, '#' * 30)
	for i in range(len(L3_LEFT)):
		g.put(13 + i, 1, '#' + L3_LEFT[i] + '#' + L3_CENTER[i] + '#' + L3_RIGHT[i] + '#')
	g.put(CHASSIS_BOTTOM, 1, '#' * 30)
	for x in (8, 15, 22):
		g.put(12, x, 'bc')
	for y, s in enumerate(LOADER):
		g.put(CHASSIS_BOTTOM + 1 + y, 4, s)
		g.put(CHASSIS_BOTTOM + 1 + y, 22, s)
	_window(g, WINDOW_L, window_l, inner_right=True)
	_window(g, WINDOW_R, window_r, inner_right=False)
	if core == 'empty':
		g.put(15, 15, 'oo')
		g.put(16, 15, 'oo')
	elif core == 'half':
		g.put(15, 15, 'kk')
		g.put(16, 15, 'ko')
	elif core == 'hot':
		g.put(15, 15, 'nm')
		g.put(16, 15, 'mn')
	if clamp_l:
		for y in (14, 17):
			g.put(y, WINDOW_L[0], 'm')
			g.put(y, WINDOW_L[1], 'm')
	if clamp_r:
		for y in (14, 17):
			g.put(y, WINDOW_R[0], 'm')
			g.put(y, WINDOW_R[1], 'm')


def _window(g: Grid, cols: tuple, mode: str, inner_right: bool) -> None:
	x0, x1 = cols
	width = x1 - x0 + 1
	if mode == 'full':
		return
	dart = [''.join(g.get(x, y) for x in range(x0, x1 + 1)) for y in (15, 16)]
	for i, y in enumerate((15, 16)):
		row = ['a'] * width
		if mode == 'half':
			# El dardo entra por el lado de dentro (el que da al bloque central): se ve su punta trasera
			shown = 3
			if inner_right:
				row[width - shown:] = list(dart[i][:shown])
			else:
				row[:shown] = list(dart[i][width - shown:])
		g.put(y, x0, ''.join(row))


def lances(fire: str = '', step: int = 0) -> Grid:
	"""Tres lanzas, en oro. fire: '' (reposo) o una lanza de LANCES. step: 1 fogonazo y retroceso con la recámara vacía,
	2 el dardo (o la carga central) entrando, 3 cargado."""
	g = Grid()
	# La lanza central se dibuja en la fila LIFT para que, ya subida, tenga la boca en la fila 0
	tops = {'left': 4, 'center': LIFT, 'right': 4}
	if fire and step == 1:
		tops[fire] += 1
	l3_lance_side(g, 7, tops['left'], BRAKE_HOT if fire == 'left' and step == 1 else BRAKE_L)
	l3_lance_side(g, 21, tops['right'], BRAKE_HOT if fire == 'right' and step == 1 else BRAKE_R)
	l3_lance_center(g, tops['center'], fire == 'center' and step == 1)
	modes = {'left': 'full', 'right': 'full', 'center': 'full'}
	if fire:
		modes[fire] = {1: 'empty', 2: 'half', 3: 'full'}[step]
	l3_chassis(g, modes['left'], modes['right'], modes['center'])
	if fire and step in (1, 2):
		cx = {'left': 9, 'center': 16, 'right': 23}[fire]
		flash(g, cx, tops[fire], FLASH[3], step == 1)
	return lift(g)


# ---------------------------------------------------------------- Niveles

def level1(fire_side: int = -1, state: str = 'idle') -> Grid:
	"""Cañón de plasma: los dos cañones en cian."""
	g = twin(fire_side, state)
	g.recolor(GREEN_TO_CYAN)
	return g


def level2(fire: str = '', step: int = 0) -> Grid:
	"""Cañón doble: las tres lanzas en verde."""
	g = lances(fire, step)
	g.recolor(GOLD_TO_GREEN)
	return g


def level3(fire: int = -1, step: int = 0) -> Grid:
	"""Lanza dorada: el cañón cuádruple."""
	return quad(fire, step)


# ---------------------------------------------------------------- Nivel 3: Lanza dorada (cuatro cañones)

# Columna del '#' izquierdo de cada tubo '#bc#' y fila de arriba de su freno de boca. Los de dentro
# son tan largos como la lanza central del nivel 2 y los de fuera como sus laterales.
QUAD_X = (2, 10, 18, 26)
QUAD_TOPS = (4, LIFT, LIFT, 4)
# Anillos de oro: dos en los cañones de dentro (la lanza central del nivel 2 lleva dos) y uno en los de fuera
QUAD_RINGS_IN = (7, 10)
QUAD_RING_OUT = 10
# Bloques: laterales en las columnas 0-8 y 23-31 (1 px fuera de la placa) y el central en las 8-23
QUAD_SIDE = 8
# Bocas (centro del freno, fila de arriba ya subida) respecto al centro del sprite; van en turret_level3.tres
QUAD_MUZZLES = [(x + 2 - 16, top - LIFT - 16) for x, top in zip(QUAD_X, QUAD_TOPS)]
# Nodo de cada cañón: un ojo en el centro para los de dentro y la ventana del dardo en los laterales
# para los de fuera; también una celda en el cargador. Al disparar destella, se vacía y se llena.
QUAD_NODE_STEP = {1: 'hot', 2: 'empty', 3: 'half'}
QUAD_EYE = {
	'full': ['####', '#nm#', '#lk#', '####'],
	'hot': ['####', '#pp#', '#nn#', '####'],
	'empty': ['####', '#oo#', '#oo#', '####'],
	'half': ['####', '#lk#', '#ko#', '####'],
}
QUAD_EYE_X = (11, 17)
QUAD_WINDOW = {
	'full': ('pnmmlk', 'nmllko'),
	'hot': ('ppnnmm', 'nnmmll'),
	'empty': ('aaaaaa', 'aaaaaa'),
	'half': ('aaapnm', 'aaanml'),  # el dardo entra por el lado de dentro
}
QUAD_CELL = {'full': ('bmk', 'blk'), 'hot': ('bnm', 'bml'), 'empty': ('baa', 'baa'), 'half': ('baa', 'blk')}
QUAD_CELL_X = (5, 9, 20, 24)


def quad_node(i: int, fire: int, step: int) -> str:
	return QUAD_NODE_STEP.get(step, 'full') if fire == i else 'full'


def quad_barrel(g: Grid, i: int, x: int, top: int, brake: list, rings: tuple) -> None:
	for y in range(top + 4, 12):
		g.put(y, x, '#bc#')
	for ring in rings:
		if top + 4 <= ring < 12:
			g.put(ring, x - 1, '#mllk#')
	for y, s in enumerate(brake):
		g.put(top + y, x - 1, s)


def quad_dart(n: int) -> tuple:
	"""Dardo de oro de n px (filas 15 y 16): 7 en la Lanza del nivel 2 y 6 en el nivel 3."""
	return 'pn' + 'm' * ((n - 2) // 2) + 'l' * (n - 3 - (n - 2) // 2) + 'k', 'nm' + 'l' * (n - 4) + 'ko'


def quad_side_details(g: Grid, left: int, edge: int, nodes: tuple, win_end: int = -1) -> None:
	"""Ventana del dardo (filas 15-16), franja (19) y rejillas (21) de los laterales. left: columna del
	contorno de fuera del lateral izquierdo; edge: la de su contorno de dentro; win_end: última columna
	de la ventana (por defecto pegada al contorno de dentro). La derecha es su reflejo."""
	start = left + 2
	end = edge - 1 if win_end < 0 else win_end
	n = end - start + 1
	for side, node in enumerate(nodes):
		rows = quad_dart(n) if node == 'full' else QUAD_WINDOW[node]
		if side == 1:
			rows = tuple(r[::-1] for r in rows)
		x0 = start if side == 0 else 31 - end
		g.put(15, x0, rows[0])
		g.put(16, x0, rows[1])
		stripe_end = edge - 1
		g.put(19, start if side == 0 else 31 - stripe_end, 'k' + 'l' * (stripe_end - start - 1) + 'k')
		for vx in (start, start + 2, start + 4):
			g.put(21, vx if side == 0 else 31 - vx, '#')


def quad_center_details(g: Grid, nodes: tuple, line: int = 6, eye_x: tuple = QUAD_EYE_X) -> None:
	"""Ojos (filas 14-17), franja de luz única (19) y rejillas (21) del bloque central. line: medio
	largo de la franja; eye_x: columna de cada ojo (el derecho se pinta primero)."""
	for i in (1, 0):
		for y, s in enumerate(QUAD_EYE[nodes[i]]):
			g.put(14 + y, eye_x[i], s)
	if line > 0:
		g.put(19, 16 - line, 'k' + 'l' * (2 * line - 2) + 'k')
	for x in (10, 12, 14, 17, 19, 21):
		if 16 - line <= x <= 15 + line or x in (14, 17):
			g.put(21, x, '#')


def quad_loaders(g: Grid, nodes: tuple, width: int = 9) -> None:
	"""Los dos cargadores, con una celda por cañón (filas 24-25). width: ancho de cada uno."""
	for side in (0, 1):
		x0 = 4 if side == 0 else 28 - width
		g.put(CHASSIS_BOTTOM, x0, '#' * width)
		for y in (1, 2):
			g.put(CHASSIS_BOTTOM + y, x0, '#' * width)
		g.put(CHASSIS_BOTTOM + 3, x0, '#' * width)
	# Las celdas se recortan al cargador: al ensancharse en la mejora, la segunda asoma poco a poco
	for i, cx in enumerate(QUAD_CELL_X):
		x0 = 4 if i < 2 else 28 - width
		for dy, cell in enumerate(QUAD_CELL[nodes[i]]):
			for dx, ch in enumerate(cell):
				if x0 < cx + dx < x0 + width - 1:
					g.put(CHASSIS_BOTTOM + 1 + dy, cx + dx, ch)


def quad(fire: int = -1, step: int = 0) -> Grid:
	"""fire: -1 (reposo) o el cañón que dispara (0-3, de izquierda a derecha). step: 1 fogonazo y
	retroceso con el nodo destellando, 2 nodo vacío, 3 nodo a medias."""
	g = Grid()
	nodes = tuple(quad_node(i, fire, step) for i in range(4))
	tops = list(QUAD_TOPS)
	if fire >= 0 and step == 1:
		tops[fire] += 1
	quad_loaders(g, nodes)
	for i, x in enumerate(QUAD_X):
		inner = i in (1, 2)
		brake = BRAKE_HOT if fire == i and step == 1 else (BRAKE_L if i < 2 else BRAKE_R)
		quad_barrel(g, i, x, tops[i], brake, QUAD_RINGS_IN if inner else (QUAD_RING_OUT,))
	body(g, rect(0, 12, QUAD_SIDE, CHASSIS_BOTTOM))
	body(g, rect(31 - QUAD_SIDE, 12, 31, CHASSIS_BOTTOM))
	body(g, rect(QUAD_SIDE, 12, 31 - QUAD_SIDE, CHASSIS_BOTTOM))
	quad_center_details(g, (nodes[1], nodes[2]))
	quad_side_details(g, 0, QUAD_SIDE, (nodes[0], nodes[3]))
	for x in QUAD_X:
		g.put(12, x + 1, 'bc')
	if fire >= 0 and step in (1, 2):
		flash(g, QUAD_X[fire] + 2, tops[fire], FLASH[3], step == 1)
	return lift(g)


# ---------------------------------------------------------------- Placas, iconos y balas

def base(level: int) -> Image.Image:
	return plate(level).image()


def compose(back: Image.Image, front: Image.Image) -> Image.Image:
	img = back.copy()
	img.alpha_composite(front)
	return img


def plasma_bullet() -> Image.Image:
	"""Bala de plasma de 4x8 (2 frames que parpadean): bola clara delante y cola que se apaga."""
	sheet = Image.new('RGBA', (8, 8), (0, 0, 0, 0))
	frames = [
		['.22.', '2332', '2332', '.22.', '.11.', '.1..', '..1.', '....'],
		['.22.', '2332', '2332', '.22.', '.11.', '..1.', '.1..', '....'],
	]
	alpha = [255, 255, 255, 255, 220, 150, 90, 0]
	for f, rows in enumerate(frames):
		for y, row in enumerate(rows):
			for x, ch in enumerate(row):
				if ch != '.':
					sheet.putpixel((f * 4 + x, y), rgba(PAL[ch])[:3] + (alpha[y],))
	return sheet


# ---------------------------------------------------------------- Animaciones de mejora (placa y cañón)

TF_FPS = 25
TF_FRAMES = 56
TF_SIZE = 64
TF_OFF = 16


def _ease(t: float, a: float, b: float) -> float:
	if t <= a:
		return 0.0
	if t >= b:
		return 1.0
	p = (t - a) / (b - a)
	return p * p * (3 - 2 * p)


def _ring_order(g: Grid, chars: str) -> list:
	"""Píxeles de luz de la placa (de los colores chars) ordenados en círculo, empezando arriba y en el
	sentido del reloj."""
	pts = [(x, y) for y, row in enumerate(g.rows) for x, ch in enumerate(row) if ch in chars]
	return sorted(pts, key=lambda p: (math.atan2(p[0] - 15.5, -(p[1] - 15.5)) + 2 * math.pi) % (2 * math.pi))


def _twin_to_lances(t: float) -> tuple:
	"""Placa y cañón (todo lo que va sobre la placa) a los t segundos del paso de los dos cañones
	(verde) a las tres lanzas (oro): cada pieza se mueve hasta su sitio. transform_state_12() lo
	recolorea de cian a verde. Tiempos (s): 0,04-0,4 las luces de la placa cambian de color en círculo; 0,4-0,7 las
	cápsulas se apartan y encajan con un "clac"; 0,7-0,9 cada cañón se abre 1 px hacia fuera
	y baja, y su aro sube hasta la boca, que a 0,9 se abre en el freno oro (chispas); 1,0 la lente
	pasa a oro; 1,0-1,5 sale la lanza central del bloque hasta la fila 0 (chispas en la boca);
	1,5-1,75 salen los cargadores por detrás ("clac"); 1,75 las cápsulas se abren en ventanas vacías;
	1,85-2,0 entra el dardo y 2,0 la ventana cierra con "clac" y vapor."""
	g = Grid()
	# Placa
	base_grid = plate(2)
	order = _ring_order(base_grid, PLATE_RAMP[2])
	for i, (x, y) in enumerate(order):
		if t >= 0.04 + 0.36 * i / len(order):
			base_grid.rows[y][x] = GREEN_TO_GOLD[base_grid.rows[y][x]]

	open_p = _ease(t, 0.4, 0.7)
	spread = round((L2_POD_LEFT - 1) * open_p)
	top_row = 12
	gold = t >= 0.9
	# Cargadores, detrás del chasis
	load_p = _ease(t, 1.5, 1.75)
	if load_p > 0:
		dy = round(4 * (1 - load_p))
		for y, s in enumerate(LOADER):
			g.put(CHASSIS_BOTTOM + 1 + y - dy, 4, s)
			g.put(CHASSIS_BOTTOM + 1 + y - dy, 22, s)
	# Lanza central: sale del bloque hacia arriba
	lance_p = _ease(t, 1.0, 1.5)
	if lance_p > 0:
		l3_lance_center(g, round(top_row - 4 - (top_row - 4 - LIFT) * lance_p))
	# Cañones de los lados
	move = _ease(t, 0.7, 0.85)
	inners = []
	for side, x in enumerate(L2_BARRELS):
		dx = (-1 if side == 0 else 1) * round(move)
		bx = x + 1 + dx
		inners.append(bx + 1)
		top = 3 + round(move)
		if gold:
			l3_lance_side(g, bx, top + (1 if top == 3 else 0), BRAKE_L if side == 0 else BRAKE_R)
		else:
			g.put(top, bx - 1, '######')
			g.put(top + 1, bx - 1, '#hihg#')
			g.put(top + 2, bx - 1, '#gggj#')
			for y in range(top + 3, top_row):
				g.put(y, bx, '#bc#')
			ring_y = 9 - round(3 * _ease(t, 0.75, 0.9))
			g.put(ring_y, bx - 1, '#ghhg#' if t < 0.8 else '#kllk#')
	# Chasis
	body(g, rect(L2_POD_LEFT - spread, top_row, 11, CHASSIS_BOTTOM))
	body(g, rect(20, top_row, 31 - L2_POD_LEFT + spread, CHASSIS_BOTTOM))
	body(g, rect(11, top_row, 20, CHASSIS_BOTTOM))
	if t < 1.75:
		# Detalles del Cañón doble, en el chasis que se abre
		l2_details(g, top_row - 12, 4 - spread)
		# Las franjas de las cápsulas pasan a oro con el "clac" y la lente a 1,0 s
		if t >= 1.0:
			g.recolor(GREEN_TO_GOLD, (0, top_row, 31, CHASSIS_BOTTOM))
		elif t >= 0.7:
			g.recolor(GREEN_TO_GOLD, (0, top_row, 10, CHASSIS_BOTTOM))
			g.recolor(GREEN_TO_GOLD, (21, top_row, 31, CHASSIS_BOTTOM))
		for x in inners:
			g.put(top_row, x, 'bc')
		if lance_p > 0:
			g.put(top_row, 15, 'bc')
	else:
		# Ya en la forma de la Lanza: las ventanas se abren vacías y entra el dardo
		mode = 'empty' if t < 1.85 else ('half' if t < 2.0 else 'full')
		l3_chassis(g, mode, mode, 'full')
	return base_grid, lift(g)


def transform_state_12(t: float) -> tuple:
	"""Mejora del Cañón de plasma (dos cañones en cian) al Cañón doble (tres lanzas en verde)."""
	plate_grid, cannon_grid = _twin_to_lances(t)
	mapping = {**GREEN_TO_CYAN, **GOLD_TO_GREEN}
	plate_grid.recolor(mapping)
	cannon_grid.recolor(mapping)
	return plate_grid, cannon_grid


def transform_state_23(t: float) -> tuple:
	"""Mejora del Cañón doble (tres lanzas en verde) a la Lanza dorada (cuatro cañones en oro): cada
	pieza se mueve hasta su sitio. Tiempos (s): 0,04-0,4 las luces de la placa pasan a oro en círculo;
	0,4-0,7 el bloque central se ensancha y los laterales se estrechan y salen 1 px, y a 0,7 cierran con
	"clac" (vapor) y sus ventanas pasan a oro; 0,7-1,0 la lanza central se parte en los dos cañones de
	dentro y las laterales se apartan hacia fuera, y a 1,0 los cuatro pasan a oro (chispas en las
	bocas); 1,0-1,2 baja el anillo de los de fuera y la lente se parte en los dos ojos; 1,2-1,4 se
	extiende la franja de luz del centro; 1,4-1,7 los cargadores se ensanchan con su segunda celda
	("clac" y vapor) y a 1,7 pasan a oro."""
	base_grid = plate(2)
	order = _ring_order(base_grid, PLATE_RAMP[2])
	for i, (x, y) in enumerate(order):
		if t >= 0.04 + 0.36 * i / len(order):
			base_grid.rows[y][x] = GREEN_TO_GOLD[base_grid.rows[y][x]]
	if t < 0.4:
		return base_grid, level2()
	e_blocks = _ease(t, 0.4, 0.7)
	e_barrels = _ease(t, 0.7, 1.0)
	e_eyes = _ease(t, 1.0, 1.2)
	e_line = _ease(t, 1.2, 1.4)
	e_load = _ease(t, 1.4, 1.7)
	full = ('full',) * 4
	g = Grid()
	# Cargadores, detrás del chasis: los del nivel 2 hasta que se ensanchan
	if t < 1.4:
		for y, s in enumerate(LOADER):
			g.put(CHASSIS_BOTTOM + 1 + y, 4, s)
			g.put(CHASSIS_BOTTOM + 1 + y, 22, s)
		g.recolor(GOLD_TO_GREEN)
	else:
		quad_loaders(g, full, 6 + round(3 * e_load))
		if t < 1.7:
			g.recolor(GOLD_TO_GREEN)
	# Cañones: las laterales se apartan y la central se parte en dos (la izquierda queda delante)
	out_x = round(7 - 5 * e_barrels)
	ring_out = (round(8 + 2 * e_eyes),) if e_eyes > 0 else ()
	quad_barrel(g, 0, out_x, 4, BRAKE_L, ring_out)
	quad_barrel(g, 3, 28 - out_x, 4, BRAKE_R, ring_out)
	rings_in = (round(9 - 2 * e_barrels), round(11 - e_barrels))
	quad_barrel(g, 2, round(14 + 4 * e_barrels), LIFT, BRAKE_R if e_barrels > 0 else BRAKE_L, rings_in)
	quad_barrel(g, 1, round(14 - 4 * e_barrels), LIFT, BRAKE_L, rings_in)
	if t < 1.0:
		g.recolor(GOLD_TO_GREEN, (0, 0, 31, 11))
	# Chasis: el centro se ensancha de 8 a 14 px y los laterales salen 1 px de la placa
	edge = round(11 - (11 - QUAD_SIDE) * e_blocks)
	outer = round(1 - e_blocks)
	body(g, rect(outer, 12, edge, CHASSIS_BOTTOM))
	body(g, rect(31 - edge, 12, 31 - outer, CHASSIS_BOTTOM))
	body(g, rect(edge, 12, 31 - edge, CHASSIS_BOTTOM))
	quad_side_details(g, outer, edge, ('full', 'full'), round(9 - 2 * e_blocks))
	if t < 0.7:
		g.recolor(GOLD_TO_GREEN, (0, 12, edge - 1, CHASSIS_BOTTOM))
		g.recolor(GOLD_TO_GREEN, (32 - edge, 12, 31, CHASSIS_BOTTOM))
	center = Grid()
	quad_center_details(center, ('full', 'full'), round(6 * e_line),
			(round(14 - 3 * e_eyes), round(14 + 3 * e_eyes)))
	if t < 1.0:
		center.recolor(GOLD_TO_GREEN)
	for y in range(center.h):
		for x in range(center.w):
			if center.rows[y][x] != ' ':
				g.rows[y][x] = center.rows[y][x]
	for x in (out_x, round(14 - 4 * e_barrels), round(14 + 4 * e_barrels), 28 - out_x):
		g.put(12, x + 1, 'bc')
	return base_grid, lift(g)


TF_EVENTS_23 = [
	(0.7, 8, 14, 'steam'), (0.7, 23, 14, 'steam'),
	(1.0, 4, 4, 'spark'), (1.0, 12, 1, 'spark'), (1.0, 20, 1, 'spark'), (1.0, 28, 4, 'spark'),
	(1.4, 8, 26, 'steam'), (1.4, 23, 26, 'steam'),
]
# Chispas y vapor: (tiempo, x, y, tipo) en coordenadas de la torreta
TF_EVENTS_12 = [
	(0.7, 1, 14, 'steam'), (0.7, 30, 14, 'steam'),
	(0.9, 9, 4, 'spark'), (0.9, 22, 4, 'spark'),
	(1.5, 15, 0, 'spark'),
	(1.75, 6, 26, 'steam'), (1.75, 25, 26, 'steam'),
	(2.0, 1, 15, 'steam'), (2.0, 30, 15, 'steam'),
]
SPARK_LIFE = 0.3
STEAM_LIFE = 0.24


def _particles(events: list) -> list:
	rnd = random.Random(7)
	parts = []
	for (t0, x, y, kind) in events:
		for _ in range(6 if kind == 'spark' else 4):
			ang = rnd.uniform(0, 2 * math.pi) if kind == 'spark' else rnd.uniform(-2.4, -0.7)
			speed = rnd.uniform(30, 60) if kind == 'spark' else rnd.uniform(10, 22)
			parts.append((t0, x, y - LIFT, kind, math.cos(ang) * speed, math.sin(ang) * speed))
	return parts


def transform_frames(to_level: int) -> tuple:
	"""Animación de mejora al nivel to_level (2 o 3) en dos capas: (placa, cañón). En el juego la del
	cañón gira hacia donde apuntaba la torreta; las chispas y el vapor salen de piezas del cañón y van
	en su capa."""
	state = transform_state_12 if to_level == 2 else transform_state_23
	parts = _particles(TF_EVENTS_12 if to_level == 2 else TF_EVENTS_23)
	spark_cols = ('i', 'h') if to_level == 2 else ('n', 'l')
	bases = []
	cannons = []
	for f in range(TF_FRAMES):
		t = f / TF_FPS
		plate_grid, cannon_grid = state(t)
		bases.append(_framed(plate_grid.image()))
		frame = _framed(cannon_grid.image())
		for (t0, x, y, kind, vx, vy) in parts:
			age = t - t0
			life = SPARK_LIFE if kind == 'spark' else STEAM_LIFE
			if not 0 <= age < life:
				continue
			px = round(TF_OFF + x + vx * age)
			py = round(TF_OFF + y + vy * age)
			if kind == 'spark':
				col = rgba(PAL[spark_cols[0]] if age < life / 2 else PAL[spark_cols[1]])
				size = 1
			else:
				col = (150, 158, 176, round(128 * (1 - age / life)))
				size = 2
			for dx in range(size):
				for dy in range(size):
					if 0 <= px + dx < TF_SIZE and 0 <= py + dy < TF_SIZE:
						frame.alpha_composite(Image.new('RGBA', (1, 1), col), (px + dx, py + dy))
		cannons.append(frame)
	# El último frame es la torreta nueva en reposo
	final = level2() if to_level == 2 else level3()
	bases[-1] = _framed(base(to_level))
	cannons[-1] = _framed(final.image())
	return bases, cannons


def _framed(img: Image.Image) -> Image.Image:
	"""Torreta de 32x32 en el centro de un frame de TF_SIZE (para que quepan chispas y vapor)."""
	frame = Image.new('RGBA', (TF_SIZE, TF_SIZE), (0, 0, 0, 0))
	frame.alpha_composite(img, (TF_OFF, TF_OFF))
	return frame


def transform_composed(to_level: int) -> list:
	"""Las dos capas de la mejora juntas, con el cañón hacia arriba (para la vista previa)."""
	return [compose(b, c) for b, c in zip(*transform_frames(to_level))]


# ---------------------------------------------------------------- Hojas y SpriteFrames

def strip(images: list) -> Image.Image:
	w, h = images[0].size
	out = Image.new('RGBA', (w * len(images), h), (0, 0, 0, 0))
	for i, im in enumerate(images):
		out.alpha_composite(im, (i * w, 0))
	return out


def cannon_sheets() -> dict:
	"""Hoja del cañón de cada nivel y sus animaciones: {nivel: (frames, [(nombre, índices, fps)])}."""
	l1 = [level1().image()]
	anims1 = [('default', [0], 5.0)]
	for side in (0, 1):
		l1 += [level1(side, 'fire').image(), level1(side, 'after').image()]
		anims1.append(('fire_%d' % side, [1 + side * 2, 2 + side * 2, 0], 15.0))
	l2 = [level2().image()]
	anims2 = [('default', [0], 5.0)]
	for i, lance in enumerate(LANCES):
		l2 += [level2(lance, s).image() for s in (1, 2, 3)]
		anims2.append(('fire_%d' % i, [1 + i * 3, 2 + i * 3, 3 + i * 3, 0], 34.0))
	l3 = [level3().image()]
	anims3 = [('default', [0], 5.0)]
	for i in range(len(QUAD_X)):
		l3 += [level3(i, s).image() for s in (1, 2, 3)]
		anims3.append(('fire_%d' % i, [1 + i * 3, 2 + i * 3, 3 + i * 3, 0], 34.0))
	return {1: (l1, anims1), 2: (l2, anims2), 3: (l3, anims3)}


def write_sprite_frames(path: str, frame_count: int, size: int, anims: list, texture: str = '') -> None:
	"""Reescribe un SpriteFrames de una sola hoja conservando su cabecera (uid y ext_resource). Si no
	existe, lo crea con la hoja `texture` (ruta res://)."""
	if os.path.exists(path):
		with open(path, encoding='utf-8') as f:
			lines = f.read().split('\n')
		header = [ln for ln in lines if ln.startswith('[gd_resource') or ln.startswith('[ext_resource')]
	else:
		header = ['[gd_resource type="SpriteFrames" format=3]',
				'[ext_resource type="Texture2D" path="%s" id="1"]' % texture]
	out = [header[0], '', *header[1:], '']
	for i in range(frame_count):
		out += ['[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]' % i, 'atlas = ExtResource("1")',
				'region = Rect2(%d, 0, %d, %d)' % (i * size, size, size), '']
	blocks = []
	for name, idx, fps in anims:
		frames = ', '.join('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % i for i in idx)
		blocks.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}' % (frames, 'false', name, fps))
	out += ['[resource]', 'animations = [' + ', '.join(blocks) + ']', '']
	with open(path, 'w', encoding='utf-8', newline='\n') as f:
		f.write('\n'.join(out))


def write_assets() -> None:
	sheets = cannon_sheets()
	dirs = {1: 'turret', 2: 'turret_fusion', 3: 'turret_level3'}
	tres = {1: 'turret_cannon.tres', 2: 'turret_fusion_cannon.tres', 3: 'turret_level3_cannon.tres'}
	for lvl, (frames, anims) in sheets.items():
		d = T + dirs[lvl] + '/'
		base(lvl).save(d + 't1_base.png')
		strip(frames).save(d + 't1_cannon_sheet.png')
		compose(base(lvl), frames[0]).save(d + 't1_full_up.png')
		write_sprite_frames(SF + tres[lvl], len(frames), 32, anims)
	plasma_bullet().save(T + 'turret/t1_bullet_sheet.png')
	# Mejoras: una hoja con los frames de la placa y detrás los del cañón; animaciones "base" y "cannon"
	for to_level in (2, 3):
		sheet = T + dirs[to_level] + '/t1_transform_sheet.png'
		bases, cannons = transform_frames(to_level)
		strip(bases + cannons).save(sheet)
		write_sprite_frames(SF + tres[to_level].replace('_cannon', '_transform'), TF_FRAMES * 2, TF_SIZE,
				[('base', list(range(TF_FRAMES)), float(TF_FPS)),
				('cannon', list(range(TF_FRAMES, TF_FRAMES * 2)), float(TF_FPS))], 'res://' + sheet)


# ---------------------------------------------------------------- Vista previa

def preview(out_dir: str) -> None:
	os.makedirs(out_dir, exist_ok=True)
	sheets = cannon_sheets()
	bg = Image.open('assets/sprites/backgrounds/fondo_1.png').convert('RGBA')
	slot = Image.open('assets/tilesets/espacio/espacio_casillas_torreta.png').convert('RGBA').crop((0, 0, 32, 32))
	z = 4
	bullets = {
		1: plasma_bullet(),
		2: Image.open(T + 'turret_fusion/t1_bullet_sheet.png').convert('RGBA'),
		3: Image.open(T + 'turret_level3/t1_bullet_sheet.png').convert('RGBA'),
	}
	muzzles = {1: [(-6, -14), (6, -14)], 2: [(-7, -13), (0, -16), (7, -13)], 3: QUAD_MUZZLES}
	cooldown = {1: 0.25, 2: 0.15, 3: 0.12}
	# Disparo: torreta a x4 sobre el fondo, disparando hacia arriba, a 50 fps
	for lvl, (frames, anims) in sheets.items():
		fire = [a for a in anims if a[0].startswith('fire_')]
		fps_out = 50
		n_shots = len(fire) * 2
		total = n_shots * cooldown[lvl] + 0.4
		gif = []
		shots = [(i * cooldown[lvl], i % len(fire)) for i in range(n_shots)]
		bw = bullets[lvl].width // 2
		bh = bullets[lvl].height
		for f in range(int(total * fps_out)):
			t = f / fps_out
			scene = bg.crop((0, 0, 48, 64)).copy()
			scene.alpha_composite(slot, (8, 28))
			idx = 0
			for (t0, k) in shots:
				name, ids, fps = fire[k]
				step = int((t - t0) * fps)
				if 0 <= step < len(ids):
					idx = ids[step]
			scene.alpha_composite(compose(base(lvl), frames[idx]), (8, 28))
			for (t0, k) in shots:
				age = t - t0
				if 0 <= age < 0.4:
					mx, my = muzzles[lvl][k]
					y = round(28 + 16 + my - 300 * age - bh / 2)
					if y > -bh:
						b = bullets[lvl].crop(((f // 4) % 2 * bw, 0, (f // 4) % 2 * bw + bw, bh))
						scene.alpha_composite(b, (round(8 + 16 + mx - bw / 2), y))
			gif.append(scene.resize((48 * z, 64 * z), Image.NEAREST).convert('P', palette=Image.ADAPTIVE))
		gif[0].save(os.path.join(out_dir, 'disparo_nivel%d.gif' % lvl), save_all=True, append_images=gif[1:],
				duration=1000 // fps_out, loop=0, disposal=2)
	# Mejoras del 1 al 2 y del 2 al 3, con medio segundo de la torreta de antes delante
	for to_level in (2, 3):
		frames = transform_composed(to_level)
		before = Image.new('RGBA', (TF_SIZE, TF_SIZE), (0, 0, 0, 0))
		old = level1() if to_level == 2 else level2()
		before.alpha_composite(compose(base(to_level - 1), old.image()), (TF_OFF, TF_OFF))
		tf = []
		for fr in [before] * 12 + frames + [frames[-1]] * 12:
			scene = bg.crop((0, 0, 64, 64)).copy()
			scene.alpha_composite(slot, (16, 16))
			scene.alpha_composite(fr)
			tf.append(scene.resize((64 * z, 64 * z), Image.NEAREST).convert('P', palette=Image.ADAPTIVE))
		tf[0].save(os.path.join(out_dir, 'mejora_%d_a_%d.gif' % (to_level - 1, to_level)), save_all=True,
				append_images=tf[1:], duration=1000 // TF_FPS, loop=0, disposal=2)
		strip(frames[::4]).resize((64 * 14 * 3, 64 * 3), Image.NEAREST).save(
				os.path.join(out_dir, 'frames_mejora_%d.png' % to_level))
	# Lámina de frames
	for lvl, (frames, _) in sheets.items():
		strip([compose(base(lvl), f) for f in frames]).resize((32 * len(frames) * 6, 32 * 6), Image.NEAREST) \
			.save(os.path.join(out_dir, 'frames_nivel%d.png' % lvl))


if __name__ == '__main__':
	if len(sys.argv) > 2 and sys.argv[1] == '--preview':
		preview(sys.argv[2])
	else:
		write_assets()
	print('ok')
