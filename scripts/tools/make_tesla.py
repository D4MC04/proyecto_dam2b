"""Genera los sprites de la Tesla (nivel 1): bobinas gemelas con un cristal en columna sobre un rombo en relieve.

Uso (desde la raíz del proyecto):
	python scripts/tools/make_tesla.py
	python scripts/tools/make_tesla.py --preview=<carpeta>   # escribe ahí en vez de en assets/

Escribe en assets/sprites/turrets/tesla/: tesla_base.png (lo que no cambia en ningún frame),
tesla_cannon_idle/charge/fire/cool_sheet.png (hojas de 32x32 con lo que cambia respecto a la base),
tesla_full_up.png (icono: base con el reposo) y tesla_bolt_0 a _3.png (rayo de 32x11 que se repite).
El impacto (tesla_impact_sheet.png) no lo toca.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "turrets", "tesla")

SIZE = 32
CX = CY = 15.5
IDLE_FRAMES = 6
CHARGE_FRAMES = 3
FIRE_FRAMES = 2
COOL_FRAMES = 2


def hexc(h: str, a: int = 255) -> tuple:
	h = h.lstrip("#")
	return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


OUTLINE = hexc("0c0e16")
M_DARK = hexc("343a4a")
M_MID = hexc("606a7c")
M_LIGHT = hexc("96a2b6")
M_HI = hexc("c4cede")
V_DEEP = hexc("3c2a8a")
V_DARK = hexc("5a3caa")
V_MID = hexc("7a5ae6")
V_LIGHT = hexc("c0aaff")
V_PALE = hexc("e0d4ff")
WHITE = hexc("f4f0ff")
CYAN_D = hexc("1c7496")
CYAN = hexc("40e0f0")
CYAN_L = hexc("befaff")
V_RAMP = [V_DEEP, V_DARK, V_MID, V_LIGHT]
C_RAMP = [CYAN_D, CYAN, CYAN_L, WHITE]

# Torres de bobina a los lados, en las puntas del rombo.
TOWERS = [(5.5, 15.5), (25.5, 15.5)]
TOWER_R = 4.2
TOWER_CAP_R = 2.2
# Mitad del ancho del cristal a la altura del centro.
CRYSTAL_SIDE = 4.6


# --- Utilidades de píxel.
def paint(fn) -> Image.Image:
	im = Image.new("RGBA", (SIZE, SIZE))
	px = im.load()
	for y in range(SIZE):
		for x in range(SIZE):
			c = fn(x, y)
			if c:
				px[x, y] = c
	return im


def put(im: Image.Image, pts: list, col: tuple) -> None:
	for p in pts:
		if 0 <= p[0] < SIZE and 0 <= p[1] < SIZE:
			im.putpixel((int(p[0]), int(p[1])), col)


def outline(body: Image.Image) -> Image.Image:
	# Contorno de 1 px (4 vecinos) alrededor de lo opaco.
	out = Image.new("RGBA", (SIZE, SIZE))
	bp, op = body.load(), out.load()
	for y in range(SIZE):
		for x in range(SIZE):
			if bp[x, y][3]:
				op[x, y] = bp[x, y]
				continue
			for ax, ay in ((1, 0), (-1, 0), (0, 1), (0, -1)):
				nx, ny = x + ax, y + ay
				if 0 <= nx < SIZE and 0 <= ny < SIZE and bp[nx, ny][3]:
					op[x, y] = OUTLINE
					break
	return out


def zig(rng: random.Random, p0: tuple, p1: tuple, amp: float, step: float) -> list:
	# Puntos de un arco quebrado entre p0 y p1.
	dx, dy = p1[0] - p0[0], p1[1] - p0[1]
	length = math.hypot(dx, dy)
	if length < 1:
		return [p0, p1]
	n = max(1, int(length / step))
	nx, ny = -dy / length, dx / length
	pts = [p0]
	for i in range(1, n):
		t = i / n
		o = rng.uniform(-amp, amp)
		pts.append((p0[0] + dx * t + nx * o, p0[1] + dy * t + ny * o))
	pts.append(p1)
	return pts


def arc(im: Image.Image, rng: random.Random, p0: tuple, p1: tuple, core: tuple, amp: float, step: float, halo: bool = False) -> None:
	d = ImageDraw.Draw(im)
	pts = zig(rng, p0, p1, amp, step)
	if halo:
		d.line(pts, fill=hexc("7a5ae6", 110), width=3)
	d.line(pts, fill=core)
	d.point((round(p1[0]), round(p1[1])), fill=WHITE)


def pip(im: Image.Image, pts: list) -> None:
	# Piloto violeta: claro el primer píxel.
	for i, p in enumerate(pts):
		put(im, [p], V_LIGHT if i == 0 else V_MID)


# --- Placa: octógono de una pieza con borde biselado y un rombo en relieve que llega a las torres.
# Todo se mide en píxeles enteros desde el centro (ax, ay = 0 en las dos columnas y filas centrales):
# así las diagonales bajan exactamente 1 px por fila, sin tramos rectos junto a los vértices.
PLATE_HALF = 14      # medio lado del octógono
PLATE_DIAG = 19      # ax + ay máximo (esquinas cortadas)
RIM = 2              # ancho del borde biselado
RHOMB_FLOOR = 7      # ax + ay del suelo violeta del rombo
RHOMB_BAND = (9, 10)  # ax + ay de la banda en relieve (entre dos contornos, en 8 y 11)


def face_tone(left: bool, top: bool, diagonal: bool, light=M_LIGHT, mid=M_MID, dark=M_DARK) -> tuple:
	# Un tono por cara, con la luz arriba a la izquierda: sin píxeles sueltos entre tonos.
	if diagonal:
		return light if (left and top) else (dark if not (left or top) else mid)
	return light if (left or top) else dark


def make_plate() -> Image.Image:
	def fn(x, y):
		ax, ay = abs(x - CX) - 0.5, abs(y - CY) - 0.5
		left, top = x < CX, y < CY
		edge_side = PLATE_HALF - max(ax, ay)
		edge_diag = PLATE_DIAG - (ax + ay)
		edge = min(edge_side, edge_diag)
		if edge < 0:
			return None
		if edge == 0:
			return OUTLINE
		s = ax + ay
		if s <= RHOMB_FLOOR:
			return V_DEEP
		if s == RHOMB_FLOOR + 1 or s == RHOMB_BAND[1] + 1:
			return OUTLINE
		if RHOMB_BAND[0] <= s <= RHOMB_BAND[1]:
			return face_tone(left, top, True)
		if edge <= RIM:
			if edge_diag <= edge_side:
				return face_tone(left, top, True)
			# Caras rectas: arriba e izquierda con luz, abajo y derecha en sombra.
			return face_tone(left and ax >= ay, top and ay >= ax, False)
		return M_MID
	im = paint(fn)
	for (x, y) in ((8, 8), (22, 8), (8, 22), (22, 22)):
		pip(im, [(x, y), (x + 1, y)])
	return im


def draw_tower(im: Image.Image, tx: float, ty: float, cap: tuple, hi: tuple) -> None:
	# Torre de bobina: aro de metal con luz arriba a la izquierda, canal oscuro y casquete de color.
	def fn(x, y):
		dx, dy = x - tx, y - ty
		d = math.hypot(dx, dy)
		if d > TOWER_R or d < TOWER_CAP_R:
			return None
		if d < 2.9:
			return OUTLINE
		s = (-dx - dy) / (abs(dx) + abs(dy) + 0.01)
		return M_HI if s > 0.5 else (M_LIGHT if s > 0 else (M_DARK if s < -0.5 else M_MID))
	im.alpha_composite(outline(paint(fn)))
	for y in range(SIZE):
		for x in range(SIZE):
			if math.hypot(x - tx, y - ty) < TOWER_CAP_R:
				im.putpixel((x, y), cap)
	put(im, [(round(tx - 1.5), round(ty - 1.5))], hi)


def crystal_v(dx: float, dy: float) -> float:
	# Columna hexagonal afilada arriba y abajo: <= 1 es dentro.
	return max(abs(dx) / CRYSTAL_SIDE, (abs(dy) + abs(dx) * 0.9) / 8.6)


def draw_crystal(im: Image.Image, mode: str, rng: random.Random, filaments: list, glint) -> None:
	ramp = {"idle": V_RAMP, "cool": [V_DEEP, V_DEEP, V_DARK, V_MID], "hot": [V_DARK, V_MID, CYAN, CYAN_L], "fire": C_RAMP}[mode]
	table = {"idle": V_DEEP, "cool": V_DEEP, "hot": V_DARK, "fire": CYAN_D}[mode]
	edge = {"idle": V_PALE, "cool": V_LIGHT, "hot": CYAN_L, "fire": WHITE}[mode]

	def fn(x, y):
		dx, dy = x - CX, y - CY
		v = crystal_v(dx, dy)
		if v > 1:
			return None
		if v <= 0.4:
			return table
		# Cuatro caras: la de arriba a la izquierda, la más clara.
		idx = {(True, True): 3, (False, True): 2, (True, False): 1, (False, False): 0}[(dx < 0, dy < 0)]
		# Arista clara arriba a la izquierda.
		if dx < 0 and dy < 0 and (crystal_v(dx - 1, dy) > 1 or crystal_v(dx, dy - 1) > 1):
			return edge
		if glint is not None and abs(dx + dy - glint) < 0.7:
			return WHITE
		return ramp[idx]
	im.alpha_composite(outline(paint(fn)))
	# Filamentos de plasma dentro del cristal.
	layer = Image.new("RGBA", (SIZE, SIZE))
	d = ImageDraw.Draw(layer)
	for a in filaments:
		r = 0.0
		while crystal_v(math.cos(a) * (r + 0.5), math.sin(a) * (r + 0.5)) <= 0.92:
			r += 0.5
		tip = (CX + math.cos(a) * r, CY + math.sin(a) * r)
		d.line(zig(rng, (CX, CY), tip, 0.6, 1.6), fill=CYAN_L if mode in ("hot", "fire") else V_LIGHT)
	lp = layer.load()
	for y in range(SIZE):
		for x in range(SIZE):
			if lp[x, y][3] and crystal_v(x - CX, y - CY) <= 0.95:
				im.putpixel((x, y), lp[x, y])
	# Corazón brillante.
	core = 2.3 if mode == "fire" else 1.6
	for y in range(SIZE):
		for x in range(SIZE):
			dd = math.hypot(x - CX, y - CY)
			if dd <= core:
				if mode == "cool":
					col = V_MID if dd > 0.8 else V_LIGHT
				else:
					col = WHITE if dd <= 0.8 else (CYAN_L if mode in ("hot", "fire") else V_LIGHT)
				im.putpixel((x, y), col)


def draw_turret(state: str, step: int) -> Image.Image:
	# state: idle, charge, fire o cool. step: frame dentro de la animación.
	c = (step + 1) / CHARGE_FRAMES if state == "charge" else 0.0
	firing, cooling = state == "fire", state == "cool"
	rng = random.Random(sum(map(ord, state)) * 31 + step * 7 + 3)
	im = make_plate()
	# Torres encendidas: en reposo salta el arco de una y luego de la otra; al cargar, las dos.
	lit = []
	if state == "idle":
		lit = [0] if step in (0, 1) else ([1] if step in (3, 4) else [])
	elif c > 0:
		lit = [0] if step == 0 else [0, 1]
	elif firing:
		lit = [0, 1]
	for k, (tx, ty) in enumerate(TOWERS):
		on = k in lit
		cap = V_DEEP if cooling else (WHITE if firing else (CYAN if (c > 0 and on) else (V_LIGHT if on else V_DARK)))
		hi = V_DARK if cooling else (V_PALE if on or firing else V_MID)
		draw_tower(im, tx, ty, cap, hi)
	mode = "cool" if cooling else ("fire" if firing else ("hot" if c > 0.5 else "idle"))
	n = 0 if cooling else (6 if firing else (2 + int(c * 3)))
	filaments = [math.radians(step * 60 + k * 360 / max(n, 1) + 30) for k in range(n)]
	# Destello en diagonal que cruza el cristal en reposo.
	glint = [-10, -5, 0, 5, 10, None][step] if state == "idle" else None
	draw_crystal(im, mode, rng, filaments, glint)
	for k in lit:
		tx, ty = TOWERS[k]
		sx = 1 if k == 0 else -1
		arc(im, rng, (tx + sx * 2, ty), (CX - sx * (CRYSTAL_SIDE + 0.3), CY), WHITE if firing else CYAN_L, 1.2, 1.6, firing)
	if firing:
		# Rayos que salen por arriba y por abajo del cristal.
		for sy in (-1, 1):
			for ox in (-3, 3):
				arc(im, rng, (CX + ox * 0.4, CY + sy * 6), (CX + ox + (step * 2 - 1), CY + sy * 13.5), CYAN_L, 1.2, 2.0)
	return im


SHEETS = {"idle": IDLE_FRAMES, "charge": CHARGE_FRAMES, "fire": FIRE_FRAMES, "cool": COOL_FRAMES}


def all_frames() -> dict:
	return {state: [draw_turret(state, i) for i in range(count)] for state, count in SHEETS.items()}


def make_base(frames: dict) -> Image.Image:
	# La base es lo que no cambia en ningún frame.
	base = frames["idle"][0].copy()
	bp = base.load()
	for state_frames in frames.values():
		for fr in state_frames:
			fp = fr.load()
			for y in range(SIZE):
				for x in range(SIZE):
					if bp[x, y] != fp[x, y]:
						bp[x, y] = (0, 0, 0, 0)
	return base


def cannon_layer(full: Image.Image, base: Image.Image) -> Image.Image:
	# Lo que cambia respecto a la base: los píxeles iguales a la base quedan transparentes.
	out = Image.new("RGBA", (SIZE, SIZE))
	fp, bp, op = full.load(), base.load(), out.load()
	for y in range(SIZE):
		for x in range(SIZE):
			if fp[x, y][3] and fp[x, y] != bp[x, y]:
				op[x, y] = fp[x, y]
	return out


def make_bolt(seed: int) -> Image.Image:
	# Rayo de 32x11 que se repite: núcleo blanco, borde cian y halo violeta, sin ramas (las lleva la Tormenta).
	h = 11
	mid = 5
	rng = random.Random(seed)
	xs = list(range(0, 33, 4))
	ys = [0] + [rng.choice([-2, -1, 1, 2]) for _ in xs[1:-1]] + [0]
	pts = [(x, mid + y) for x, y in zip(xs, ys)]
	# Se dibuja dos veces seguido y se recorta el centro, para que enlace al repetirse.
	big = Image.new("RGBA", (64, h))
	d = ImageDraw.Draw(big)
	ext = pts + [(x + 32, y) for x, y in pts[1:]]
	d.line(ext, fill=hexc("5a3caa", 110), width=5, joint="curve")
	d.line(ext, fill=CYAN, width=3, joint="curve")
	d.line(ext, fill=hexc("f0faff"), width=1)
	return big.crop((16, 0, 48, h))


BOLT_SEEDS = (3, 7, 11, 19)


def main() -> None:
	out_dir = OUT_DIR
	for arg in sys.argv[1:]:
		if arg.startswith("--preview="):
			out_dir = arg.split("=", 1)[1]
	os.makedirs(out_dir, exist_ok=True)
	frames = all_frames()
	base = make_base(frames)
	base.save(os.path.join(out_dir, "tesla_base.png"))
	for state, state_frames in frames.items():
		sheet = Image.new("RGBA", (SIZE * len(state_frames), SIZE))
		for i, fr in enumerate(state_frames):
			sheet.alpha_composite(cannon_layer(fr, base), (i * SIZE, 0))
		sheet.save(os.path.join(out_dir, "tesla_cannon_%s_sheet.png" % state))
	icon = base.copy()
	icon.alpha_composite(cannon_layer(frames["idle"][0], base))
	icon.save(os.path.join(out_dir, "tesla_full_up.png"))
	for i, seed in enumerate(BOLT_SEEDS):
		make_bolt(seed).save(os.path.join(out_dir, "tesla_bolt_%d.png" % i))
	print("ok", out_dir)


if __name__ == "__main__":
	main()
