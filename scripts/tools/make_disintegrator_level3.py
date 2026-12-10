"""Genera los sprites del Reactor (nivel 3 del Disintegrator).

Uso (desde la raíz del proyecto):
	python scripts/tools/make_disintegrator_level3.py
	python scripts/tools/make_disintegrator_level3.py --preview=<carpeta>   # escribe ahí en vez de en assets/

Escribe en assets/sprites/turrets/disintegrator_level3/: disint_base.png (copia de la
placa del Aniquilador), disint_cannon_idle_sheet.png (4 frames: todo apagado y un brillo
que cruza el cristal), disint_cannon_fire_l1/l2/l3_sheet.png (2 frames que laten: tubos
traseros, más los delanteros, más el núcleo) y disint_full_up.png (icono: placa con el
cañón en reposo). El haz, la boca, el impacto y la muerte son los del Aniquilador.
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


def draw_cannon(level: int, frame: int, glint: float = None) -> Image.Image:
	"""level 0 = reposo (todo apagado); 1-3 = nivel del haz. frame elige el latido."""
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
		cv.part(rod, rod_shade)
	# Cola trasera corta con dos rejillas
	tail = rect(12, 22, 19, 27) | rect(13, 28, 18, 28)
	cv.part(tail, lambda x, y: M_DARK if y in (24, 26) and 13 <= x <= 18 else (M_LIGHT if x < 16 else M_MID))
	# Boquilla delantera con ranura; el haz sale de la luz de la punta
	nozzle = rect(13, 2, 18, 7) | rect(14, 1, 17, 1)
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
	cv.part(core, core_shade)
	return cv.finish()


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
	# La placa no cambia: copia de la del Aniquilador
	shutil.copyfile(os.path.join(SRC_DIR, "disint_base.png"), os.path.join(out_dir, "disint_base.png"))
	idle = [draw_cannon(0, 0, g) for g in GLINT_STEPS]
	sheet(idle).save(os.path.join(out_dir, "disint_cannon_idle_sheet.png"))
	for level in (1, 2, 3):
		frames = [draw_cannon(level, f) for f in range(FIRE_FRAMES)]
		sheet(frames).save(os.path.join(out_dir, "disint_cannon_fire_l%d_sheet.png" % level))
	icon = Image.open(os.path.join(SRC_DIR, "disint_base.png")).convert("RGBA")
	icon.alpha_composite(draw_cannon(0, 0))
	icon.save(os.path.join(out_dir, "disint_full_up.png"))
	print("Escrito en", out_dir)


if __name__ == "__main__":
	main()
