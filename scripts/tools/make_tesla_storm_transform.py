"""Genera la animación de mejora de la Tesla (nivel 1) a la Tormenta (nivel 2): cada pieza del nivel 1
se convierte en una del nivel 2.

Uso (desde la raíz del proyecto; si cambian los sprites del nivel 1 o del 2, volver a lanzarlo):
	python scripts/tools/make_tesla_storm_transform.py
	python scripts/tools/make_tesla_storm_transform.py --preview=<carpeta>   # escribe ahí en vez de en el proyecto

Escribe assets/sprites/turrets/tesla_fusion/tesla_transform_sheet.png (frames de 64x64 con la torreta en
el centro, para que quepan chispas y vapor) y resources/sprite_frames/tesla_fusion_transform.tres
(25 fps, sin bucle), que usa `upgrade_frames` de la Tormenta.

Tiempos (s):
- 0,00-0,16 las luces del canal se apagan por cuartos, en círculo;
- 0,16-0,48 los paneles violetas se recogen bajo el marco;
- 0,40-0,80 cada torre de bobina se parte en dos y las mitades se deslizan a las esquinas; "clac" y chispas;
- 0,80-1,12 las placas de la Tormenta entran desde el marco y encajan; "clac", vapor en las juntas y el
  marco pasa a ser la base de la Tormenta;
- 1,12-1,44 el cristal recoge sus puntas hasta ser la esfera (destello al cerrarse);
- 1,52-1,84 las luces violetas de la Tormenta se encienden por cuartos; termina en la Tormenta en reposo.
"""
import math
import os
import random
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_tesla as R  # noqa: E402

ROOT = R.ROOT
L2_DIR = os.path.join(ROOT, "assets", "sprites", "turrets", "tesla_fusion")
SIZE = 32
FRAME = 64
OFFSET = (FRAME - SIZE) // 2
FPS = 25
DURATION = 2.16
CX = CY = 15.5

L2_TOWERS = [(0, 0, 11, 11), (21, 0, 11, 11), (21, 21, 11, 11), (0, 21, 11, 11)]
# Torre del nivel 1 de la que sale cada torre del nivel 2 y destino de su centro.
TOWER_FROM = [0, 1, 1, 0]
TOWER_TO = [(5.5, 5.5), (25.5, 5.5), (25.5, 25.5), (5.5, 25.5)]
SPHERE_RADIUS = 6.2
BODY_TRAVEL = 6
CRYSTAL_TO_RADIUS = 4.6


def seg(t, t0, t1):
	return min(1.0, max(0.0, (t - t0) / (t1 - t0)))


def smooth(q):
	return q * q * (3 - 2 * q)


def blank(size=SIZE):
	return Image.new("RGBA", (size, size))


def load(name):
	return Image.open(os.path.join(L2_DIR, name)).convert("RGBA")


def without_arc(sheet, n):
	# Reposo de la Tormenta sin arco: en cada píxel, el color que más se repite en los frames.
	out = blank()
	sp, op = sheet.load(), out.load()
	for y in range(SIZE):
		for x in range(SIZE):
			counts = {}
			for i in range(n):
				c = sp[i * SIZE + x, y]
				counts[c] = counts.get(c, 0) + 1
			op[x, y] = max(counts, key=counts.get)
	return out


# --- Piezas.
L2_BASE = load("tesla_base.png")
L2_REST = without_arc(load("tesla_cannon_idle_sheet.png"), 6)
L2_FULL = L2_BASE.copy()
L2_FULL.alpha_composite(L2_REST)
L2_TOWER_IMGS = [L2_REST.crop((x, y, x + w, y + h)) for x, y, w, h in L2_TOWERS]
L2_SPHERE = blank()
L2_BODY = [blank() for _ in range(4)]  # arriba, derecha, abajo, izquierda


def in_l2_tower(x, y):
	return any(rx <= x < rx + w and ry <= y < ry + h for rx, ry, w, h in L2_TOWERS)


for y in range(SIZE):
	for x in range(SIZE):
		c = L2_REST.getpixel((x, y))
		if c[3] == 0 or in_l2_tower(x, y):
			continue
		if math.hypot(x - CX, y - CY) <= SPHERE_RADIUS:
			L2_SPHERE.putpixel((x, y), c)
			continue
		dx, dy = x - CX, y - CY
		side = (1 if dx > 0 else 3) if abs(dx) > abs(dy) else (2 if dy > 0 else 0)
		L2_BODY[side].putpixel((x, y), c)
BODY_DIR = [(0, -1), (1, 0), (0, 1), (-1, 0)]
VIOLET = {R.V_DEEP, R.V_DARK, R.V_MID, R.V_LIGHT, R.V_PALE, (0xb4, 0x8c, 0xff, 255), (0xa8, 0x88, 0xee, 255), (0x3c, 0x24, 0x78, 255)}

L1_PLATE = R.make_plate()
L1_CRYSTAL = blank()
R.draw_crystal(L1_CRYSTAL, "idle", random.Random(1), [], None)


def quadrant(x, y):
	# 0 arriba izquierda, 1 arriba derecha, 2 abajo derecha, 3 abajo izquierda.
	left, top = x < CX, y < CY
	return 0 if (left and top) else (1 if top else (2 if not left else 3))


def l1_plate_at(t):
	im = L1_PLATE.copy()
	px = im.load()
	retract = smooth(seg(t, 0.16, 0.48))
	for y in range(SIZE):
		for x in range(SIZE):
			ax, ay, edge = R.metrics(x, y)
			col = R.armor_pixel(x, y, "idle", 2)
			if col is None:
				continue
			if edge == R.CANAL:
				# Luces del canal: se apagan por cuartos, en círculo.
				if t >= 0.04 * (quadrant(x, y) + 1):
					col = R.V_DEEP
				px[x, y] = col
				continue
			# Paneles: se recogen hacia el marco (queda el metal de debajo).
			reach = R.CANAL + 1 + (1.0 - retract) * 12
			if edge <= reach:
				px[x, y] = col
	return im


def towers_at(t):
	out = blank()
	q = smooth(seg(t, 0.40, 0.80))
	if t < 0.80:
		for k in range(4):
			fx, fy = R.TOWERS[TOWER_FROM[k]]
			tx, ty = TOWER_TO[k]
			cx = fx + (tx - fx) * q
			cy = fy + round((ty - fy) * q)
			layer = blank()
			R.draw_tower(layer, cx, cy, R.V_DARK, R.V_MID)
			out.alpha_composite(layer)
	else:
		bump = 1 if t < 0.84 else 0
		for k, (x, y, w, h) in enumerate(L2_TOWERS):
			ox = (-bump if x < 16 else bump)
			oy = (-bump if y < 16 else bump)
			out.alpha_composite(L2_TOWER_IMGS[k], (x + ox, y + oy))
	return out


def body_at(t):
	out = blank()
	if t < 0.80:
		return out
	q = smooth(seg(t, 0.80, 1.12))
	clip = t < 1.12
	for k in range(4):
		d = round((1.0 - q) * BODY_TRAVEL)
		# Empieza desplazada hacia fuera (bajo el marco) y entra hasta su sitio.
		ox, oy = BODY_DIR[k][0] * d, BODY_DIR[k][1] * d
		layer = blank()
		layer.alpha_composite(L2_BODY[k], (0, 0))
		moved = blank()
		moved.paste(layer, (ox, oy), layer)
		if clip:
			mp = moved.load()
			for y in range(SIZE):
				for x in range(SIZE):
					if mp[x, y][3] and R.metrics(x, y)[2] < R.FRAME + 2:
						mp[x, y] = (0, 0, 0, 0)
		out.alpha_composite(moved)
	return out


def crystal_at(t):
	q = smooth(seg(t, 1.12, 1.44))
	if q <= 0.0:
		return L1_CRYSTAL.copy()
	if t >= 1.52:
		return L2_SPHERE.copy()
	out = blank()
	op = out.load()
	cp = L1_CRYSTAL.load()
	inside = lambda x, y: (1 - q) * R.crystal_v(x - CX, y - CY) + q * math.hypot(x - CX, y - CY) / CRYSTAL_TO_RADIUS <= 1
	for y in range(SIZE):
		for x in range(SIZE):
			if inside(x, y):
				c = cp[x, y]
				op[x, y] = c if c[3] and c != R.OUTLINE else R.V_MID
			elif any(inside(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
				op[x, y] = R.OUTLINE
	if t >= 1.44:
		# Destello al cerrarse en esfera.
		out = L2_SPHERE.copy()
		op = out.load()
		for y in range(SIZE):
			for x in range(SIZE):
				dd = math.hypot(x - CX, y - CY)
				if dd <= 3.2:
					op[x, y] = R.WHITE if dd < 2.2 else R.CYAN_L
	return out


def l2_lights(im, t):
	# Luces violetas de la Tormenta: apagadas hasta 1,52 y luego se encienden por cuartos, en círculo.
	px = im.load()
	for y in range(SIZE):
		for x in range(SIZE):
			c = px[x, y]
			if c in VIOLET and math.hypot(x - CX, y - CY) > SPHERE_RADIUS:
				on_at = 1.52 + 0.08 * quadrant(x, y)
				if t < on_at:
					px[x, y] = R.V_DEEP if c != R.V_DEEP else (0x2a, 0x1c, 0x5a, 255)


SPARKS = []


def emit(points, t0, rng):
	for (x, y) in points:
		for _ in range(3):
			a = rng.uniform(0, math.tau)
			SPARKS.append((x, y, math.cos(a) * rng.uniform(0.6, 1.2), math.sin(a) * rng.uniform(0.6, 1.2), t0))


def effects(im, t):
	px = im.load()
	for (x, y, vx, vy, t0) in SPARKS:
		age = t - t0
		if 0 <= age < 0.24:
			n = age * FPS
			px_x, px_y = round(OFFSET + x + vx * n), round(OFFSET + y + vy * n)
			if 0 <= px_x < FRAME and 0 <= px_y < FRAME:
				px[px_x, px_y] = R.WHITE if age < 0.1 else R.CYAN
	# Vapor en las juntas al encajar las placas.
	age = t - 1.12
	if 0 <= age < 0.16:
		rise = int(age * FPS / 2)
		for (x, y) in ((15.5, 6), (15.5, 25), (6, 15.5), (25, 15.5)):
			sx, sy = round(OFFSET + x), round(OFFSET + y - rise)
			steam = Image.new("RGBA", (2, 2), (150, 158, 176, 128))
			im.alpha_composite(steam, (sx, sy))


def frame_at(t):
	turret = blank()
	if t < 1.12:
		turret.alpha_composite(l1_plate_at(t))
	else:
		turret.alpha_composite(L2_BASE)
	turret.alpha_composite(body_at(t))
	turret.alpha_composite(crystal_at(t))
	turret.alpha_composite(towers_at(t))
	if t >= 0.80:
		l2_lights(turret, t)
	out = blank(FRAME)
	out.alpha_composite(turret, (OFFSET, OFFSET))
	effects(out, t)
	return out


def build():
	rng = random.Random(7)
	SPARKS.clear()
	emit([(5, 5), (26, 5), (26, 26), (5, 26)], 0.80, rng)
	emit([(15.5, 7), (15.5, 24), (8, 15.5), (23, 15.5)], 1.12, rng)
	emit([(15.5, 15.5)], 1.44, rng)
	n = round(DURATION * FPS)
	return [frame_at(i / FPS) for i in range(n)]


SHEET_PATH = os.path.join(L2_DIR, "tesla_transform_sheet.png")
FRAMES_PATH = os.path.join(ROOT, "resources", "sprite_frames", "tesla_fusion_transform.tres")
SHEET_RES = "res://assets/sprites/turrets/tesla_fusion/tesla_transform_sheet.png"


def write_frames_tres(path: str, count: int) -> None:
	# SpriteFrames con una animación "default" de `count` frames de la hoja, a FPS y sin bucle.
	lines = ['[gd_resource type="SpriteFrames" format=3]', "", '[ext_resource type="Texture2D" path="%s" id="1"]' % SHEET_RES, ""]
	for i in range(count):
		lines += ['[sub_resource type="AtlasTexture" id="AtlasTexture_%d"]' % i, 'atlas = ExtResource("1")', "region = Rect2(%d, 0, %d, %d)" % (i * FRAME, FRAME, FRAME), ""]
	entries = ['{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % i for i in range(count)]
	lines += ["[resource]", 'animations = [{\n"frames": [' + ", ".join(entries) + '],\n"loop": false,\n"name": &"default",\n"speed": %.1f\n}]' % FPS, ""]
	with open(path, "w", encoding="utf-8", newline="\n") as f:
		f.write("\n".join(lines))


def main() -> None:
	sheet_path, frames_path = SHEET_PATH, FRAMES_PATH
	for arg in sys.argv[1:]:
		if arg.startswith("--preview="):
			out_dir = arg.split("=", 1)[1]
			os.makedirs(out_dir, exist_ok=True)
			sheet_path = os.path.join(out_dir, "tesla_transform_sheet.png")
			frames_path = os.path.join(out_dir, "tesla_fusion_transform.tres")
	frames = build()
	sheet = Image.new("RGBA", (FRAME * len(frames), FRAME))
	for i, f in enumerate(frames):
		sheet.alpha_composite(f, (i * FRAME, 0))
	sheet.save(sheet_path)
	write_frames_tres(frames_path, len(frames))
	print("ok", len(frames), "frames:", sheet_path)


if __name__ == "__main__":
	main()
