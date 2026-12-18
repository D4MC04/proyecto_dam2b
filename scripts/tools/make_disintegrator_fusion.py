"""Genera los sprites del Aniquilador (nivel 2 del Disintegrator): la Pinza.

Uso (desde la raíz del proyecto):
	python scripts/tools/make_disintegrator_fusion.py
	python scripts/tools/make_disintegrator_fusion.py --preview=<carpeta>   # escribe ahí en vez de en assets/

Escribe en assets/sprites/turrets/disintegrator_fusion/: disint_base.png (la placa sin las dos
cruces doradas de delante; se puede repetir, no cambia nada si ya no las tiene),
disint_cannon_idle_sheet.png (4 frames: todo apagado y un brillo que cruza el cristal),
disint_cannon_fire_l1/l2/l3_sheet.png (2 frames que laten: puntas de las garras, más la barra
trasera, más el cristal; con los rayos y la bola de energía de la que sale el haz) y
disint_full_up.png (icono: placa con el cañón en reposo). El haz, la boca, el impacto y la
muerte no se tocan.
"""
import math
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "turrets", "disintegrator_fusion")

SIZE = 32
CX, CY = 16.0, 15.0
IDLE_FRAMES = 4
FIRE_FRAMES = 2


def hexc(h: str, a: int = 255) -> tuple:
	h = h.lstrip("#")
	return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


OUTLINE = hexc("0c0e16")
M_HI = hexc("c4cede")
M_LIGHT = hexc("96a2b6")
M_MID = hexc("606a7c")
M_DARK = hexc("343a4a")
G0 = hexc("8c641e")
G1 = hexc("ecb23c")
G2 = hexc("ffd25a")
G3 = hexc("fff0b4")
G4 = hexc("fff5fc")
WHITE = hexc("ffffff")

# Color de las luces según el nivel del haz: (frame 0, frame 1 que late); 0 = reposo
LIGHT_ON = {0: (G0, G0), 1: (G2, G3), 2: (G3, G4), 3: (G4, WHITE)}
# Cristal encendido (nivel 3): (brillo, cristal, centro) en cada frame
CRYSTAL_ON = [(WHITE, G4, G3), (WHITE, WHITE, G4)]
# Cristal apagado: gris, nunca negro
CRYSTAL_OFF = (M_LIGHT, M_MID, M_DARK)
# Posiciones del brillo de reposo sobre la diagonal del cristal (None = sin brillo)
GLINT_STEPS = [-2.0, 0.0, 2.0, None]
# Garra izquierda: (fila, columnas) con trazo de 2 px; las dos últimas filas son la punta con luz.
# La derecha es su reflejo (x -> 31 - x).
CLAW_ROWS = [(12, (9, 10)), (11, (8, 9)), (10, (7, 8)), (9, (6, 7)), (8, (6, 7)), (7, (6, 7)), (6, (7, 8)), (5, (8, 9))]
CLAW_TIP_ROWS = (5, 6)
# Rayo izquierdo, en diagonal 1:1 hacia el eje; el derecho es su reflejo
RAY_FROM, RAY_TO = (10, 4), (14, 0)
# Bola de energía de la que sale el haz (coincide con muzzle_offset (0, -14))
BALL_CENTER = (16.0, 1.5)
# Por nivel del haz: (radio, centro, borde)
BALL = {1: (1.3, G3, G1), 2: (1.8, G4, G2), 3: (2.2, WHITE, G3)}
BALL_PULSE = 0.25
RAY_HALO_ALPHA = 150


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
			self.px[x, y] = shade(x, y)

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


def disc(cx: float, cy: float, r: float) -> set:
	return {(x, y) for y in range(SIZE) for x in range(SIZE) if math.hypot(x + 0.5 - cx, y + 0.5 - cy) <= r}


def ring_light(x: int, y: int) -> float:
	# > 0 en la mitad que mira a la luz (arriba a la izquierda)
	th = math.atan2(y + 0.5 - CY, x + 0.5 - CX)
	return math.cos(th + math.radians(135))


def claw_pixels(side: int) -> dict:
	"""Píxeles de una garra (side -1 izquierda, 1 derecha) -> True si es el píxel de fuera."""
	pixels = {}
	for (y, (a, b)) in CLAW_ROWS:
		outer, inner = (a, b) if side < 0 else (31 - a, 31 - b)
		pixels[(outer, y)] = True
		pixels[(inner, y)] = False
	return pixels


def draw_cannon(level: int, frame: int, glint: float = None) -> Image.Image:
	"""level 0 = reposo (todo apagado); 1-3 = nivel del haz. frame elige el latido."""
	cv = Canvas()
	light = LIGHT_ON[level][frame]
	# Barra trasera: banda de luz (filas 23-24) y tapa (27-29), encendidas desde el nivel 2
	rear_on = level >= 2
	band_c = light if rear_on else M_DARK
	cap_c = light if rear_on else M_MID

	def rear_shade(x, y):
		if y >= 27:
			return cap_c
		if 23 <= y <= 24:
			return band_c
		if x == 12:
			return M_HI
		return M_LIGHT if x < 16 else M_MID
	cv.part(rect(12, 20, 19, 28) | rect(13, 29, 18, 29), rear_shade)
	# Garras finas de 2 px, con luz solo en la punta
	for side in (-1, 1):
		pixels = claw_pixels(side)

		def claw_shade(x, y, pixels=pixels):
			if y in CLAW_TIP_ROWS:
				return light
			return M_HI if pixels[(x, y)] else M_LIGHT
		cv.part(set(pixels), claw_shade)
	# Radiadores cortos, pegados a la columna y sin luces
	for side in (-1, 1):
		x0, x1 = (7, 11) if side < 0 else (20, 24)
		outer_x = x0 if side < 0 else x1
		pod = rect(x0, 12, x1, 19) - {(outer_x, 12), (outer_x, 19)}
		# Rejillas sin tocar ningún borde visible (la columna tapa la columna de dentro)
		gx0, gx1 = (x0 + 1, x1 - 2) if side < 0 else (x0 + 2, x1 - 1)

		def pod_shade(x, y, gx0=gx0, gx1=gx1, side=side):
			if y in (14, 16, 18) and gx0 <= x <= gx1:
				return M_DARK
			if y == 12:
				return M_HI if side < 0 else M_LIGHT
			return M_LIGHT if side < 0 else M_MID
		cv.part(pod, pod_shade)
	# Columna central
	column = rect(11, 10, 20, 21) - {(11, 10), (20, 10), (11, 21), (20, 21)}
	cv.part(column, lambda x, y: M_HI if y == 10 and x < 16 else (M_LIGHT if x < 16 else M_MID))
	# Aro de metal y cristal
	cv.part(disc(CX, CY, 4.6), lambda x, y: M_LIGHT if ring_light(x, y) > 0 else M_MID)
	c_light, c_dark, c_inner = CRYSTAL_ON[frame] if level >= 3 else CRYSTAL_OFF

	def crystal_shade(x, y):
		dx, dy = x + 0.5 - CX, y + 0.5 - CY
		if glint is not None:
			# Brillo de reposo: una raya de 2 px perpendicular a la diagonal que la cruza
			along = (dx + dy) / math.sqrt(2)
			perp = (dx - dy) / math.sqrt(2)
			if abs(along - glint) < 0.75 and abs(perp) < 1.1:
				return M_HI
		if dx + dy < -1.5:
			return c_light
		return c_inner if abs(dx) < 1.6 and abs(dy) < 1.6 else c_dark
	cv.part(disc(CX, CY, 3.4), crystal_shade)
	im = cv.finish()
	if level:
		draw_rays_and_ball(im, level, frame)
	return im


def draw_rays_and_ball(im: Image.Image, level: int, frame: int) -> None:
	"""Efectos sin contorno: un rayo desde cada punta y la bola donde se juntan."""
	px = im.load()
	radius, core_c, rim_c = BALL[level]
	for side in (-1, 1):
		x, y = RAY_FROM
		end_x = RAY_TO[0]
		if side > 0:
			x, end_x = 31 - x, 31 - end_x
		step = 0
		while True:
			# Un píxel de cada tres en el tono del borde, que avanza con el frame
			flick = (step + frame) % 3 == 0
			px[x, y] = rim_c if flick else core_c
			if y + 1 < SIZE and px[x, y + 1][3] == 0:
				px[x, y + 1] = rim_c[:3] + (RAY_HALO_ALPHA,)
			if x == end_x:
				break
			x -= side
			y -= 1
			step += 1
	r = radius + (BALL_PULSE if frame else 0.0)
	bx, by = BALL_CENTER
	for y in range(0, 6):
		for x in range(11, 21):
			d = math.hypot(x + 0.5 - bx, y + 0.5 - by)
			if d <= r:
				px[x, y] = core_c if d <= r - 0.9 else rim_c


def plate_without_front_crosses(base: Image.Image) -> Image.Image:
	"""Placa sin las dos cruces doradas de las esquinas de delante ni su contorno: el oro que queda
	dentro de la placa pasa a metal claro."""
	im = base.copy()
	px = im.load()
	gold = {hexc(c)[:3] for c in ("ffd25a", "ecb23c", "fff0b4", "8c641e")}
	metal = {hexc(c)[:3] for c in ("96a2b6", "606a7c", "343a4a")}
	sides = ((1, 0), (-1, 0), (0, 1), (0, -1))
	for (x0, x1) in ((0, 9), (22, SIZE)):
		for y in range(0, 10):
			for x in range(x0, x1):
				c = px[x, y]
				if c[3] and c[:3] in gold:
					inside = sum(1 for dx, dy in sides if 0 <= x + dx < SIZE and 0 <= y + dy < SIZE
							and px[x + dx, y + dy][3] and px[x + dx, y + dy][:3] in metal)
					px[x, y] = M_LIGHT if inside >= 2 else (0, 0, 0, 0)
		# Contorno que ya no rodea nada
		for _ in range(2):
			for y in range(0, 10):
				for x in range(x0, x1):
					c = px[x, y]
					if c[3] and c[:3] == OUTLINE[:3]:
						near = any(0 <= x + dx < SIZE and 0 <= y + dy < SIZE and px[x + dx, y + dy][3]
								and px[x + dx, y + dy][:3] != OUTLINE[:3] for dx, dy in sides)
						if not near:
							px[x, y] = (0, 0, 0, 0)
	return im


def sheet(frames: list) -> Image.Image:
	out = Image.new("RGBA", (SIZE * len(frames), SIZE), (0, 0, 0, 0))
	for i, f in enumerate(frames):
		out.alpha_composite(f, (i * SIZE, 0))
	return out


def main() -> None:
	out_dir = OUT_DIR
	for arg in sys.argv[1:]:
		if arg.startswith("--preview="):
			out_dir = arg.split("=", 1)[1]
	os.makedirs(out_dir, exist_ok=True)
	base = plate_without_front_crosses(Image.open(os.path.join(OUT_DIR, "disint_base.png")).convert("RGBA"))
	base.save(os.path.join(out_dir, "disint_base.png"))
	sheet([draw_cannon(0, 0, g) for g in GLINT_STEPS]).save(os.path.join(out_dir, "disint_cannon_idle_sheet.png"))
	for level in (1, 2, 3):
		frames = [draw_cannon(level, f) for f in range(FIRE_FRAMES)]
		sheet(frames).save(os.path.join(out_dir, "disint_cannon_fire_l%d_sheet.png" % level))
	icon = base.copy()
	icon.alpha_composite(draw_cannon(0, 0))
	icon.save(os.path.join(out_dir, "disint_full_up.png"))
	print("Escrito en", out_dir)


if __name__ == "__main__":
	main()
