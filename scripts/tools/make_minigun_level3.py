"""Genera los sprites de la Minigun de nivel 3 en assets/sprites/turrets/minigun_level3/ y sus SpriteFrames, con la
animación de mejora desde la de nivel 2.

Uso (desde la raíz del proyecto):
	python scripts/tools/make_minigun_level3.py              # escribe los PNG y los .tres
	python scripts/tools/make_minigun_level3.py --preview D  # solo una lámina y el GIF de la mejora en D

Archivos: minigun_cannon_sheet.png (4 frames de 32x46 del giro, con la luz encendida), minigun_cannon_off_sheet.png
(los mismos sin luz: el primero es el reposo), minigun_cannon_neck_sheet.png (de esos, solo el cuello, para el calor del
juego), minigun_full_up.png (icono), minigun_flash_sheet.png (3 de 16x16),
minigun_bullet_sheet.png (2 de 6x12), minigun_impact_sheet.png (4 de 16x16) y minigun_transform_sheet.png (la mejora: la
placa y 56 frames del cañón, de 64x64). La placa es la misma que la del nivel 2 (minigun_fusion/minigun_base.png).

Diseño "lira": las puntas de la media luna suben por fuera de los cargadores y se cierran arriba, así que el marco, los
cargadores y la ranura de luz son una sola pieza. Las balas (cuatro por lado) bajan por el cargador y, en el fondo del
marco, pasan a ser las balas de luz que corren hacia el centro. Pintura negra con filo de oro, aros en carmesí y luz
amarilla. El cañón es el del nivel 2, 3 px más largo.

Parte de las piezas de make_minigun_heavy.py, en sus mismas coordenadas (u, v). Caracteres: los de allí y 'A' 'B' 'C'
'D' pintura negra y 'W' 'X' 'Y' 'Z' oro, de oscuro a claro.
"""
import os
import sys
from PIL import Image

import make_minigun as light
import make_minigun_heavy as heavy
from make_cannon_turrets import write_sprite_frames

OUT_DIR = 'assets/sprites/turrets/minigun_level3/'
FRAMES_DIR = heavy.FRAMES_DIR
FRAMES = heavy.FRAMES
CENTER_X, CENTER_Y = heavy.CENTER_X, heavy.CENTER_Y
CANNON_WIDTH, CANNON_HEIGHT = 32, 46
N4 = heavy.N4

PAL = {
	**heavy.PAL,
	'A': '17121f', 'B': '2c2438', 'C': '463a56', 'D': '6c5c80',
	'W': '5a3418', 'X': 'a06a30', 'Y': 'e0a850', 'Z': 'ffe29a',
	'g': 'e0902c', 'h': 'ffe08c', 'i': 'fff8dc',
}
BLACK = 'ABCD'

# Cuello: fila de las bocas y aros (desde las bocas, semiancho y alto)
BARREL_TOP = -22
RINGS = ((2, 7, 3), (7, 6, 2), (12, 6, 2))
# Hueco por donde bajan las balas: filas y distancias al eje, y peldaños de sus esquinas de fuera
HOLLOW_TOP, HOLLOW_BOTTOM = -16, 5
HOLLOW_IN, HOLLOW_OUT = 8, 12
CUT_TOP, CUT_BOTTOM = 2, 1
# Última fila del cargador: debajo, el hueco es ya la ranura de luz
MAG_BOTTOM = 0
# Marco: el hueco ensanchado (contorno, pintura, filo y contorno) con la misma escalera arriba y abajo
FRAME_OUT, FRAME_TOP, FRAME_BOTTOM = HOLLOW_OUT + 4, HOLLOW_TOP - 4, HOLLOW_BOTTOM + 4
FRAME_CUT_TOP = FRAME_OUT - FRAME_TOP - 4
FRAME_CUT_BOTTOM = FRAME_OUT + FRAME_BOTTOM - 4
# Recorrido de las balas de luz, del cargador al centro de la media luna
LIGHT_PATH = ((-10, 1), (-10, 2), (-10, 3), (-9, 4), (-8, 3), (-7, 2), (-6, 1), (-5, 0), (-4, -1), (-3, -1), (-2, -1), (-1, -1))


class Grid(heavy.Grid):
	palette = PAL
	right = {**heavy.RIGHT, 'D': 'C', 'Z': 'Y'}


# ---------------------------------------------------------------- Piezas (mitad izquierda)

def slot_mask() -> set:
	"""La ranura de luz de la media luna del nivel 1."""
	return {(x - 16, y - 17) for x, (top, bottom) in light.SLOT.items() for y in range(top, bottom + 1)}


def magazine_hollow() -> set:
	return heavy.region(lambda a, v: HOLLOW_IN <= a <= HOLLOW_OUT and HOLLOW_TOP <= v <= MAG_BOTTOM
			and a - v <= HOLLOW_OUT - HOLLOW_TOP - CUT_TOP)


def light_hollow() -> set:
	"""Ranura de luz: la del arco, que se abre al cargador. Su punta es plana y va centrada en el fondo del marco."""
	corner = heavy.region(lambda a, v: HOLLOW_IN <= a <= HOLLOW_OUT and MAG_BOTTOM < v <= HOLLOW_BOTTOM
			and a + v <= HOLLOW_OUT + HOLLOW_BOTTOM - CUT_BOTTOM and a - v >= 4)
	return corner | {(u, v) for (u, v) in slot_mask() if -u < HOLLOW_IN}


def outline_hollow(g: Grid, hollow: set) -> None:
	for (u, v) in hollow:
		for dx, dy in N4:
			if (u + dx, v + dy) not in hollow and u + dx < 0:
				g.set(u + dx, v + dy, 'O')


def frame_piece(g: Grid) -> None:
	"""Marco negro con filo de oro de 1 px (2 en las esquinas a 45°, para que se vea igual de grueso)."""
	body = heavy.region(lambda a, v: 7 <= a <= FRAME_OUT and FRAME_TOP <= v <= FRAME_BOTTOM and a - v <= FRAME_CUT_TOP
			and a + v <= FRAME_CUT_BOTTOM and (v < 1 or a - v >= -2))
	body |= {(u, v) for (u, v) in heavy.moon_mask() if v >= 0 and u >= -8}

	def inside(u: int, v: int) -> bool:
		return (u, v) in body or (u >= 0 and (-1 - u, v) in body)

	border = {(u, v) for (u, v) in body if not all(inside(u + dx, v + dy) for dx, dy in N4)}
	for (u, v) in body:
		a = -u
		near = any((u + dx if u + dx < 0 else -1 - u - dx, v + dy) in border for dx in (-1, 0, 1) for dy in (-1, 0, 1))
		if (u, v) in border or (a == 7 and v <= 0):
			ch = 'O'
		elif near and not (a == 8 and FRAME_TOP + 1 < v < 0):
			if v == FRAME_TOP + 1 or a - v >= FRAME_CUT_TOP - 2:
				ch = 'Z'
			else:
				ch = 'X' if v > 0 and (a < 12 or v == FRAME_BOTTOM - 1 or a + v >= FRAME_CUT_BOTTOM - 2) else 'Y'
		else:
			ch = 'C' if v <= FRAME_TOP + 2 or a - v >= FRAME_CUT_TOP - 4 else 'B'
		g.set(u, v, ch)


def light_flow(g: Grid, frame: int, lit: bool) -> None:
	"""Luz con las balas (punto blanco con halo) que corren por LIGHT_PATH, una cada 4 casillas, 1 px por frame."""
	slot = light_hollow()
	for (u, v) in slot:
		edge = not all((u + dx, v + dy) in slot or (u + dx >= 0 and (-1 - u - dx, v + dy) in slot) for dx, dy in N4)
		g.set(u, v, ('g' if edge else 'h') if lit else ('e' if edge else 'f'))
	if not lit:
		return
	balls = [p for i, p in enumerate(LIGHT_PATH) if (i - frame - 1) % 4 == 0]
	for (u, v) in balls:
		for dx, dy in N4:
			if (u + dx, v + dy) in slot:
				g.set(u + dx, v + dy, 'i')
	for (u, v) in balls:
		g.set(u, v, 'j')


def body(frame: int, lit: bool) -> Grid:
	"""Todo menos el cuello."""
	g = Grid()
	heavy.drum(g, lit)
	frame_piece(g)
	magazine = magazine_hollow()
	for (u, v) in magazine:
		g.set(u, v, 'k')
	outline_hollow(g, magazine | light_hollow())
	# Hombro de la media luna, bajo el cuello: canto de oro y pintura
	for v, ch in ((-6, 'O'), (-5, 'Z'), (-4, 'C'), (-3, 'O')):
		g.put(-7, v, 'O' + ch * 6)
	heavy.rounds(g, frame - 1, lit, magazine)
	light_flow(g, frame, lit)
	g.mirror()
	return g


def cannon(frame: int, lit: bool = True) -> Grid:
	g = body(frame, lit)
	heavy.barrel(g, frame / FRAMES, 0, BARREL_TOP, RINGS)
	g.close_outline()
	return g


# ---------------------------------------------------------------- Mejora desde el nivel 2

TF_FPS = heavy.TF_FPS
TF_FRAMES = 56
# Tiempos (s) de cada paso de la mejora; ver transform_state()
PAINT_START, PAINT_END = 0.12, 0.50
NECK_IN, NECK_LOW = 0.36, 0.60
CASE_OUT, CASE_SET = 0.56, 0.80
TIPS_WIDEN, TIPS_SET = 0.72, 0.84
FRAME_RISE, FRAME_SET = 0.96, 1.36
BARREL_OUT, BARREL_SET = 1.12, 1.48
ROUNDS_DROP, ROUNDS_SET = 1.56, 1.68
LIGHT_ON, LIGHT_OFF = 1.78, 2.16
# Filas que se recoge el cuello del nivel 2 en la campana
NECK_DROP = 5
TF_EVENTS = (
	(NECK_LOW, 6, -7, 'steam'), (CASE_SET, 13, -20, 'spark'), (FRAME_SET, 9, -20, 'spark'), (FRAME_SET, 15, -17, 'steam'),
	(BARREL_SET, 7, -20, 'spark'), (BARREL_SET, 7, -8, 'steam'), (ROUNDS_SET, 12, 4, 'spark'), (ROUNDS_SET, 14, 6, 'steam'),
)


def _painted_moon() -> dict:
	"""La media luna del nivel 2, con la misma forma, ya negra y con el filo de oro."""
	mask = heavy.moon_mask()

	def inside(u: int, v: int) -> bool:
		return (u, v) in mask or (u >= 0 and (-1 - u, v) in mask)

	tones = heavy.relief(mask, BLACK)
	for (u, v), ch in tones.items():
		if ch == 'O':
			continue
		if not inside(u, v - 2) or not inside(u - 1, v - 1):
			tones[(u, v)] = 'Z'
		elif not inside(u, v + 2) or not inside(u - 1, v + 1):
			tones[(u, v)] = 'X'
		elif not inside(u - 2, v):
			tones[(u, v)] = 'Y'
	return tones


def _level2_body(t: float) -> Grid:
	"""El nivel 2 sin cuello: la pintura negra avanza por la media luna y los cargadores se estiran hacia arriba."""
	g = Grid()
	lift = round(3 * heavy.ease(t, CASE_OUT, CASE_SET))
	heavy.drum(g, False)
	heavy.magazine(g, 0, lift)
	heavy.rounds(g, 0, False, heavy.magazine_window(lift))
	heavy.moon(g, 0, False)
	reach = heavy.ease(t, PAINT_START, PAINT_END) * 15
	slot = slot_mask()
	slot_border = {(u + dx, v + dy) for (u, v) in slot for dx, dy in N4}
	for (u, v), ch in _painted_moon().items():
		if t >= PAINT_START and -u <= reach and (u, v) not in slot | slot_border:
			g.set(u, v, ch)
	g.mirror()
	return g


def _widen_tips(g: Grid, level3: Grid, inset: int) -> None:
	"""Las puntas de la media luna pasan a ser el fondo del marco, aún `inset` px más estrechas."""
	for v in range(1, FRAME_BOTTOM + 1):
		for a in range(5, FRAME_OUT + 1):
			ch = level3.get(-a if a < HOLLOW_OUT else -a - inset, v)
			if inset and a == HOLLOW_OUT and v < HOLLOW_BOTTOM:
				ch = 'O'
			g.rows[v + CENTER_Y][CENTER_X - a] = ch
			g.rows[v + CENTER_Y][CENTER_X + a - 1] = g.right.get(ch, ch)


def transform_state(t: float) -> Grid:
	"""El cañón a los t segundos de la mejora: cada pieza del nivel 2 pasa a una del 3. La pintura negra con filo de
	oro corre del centro a las puntas de la media luna; el cuello se recoge en la campana; los cargadores se estiran
	hacia arriba; las puntas se ensanchan y suben por fuera de ellos hasta cerrar el marco, abriendo a su paso la ranura
	de luz; el cuello sale girando, más largo; las balas bajan un paso, y la luz se enciende y se apaga en el reposo."""
	g = _level2_body(t)
	if t >= TIPS_WIDEN:
		# Las balas empiezan donde las deja el nivel 2 y bajan 3 px hasta el reposo
		level3 = body((1 + round(3 * heavy.ease(t, ROUNDS_DROP, ROUNDS_SET))) % FRAMES, False)
		if t < FRAME_RISE:
			_widen_tips(g, level3, int(t < TIPS_SET))
		else:
			# El marco va 4 filas por delante de lo que envuelve
			front = round(1 - 25 * (t - FRAME_RISE) / (FRAME_SET - FRAME_RISE))
			for y in range(heavy.HEIGHT):
				for x in range(heavy.WIDTH):
					a = CENTER_X - x if x < CENTER_X else x - CENTER_X + 1
					if y - CENTER_Y >= front + (0 if a > HOLLOW_OUT else 4):
						g.rows[y][x] = level3.rows[y][x]
	out = heavy.ease(t, BARREL_OUT, BARREL_SET)
	if out > 0.0:
		drop = round(heavy.BARREL_TOP + NECK_DROP - BARREL_TOP - 8 * out)
		heavy.barrel(g, round(12 * (1 - out)) / 4 % 1, drop, BARREL_TOP, RINGS)
	else:
		heavy.barrel(g, 0.0, round(NECK_DROP * heavy.ease(t, NECK_IN, NECK_LOW)))
	g.close_outline()
	return g


def transform_frames() -> tuple:
	"""Las dos capas de la mejora: la placa (la misma en los dos niveles) y los frames del cañón."""
	parts = heavy.particles(TF_EVENTS)
	rest, lit = cannon(0, False).image(), cannon(0).image()
	cannons = []
	for f in range(TF_FRAMES):
		t = f / TF_FPS
		# La luz se enciende y se apaga fundida, como en el juego al arrancar y parar los tubos
		glow = heavy.ease(t, LIGHT_ON, LIGHT_ON + 0.12) - heavy.ease(t, LIGHT_ON + 0.18, LIGHT_OFF)
		frame = heavy.framed(transform_state(t).image() if glow <= 0.0 else Image.blend(rest, lit, glow))
		heavy.draw_particles(frame, parts, t, PAL)
		cannons.append(frame)
	# El último frame es la torreta nueva en reposo
	cannons[-1] = heavy.framed(rest)
	return heavy.framed(heavy.plate().image()), cannons


# ---------------------------------------------------------------- Salida

def build() -> dict:
	on = [cannon(f).image() for f in range(FRAMES)]
	off = [cannon(f, False).image() for f in range(FRAMES)]
	icon = heavy.plate().image()
	icon.alpha_composite(off[0])
	back, cannons = transform_frames()
	return {
		'minigun_cannon_sheet.png': light.strip([heavy.crop(i, CANNON_WIDTH, CANNON_HEIGHT) for i in on]),
		'minigun_cannon_off_sheet.png': light.strip([heavy.crop(i, CANNON_WIDTH, CANNON_HEIGHT) for i in off]),
		'minigun_cannon_neck_sheet.png': light.strip(
				[heavy.crop(heavy.neck_image(i, f, BARREL_TOP, RINGS), CANNON_WIDTH, CANNON_HEIGHT) for f, i in enumerate(off)]),
		'minigun_full_up.png': heavy.crop(icon, CANNON_WIDTH, CANNON_HEIGHT),
		'minigun_flash_sheet.png': light.strip(
				[heavy.from_rows(r, 16, 16, 2, heavy.FLASH_BOTTOM - len(r), PAL) for r in heavy.FLASH]),
		'minigun_bullet_sheet.png': light.strip([heavy.from_rows(r, 6, 12, 0, 1, PAL) for r in heavy.BULLET]),
		'minigun_impact_sheet.png': light.strip(heavy.impact_frames(PAL)),
		'minigun_transform_sheet.png': light.strip([back] + cannons),
	}


def write_effect_frames(name: str, count: int, w: int, h: int, loop: bool, fps: float) -> None:
	"""SpriteFrames de una tira de efecto (fogonazo, bala o impacto), con una sola animación `default`."""
	out = ['[gd_resource type="SpriteFrames" format=3]', '',
			'[ext_resource type="Texture2D" path="res://%sminigun_%s_sheet.png" id="1"]' % (OUT_DIR, name), '']
	for i in range(count):
		out += ['[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]' % i, 'atlas = ExtResource("1")',
				'region = Rect2(%d, 0, %d, %d)' % (i * w, w, h), '']
	frames = ', '.join('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % i for i in range(count))
	out += ['[resource]', 'animations = [{\n"frames": [%s],\n"loop": %s,\n"name": &"default",\n"speed": %s\n}]'
			% (frames, str(loop).lower(), fps), '']
	with open('%sminigun_level3_%s.tres' % (FRAMES_DIR, name), 'w', encoding='utf-8', newline='\n') as f:
		f.write('\n'.join(out))


def preview(out_dir: str) -> None:
	"""Lámina ×8 (los cuatro frames y el reposo, con la placa) y GIF de la mejora."""
	os.makedirs(out_dir, exist_ok=True)
	scale = 8
	width, height = heavy.WIDTH * scale, heavy.HEIGHT * scale
	grids = [cannon(f) for f in range(FRAMES)] + [cannon(0, False)]
	sheet = Image.new('RGBA', (len(grids) * width, height), (20, 18, 40, 255))
	for i, g in enumerate(grids):
		tile = heavy.plate().image()
		tile.alpha_composite(g.image())
		sheet.alpha_composite(tile.resize((width, height), Image.NEAREST), (i * width, 0))
	sheet.save(os.path.join(out_dir, 'minigun_nivel3_lamina.png'))
	back, fronts = transform_frames()
	frames = []
	for front in fronts:
		img = Image.new('RGBA', back.size, (20, 18, 40, 255))
		img.alpha_composite(back)
		img.alpha_composite(front)
		frames.append(img.resize((img.width * scale, img.height * scale), Image.NEAREST).convert('RGB'))
	frames[0].save(os.path.join(out_dir, 'minigun_nivel3_mejora.gif'), save_all=True, append_images=frames[1:],
			duration=[500] + [40] * (TF_FRAMES - 2) + [900], loop=0)


def main() -> None:
	if len(sys.argv) > 2 and sys.argv[1] == '--preview':
		preview(sys.argv[2])
		return
	os.makedirs(OUT_DIR, exist_ok=True)
	for name, img in build().items():
		img.save(OUT_DIR + name)
		print('Guardado ' + OUT_DIR + name)
	heavy.write_cannon_frames(FRAMES_DIR + 'minigun_level3_cannon.tres', OUT_DIR, CANNON_HEIGHT)
	write_effect_frames('flash', len(heavy.FLASH), 16, 16, False, 20.0)
	write_effect_frames('bullet', len(heavy.BULLET), 6, 12, True, 12.0)
	write_effect_frames('impact', 4, 16, 16, False, 16.0)
	write_sprite_frames(FRAMES_DIR + 'minigun_level3_transform.tres', TF_FRAMES + 1, heavy.TF_SIZE,
			[('base', [0] * TF_FRAMES, float(TF_FPS)), ('cannon', list(range(1, TF_FRAMES + 1)), float(TF_FPS))],
			'res://' + OUT_DIR + 'minigun_transform_sheet.png')


if __name__ == '__main__':
	main()
