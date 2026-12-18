"""Genera los sprites del Reactor (nivel 3 del Disintegrator).

Uso (desde la raíz del proyecto):
	python scripts/tools/make_disintegrator_level3.py
	python scripts/tools/make_disintegrator_level3.py --preview=<carpeta>   # escribe ahí en vez de en assets/

Escribe en assets/sprites/turrets/disintegrator_level3/: disint_base.png (la placa
del Reactor, que no se regenera), disint_cannon_idle_sheet.png (4 frames: todo apagado y un brillo
que cruza el cristal), disint_cannon_fire_l1/l2/l3_sheet.png (2 frames que laten: tubos
traseros, más los delanteros, más el núcleo), disint_full_up.png (icono: placa con el
cañón en reposo) y disint_transform_sheet.png (mejora desde el Aniquilador, 58 frames de 64x64
de la placa y detrás 58 del cañón), con su resources/sprite_frames/disintegrator_level3_transform.tres. El haz, la boca, el impacto y la muerte son los del Aniquilador.
"""
import math
import os
import shutil
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC_DIR = os.path.join(ROOT, "assets", "sprites", "turrets", "disintegrator_fusion")
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "turrets", "disintegrator_level3")

SIZE = 32
CX, CY = 16.0, 15.0
CORE_R = 6.2
IDLE_FRAMES = 4
FIRE_FRAMES = 2


def hexc(h: str, a: int = 255) -> tuple:
	h = h.lstrip("#")
	return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


OUTLINE = hexc("0c0e16")
M_LIGHT = hexc("96a2b6")
M_MID = hexc("606a7c")
M_DARK = hexc("343a4a")
M_HI = hexc("c4cede")
G0 = hexc("8c641e")
G1 = hexc("ecb23c")
G2 = hexc("ffd25a")
G3 = hexc("fff0b4")
G4 = hexc("fff5fc")
WHITE = hexc("ffffff")

# Color de los condensadores encendidos según el nivel del haz: (frame 0, frame 1 que late)
ROD_ON = {1: (G2, G3), 2: (G3, G4), 3: (G4, WHITE)}
# Núcleo encendido (nivel 3): (brillo, cristal, centro) en cada frame
CORE_ON = [(WHITE, G4, G3), (WHITE, WHITE, G4)]
# Núcleo apagado: cristal gris, nunca negro
CORE_OFF = (M_LIGHT, M_MID, M_DARK)
# Posiciones del brillo de reposo sobre la diagonal del cristal (None = sin brillo)
GLINT_STEPS = [-2.5, 0.0, 2.5, None]


class Canvas:
	"""Pinta por piezas: cada pieza deja su contorno alrededor y luego se rellena."""

	def __init__(self) -> None:
		self.im = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
		self.px = self.im.load()

	def part(self, mask: set, shade) -> None:
		mask = {(x, y) for (x, y) in mask if 0 <= x < SIZE and 0 <= y < SIZE}
		for (x, y) in mask:
			for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
				q = (x + dx, y + dy)
				if q not in mask and 0 <= q[0] < SIZE and 0 <= q[1] < SIZE:
					self.px[q] = OUTLINE
		for (x, y) in mask:
			c = shade(x, y)
			if c is not None:
				self.px[x, y] = c

	def put(self, x: int, y: int, c: tuple) -> None:
		if 0 <= x < SIZE and 0 <= y < SIZE:
			self.px[x, y] = c

	def finish(self) -> Image.Image:
		# Contorno exterior cerrado
		out = self.im.copy()
		opx = out.load()
		for y in range(SIZE):
			for x in range(SIZE):
				if self.px[x, y][3]:
					continue
				for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
					q = (x + dx, y + dy)
					if 0 <= q[0] < SIZE and 0 <= q[1] < SIZE and self.px[q][3] and self.px[q] != OUTLINE:
						opx[x, y] = OUTLINE
						break
		return out


def rect(x0: int, y0: int, x1: int, y1: int) -> set:
	return {(x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1)}


def ring_light(x: int, y: int) -> float:
	# > 0 en la mitad que mira a la luz (arriba a la izquierda)
	th = math.atan2(y + 0.5 - CY, x + 0.5 - CX)
	return math.cos(th + math.radians(135))


def draw_cannon(level: int, frame: int, glint: float = None, only: str = None) -> Image.Image:
	"""level 0 = reposo (todo apagado); 1-3 = nivel del haz. frame elige el latido. Con only se pinta
	solo esa pieza (rod_-1_-1 y demás condensadores por su diagonal, tail, nozzle o core), sola y con su
	contorno, para la animación de mejora."""
	cv = Canvas()
	# Cuatro condensadores en diagonal (X): el nivel 1 enciende los traseros, el 2 los delanteros
	for (sx, sy) in [(-1, 1), (1, 1), (-1, -1), (1, -1)]:
		rear = sy > 0
		on = level >= (1 if rear else 2)
		band_c = ROD_ON[level][frame] if on else M_DARK
		cap_c = band_c if on else M_MID
		rod = set()
		for y in range(SIZE):
			for x in range(SIZE):
				dx, dy = x + 0.5 - CX, y + 0.5 - CY
				along = (dx * sx + dy * sy) / math.sqrt(2)
				perp = (dx * sy - dy * sx) / math.sqrt(2)
				if 6 <= along <= 14.5 and abs(perp) <= 2.2:
					rod.add((x, y))

		def rod_shade(x, y, sx=sx, sy=sy, band_c=band_c, cap_c=cap_c):
			dx, dy = x + 0.5 - CX, y + 0.5 - CY
			along = (dx * sx + dy * sy) / math.sqrt(2)
			if along > 12.3:
				return cap_c
			if 8.5 <= along <= 10.5:
				return band_c
			return M_LIGHT if ring_light(x, y) > 0 else M_MID
		if only in (None, "rod_%d_%d" % (sx, sy)):
			cv.part(rod, rod_shade)
	# Cola trasera corta con dos rejillas
	tail = rect(12, 22, 19, 27) | rect(13, 28, 18, 28)
	if only in (None, "tail"):
		cv.part(tail, lambda x, y: M_DARK if y in (24, 26) and 13 <= x <= 18 else (M_LIGHT if x < 16 else M_MID))
	# Boquilla delantera con ranura; el haz sale de la luz de la punta
	nozzle = rect(13, 2, 18, 7) | rect(14, 1, 17, 1)
	if only in (None, "nozzle"):
		cv.part(nozzle, lambda x, y: M_DARK if x in (15, 16) and y >= 3 else (M_LIGHT if x < 16 else M_MID))
		cv.put(15, 1, G3 if level else G0)
		cv.put(16, 1, G2 if level else G0)
	# Núcleo redondo: aro de metal y cristal, apagado hasta el nivel 3
	core = {(x, y) for y in range(SIZE) for x in range(SIZE) if math.hypot(x + 0.5 - CX, y + 0.5 - CY) <= CORE_R}
	light, dark, inner = CORE_ON[frame] if level >= 3 else CORE_OFF

	def core_shade(x, y):
		dx, dy = x + 0.5 - CX, y + 0.5 - CY
		r = math.hypot(dx, dy)
		if r > 5.0:
			return M_LIGHT if ring_light(x, y) > 0 else M_MID
		if glint is not None:
			# Brillo de reposo: una raya de 2 px perpendicular a la diagonal que la cruza
			along = (dx + dy) / math.sqrt(2)
			perp = (dx - dy) / math.sqrt(2)
			if abs(along - glint) < 0.75 and abs(perp) < 1.1:
				return M_HI
		if dx < -0.5 and dy < -0.5 and r > 1.8:
			return light
		return inner if r < 2.2 else dark
	if only in (None, "core"):
		cv.part(core, core_shade)
	return cv.finish()


# ---------------------------------------------------------------- Mejora del Aniquilador al Reactor

TF_SIZE = 64
TF_OFF = (TF_SIZE - SIZE) // 2
TF_FPS = 25
TF_FRAMES = 58
SPARK_LIFE = 0.3
STEAM_LIFE = 0.24
GOLD = {hexc(c)[:3] for c in ("ffd25a", "ecb23c", "8c641e", "fff0b4", "28182e")}
# Al apagarse (paso 1): prismas de oro a gris de cristal, luz de la garra a tapa, luz del depósito a banda
DIM_PRISM = {"ffd25a": M_LIGHT, "ecb23c": M_LIGHT, "8c641e": M_MID, "28182e": M_DARK, "fff0b4": M_HI}
DIM_CLAW = {"ffd25a": M_MID}
DIM_TANK = {"ecb23c": M_DARK}
# Uniones de los condensadores con el núcleo (along = 6 en cada diagonal)
JOINTS = [(CX + sx * 4.24, CY + sy * 4.24) for (sx, sy) in [(-1, -1), (1, -1), (-1, 1), (1, 1)]]
# Chispas y vapor: (instante, x, y, tipo), en coordenadas del cañón de 32x32
TF_EVENTS = [(0.72, CX + dx, CY + dy, "spark") for (dx, dy) in [(-4, -4), (4, -4), (-5, 2), (5, 2)]]
TF_EVENTS += [(1.88, x, y, kind) for (x, y) in JOINTS for kind in ("spark", "steam")]


def smooth(t0: float, t1: float, t: float) -> float:
	u = min(1.0, max(0.0, (t - t0) / (t1 - t0)))
	return u * u * (3 - 2 * u)


def lerp(a, b, u: float):
	if isinstance(a, tuple):
		return tuple(lerp(x, y, u) for x, y in zip(a, b))
	return a + (b - a) * u


class Piece:
	"""Pieza recortada de un sprite de 32x32. full: con su contorno, tal cual (se usa quieta). fill: sin el
	contorno del borde (se usa movida, girada o estirada, y se le vuelve a poner el contorno). native:
	(centro, ángulo, (ancho, largo)) de la pieza en su sitio, medido sobre su eje."""

	def __init__(self, full: dict, fill: dict, angle: float = 0.0) -> None:
		self.full = full
		self.fill = fill
		a = math.radians(angle)
		ax, ay = math.sin(a), -math.cos(a)
		pts = [(x + 0.5, y + 0.5) for (x, y) in fill]
		c = (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))
		along = [(p[0] - c[0]) * ax + (p[1] - c[1]) * ay for p in pts]
		perp = [(p[0] - c[0]) * -ay + (p[1] - c[1]) * ax for p in pts]
		cx = c[0] + ax * (max(along) + min(along)) / 2 - ay * (max(perp) + min(perp)) / 2
		cy = c[1] + ay * (max(along) + min(along)) / 2 + ax * (max(perp) + min(perp)) / 2
		self.native = ((cx, cy), angle, (max(perp) - min(perp) + 1, max(along) - min(along) + 1))


def recolor(px: dict, table: dict, u: float) -> dict:
	"""Lleva los colores de table hacia su destino (u de 0 a 1) en pasos de color mezclado."""
	if u <= 0:
		return px
	out = {}
	for p, c in px.items():
		key = "%02x%02x%02x" % c[:3]
		if key in table:
			c = tuple(round(lerp(c[i], table[key][i], round(u * 5) / 5)) for i in range(3)) + (255,)
		out[p] = c
	return out


def annihilator_pieces() -> dict:
	"""Recorta en piezas el cañón del Aniquilador (frame 0 del reposo)."""
	src = Image.open(os.path.join(SRC_DIR, "disint_cannon_idle_sheet.png")).convert("RGBA").crop((0, 0, SIZE, SIZE))
	spx = src.load()
	own = {}
	for y in range(SIZE):
		for x in range(SIZE):
			c = spx[x, y]
			if c[3] == 0 or c == OUTLINE:
				continue
			if (x, y) in ((15, 3), (16, 3)):
				own[(x, y)] = "spark"
			elif y <= 16 and x <= 8:
				own[(x, y)] = "claw_l"
			elif y <= 16 and x >= 23:
				own[(x, y)] = "claw_r"
			elif x <= 8:
				own[(x, y)] = "tank_l"
			elif x >= 23:
				own[(x, y)] = "tank_r"
			elif c[:3] in GOLD and y <= 15:
				own[(x, y)] = "prism_l" if x <= 15 else "prism_r"
			else:
				own[(x, y)] = "body"
	pieces = {}
	for name in set(own.values()):
		full = {}
		fill = {}
		for y in range(SIZE):
			for x in range(SIZE):
				c = spx[x, y]
				if own.get((x, y)) == name:
					full[(x, y)] = fill[(x, y)] = c
				elif c == OUTLINE:
					near = [own.get((x + dx, y + dy)) for dx in (-1, 0, 1) for dy in (-1, 0, 1)]
					if name not in near:
						continue
					full[(x, y)] = c
					# Contorno de dentro de la pieza (rayas del cuerpo): se queda al moverla
					edge = any(spx[x + dx, y + dy][3] == 0 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
					if not edge and all(n in (None, name) for n in near):
						fill[(x, y)] = c
		pieces[name] = Piece(full, fill)
	return pieces


def reactor_pieces() -> dict:
	"""Piezas del Reactor en reposo (frame 0), cada una sola. El núcleo va en dos: aro y cristal."""
	def grab(im: Image.Image) -> dict:
		ipx = im.load()
		return {(x, y): ipx[x, y] for y in range(SIZE) for x in range(SIZE) if ipx[x, y][3]}

	pieces = {}
	for (sx, sy) in [(-1, -1), (1, -1), (-1, 1), (1, 1)]:
		full = grab(draw_cannon(0, 0, GLINT_STEPS[0], "rod_%d_%d" % (sx, sy)))
		# Eje de la pieza: el ángulo lleva la vertical a su diagonal
		angle = 45.0 * (sx * sy)
		pieces["rod_%d_%d" % (sx, sy)] = Piece(full, {p: c for p, c in full.items() if c != OUTLINE}, angle)
	for name in ("tail", "nozzle"):
		full = grab(draw_cannon(0, 0, GLINT_STEPS[0], name))
		pieces[name] = Piece(full, {p: c for p, c in full.items() if c != OUTLINE})
	core = grab(draw_cannon(0, 0, GLINT_STEPS[0], "core"))
	crystal = {(x, y): c for (x, y), c in core.items() if math.hypot(x + 0.5 - CX, y + 0.5 - CY) <= 5.0}
	ring = {p: c for p, c in core.items() if p not in crystal}
	pieces["ring"] = Piece(ring, {p: c for p, c in ring.items() if c != OUTLINE})
	pieces["crystal"] = Piece(crystal, crystal)
	return pieces


def place(piece: Piece, center: tuple, angle: float, size: tuple) -> dict:
	"""Relleno de la pieza llevado a center, girado a angle y con su ancho y largo en size. Muestreo del
	píxel más cercano, sin huecos (se recorre la salida)."""
	(ncx, ncy), nang, (nw, nl) = piece.native
	a = math.radians(angle)
	na = math.radians(nang)
	sw, sl = size[0] / nw, size[1] / nl
	out = {}
	for y in range(-TF_OFF, SIZE + TF_OFF):
		for x in range(-TF_OFF, SIZE + TF_OFF):
			dx, dy = x + 0.5 - center[0], y + 0.5 - center[1]
			# A los ejes de la pieza (ancho, largo), se deshace la escala y se vuelve al giro original
			u = (dx * math.cos(a) + dy * math.sin(a)) / sw
			v = (-dx * math.sin(a) + dy * math.cos(a)) / sl
			qx = ncx + u * math.cos(na) - v * math.sin(na)
			qy = ncy + u * math.sin(na) + v * math.cos(na)
			q = (math.floor(qx), math.floor(qy))
			if q in piece.fill:
				out[(x, y)] = piece.fill[q]
	return out


class Morph:
	"""Una pieza del Aniquilador que se convierte en una del Reactor. keys: [(t, centro, ángulo, tamaño)];
	hasta swap se ve la vieja (old) y desde swap la nueva (new), en la misma caja."""

	def __init__(self, old, new, keys: list, swap: float) -> None:
		self.old = old
		self.new = new
		self.keys = keys
		self.swap = swap

	def state(self, t: float) -> tuple:
		if t <= self.keys[0][0]:
			return self.keys[0][1:]
		for k0, k1 in zip(self.keys, self.keys[1:]):
			if t <= k1[0]:
				u = smooth(k0[0], k1[0], t)
				return lerp(k0[1], k1[1], u), lerp(k0[2], k1[2], u), lerp(k0[3], k1[3], u)
		return self.keys[-1][1:]


def _particles(events: list) -> list:
	import random
	rnd = random.Random(7)
	parts = []
	for (t0, x, y, kind) in events:
		for _ in range(3 if kind == "spark" else 2):
			ang = rnd.uniform(0, 2 * math.pi) if kind == "spark" else rnd.uniform(-2.4, -0.7)
			speed = rnd.uniform(25, 45) if kind == "spark" else rnd.uniform(8, 16)
			parts.append((t0, x, y, kind, math.cos(ang) * speed, math.sin(ang) * speed))
	return parts


def transform_frames() -> tuple:
	"""Mejora del Aniquilador al Reactor en dos capas: (placa, cañón). La placa no cambia; el cañón (con
	las chispas y el vapor) gira en el juego hacia donde apuntaba la torreta."""
	old = annihilator_pieces()
	new = reactor_pieces()

	def key(p: Piece, t: float) -> tuple:
		return (t,) + p.native

	# Paso 2: los prismas se juntan en el centro; luego se redondean hasta ser el cristal
	cr = new["crystal"]
	prism_morphs = []
	for side, dx in (("prism_l", -2.0), ("prism_r", 2.0)):
		p = old[side]
		prism_morphs.append(Morph(p, None, [key(p, 0.36), (0.56, (CX + dx, CY), 0.0, p.native[2])], 99.0))
	union = (cr.native[2][0], old["prism_l"].native[2][1])
	crystal_morph = Morph(None, cr, [(0.56, cr.native[0], 0.0, union), key(cr, 0.72)], 0.56)
	# Paso 3: las garras giran hacia fuera hasta la diagonal de delante y se enderezan en condensadores.
	# Paso 4: los depósitos bajan, giran hasta la diagonal de atrás y se alargan.
	limbs = [("claw_l", "rod_-1_-1", 0.84, 1.08, 1.28), ("claw_r", "rod_1_-1", 0.84, 1.08, 1.28),
			("tank_l", "rod_-1_1", 1.00, 1.24, 1.44), ("tank_r", "rod_1_1", 1.00, 1.24, 1.44)]
	limb_morphs = []
	for o, n, t0, t1, t2 in limbs:
		po, pn = old[o], new[n]
		limb_morphs.append(Morph(po, pn, [key(po, t0), (t1, pn.native[0], pn.native[1], po.native[2]),
				key(pn, t2)], t1))
	# Paso 5: el cuerpo se estrecha y baja hasta ser la cola; la boquilla sube de detrás del núcleo.
	pb, pt = old["body"], new["tail"]
	body_morph = Morph(pb, pt, [key(pb, 1.36), key(pt, 1.80)], 1.58)
	pz = new["nozzle"]
	nozzle_morph = Morph(None, pz, [(1.44, (pz.native[0][0], pz.native[0][1] + 9), 0.0, pz.native[2]),
			key(pz, 1.84)], 1.44)
	# El aro del núcleo sube de detrás del cuerpo
	pr = new["ring"]
	ring_bottom = max(y for (x, y) in pr.full)
	ring_morph = Morph(None, pr, [(0.56, (pr.native[0][0], pr.native[0][1] + 6), 0.0, pr.native[2]),
			key(pr, 0.80)], 0.56)
	parts = _particles(TF_EVENTS)
	base_img = Image.open(os.path.join(SRC_DIR, "disint_base.png")).convert("RGBA")
	bases = []
	cannons = []
	for f in range(TF_FRAMES):
		t = f / TF_FPS
		dim = smooth(0.0, 0.36, t)
		# "Clac" de 1 px: el cañón baja un píxel dos frames
		clac = 1 if (0.72 <= t < 0.80 or 1.88 <= t < 1.96) else 0
		layers = []  # (píxeles, volver a poner el contorno, nombre, última fila que se ve)

		def draw(m: Morph, name: str = "", table: dict = None) -> None:
			if m.old is None and t < m.keys[0][0]:
				return
			center, angle, size = m.state(t)
			piece = m.old if (m.old is not None and t < m.swap) else m.new
			if piece is m.old and t <= m.keys[0][0]:
				# Quieta en su sitio: tal cual, con su contorno
				px, outline = piece.full, False
			elif piece is m.new and t >= m.keys[-1][0]:
				px, outline = piece.full, False
			else:
				px, outline = place(piece, center, angle, size), True
			if table is not None and piece is m.old:
				px = recolor(px, table, dim)
			# El aro sale del cuerpo: se ve lo que ha subido por encima de donde acabará su borde de abajo
			clip = ring_bottom - round(center[1] - pr.native[0][1]) if name == "ring" else 99
			layers.append((px, outline, name, clip))

		# De abajo arriba: condensadores, boquilla, aro, cuerpo o cola, y cristal o prismas
		for m, o in zip(limb_morphs, limbs):
			draw(m, o[0], DIM_CLAW if o[0].startswith("claw") else DIM_TANK)
		draw(nozzle_morph, "nozzle")
		draw(body_morph, "body")
		draw(ring_morph, "ring")
		if t < 0.56:
			for m in prism_morphs:
				draw(m, "prism", DIM_PRISM)
			# La chispa de entre las puntas se apaga (es energía)
			fade = 1 - smooth(0.0, 0.36, t)
			if fade > 0.3:
				spark = recolor(old["spark"].full, {"ffd25a": G0}, 1 - fade)
				layers.append((spark, False, "spark", 99))
		else:
			draw(crystal_morph, "crystal")
		frame = Image.new("RGBA", (TF_SIZE, TF_SIZE), (0, 0, 0, 0))
		fpx = frame.load()
		ring_px = set()
		for px, outline, name, clip in layers:
			if outline:
				for (x, y) in px:
					for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
						q = (x + dx, y + dy)
						# El cristal no lleva contorno contra su aro (son una pieza)
						if q in px or (name == "crystal" and q in ring_px) or q[1] > clip:
							continue
						X, Y = q[0] + TF_OFF, q[1] + TF_OFF + clac
						if 0 <= X < TF_SIZE and 0 <= Y < TF_SIZE:
							fpx[X, Y] = OUTLINE
			for (x, y), c in px.items():
				if y > clip:
					continue
				X, Y = x + TF_OFF, y + TF_OFF + clac
				if 0 <= X < TF_SIZE and 0 <= Y < TF_SIZE:
					fpx[X, Y] = c
			if name == "ring":
				ring_px = {p for p in px if p[1] <= clip}
		for (t0, x, y, kind, vx, vy) in parts:
			age = t - t0
			life = SPARK_LIFE if kind == "spark" else STEAM_LIFE
			if not 0 <= age < life:
				continue
			X = round(TF_OFF + x + vx * age)
			Y = round(TF_OFF + y + vy * age)
			if kind == "spark":
				col = G2 if age < life / 2 else G0
				size = 1
			else:
				col = (150, 158, 176, round(128 * (1 - age / life)))
				size = 2
			for dx in range(size):
				for dy in range(size):
					if 0 <= X + dx < TF_SIZE and 0 <= Y + dy < TF_SIZE:
						frame.alpha_composite(Image.new("RGBA", (1, 1), col), (X + dx, Y + dy))
		cannons.append(frame)
		based = Image.new("RGBA", (TF_SIZE, TF_SIZE), (0, 0, 0, 0))
		based.alpha_composite(base_img, (TF_OFF, TF_OFF))
		bases.append(based)
	# El último frame es el Reactor en reposo
	last = Image.new("RGBA", (TF_SIZE, TF_SIZE), (0, 0, 0, 0))
	last.alpha_composite(draw_cannon(0, 0, GLINT_STEPS[0]), (TF_OFF, TF_OFF))
	cannons[-1] = last
	return bases, cannons


def sheet(frames: list) -> Image.Image:
	w, h = frames[0].size
	out = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
	for i, f in enumerate(frames):
		out.alpha_composite(f, (i * w, 0))
	return out


def write_transform_frames(path: str, texture: str) -> None:
	"""SpriteFrames de la mejora: una hoja con los frames de la placa y detrás los del cañón, en las
	animaciones "base" y "cannon" (sin bucle). Conserva la cabecera (uid) si ya existe."""
	if os.path.exists(path):
		with open(path, encoding="utf-8") as f:
			header = [ln for ln in f.read().split("\n") if ln.startswith("[gd_resource") or ln.startswith("[ext_resource")]
	else:
		header = ['[gd_resource type="SpriteFrames" format=3]',
				'[ext_resource type="Texture2D" path="%s" id="1"]' % texture]
	out = [header[0], "", *header[1:], ""]
	for i in range(TF_FRAMES * 2):
		out += ['[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]' % i, 'atlas = ExtResource("1")',
				"region = Rect2(%d, 0, %d, %d)" % (i * TF_SIZE, TF_SIZE, TF_SIZE), ""]
	blocks = []
	for name, first in (("base", 0), ("cannon", TF_FRAMES)):
		frames = ", ".join('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % i
				for i in range(first, first + TF_FRAMES))
		blocks.append('{\n"frames": [%s],\n"loop": false,\n"name": &"%s",\n"speed": %s\n}' % (frames, name, float(TF_FPS)))
	out += ["[resource]", "animations = [" + ", ".join(blocks) + "]", ""]
	with open(path, "w", encoding="utf-8", newline="\n") as f:
		f.write("\n".join(out))


def main() -> None:
	out_dir = OUT_DIR
	for arg in sys.argv[1:]:
		if arg.startswith("--preview="):
			out_dir = arg.split("=", 1)[1]
	os.makedirs(out_dir, exist_ok=True)
	# La placa es la del Reactor, con sus cuatro cruces (la del Aniquilador ya no tiene las de delante):
	# no se toca, solo se copia al ensayar en otra carpeta
	own_base = os.path.join(OUT_DIR, "disint_base.png")
	if out_dir != OUT_DIR:
		shutil.copyfile(own_base, os.path.join(out_dir, "disint_base.png"))
	idle = [draw_cannon(0, 0, g) for g in GLINT_STEPS]
	sheet(idle).save(os.path.join(out_dir, "disint_cannon_idle_sheet.png"))
	for level in (1, 2, 3):
		frames = [draw_cannon(level, f) for f in range(FIRE_FRAMES)]
		sheet(frames).save(os.path.join(out_dir, "disint_cannon_fire_l%d_sheet.png" % level))
	icon = Image.open(own_base).convert("RGBA")
	icon.alpha_composite(draw_cannon(0, 0))
	icon.save(os.path.join(out_dir, "disint_full_up.png"))
	# Mejora del Aniquilador al Reactor
	bases, cannons = transform_frames()
	tf_sheet = os.path.join(out_dir, "disint_transform_sheet.png")
	sheet(bases + cannons).save(tf_sheet)
	if out_dir == OUT_DIR:
		write_transform_frames(os.path.join(ROOT, "resources", "sprite_frames", "disintegrator_level3_transform.tres"),
				"res://assets/sprites/turrets/disintegrator_level3/disint_transform_sheet.png")
	print("Escrito en", out_dir)


if __name__ == "__main__":
	main()
