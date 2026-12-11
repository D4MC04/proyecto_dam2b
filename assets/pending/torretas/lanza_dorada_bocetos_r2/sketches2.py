"""Bocetos (ronda 2) del nivel 3 cuádruple de la familia del cañón (oro).
Condiciones: cada cañón tiene su nodo propio que parpadea al disparar; los laterales se ensanchan
respecto al nivel 2 (o, en su lugar, el centro se ensancha y lleva doble ojo).
Se dibuja directamente en coordenadas finales (sin lift)."""
import os
import sys

ROOT = 'C:/Users/David/Documents/Astro Artillery/.claude/worktrees/priceless-pasteur-751115'
sys.path.insert(0, ROOT + '/scripts/tools')
os.chdir(ROOT)
import make_cannon_turrets as m
from PIL import Image

OUT = os.path.dirname(os.path.abspath(__file__))
Grid, body, rect, flash = m.Grid, m.body, m.rect, m.flash
FL = m.FLASH[3]
BRAKE = ['#mnnm#', '#lolo#', '#k##k#', '#llll#']
BRAKE_R = ['#mnnm#', '#olol#', '#k##k#', '#llll#']
BRAKE_HOT = ['#pnnp#', '#nmnm#', '#k##k#', '#mmmm#']

# Ojo redondo de 5x5 por estado: lleno, caliente (destello al disparar), vacío y medio
EYE5 = {
	'full': [' ### ', '#nml#', '#mlk#', '#lko#', ' ### '],
	'hot': [' ### ', '#ppn#', '#pnm#', '#nml#', ' ### '],
	'empty': [' ### ', '#kao#', '#aao#', '#ooo#', ' ### '],
	'half': [' ### ', '#lko#', '#kko#', '#koo#', ' ### '],
}
# Ojo cuadrado de 4x4 (como la lente de los niveles 1 y 2)
EYE4 = {
	'full': ['####', '#nm#', '#lk#', '####'],
	'hot': ['####', '#pp#', '#nn#', '####'],
	'empty': ['####', '#oo#', '#oo#', '####'],
	'half': ['####', '#lk#', '#ko#', '####'],
}
STEP_EYE = {0: 'full', 1: 'hot', 2: 'empty', 3: 'half'}


def eye_state(i, fire, step):
	return STEP_EYE[step] if fire == i else 'full'


def put_block(g, x, y, rows):
	for dy, s in enumerate(rows):
		g.put(y + dy, x, s)


def barrel(g, x, top, brake, bottom, ring=None):
	"""Tubo '#bc#' en las columnas x..x+3 con su freno de boca (6 px) encima; ring: fila de un aro de oro."""
	for y in range(top + 4, bottom):
		g.put(y, x, '#bc#')
	if ring is not None and top + 4 < ring < bottom:
		g.put(ring, x - 1, '#mllk#')
	put_block(g, x - 1, top, brake)


def brake_for(i, fire, step):
	if fire == i and step == 1:
		return BRAKE_HOT
	return BRAKE if i < 2 else BRAKE_R


def tops_for(base, fire, step):
	tops = list(base)
	if fire >= 0 and step == 1:
		tops[fire] += 1
	return tops


def fire_flash(g, xs, tops, fire, step):
	if fire >= 0 and step in (1, 2):
		flash(g, xs[fire] + 2, tops[fire], FL, step == 1)


def loaders(g, xs, row=22):
	"""Cargadores de la Lanza, detrás del chasis."""
	for x in xs:
		put_block(g, x, row, ['#bbcc#', '#bkkc#', '#bkkc#', '######'])


def chamfer(mask, x0, y0, x1, y1, cut, corners):
	"""Quita a un rectángulo las esquinas indicadas ('tl', 'tr', 'bl', 'br') en diagonal 1:1."""
	out = set()
	for (x, y) in mask:
		ok = True
		if 'tl' in corners and (x - x0) + (y - y0) < cut:
			ok = False
		if 'tr' in corners and (x1 - x) + (y - y0) < cut:
			ok = False
		if 'bl' in corners and (x - x0) + (y1 - y) < cut:
			ok = False
		if 'br' in corners and (x1 - x) + (y1 - y) < cut:
			ok = False
		if ok:
			out.add((x, y))
	return out


# ------------------------------------------------ 1: Dos baterías (laterales anchos con dos ojos)
# Cada lateral pasa de 9 a 11 px y lleva su pareja de cañones escalonados (el de dentro más alto),
# cada uno con su ojo redondo justo debajo. El centro se estrecha a 6 px y conserva la lente de la
# familia con dos raíles de oro que suben hasta los cañones de dentro.
X1 = (2, 8, 20, 26)


def s1(fire=-1, step=0):
	g = Grid()
	tops = tops_for((4, 1, 1, 4), fire, step)
	loaders(g, (3, 23))
	# Raíles de carga: del centro a los cañones de dentro
	for i, x in enumerate(X1):
		barrel(g, x, tops[i], brake_for(i, fire, step), 11, ring=8 if i in (1, 2) else 9)
	# Chasis: laterales de 11 px (columnas 0-12 y 19-31) y centro de 6 (13-18)
	left = chamfer(rect(0, 11, 12, 21), 0, 11, 12, 21, 2, ('bl',))
	right = chamfer(rect(19, 11, 31, 21), 19, 11, 31, 21, 2, ('br',))
	center = rect(12, 11, 19, 22)
	body(g, left)
	body(g, right)
	body(g, center)
	# Lente de la familia y franja de oro en el centro
	put_block(g, 14, 13, ['####', '#ml#', '#lk#', '####'])
	g.put(18, 14, 'kllk')
	g.put(20, 14, '#cc#')
	# En cada lateral, dos ojos redondos (uno por cañón) y debajo una franja de oro con rejillas
	for i, x in enumerate((1, 7, 20, 26)):
		put_block(g, x, 13, EYE5[eye_state(i, fire, step)])
	for x0 in (1, 20):
		g.put(19, x0, 'k' + 'l' * 9 + 'k')
	# Junta del tubo con el chasis
	for x in X1:
		g.put(11, x + 1, 'bc')
	fire_flash(g, X1, tops, fire, step)
	return g


# ------------------------------------------------ 2: Centro ancho con doble ojo
# El bloque central pasa de 8 a 12 px y lleva la pareja de cañones de dentro, unidos por un puente de
# oro, con un ojo bajo cada uno. Los laterales conservan la ventana con el dardo de la Lanza (el
# nodo de cada cañón de fuera) y sobresalen 1 px de la placa con una aleta de oro.
X2 = (3, 11, 17, 25)


def s2(fire=-1, step=0):
	g = Grid()
	tops = tops_for((4, 1, 1, 4), fire, step)
	loaders(g, (2, 24))
	for i, x in enumerate(X2):
		barrel(g, x, tops[i], brake_for(i, fire, step), 11, ring=9 if i in (0, 3) else None)
	# Puente de oro entre los dos cañones de dentro
	put_block(g, 14, 6, ['####', 'mmmm', 'lllk', '####'])
	left = chamfer(rect(0, 11, 9, 21), 0, 11, 9, 21, 2, ('bl', 'tl'))
	right = chamfer(rect(22, 11, 31, 21), 22, 11, 31, 21, 2, ('br', 'tr'))
	center = chamfer(rect(9, 10, 22, 22), 9, 10, 22, 22, 2, ('tl', 'tr'))
	body(g, left)
	body(g, right)
	body(g, center)
	# Doble ojo del centro, con un nervio de oro entre los dos
	for i, x in ((1, 11), (2, 17)):
		put_block(g, x, 12, EYE4[eye_state(i, fire, step)])
	# Ventanas con dardo de los laterales (nodo de los cañones de fuera)
	for i, x0 in ((0, 2), (3, 24)):
		st = eye_state(i, fire, step)
		dart = {'full': ('nmmllk', 'mllkko'), 'hot': ('ppnnmm', 'nnmmll'),
				'empty': ('aaaaaa', 'aaaaaa'), 'half': ('aaaaml', 'aaaalk')}[st]
		if i == 3:
			dart = tuple(s[::-1] for s in dart)
			if st == 'half':
				dart = ('lmaaaa', 'klaaaa')
		g.put(13, x0, '######')
		g.put(14, x0 - 1, '#' + dart[0] + '#')
		g.put(15, x0 - 1, '#' + dart[1] + '#')
		g.put(16, x0, '######')
		g.put(18, x0, 'kllllk')
	fire_flash(g, X2, tops, fire, step)
	for x in X2:
		g.put(11 if x in (3, 25) else 10, x + 1, 'bc')
	return g


# ------------------------------------------------ 3: Cuatro módulos en punta de flecha
# El chasis se parte en cuatro módulos, uno por cañón, con su ojo. Los de dentro adelantan 2 filas y
# los de fuera, más anchos que los laterales del nivel 2 a lo alto, bajan siguiendo la placa:
# la silueta queda en punta de flecha. Una banda de oro recorre la base de los cuatro.
X3 = (2, 10, 18, 26)


def s3(fire=-1, step=0):
	g = Grid()
	tops = tops_for((5, 1, 1, 5), fire, step)
	for i, x in enumerate(X3):
		barrel(g, x, tops[i], brake_for(i, fire, step), 12 if i in (0, 3) else 9, ring=9 if i in (0, 3) else 6)
	outer_l = chamfer(rect(0, 12, 8, 24), 0, 12, 8, 24, 4, ('bl',))
	outer_r = chamfer(rect(23, 12, 31, 24), 23, 12, 31, 24, 4, ('br',))
	inner_l = rect(8, 9, 15, 22)
	inner_r = rect(16, 9, 23, 22)
	for mask in (outer_l, outer_r, inner_l, inner_r):
		body(g, mask)
	# Ojos: redondos en los de fuera, cuadrados (como la lente) en los de dentro
	for i, (x, y) in enumerate(((2, 14), (10, 11), (18, 11), (25, 14))):
		if i in (0, 3):
			put_block(g, x, y, EYE5[eye_state(i, fire, step)])
		else:
			put_block(g, x, y, EYE4[eye_state(i, fire, step)])
	# Banda de oro en la base de los cuatro módulos y rejillas
	g.put(20, 1, 'klllllk')
	g.put(20, 24, 'klllllk')
	g.put(17, 9, 'kllllk')
	g.put(17, 17, 'kllllk')
	for x in (10, 12, 19, 21):
		g.put(19, x, '#')
	for x in X3:
		g.put(12 if x in (2, 26) else 9, x + 1, 'bc')
	fire_flash(g, X3, tops, fire, step)
	return g


def muzzles(xs, tops):
	return [(x + 2 - 16, t - 16) for x, t in zip(xs, tops)]


SKETCHES = [
	('1_dos_baterias', s1, muzzles(X1, (4, 1, 1, 4))),
	('2_centro_ancho', s2, muzzles(X2, (4, 1, 1, 4))),
	('3_cuatro_modulos', s3, muzzles(X3, (5, 1, 1, 5))),
]


def frames_of(draw):
	fr = [draw().image()]
	ids = []
	for i in range(4):
		fr += [draw(i, s).image() for s in (1, 2, 3)]
		ids.append([1 + i * 3, 2 + i * 3, 3 + i * 3, 0])
	return fr, ids


def render():
	bg = Image.open('assets/sprites/backgrounds/fondo_1.png').convert('RGBA')
	slot = Image.open('assets/tilesets/espacio/espacio_casillas_torreta.png').convert('RGBA').crop((0, 0, 32, 32))
	bullet = Image.open(m.T + 'turret_level3/t1_bullet_sheet.png').convert('RGBA')
	bw, bh = bullet.width // 2, bullet.height
	base3 = m.base(3)
	refs = [m.compose(m.base(1), m.level1().image()), m.compose(m.base(2), m.level2().image())]
	comp = []
	for key, draw, mz in SKETCHES:
		frames, ids = frames_of(draw)
		idle = m.compose(base3, frames[0])
		comp.append(idle)
		sheet = bg.crop((0, 0, 120, 48)).copy()
		for i, im in enumerate(refs + [idle]):
			sheet.alpha_composite(slot, (4 + i * 40, 8))
			sheet.alpha_composite(im, (4 + i * 40, 8))
		lam = Image.new('RGBA', (480 + 256 + 8, 256), (20, 22, 30, 255))
		lam.alpha_composite(sheet.resize((480, 192), Image.NEAREST), (0, 32))
		lam.alpha_composite(idle.resize((256, 256), Image.NEAREST), (488, 0))
		lam.save(os.path.join(OUT, key + '.png'))
		cd = 0.12
		shots = [(i * cd + 0.2, i % 4) for i in range(8)]
		gif = []
		fps = 50
		for f in range(int((8 * cd + 0.8) * fps)):
			t = f / fps
			scene = bg.crop((0, 0, 48, 64)).copy()
			scene.alpha_composite(slot, (8, 28))
			idx = 0
			for (t0, k) in shots:
				st = int((t - t0) * 34)
				if 0 <= st < 4:
					idx = ids[k][st]
			scene.alpha_composite(m.compose(base3, frames[idx]), (8, 28))
			for (t0, k) in shots:
				age = t - t0
				if 0 <= age < 0.4:
					mx, my = mz[k]
					y = round(28 + 16 + my - 300 * age - bh / 2)
					if y > -bh:
						b = bullet.crop(((f // 4) % 2 * bw, 0, (f // 4) % 2 * bw + bw, bh))
						scene.alpha_composite(b, (round(8 + 16 + mx - bw / 2), y))
			gif.append(scene.resize((192, 256), Image.NEAREST).convert('P', palette=Image.ADAPTIVE))
		gif[0].save(os.path.join(OUT, key + '_disparo.gif'), save_all=True, append_images=gif[1:],
				duration=1000 // fps, loop=0, disposal=2)
		m.strip([m.compose(base3, f) for f in frames]).resize((32 * 13 * 4, 128), Image.NEAREST).save(
				os.path.join(OUT, key + '_frames.png'))
	sheet = bg.crop((0, 0, 120, 44)).copy()
	for i, im in enumerate(comp):
		sheet.alpha_composite(slot, (4 + i * 40, 6))
		sheet.alpha_composite(im, (4 + i * 40, 6))
	sheet.resize((720, 264), Image.NEAREST).save(os.path.join(OUT, 'comparativa.png'))


def dump(draw):
	g = draw()
	b = m.plate(3)
	for y in range(32):
		print('%2d ' % y + ''.join(g.rows[y][x] if g.rows[y][x] != ' ' else (b.rows[y][x] if b.rows[y][x] != ' ' else ' ') for x in range(32)))


if __name__ == '__main__':
	render()
	if len(sys.argv) > 1:
		dump([s1, s2, s3][int(sys.argv[1]) - 1])
	print('ok')
