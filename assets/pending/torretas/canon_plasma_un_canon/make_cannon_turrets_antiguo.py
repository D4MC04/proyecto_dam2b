"""Genera los sprites de la familia del cañón: Cañón de plasma (nivel 1), Cañón doble (nivel 2) y
Lanza dorada (nivel 3), sus animaciones de disparo, la bala de plasma y las animaciones de mejora
del nivel 1 al 2 y del 2 al 3 (en dos capas: placa y cañón, que en el juego gira).

Uso (desde la raíz del proyecto):
	python scripts/tools/make_cannon_turrets.py              # escribe assets y resources
	python scripts/tools/make_cannon_turrets.py --preview D  # solo láminas y GIF ampliados en D

Los tres niveles comparten la misma placa (la octogonal de metal y, encima, una placa elevada con
luces del color del nivel) y el mismo chasis: un bloque central de 10 px
(columnas 11-20) con una lente, y una cápsula a cada lado. Lo que crece de nivel a nivel son las
cápsulas, los cañones (1, 2 y 3) y el detalle. Las piezas se pintan con plantillas de texto (un
carácter por píxel) o con rectángulos que se sombrean solos (contorno, bisel claro arriba y a la
izquierda y cara oscura abajo). Los detalles son simétricos a izquierda y derecha y, en la placa, en
los cuatro cuartos. Todo lo que va sobre la placa se dibuja aquí con el chasis en las filas 12-22 y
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
	'1': '1c7496', '2': '40e0f0', '3': 'befaff',
	# Verde del Cañón doble
	'j': '0e3a24', 'g': '1c7440', 'h': '3cb860', 'v': '7ee89a', 'i': 'c4f5d0',
	# Oro de la Lanza dorada
	'o': '4a3210', 'k': '96641e', 'l': 'ecb23c', 'm': 'ffe082', 'n': 'fff8e6', 'p': 'ffffff',
}
# Verde -> oro (luces de la placa y lente al mejorar al nivel 3)
GREEN_TO_GOLD = {'j': 'o', 'g': 'k', 'h': 'l', 'v': 'm', 'i': 'n'}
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


# ---------------------------------------------------------------- Nivel 1: Cañón de plasma

def level1(state: str = 'idle') -> Grid:
	"""state: 'idle', 'fire' (retroceso 1 px y fogonazo grande) o 'after' (fogonazo pequeño)."""
	g = Grid()
	recoil = 1 if state == 'fire' else 0
	top = 3 + recoil
	# Cañón grueso con freno de boca cian
	g.put(top, 12, '########')
	g.put(top + 1, 12, '#333333#' if state == 'fire' else '#233321#')
	g.put(top + 2, 12, '#111111#')
	for y in range(top + 3, 12):
		g.put(y, 13, '#bbcc#')
	# Chasis: dos cápsulas estrechas y el bloque central, todo de la fila 12 a la 22
	body(g, rect(5, 12, 11, 22))
	body(g, rect(20, 12, 26, 22))
	body(g, rect(11, 12, 20, 22))
	g.put(12, 14, 'bbcc')
	# La lente se vacía al disparar y se vuelve a llenar (como el núcleo del nivel 3)
	lens = {'fire': ('11', '11'), 'after': ('21', '11')}.get(state, ('32', '21'))
	for y, s in enumerate(['####', '#' + lens[0] + '#', '#' + lens[1] + '#', '####']):
		g.put(14 + y, 14, s)
	# Franja cian sin llegar a los bordes y rejillas
	pod_details(g, 6, ('12', '12'))
	if state == 'fire':
		flash(g, 16, top, FLASH[1], True)
	elif state == 'after':
		flash(g, 16, top, FLASH[1], False)
	return lift(g)


# ---------------------------------------------------------------- Nivel 2: Cañón doble

L2_BARRELS = (7, 19)  # columna izquierda del freno de boca de cada cañón


def level2(fire_side: int = -1, state: str = 'idle') -> Grid:
	"""fire_side: 0 izquierda, 1 derecha, -1 ninguno. state como en level1."""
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
	body(g, rect(L2_POD_LEFT, 12, 11, 22))
	body(g, rect(20, 12, 31 - L2_POD_LEFT, 22))
	body(g, rect(11, 12, 20, 22))
	for x in L2_BARRELS:
		g.put(12, x + 2, 'bc')
	l2_details(g)
	# La franja de la cápsula que dispara se vacía y se vuelve a llenar (como la ventana del nivel 3)
	if fire_side >= 0 and state in ('fire', 'after'):
		empty = 'jj' if state == 'fire' else 'gg'
		pod_details(g, 4, (empty, 'gh') if fire_side == 0 else ('gh', empty))
	return lift(g)


# Cápsulas del nivel 2: de 9 px (columnas 3-11 y 20-28), entre las de 7 del nivel 1 y las de 11 del 3
L2_POD_LEFT = 3


def pod_details(g: Grid, inner: int, ramps: tuple, dy: int = 0) -> None:
	"""Franja de luz (fila 16) y dos rejillas (fila 19) de las dos cápsulas laterales. inner es la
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
			g.put(19 + dy, vx if side == 0 else 31 - vx, '#')


def l2_details(g: Grid, dy: int = 0, inner: int = 4) -> None:
	"""Lente del bloque central y, en cada cápsula, franja verde y rejillas. dy baja todo."""
	for y, s in enumerate(['####', '#ih#', '#hg#', '####']):
		g.put(14 + y + dy, 14, s)
	pod_details(g, inner, ('gh', 'gh'), dy)


# ---------------------------------------------------------------- Nivel 3: Lanza dorada

BRAKE_L = ['#mnnm#', '#lolo#', '#k##k#', '#llll#']
BRAKE_R = ['#mnnm#', '#olol#', '#k##k#', '#llll#']
BRAKE_HOT = ['#pnnp#', '#nmnm#', '#k##k#', '#mmmm#']
# Cápsulas (interior de 9 px) y bloque central (8 px), filas 13-21, con el bisel arriba
L3_LEFT = ['bbbbbbbbb', 'bcccccccc', 'bpnmmllk#', 'bnmlllko#', 'bcccccccc', 'bkllllllk', 'bcccccccc', 'b#c#c#ccc', 'baaaaaaaa']
L3_CENTER = ['bbbbbbbc', 'bb####cc', 'bb#ml#cc', 'bb#lk#cc', 'bb####cc', 'bccccccc', 'bcccccca', 'bc#cc#ca', 'baaaaaaa']
L3_RIGHT = ['bbbbbbbbc', 'bbbbbbbbc', '#kllmmnpc', '#oklllmnc', 'bbbbbbbbc', 'kllllllkc', 'bbbbbbbbc', 'bbb#b#b#c', 'aaaaaaaac']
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
	for i in range(9):
		g.put(13 + i, 1, '#' + L3_LEFT[i] + '#' + L3_CENTER[i] + '#' + L3_RIGHT[i] + '#')
	g.put(22, 1, '#' * 30)
	for x in (8, 15, 22):
		g.put(12, x, 'bc')
	for y, s in enumerate(['#bbcc#', '#bkkc#', '#bkkc#', '######']):
		g.put(23 + y, 4, s)
		g.put(23 + y, 22, s)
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


def level3(fire: str = '', step: int = 0) -> Grid:
	"""fire: '' (reposo) o una lanza de LANCES. step: 1 fogonazo y retroceso con la recámara vacía,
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


def transform_state_12(t: float) -> tuple:
	"""Placa y cañón (todo lo que va sobre la placa) a los t segundos de la mejora del Cañón de plasma al Cañón doble. Tiempos (s):
	0,04-0,4 las luces de la placa elevada pasan de cian a verde en círculo; 0,4 el cañón baja 1 px ("clac") y se parte a lo largo; 0,55-1,05 las dos mitades se
	apartan hasta su sitio; 1,1 sus bocas pasan a verde (chispas); 1,1-1,3 baja por cada tubo su aro
	verde desde la boca; 1,3-1,6 las cápsulas se ensanchan 1 px hacia fuera y a 1,6 cierran con
	"clac" (vapor) con la franja verde, la junta y los remaches; 1,7 la lente pasa a verde."""
	g = Grid()
	base_grid = plate(1)
	order = _ring_order(base_grid, PLATE_RAMP[1])
	for i, (x, y) in enumerate(order):
		if t >= 0.04 + 0.36 * i / len(order):
			base_grid.rows[y][x] = CYAN_TO_GREEN[base_grid.rows[y][x]]

	split = _ease(t, 0.55, 1.05)
	green = t >= 1.1
	if t < 0.4:
		# Cañón del nivel 1 entero
		g.put(3, 12, '########')
		g.put(4, 12, '#233321#')
		g.put(5, 12, '#111111#')
		for y in range(6, 12):
			g.put(y, 13, '#bbcc#')
		inners = [14]
	else:
		# El cañón se parte en dos mitades que se apartan (la izquierda queda delante)
		drop = 1 if t < 0.55 else 0
		inners = []
		for side in (1, 0):
			start = 13 if side == 0 else 15
			end = 8 if side == 0 else 20
			x = round(start + (end - start) * split)
			top = 3 + drop
			g.put(top, x - 1, '######')
			g.put(top + 1, x - 1, '#hihg#' if green else '#2321#')
			g.put(top + 2, x - 1, '#gggj#' if green else '#111a#')
			for y in range(top + 3, 12):
				g.put(y, x, '#bc#')
			ring = _ease(t, 1.1, 1.3)
			if ring > 0:
				g.put(round(5 + 4 * ring), x - 1, '#ghhg#')
			inners.append(x + 1)
	widen = round((5 - L2_POD_LEFT) * _ease(t, 1.3, 1.6))
	body(g, rect(5 - widen, 12, 11, 22))
	body(g, rect(20, 12, 26 + widen, 22))
	body(g, rect(11, 12, 20, 22))
	for x in inners:
		g.put(12, x, 'bc' if len(inners) > 1 else 'bbcc')
	if t < 1.6:
		pod_details(g, 6 - widen, ('12', '12'))
	else:
		l2_details(g)
	# La lente pasa a verde la última
	if t < 1.7:
		for y, s in enumerate(['####', '#32#', '#21#', '####']):
			g.put(14 + y, 14, s)
	return base_grid, lift(g)


TF_EVENTS_12 = [
	(0.4, 15, 3, 'steam'), (0.4, 16, 3, 'steam'),
	(1.1, 10, 3, 'spark'), (1.1, 21, 3, 'spark'),
	(1.6, 3, 14, 'steam'), (1.6, 28, 14, 'steam'),
]


def _ring_order(g: Grid, chars: str) -> list:
	"""Píxeles de luz de la placa (de los colores chars) ordenados en círculo, empezando arriba y en el
	sentido del reloj."""
	pts = [(x, y) for y, row in enumerate(g.rows) for x, ch in enumerate(row) if ch in chars]
	return sorted(pts, key=lambda p: (math.atan2(p[0] - 15.5, -(p[1] - 15.5)) + 2 * math.pi) % (2 * math.pi))


def transform_state_23(t: float) -> tuple:
	"""Placa y cañón (todo lo que va sobre la placa) a los t segundos de la mejora: cada pieza del Cañón doble se mueve hasta su sitio en la
	Lanza dorada. Tiempos (s): 0,04-0,4 las luces de la placa pasan a oro en círculo; 0,4-0,7 las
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
		for y, s in enumerate(['#bbcc#', '#bkkc#', '#bkkc#', '######']):
			g.put(23 + y - dy, 4, s)
			g.put(23 + y - dy, 22, s)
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
	body(g, rect(L2_POD_LEFT - spread, top_row, 11, 22))
	body(g, rect(20, top_row, 31 - L2_POD_LEFT + spread, 22))
	body(g, rect(11, top_row, 20, 22))
	if t < 1.75:
		# Detalles del Cañón doble, en el chasis que se abre
		l2_details(g, top_row - 12, 4 - spread)
		# Las franjas de las cápsulas pasan a oro con el "clac" y la lente a 1,0 s
		if t >= 1.0:
			g.recolor(GREEN_TO_GOLD, (0, top_row, 31, 22))
		elif t >= 0.7:
			g.recolor(GREEN_TO_GOLD, (0, top_row, 10, 22))
			g.recolor(GREEN_TO_GOLD, (21, top_row, 31, 22))
		for x in inners:
			g.put(top_row, x, 'bc')
		if lance_p > 0:
			g.put(top_row, 15, 'bc')
	else:
		# Ya en la forma de la Lanza: las ventanas se abren vacías y entra el dardo
		mode = 'empty' if t < 1.85 else ('half' if t < 2.0 else 'full')
		l3_chassis(g, mode, mode, 'full')
	return base_grid, lift(g)


# Chispas y vapor: (tiempo, x, y, tipo) en coordenadas de la torreta
TF_EVENTS_23 = [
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
	l1 = [level1('idle').image(), level1('fire').image(), level1('after').image()]
	l2 = [level2().image()]
	anims2 = [('default', [0], 5.0)]
	for side in (0, 1):
		l2 += [level2(side, 'fire').image(), level2(side, 'after').image()]
		anims2.append(('fire_%d' % side, [1 + side * 2, 2 + side * 2, 0], 15.0))
	l3 = [level3().image()]
	anims3 = [('default', [0], 5.0)]
	for i, lance in enumerate(LANCES):
		l3 += [level3(lance, s).image() for s in (1, 2, 3)]
		anims3.append(('fire_%d' % i, [1 + i * 3, 2 + i * 3, 3 + i * 3, 0], 34.0))
	return {
		1: (l1, [('default', [0], 5.0), ('fire_0', [1, 2, 0], 15.0)]),
		2: (l2, anims2),
		3: (l3, anims3),
	}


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
	muzzles = {1: [(0, -14)], 2: [(-6, -14), (6, -14)], 3: [(-7, -13), (0, -16), (7, -13)]}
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
