"""Genera los sprites de la Lámpara de plasma (nivel 3 de la Tesla).

Uso (desde la raíz del proyecto):
	python scripts/tools/make_tesla_lamp.py
	python scripts/tools/make_tesla_lamp.py --preview=<carpeta>   # escribe ahí en vez de en assets/

Escribe en assets/sprites/turrets/tesla_level3/: tesla_base.png (el donut fijo),
tesla_cannon_idle/charge/fire/cool_sheet.png (hojas de 32x32 con la bola, las bombillas
y los segmentos encendidos) y tesla_full_up.png (icono: base con el cañón en reposo).
El rayo y el impacto son los de la Tormenta (tesla_fusion/).
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "turrets", "tesla_level3")

SIZE = 32
CX = CY = 15.5
IDLE_FRAMES = 16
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
CYAN = hexc("40e0f0")
CYAN_L = hexc("befaff")
GLASS = hexc("1c1238")
GLASS_IN = hexc("2a1c5a")

# Bombilla de 7x7: K contorno, M aro de metal, G cristal, C núcleo.
BULB = ["..KKK..", ".KMMMK.", "KMGGGMK", "KMGCGMK", "KMGGGMK", ".KMMMK.", "..KKK.."]
BULB_CORNERS = [(2, 2), (23, 2), (23, 23), (2, 23)]


def box(r: float) -> tuple:
	# Caja en píxeles enteros simétrica respecto al centro (15,5): así todo queda centrado.
	x0 = math.floor(CX + 0.5 - r)
	y0 = math.floor(CY + 0.5 - r)
	return (x0, y0, round(2 * CX) - x0, round(2 * CY) - y0)


def disc(d: ImageDraw.ImageDraw, r: float, col: tuple) -> None:
	d.ellipse(box(r), fill=col)


def zig(rng: random.Random, p0: tuple, p1: tuple, amp: float, step: float) -> list:
	# Puntos de un filamento quebrado entre p0 y p1.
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


def draw_donut(d: ImageDraw.ImageDraw, lit: list, cyan: bool) -> None:
	# Donut de metal con luz arriba a la izquierda, 8 segmentos y radios oscuros.
	disc(d, 15, OUTLINE)
	disc(d, 14, M_MID)
	d.arc(box(14), 190, 280, fill=M_LIGHT, width=2)
	d.arc(box(14), 10, 100, fill=M_DARK, width=2)
	for k in lit:
		a0 = k * 45 - 90
		d.arc(box(12.5), a0 + 6, a0 + 39, fill=CYAN if cyan else V_MID, width=2)
	for k in range(8):
		a = math.radians(k * 45 - 90)
		d.line([(CX + math.cos(a) * 11, CY + math.sin(a) * 11), (CX + math.cos(a) * 15, CY + math.sin(a) * 15)], fill=OUTLINE)


def draw_lamp(state: str, step: int) -> Image.Image:
	# state: idle, charge, fire o cool. step: frame dentro de la animación.
	firing = state == "fire"
	cooling = state == "cool"
	c = (step + 1) / CHARGE_FRAMES if state == "charge" else 0.0
	full = firing or c >= 0.99
	# Fase del giro: en reposo los 3 filamentos dan 2/3 de vuelta en el bucle, así cierra.
	if state == "idle":
		phase = step / IDLE_FRAMES
	else:
		phase = (IDLE_FRAMES + step + {"charge": 0, "fire": CHARGE_FRAMES, "cool": CHARGE_FRAMES + FIRE_FRAMES}[state]) / IDLE_FRAMES
	seed = {"idle": 0, "charge": 100, "fire": 200, "cool": 300}[state] + step

	im = Image.new("RGBA", (SIZE, SIZE))
	d = ImageDraw.Draw(im)
	if firing:
		lit = list(range(8))
		on = [0, 1, 2, 3]
	elif c > 0:
		lit = list(range(min(8, int(c * 8) + 1)))
		on = list(range(min(4, int(c * 4) + 1)))
	elif cooling:
		lit = []
		on = []
	else:
		lit = [step % 8]
		on = [(step // 4) % 4]
	draw_donut(d, lit, firing or c > 0.85)

	# Mini bombillas de plasma en las esquinas.
	bulbs = []
	for k, (x0, y0) in enumerate(BULB_CORNERS):
		a = math.atan2(y0 + 3 - CY, x0 + 3 - CX)
		is_on = k in on
		bulbs.append((x0 + 3, y0 + 3, a, is_on))
		if is_on:
			core = WHITE if firing else (CYAN_L if c > 0 else V_LIGHT)
			glass = CYAN if (firing or c > 0) else V_MID
		else:
			core = V_DARK
			glass = GLASS
		for yy, row in enumerate(BULB):
			for xx, ch in enumerate(row):
				col = {"K": OUTLINE, "M": M_LIGHT, "G": glass, "C": core}.get(ch)
				if col:
					d.point((x0 + xx, y0 + yy), fill=col)
		d.point((x0 + 2, y0 + 1), fill=M_HI)
		d.point((x0 + 1, y0 + 2), fill=M_HI)
		d.point((x0 + 2, y0 + 2), fill=WHITE if is_on else V_DEEP)

	# Bola de cristal.
	disc(d, 11, OUTLINE)
	disc(d, 10.5, GLASS)
	disc(d, 7, GLASS_IN if (c < 0.5 and not firing) else V_DEEP)
	rng = random.Random(seed * 5 + 1)
	# Filamento blanco hacia cada bombilla encendida.
	for (_bx, _by, a, is_on) in bulbs:
		if is_on and not firing:
			tip = (CX + math.cos(a) * 10, CY + math.sin(a) * 10)
			d.line(zig(rng, (CX, CY), tip, 1.2, 3), fill=WHITE, width=1)
	n = 8 if firing else (2 if cooling else 3 + int(c * 3))
	for k in range(n):
		a = phase * math.tau * 2 / 3 + k * math.tau / n + math.sin(phase * math.tau * 2 + k) * 0.3
		tip = (CX + math.cos(a) * 10, CY + math.sin(a) * 10)
		d.line(zig(rng, (CX, CY), tip, 1.6, 3), fill=CYAN_L if full else V_LIGHT, width=1)
		d.point(tip, fill=WHITE)
	# Brillo del cristal arriba a la izquierda: lila mezclado con lo de debajo, opaco.
	shine = Image.new("RGBA", (SIZE, SIZE))
	ImageDraw.Draw(shine).arc(box(9), 195, 250, fill=hexc("c0aaff", 170), width=1)
	im.alpha_composite(shine)
	d = ImageDraw.Draw(im)
	# Arco corto del cristal de la bola a cada bombilla encendida.
	for (bx, by, a, is_on) in bulbs:
		if is_on and (firing or step % 3 != 2):
			p0 = (CX + math.cos(a) * 10.5, CY + math.sin(a) * 10.5)
			d.line(zig(rng, p0, (bx - math.cos(a) * 2.5, by - math.sin(a) * 2.5), 0.8, 1.5), fill=CYAN_L, width=1)
	disc(d, 3.5, CYAN_L if firing else V_LIGHT)
	disc(d, 2, WHITE if (c > 0.5 or firing) else V_PALE)
	return im


def make_base() -> Image.Image:
	im = Image.new("RGBA", (SIZE, SIZE))
	draw_donut(ImageDraw.Draw(im), [], False)
	return im


def cannon_layer(full: Image.Image, base: Image.Image) -> Image.Image:
	# Lo que cambia respecto a la base: los píxeles iguales a la base quedan transparentes.
	out = Image.new("RGBA", (SIZE, SIZE))
	fp, bp, op = full.load(), base.load(), out.load()
	for y in range(SIZE):
		for x in range(SIZE):
			if fp[x, y][3] and fp[x, y] != bp[x, y]:
				op[x, y] = fp[x, y]
	return out


def sheet(state: str, count: int, base: Image.Image) -> Image.Image:
	out = Image.new("RGBA", (SIZE * count, SIZE))
	for i in range(count):
		out.alpha_composite(cannon_layer(draw_lamp(state, i), base), (i * SIZE, 0))
	return out


def main() -> None:
	out_dir = OUT_DIR
	for arg in sys.argv[1:]:
		if arg.startswith("--preview="):
			out_dir = arg.split("=", 1)[1]
	os.makedirs(out_dir, exist_ok=True)
	base = make_base()
	base.save(os.path.join(out_dir, "tesla_base.png"))
	sheets = {"idle": IDLE_FRAMES, "charge": CHARGE_FRAMES, "fire": FIRE_FRAMES, "cool": COOL_FRAMES}
	for state, count in sheets.items():
		sheet(state, count, base).save(os.path.join(out_dir, "tesla_cannon_%s_sheet.png" % state))
	icon = base.copy()
	icon.alpha_composite(cannon_layer(draw_lamp("idle", 0), base))
	icon.save(os.path.join(out_dir, "tesla_full_up.png"))
	print("ok", out_dir)


if __name__ == "__main__":
	main()
