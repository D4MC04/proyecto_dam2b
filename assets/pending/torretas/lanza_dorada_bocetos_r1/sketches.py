"""Bocetos del nivel 3 cuádruple de la familia del cañón (oro)."""
import os
import sys

ROOT = 'C:/Users/David/Documents/Astro Artillery/.claude/worktrees/priceless-pasteur-751115'
sys.path.insert(0, ROOT + '/scripts/tools')
os.chdir(ROOT)
import make_cannon_turrets as m
from PIL import Image

OUT = os.path.dirname(os.path.abspath(__file__))
Grid, body, rect, flash, lift = m.Grid, m.body, m.rect, m.flash, m.lift
BRAKE_L, BRAKE_R, BRAKE_HOT = m.BRAKE_L, m.BRAKE_R, m.BRAKE_HOT
FL = m.FLASH[3]

# Cuatro cañones: columna del '#' izquierdo de cada tubo '#bc#'
QUAD = (4, 10, 18, 24)


def barrel(g, x, top, brake, bottom=12):
	for y, s in enumerate(brake):
		g.put(top + y, x - 1, s)
	for y in range(top + 4, bottom):
		g.put(y, x, '#bc#')


def fire_brake(i, fire, step, side_l=True):
	if fire == i and step == 1:
		return BRAKE_HOT
	return BRAKE_L if i < 2 else BRAKE_R


# ------------------------------------------------ 1: Cuatro lanzas con aguja
Q1 = (4, 11, 17, 24)


def s1(fire=-1, step=0):
	g = Grid()
	tops = [4, 2, 2, 4]
	if fire >= 0 and step == 1:
		tops[fire] += 1
	for i, x in enumerate(Q1):
		barrel(g, x, tops[i], fire_brake(i, fire, step))
	# Yugo: una abrazadera de oro en cada tubo, a la misma altura
	for x in Q1:
		g.put(9, x - 1, '#mllk#')
	# Aguja de energía entre los dos tubos de dentro (comparten su contorno); late al disparar
	hot = fire >= 0 and step == 1
	for y in range(6, 12):
		g.put(y, 15, ('nn' if hot else 'mm') if y == 6 else ('nm' if hot else 'ml') if y < 9 else 'lk')
	modes = ['full', 'full']
	if fire >= 0:
		side = 0 if fire < 2 else 1
		modes[side] = {1: 'empty', 2: 'half', 3: 'full'}[step]
	m.l3_chassis(g, modes[0], modes[1], 'hot' if hot else 'full')
	for x in Q1:
		g.put(12, x + 1, 'bc')
	if fire >= 0 and step in (1, 2):
		flash(g, Q1[fire] + 2, tops[fire], FL, step == 1)
	return lift(g)


# ------------------------------------------------ 2: Dos pares con reactor
PAIRS = ((3, 7), (20, 24))


def s2(fire=-1, step=0):
	g = Grid()
	xs = (4, 8, 20, 24)
	tops = [3, 3, 3, 3]
	if fire >= 0 and step == 1:
		tops[fire] += 1
	# Cada par: dos tubos juntos bajo una carcasa común
	for i, x in enumerate(xs):
		barrel(g, x, tops[i], fire_brake(i, fire, step))
	for x0 in (3, 19):
		g.put(8, x0, '#mllkmllk#')
		g.put(9, x0, '##########')
	# Reactor de oro en el centro: esfera con aro, encima del bloque central
	core = ['  ####  ', ' #nmml# ', '#nmmllk#', '#mmllkk#', '#mllkko#', ' #lkko# ', '  ####  ']
	hot = ['  ####  ', ' #pnnm# ', '#pnnmml#', '#nnmmll#', '#nmmllk#', ' #mllk# ', '  ####  ']
	for y, s in enumerate(hot if fire >= 0 and step == 1 else core):
		g.put(4 + y, 12, s)
	g.put(11, 11, '#mllllllk#')
	modes = ['full', 'full']
	if fire >= 0:
		side = 0 if fire < 2 else 1
		modes[side] = {1: 'empty', 2: 'half', 3: 'full'}[step]
	m.l3_chassis(g, modes[0], modes[1], 'full')
	for x in xs:
		g.put(12, x + 1, 'bc')
	if fire >= 0 and step in (1, 2):
		flash(g, xs[fire] + 2, tops[fire], FL, step == 1)
	return lift(g)


# ------------------------------------------------ 3: Corona con depósitos esféricos
def s3(fire=-1, step=0):
	g = Grid()
	tops = [5, 2, 2, 5]
	if fire >= 0 and step == 1:
		tops[fire] += 1
	for i, x in enumerate(Q1):
		barrel(g, x, tops[i], fire_brake(i, fire, step))
	# Corona: banda de oro sobre el chasis que abraza los cuatro tubos, con una gema entre los de dentro
	g.put(9, 2, '#' * 28)
	g.put(10, 2, '#' + 'm' * 26 + '#')
	g.put(11, 2, '#' + 'l' * 25 + 'k#')
	hot = fire >= 0 and step == 1
	for y, s in enumerate(('nn', 'nm', 'ml', 'lk') if hot else ('mm', 'ml', 'lk', 'lk')):
		g.put(5 + y, 15, s)
	g.put(4, 15, '##')
	# Chasis de la Lanza; las ventanas de las cápsulas pasan a depósitos esféricos
	m.l3_chassis(g, 'full', 'full', 'hot' if fire >= 0 and step == 1 else 'full')
	orb = ['  ####  ', ' #nmml# ', '#nmllkk#', '#mllkko#', ' #lkko# ', '  ####  ']
	empty = ['  ####  ', ' #kkko# ', '#kkoooo#', '#koooo##', ' #ooo## ', '  ####  ']
	for side, x0 in ((0, 2), (1, 22)):
		drained = fire >= 0 and (fire < 2) == (side == 0) and step in (1, 2)
		for y, s in enumerate(empty if drained and step == 1 else orb):
			g.put(13 + y, x0, s)
	for x in Q1:
		g.put(12, x + 1, 'bc')
	if fire >= 0 and step in (1, 2):
		flash(g, Q1[fire] + 2, tops[fire], FL, step == 1)
	return lift(g)


SKETCHES = [
	('1_cuatro_lanzas', 'Cuatro lanzas con aguja', s1, [(-10, -13), (-3, -15), (3, -15), (10, -13)]),
	('2_dos_pares', 'Dos pares con reactor', s2, [(-10, -14), (-6, -14), (6, -14), (10, -14)]),
	('3_corona', 'Corona y depósitos', s3, [(-10, -12), (-3, -15), (3, -15), (10, -12)]),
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
	z = 4
	comp = []
	for key, name, draw, muzzles in SKETCHES:
		frames, ids = frames_of(draw)
		idle = m.compose(base3, frames[0])
		comp.append(idle)
		# Lámina: niveles 1 y 2 y el boceto a x1 sobre el fondo, y el boceto ampliado
		sheet = bg.crop((0, 0, 120, 48)).copy()
		for i, im in enumerate(refs + [idle]):
			sheet.alpha_composite(slot, (4 + i * 40, 8))
			sheet.alpha_composite(im, (4 + i * 40, 8))
		big = sheet.resize((120 * 4, 48 * 4), Image.NEAREST)
		zoom = idle.resize((32 * 8, 32 * 8), Image.NEAREST)
		lam = Image.new('RGBA', (480 + 256 + 8, 256), (20, 22, 30, 255))
		lam.alpha_composite(big, (0, 32))
		lam.alpha_composite(zoom, (488, 0))
		lam.save(os.path.join(OUT, key + '.png'))
		# GIF de disparo: cuatro disparos dos veces, 50 fps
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
				step = int((t - t0) * 34)
				if 0 <= step < 4:
					idx = ids[k][step]
			scene.alpha_composite(m.compose(base3, frames[idx]), (8, 28))
			for (t0, k) in shots:
				age = t - t0
				if 0 <= age < 0.4:
					mx, my = muzzles[k]
					y = round(28 + 16 + my - 300 * age - bh / 2)
					if y > -bh:
						b = bullet.crop(((f // 4) % 2 * bw, 0, (f // 4) % 2 * bw + bw, bh))
						scene.alpha_composite(b, (round(8 + 16 + mx - bw / 2), y))
			gif.append(scene.resize((48 * z, 64 * z), Image.NEAREST).convert('P', palette=Image.ADAPTIVE))
		gif[0].save(os.path.join(OUT, key + '_disparo.gif'), save_all=True, append_images=gif[1:],
				duration=1000 // fps, loop=0, disposal=2)
		m.strip([m.compose(base3, f) for f in frames]).resize((32 * 13 * 4, 128), Image.NEAREST).save(
				os.path.join(OUT, key + '_frames.png'))
	# Comparativa: los tres a x1 sobre el fondo y ampliados
	sheet = bg.crop((0, 0, 120, 44)).copy()
	for i, im in enumerate(comp):
		sheet.alpha_composite(slot, (4 + i * 40, 6))
		sheet.alpha_composite(im, (4 + i * 40, 6))
	sheet.resize((120 * 6, 44 * 6), Image.NEAREST).save(os.path.join(OUT, 'comparativa.png'))


if __name__ == '__main__':
	render()
	print('ok')
