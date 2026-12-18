"""Genera los sprites grandes de los poderes para su aviso de desbloqueo (pantalla de victoria).

32x32 px (en el aviso salen a x2, como las torretas), animados en bucle. Tres estilos de boceto:
  1  fiel al icono del botón: la misma composición, con más detalle.
  2  en acción: el poder haciendo su efecto.
  3  holograma: las siluetas del 1 proyectadas en el color del poder.
Se eligió el 1. Sin argumentos escribe los del juego: assets/sprites/powers/<poder>_unlock/<poder>_unlock_<i>.png
y resources/sprite_frames/power_<poder>_unlock.tres (animación `default` en bucle a FPS, que lee
UnlockInfo.from_power). Los otros estilos se guardan en assets/pending/ui/poderes_desbloqueo/.

Uso: python scripts/tools/make_power_unlocks.py                       (los del juego, estilo 1)
     python scripts/tools/make_power_unlocks.py --style=N --preview=<carpeta>
Después, importar: godot --headless --path . --import
"""
import math
import os
import sys

from PIL import Image

SIZE = 32
OUT = (12, 14, 22, 255)
METAL = ["#343a4a", "#606a7c", "#96a2b6"]
FIRE = ["#a8401a", "#dc461e", "#ff8c32", "#ffe28c", "#fff4e0"]
SMOKE = "#462c62"
CYAN = ["#14304a", "#1c7496", "#40e0f0", "#befaff", "#f0faff"]
ICE = ["#245296", "#54a0e2", "#a6defa", "#ecfaff"]
POWERS = ["meteor", "orbital", "freeze"]
ACCENT = {"meteor": FIRE, "orbital": CYAN, "freeze": ICE}
# Fotogramas por segundo de la animación en el aviso.
FPS = 10.0
GAME_STYLE = 1
SPRITE_DIR = "assets/sprites/powers"
FRAMES_DIR = "resources/sprite_frames"


def rgba(color, alpha=255):
	if isinstance(color, tuple):
		return color
	h = color.lstrip("#")
	return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), alpha)


class Canvas:
	"""Píxeles por capas: el cuerpo (lleva contorno) y lo que va encima o detrás sin contorno."""

	def __init__(self):
		self.px = {}

	def put(self, x, y, color, alpha=255):
		if 0 <= x < SIZE and 0 <= y < SIZE:
			self.px[(x, y)] = rgba(color, alpha)

	def disc(self, cx, cy, r, color):
		for y in range(SIZE):
			for x in range(SIZE):
				if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= r * r:
					self.put(x, y, color)

	def rect(self, x0, y0, w, h, color):
		for y in range(y0, y0 + h):
			for x in range(x0, x0 + w):
				self.put(x, y, color)

	def outline(self):
		"""Contorno de 1 px por fuera de todo lo pintado (en cruz, sin esquinas)."""
		edge = set()
		for (x, y) in self.px:
			for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
				q = (x + dx, y + dy)
				if q not in self.px:
					edge.add(q)
		for (x, y) in edge:
			self.put(x, y, OUT)

	def under(self, other):
		"""Pinta `other` solo donde este lienzo está vacío (lo de detrás)."""
		for q, c in other.px.items():
			if q not in self.px:
				self.px[q] = c

	def over(self, other):
		self.px.update(other.px)

	def image(self):
		img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
		for (x, y), c in self.px.items():
			img.putpixel((x, y), c)
		return img


def hash01(a, b):
	return (math.sin(a * 12.9898 + b * 78.233) * 43758.5453) % 1.0


# --- Estilo 1: fiel al icono del botón -----------------------------------------------------------

def rock(cx, cy, r):
	"""Roca redonda con luz arriba a la izquierda (tres discos desplazados) y dos cráteres."""
	c = Canvas()
	c.disc(cx, cy, r, METAL[0])
	c.disc(cx - r * 0.2, cy - r * 0.2, r * 0.8, METAL[1])
	c.disc(cx - r * 0.42, cy - r * 0.42, r * 0.42, METAL[2])
	k = r / 8.6
	for ox, oy, s in ((2.2, 2.6, 2), (-2.6, 3.4, 1), (3.6, -1.6, 1)):
		x, y = int(cx + ox * k), int(cy + oy * k)
		c.rect(x, y, s, s, METAL[0])
	c.outline()
	return c


def meteor_1(f, n):
	cx, cy, r = 21.5, 21.5, 7.2
	body = rock(cx, cy, r)
	fire = Canvas()
	# Cola de fuego detrás de la roca (arriba a la izquierda): se estrecha con la distancia y sus bordes
	# ondulan de un frame a otro; por el centro, más clara.
	for y in range(SIZE):
		for x in range(SIZE):
			dx, dy = x + 0.5 - cx, y + 0.5 - cy
			along = (-dx - dy) / math.sqrt(2)
			across = abs(dx - dy) / math.sqrt(2)
			if along <= 0 or along > r + 21:
				continue
			wave = 0.8 * math.sin(along * 1.3 - f * 2 * math.pi / n)
			width = (r + 0.6) * (1 - max(along - r * 0.6, 0) / 21.0) + wave
			if across < width:
				k = across / max(width, 0.1)
				tone = FIRE[3] if k < 0.4 and along < r + 7 else FIRE[2] if k < 0.75 else FIRE[1]
				if along > r + 13:
					tone = FIRE[1] if k < 0.5 else FIRE[0]
				fire.put(x, y, tone)
	# Ascuas que se alejan por la diagonal en zigzag, cada vez más pequeñas y oscuras.
	for k in range(4):
		d = 26 + 4 * k + f * 4 // n
		size = 3 if d < 14 else (2 if d < 21 else 1)
		tone = FIRE[3] if d < 12 else FIRE[2] if d < 17 else FIRE[1] if d < 23 else FIRE[0]
		side = 1.6 if k % 2 else -1.6
		x0 = round(cx - d / math.sqrt(2) + side / math.sqrt(2) - size / 2)
		y0 = round(cy - d / math.sqrt(2) - side / math.sqrt(2) - size / 2)
		fire.rect(x0, y0, size, size, tone)
	body.under(fire)
	return body


def satellite(c, cx, top, span):
	"""Satélite visto de frente: núcleo de metal y dos paneles cian."""
	sat = Canvas()
	w = span
	sat.rect(cx - 3, top, 6, 6, METAL[1])
	sat.rect(cx - 3, top, 6, 1, METAL[2])
	sat.rect(cx - 3, top, 1, 6, METAL[2])
	sat.rect(cx + 2, top + 1, 1, 5, METAL[0])
	sat.rect(cx - 3, top + 5, 6, 1, METAL[0])
	for side in (-1, 1):
		x0 = cx - 4 - w if side < 0 else cx + 4
		sat.rect(x0, top + 1, w, 4, CYAN[1])
		sat.rect(x0, top + 1, w, 1, CYAN[2])
		for gx in range(x0 + 3, x0 + w, 4):
			sat.rect(gx, top + 1, 1, 4, CYAN[0])
		sat.rect(cx - 4 if side < 0 else cx + 3, top + 2, 1, 2, METAL[0])
	sat.outline()
	return sat


def beam(c, cx, y0, y1, f, n, bottom_flare=True):
	for y in range(y0, y1 + 1):
		t = (y - y0) / max(y1 - y0, 1)
		half = (3 if bottom_flare else 2) + (int((t - 0.65) * 10) if t > 0.65 and bottom_flare else 0)
		pulse = 1 if (y - y0 - f * 24 // n) % 12 < 2 else 0
		half += pulse
		for x in range(cx - half, cx + half):
			e = min(x - (cx - half), cx + half - 1 - x)
			tone = CYAN[2] if e == 0 else CYAN[3] if e == 1 else CYAN[4]
			c.put(x, y, tone)


def orbital_1(f, n):
	c = Canvas()
	beam(c, 16, 9, 27, f, n)
	# Destello del impacto, abajo.
	for x in range(5, 27):
		e = abs(x + 0.5 - 16)
		if e < 11:
			c.put(x, 28, CYAN[2] if e > 7 else CYAN[3])
		if e < 7:
			c.put(x, 29, CYAN[1] if e > 4 else CYAN[2])
	for k in range(4):
		a = hash01(k, f) * math.pi
		r = 4 + ((f + k * 2) % n) * 9 / n
		c.put(int(16 + math.cos(a) * r * (1 if k % 2 else -1)), int(27 - math.sin(a) * r * 0.5), CYAN[3])
	sat = satellite(c, 16, 2, 10)
	sat.under(c)
	return sat


def flake_body():
	"""Copo de ocho brazos (rectos y a 45°) con ramas en V, de 2 px de grueso."""
	c = Canvas()
	cx = cy = 16
	for (dx, dy) in ((0, -1), (0, 1), (-1, 0), (1, 0)):
		for s in range(0, 14):
			for o in (-1, 0):
				x = cx + dx * s + (o if dx == 0 else 0) + (0 if dx >= 0 else -1)
				y = cy + dy * s + (o if dy == 0 else 0) + (0 if dy >= 0 else -1)
				c.put(x, y, ICE[1])
		# Ramas en V a 45° hacia la punta.
		for s in range(1, 5):
			for side in (-1, 1):
				px, py = (side * s, -s) if (dx, dy) == (0, -1) else (side * s, s) if (dx, dy) == (0, 1) else (-s, side * s) if (dx, dy) == (-1, 0) else (s, side * s)
				bx = cx + dx * 7 + (0 if dx >= 0 else -1) + (0 if dx != 0 else (0 if side > 0 else -1))
				by = cy + dy * 7 + (0 if dy >= 0 else -1) + (0 if dy != 0 else (0 if side > 0 else -1))
				c.put(bx + px, by + py, ICE[1])
	for (dx, dy) in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
		for s in range(0, 10):
			bx = cx + (s if dx > 0 else -1 - s)
			by = cy + (s if dy > 0 else -1 - s)
			c.put(bx, by, ICE[1])
			c.put(bx + (-dx if s else 0), by, ICE[1])
	c.disc(16, 16, 4.2, ICE[1])
	# Luz: la mitad de arriba a la izquierda de cada brazo, más clara; el centro, claro.
	for (x, y), col in list(c.px.items()):
		if (x + 0.5 - 16) + (y + 0.5 - 16) < -2:
			c.px[(x, y)] = rgba(ICE[2])
		elif (x + 0.5 - 16) + (y + 0.5 - 16) > 6:
			c.px[(x, y)] = rgba(ICE[0])
	c.disc(16, 16, 2.3, ICE[2])
	c.rect(15, 15, 2, 2, ICE[3])
	c.outline()
	return c


TIPS = [(15, 2), (29, 15), (15, 29), (2, 15), (26, 5), (26, 26), (5, 26), (5, 5)]


def freeze_1(f, n):
	c = flake_body()
	# Un destello de cuatro puntas recorre las puntas de los brazos, de una en una.
	x, y = TIPS[f * len(TIPS) // n % len(TIPS)]
	for (ox, oy, tone) in ((0, 0, 3), (1, 0, 3), (0, 1, 3), (1, 1, 3), (-1, 0, 2), (2, 0, 2), (-1, 1, 2), (2, 1, 2), (0, -1, 2), (1, -1, 2), (0, 2, 2), (1, 2, 2)):
		c.put(x + ox, y + oy, ICE[tone])
	return c


# --- Estilo 2: en acción -------------------------------------------------------------------------

def meteor_2(f, n):
	c = Canvas()
	fall = n * 9 // 16
	if f < fall:
		t = f / fall
		cx, cy = 5 + t * 12, 5 + t * 12
		body = rock(cx, cy, 5.2)
		trail = Canvas()
		for s in range(6, 14):
			tone = FIRE[3] if s < 8 else FIRE[2] if s < 10 else FIRE[1] if s < 12 else FIRE[0]
			if (s + f) % 3:
				trail.rect(int(cx - s * 0.71), int(cy - s * 0.71), 2 if s < 10 else 1, 2 if s < 10 else 1, tone)
		body.under(trail)
		return body
	t = (f - fall) / (n - fall)
	r = 4 + 10 * min(t / 0.45, 1)
	for y in range(SIZE):
		for x in range(SIZE):
			d = math.hypot(x + 0.5 - 18, y + 0.5 - 18)
			if t < 0.6 and d <= r:
				k = d / r
				c.put(x, y, FIRE[4] if k < 0.3 - t * 0.4 else FIRE[3] if k < 0.55 else FIRE[2] if k < 0.8 else FIRE[1])
			elif t >= 0.6 and r - 2 <= d <= r and (int(math.atan2(y - 18, x - 18) * 4) + f) % 2:
				c.put(x, y, SMOKE, int(255 * (1.3 - t)))
	for k in range(6):
		a = k * math.pi / 3 + 0.3
		d = 5 + t * 12
		c.rect(int(18 + math.cos(a) * d), int(18 + math.sin(a) * d), 1, 1, METAL[1] if t > 0.4 else FIRE[2])
	return c


def orbital_2(f, n):
	c = Canvas()
	sweep = n * 3 // 4
	on = f < sweep
	bx = 5 + (f * 22 // sweep if on else 22)
	# Marcas de quemado que deja el rayo por donde ha pasado.
	for x in range(5, bx if on else 27):
		if x % 2 == 0:
			alpha = 255 if on else int(255 * (1 - (f - sweep) / (n - sweep)))
			c.put(x, 29, SMOKE, alpha)
			c.put(x, 28, CYAN[0], alpha)
	if on:
		beam(c, bx + 1, 9, 27, f, n, bottom_flare=False)
		for x in range(bx - 3, bx + 5):
			c.put(x, 28, CYAN[3] if abs(x - bx - 0.5) < 2 else CYAN[2])
		for k in range(3):
			c.put(bx + 1 + (k * 2 - 2) * (1 + f % 2), 26 - k, CYAN[3])
	sat = satellite(c, bx + 1 if on else 27, 2, 5)
	sat.under(c)
	return sat


def freeze_2(f, n):
	c = Canvas()
	t = f / n
	r = 2 + t * 22
	# Onda de frío desde el centro y escarcha que se queda en las puntas.
	for y in range(SIZE):
		for x in range(SIZE):
			d = math.hypot(x + 0.5 - 16, y + 0.5 - 16)
			if r - 2 <= d < r and t < 0.7:
				c.put(x, y, ICE[2] if d > r - 1 else ICE[1], int(255 * (1 - t)))
	grow = min(t / 0.5, 1.0)
	body = flake_body()
	keep = Canvas()
	for (x, y), col in body.px.items():
		if math.hypot(x + 0.5 - 16, y + 0.5 - 16) <= 3 + grow * 13:
			keep.px[(x, y)] = col
	keep.under(c)
	return keep


# --- Estilo 3: holograma -------------------------------------------------------------------------

def hologram(base, power, f, n):
	ramp = ACCENT[power]
	glow, mid, rim = rgba(ramp[1]), rgba(ramp[2]), rgba(ramp[-2])
	mask = {q for q, c in base.px.items() if c[3] > 0}
	c = Canvas()
	for (x, y) in mask:
		edge = any((x + dx, y + dy) not in mask for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
		if edge:
			c.px[(x, y)] = rim
		elif (y + f) % 3 == 0:
			c.px[(x, y)] = (mid[0], mid[1], mid[2], 170)
		else:
			c.px[(x, y)] = (glow[0], glow[1], glow[2], 90)
	if f == n // 2:
		for q, col in c.px.items():
			c.px[q] = (col[0], col[1], col[2], col[3] * 2 // 3)
	return c


STYLES = {
	1: (8, {"meteor": meteor_1, "orbital": orbital_1, "freeze": freeze_1}),
	2: (16, {"meteor": meteor_2, "orbital": orbital_2, "freeze": freeze_2}),
}


def frames(style, power):
	if style == 3:
		n, draw = STYLES[1]
		return [hologram(draw[power](f, n), power, f, n).image() for f in range(n)]
	n, draw = STYLES[style]
	return [draw[power](f, n).image() for f in range(n)]


def write_game_assets():
	for power in POWERS:
		folder = "%s/%s_unlock" % (SPRITE_DIR, power)
		os.makedirs(folder, exist_ok=True)
		images = frames(GAME_STYLE, power)
		paths = []
		for i, img in enumerate(images):
			path = "%s/%s_unlock_%d.png" % (folder, power, i)
			img.save(path)
			paths.append(path)
		lines = ['[gd_resource type="SpriteFrames" format=3]', ""]
		for i, path in enumerate(paths):
			lines.append('[ext_resource type="Texture2D" path="res://%s" id="%d"]' % (path, i + 1))
		entries = ",\n".join('{\n"duration": 1.0,\n"texture": ExtResource("%d")\n}' % (i + 1) for i in range(len(paths)))
		lines += ["", "[resource]", 'animations = [{', '"frames": [%s],' % entries, '"loop": true,',
				'"name": &"default",', '"speed": %.1f' % FPS, "}]", ""]
		with open("%s/power_%s_unlock.tres" % (FRAMES_DIR, power), "w", encoding="utf8", newline="\n") as out:
			out.write("\n".join(lines))


def main():
	args = dict(a.lstrip("-").split("=", 1) for a in sys.argv[1:] if "=" in a)
	if "preview" not in args:
		write_game_assets()
		return
	style = int(args.get("style", "1"))
	out = args["preview"]
	os.makedirs(out, exist_ok=True)
	for power in POWERS:
		for i, img in enumerate(frames(style, power)):
			img.save(os.path.join(out, "s%d_%s_%02d.png" % (style, power, i)))


if __name__ == "__main__":
	main()
