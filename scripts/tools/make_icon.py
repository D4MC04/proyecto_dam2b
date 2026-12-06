"""Genera el icono del juego (ventana, barra de tareas y ejecutable de Windows).

Uso (desde la raíz del proyecto):
	python scripts/tools/make_icon.py --preview D   # láminas de los bocetos en D, sin tocar el proyecto
	python scripts/tools/make_icon.py --write 1     # escribe el icono del juego (el elegido es el 1, la estación)

Cada boceto tiene dos dibujos propios: uno de 32x32 y otro de 16x16 (el de 16 no es el de 32
reducido, que a ese tamaño sale borroso). Los tamaños grandes salen de ellos escalando en
enteros: 48 = 16x3; 64, 128 y 256 = 32x2, x4 y x8.

Sin marco ni fondo: el dibujo solo, con su contorno de 1 px, sobre transparente, con la paleta
y la luz del juego (docs/design/art.md): luz arriba a la izquierda, sombreado plano por bloques
y sin píxeles semitransparentes.

Plantillas: una cadena por fila con la mitad izquierda del dibujo, que se refleja. Las letras de
SIDE cambian de tono según el lado (claro a la izquierda, oscuro a la derecha), así la luz sigue
viniendo de la izquierda aunque el dibujo sea simétrico.
"""
import math
import os
import sys
from PIL import Image, ImageDraw, ImageFont


def hexc(s: str) -> tuple:
	return (int(s[1:3], 16), int(s[3:5], 16), int(s[5:7], 16), 255)


OUTLINE = hexc("#0c0e16")
OUTLINE_ENEMY = hexc("#0a0810")
METAL = [hexc(c) for c in ("#343a4a", "#606a7c", "#96a2b6", "#d2dceb")]
CYAN = [hexc(c) for c in ("#0e3a4c", "#1c7496", "#40e0f0", "#befaff")]
GLASS = [hexc(c) for c in ("#223470", "#4060aa", "#96b4eb")]
DOME = [hexc(c) for c in ("#12223e", "#224a70", "#5c9ec4")]

# colores de las plantillas
SYM = {
	"o": OUTLINE, "1": METAL[0], "2": METAL[1], "3": METAL[2], "4": METAL[3],
	"c": CYAN[0], "C": CYAN[1], "x": CYAN[2], "X": CYAN[3],
	"a": OUTLINE_ENEMY,
	"r": hexc("#f0323c"), "R": hexc("#8a2238"), "g": hexc("#561428"), "G": hexc("#2a0a1a"),
	"d": hexc("#c0384e"), "n": hexc("#a882c8"), "m": hexc("#2c303e"), "l": hexc("#545c6e"), "k": hexc("#ff8c5a"), "p": hexc("#ffdc78"), "q": hexc("#fff4dc"),
}
# (izquierda, derecha)
SIDE = {
	"L": (METAL[2], METAL[0]), "D": (METAL[0], METAL[2]),
	"S": (hexc("#d2dceb"), hexc("#8c96aa")), "s": (hexc("#8c96aa"), hexc("#545c6e")),
	"W": (hexc("#785096"), hexc("#462c62")), "w": (hexc("#462c62"), hexc("#221632")),
	"v": (hexc("#221632"), hexc("#140c1e")),
}


def blank(n: int) -> Image.Image:
	return Image.new("RGBA", (n, n), (0, 0, 0, 0))


def paint_template(img: Image.Image, rows: list, dy: int = 0, dx: int = 0) -> None:
	"""Pinta una plantilla de media fila reflejada. '.' no pinta."""
	n = img.width
	for y, half in enumerate(rows):
		full = half + half[::-1]
		for x, ch in enumerate(full):
			if ch == ".":
				continue
			right = x >= len(half)
			c = SIDE[ch][1 if right else 0] if ch in SIDE else SYM[ch]
			px, py = x + dx, y + dy
			if 0 <= px < n and 0 <= py < n:
				img.putpixel((px, py), c)


# ---------------------------------------------------------------- 1. Estación

def station(n: int) -> Image.Image:
	"""Anillo con radios, núcleo de cúpula y cuatro placas solares en las diagonales."""
	img = blank(n)
	big = n >= 32
	c = n / 2.0
	if big:
		r_out, r_in, r_hub, r_core, panel_off, panel_r = 12.0, 10.0, 4.5, 2.8, 5, 3
	else:
		r_out, r_in, r_hub, r_core, panel_off, panel_r = 6.2, 4.8, 2.6, 2.6, 2, 1

	def dist(x: int, y: int) -> float:
		return math.hypot(x + 0.5 - c, y + 0.5 - c)

	def light(x: int, y: int) -> float:
		# +1 arriba a la izquierda, -1 abajo a la derecha
		dx, dy = x + 0.5 - c, y + 0.5 - c
		d = math.hypot(dx, dy) or 1.0
		return -(dx + dy) / (d * math.sqrt(2))

	def put(x: int, y: int, col: tuple) -> None:
		if 0 <= x < n and 0 <= y < n:
			img.putpixel((x, y), col)

	def blob(mask: set, colour) -> None:
		"""Contorno de 1 px por fuera y relleno (colour es función de x, y)."""
		for (x, y) in mask:
			for ex, ey in ((1, 0), (-1, 0), (0, 1), (0, -1)):
				if (x + ex, y + ey) not in mask:
					put(x + ex, y + ey, OUTLINE)
		for (x, y) in mask:
			put(x, y, colour(x, y))

	allpx = [(x, y) for y in range(n) for x in range(n)]

	# placas solares: rombos con una cruz de juntas, por detrás del anillo
	for (px, py) in ((panel_off, panel_off), (n - 1 - panel_off, panel_off), (panel_off, n - 1 - panel_off), (n - 1 - panel_off, n - 1 - panel_off)):
		if big:
			mask = {(x, y) for (x, y) in allpx if abs(x - px) + abs(y - py) <= panel_r}
		else:
			# en el de 16, un cuadrado de 2x2 (el rombo de 1 px no se lee)
			sx = px if px < c else px - 1
			sy = py if py < c else py - 1
			mask = {(sx + i, sy + j) for i in range(2) for j in range(2)}
			px, py = sx + 0.5, sy + 0.5

		def panel_col(x: int, y: int, px=px, py=py) -> tuple:
			ax, ay = x - px, y - py
			if ax <= 0 and ay <= 0:
				return GLASS[2]
			if ax > 0 and ay > 0:
				return GLASS[0]
			return GLASS[1]

		blob(mask, panel_col)

	# radios en cruz (solo en el de 32; en el de 16 no caben)
	if big:
		spokes = {(x, y) for (x, y) in allpx if (abs(x + 0.5 - c) <= 1 or abs(y + 0.5 - c) <= 1) and dist(x, y) <= r_in + 0.5}

		def spoke_col(x: int, y: int) -> tuple:
			vertical = abs(x + 0.5 - c) <= 1
			first = (x + 0.5 < c) if vertical else (y + 0.5 < c)
			return METAL[2] if first else METAL[1]

		blob(spokes, spoke_col)

	# anillo: la luz gira suave alrededor, canto exterior un tono más claro que el interior
	ring = {(x, y) for (x, y) in allpx if r_in <= dist(x, y) <= r_out}

	def ring_col(x: int, y: int) -> tuple:
		l = light(x, y)
		t = 2 if l > 0.35 else (1 if l > -0.45 else 0)
		d = dist(x, y)
		if d > r_out - 1.0 and l > -0.2:
			t += 1
		elif d < r_in + 1.0 and l < 0.2:
			t -= 1
		return METAL[max(0, min(3, t))]

	blob(ring, ring_col)

	# buje y núcleo
	if big:
		hub = {(x, y) for (x, y) in allpx if dist(x, y) <= r_hub}

		def hub_col(x: int, y: int) -> tuple:
			l = light(x, y)
			if dist(x, y) <= r_core:
				return DOME[1] if l > -0.5 else DOME[0]
			return METAL[2] if l > 0.3 else (METAL[1] if l > -0.5 else METAL[0])

		blob(hub, hub_col)
		# brillo del núcleo: pieza de 3 px arriba a la izquierda
		for (x, y) in ((14, 14), (15, 14), (14, 15)):
			put(x, y, CYAN[2])
		put(14, 14, CYAN[3])
	else:
		core = {(x, y) for (x, y) in allpx if dist(x, y) <= r_core}

		def core_col(x: int, y: int) -> tuple:
			return DOME[1] if light(x, y) > -0.3 else DOME[0]

		blob(core, core_col)
		put(7, 7, CYAN[3])
		put(8, 7, CYAN[2])
		put(7, 8, CYAN[2])
	return img


# ---------------------------------------------------------------- 2. Cañón de plasma

CANNON_16 = [
	"........",
	"...oooo.",
	"...oxXo.",
	"...oLDo.",
	"..ooLDoo",
	".oxoLDo3",
	"oLoooooo",
	"oLo33333",
	"oLoL222x",
	"oLoL222C",
	"oLo11111",
	"oLoooooo",
	".o222xxx",
	"..o11111",
	"...ooooo",
]


def cannon(n: int) -> Image.Image:
	img = blank(n)
	if n >= 32:
		# el Cañón de plasma del juego tal cual (icono de la tienda: placa y cañón en reposo)
		img.alpha_composite(Image.open("assets/sprites/turrets/turret/t1_full_up.png").convert("RGBA"))
	else:
		paint_template(img, CANNON_16)
	return img


# ---------------------------------------------------------------- 3. Nave Vanguard

SHIP_16 = [
	"........",
	"........",
	".......a",
	"......aR",
	"......ar",
	"......ar",
	".....aWR",
	".....aWg",
	"....aWwg",
	"...aWwwg",
	"..aWwwvg",
	".aSwwlvg",
	"adwvaoag",
	"a..a.p.a",
	".....g..",
	"........",
]


def ship(n: int) -> Image.Image:
	img = blank(n)
	if n >= 32:
		# el Corsair del juego tal cual (frame 0), centrado
		src = Image.open("assets/sprites/enemies/nave_normal/nave_normal_0.png").convert("RGBA")
		img.alpha_composite(src, (0, 2))
	else:
		paint_template(img, SHIP_16)
	return img


SKETCHES = [
	("Estación", station, "anillo, radios, núcleo y placas solares"),
	("Cañón de plasma", cannon, "el nivel 1: dos cañones cian sobre la placa"),
	("Corsair", ship, "la nave estándar de los primeros niveles"),
]


# ---------------------------------------------------------------- láminas

GAME_BG = (10, 15, 26, 255)
BAR_DARK = (32, 32, 32, 255)
BAR_LIGHT = (238, 238, 238, 255)
TEXT = (220, 230, 245, 255)
TEXT_DIM = (150, 162, 182, 255)


def font(size: int):
	try:
		return ImageFont.truetype("assets/fonts/Monogram.ttf", size)
	except OSError:
		return ImageFont.load_default()


def scaled(img: Image.Image, k: int) -> Image.Image:
	return img.resize((img.width * k, img.height * k), Image.NEAREST)


def sheet(i: int, name: str, desc: str, i32: Image.Image, i16: Image.Image, refs: list) -> Image.Image:
	s = Image.new("RGBA", (900, 430), GAME_BG)
	d = ImageDraw.Draw(s)
	d.text((16, 6), f"{i}. {name}", font=font(32), fill=TEXT)
	d.text((16, 38), desc, font=font(16), fill=TEXT_DIM)
	s.alpha_composite(scaled(i32, 8), (16, 64))
	d.text((16, 326), "32 px ×8", font=font(16), fill=TEXT)
	s.alpha_composite(scaled(i16, 8), (296, 64))
	d.text((296, 196), "16 px ×8", font=font(16), fill=TEXT)
	# tamaños reales en barra oscura, barra clara y fondo del juego
	for row, bg in enumerate((BAR_DARK, BAR_LIGHT, GAME_BG)):
		y = 222 + row * 62
		d.rectangle((296, y, 596, y + 54), fill=bg)
		x = 306
		for img, k in ((i16, 1), (i32, 1), (i16, 3), (i32, 2)):
			im = scaled(img, k)
			s.alpha_composite(im, (x, y + 27 - im.height // 2))
			x += im.width + 14
	d.text((296, 410), "16, 32, 48 y 64 px", font=font(16), fill=TEXT_DIM)
	d.text((640, 64), "Referencias (×1 y ×2)", font=font(16), fill=TEXT)
	y = 90
	for ref in refs:
		s.alpha_composite(ref, (640, y))
		s.alpha_composite(scaled(ref, 2), (640 + ref.width + 12, y))
		y += ref.height * 2 + 12
	return s


def references() -> list:
	st = Image.open("assets/sprites/base/estacion/estacion_fase_0_sheet.png").convert("RGBA").crop((0, 0, 96, 96))
	return [
		[st],
		[Image.open("assets/sprites/turrets/turret/t1_full_up.png").convert("RGBA")],
		[Image.open("assets/sprites/enemies/nave_normal/nave_normal_0.png").convert("RGBA")],
	]


def preview(out: str) -> None:
	os.makedirs(out, exist_ok=True)
	refs = references()
	made = []
	for i, (name, fn, desc) in enumerate(SKETCHES):
		i32, i16 = fn(32), fn(16)
		i32.save(os.path.join(out, f"icono_{i + 1}_32.png"))
		i16.save(os.path.join(out, f"icono_{i + 1}_16.png"))
		sheet(i + 1, name, desc, i32, i16, refs[i]).save(os.path.join(out, f"lamina_{i + 1}.png"))
		made.append((name, i32, i16))
	comp = Image.new("RGBA", (3 * 300 + 16, 400), GAME_BG)
	d = ImageDraw.Draw(comp)
	for i, (name, i32, i16) in enumerate(made):
		x = 16 + i * 300
		comp.alpha_composite(scaled(i32, 8), (x, 16))
		d.text((x, 278), f"{i + 1}. {name}", font=font(32), fill=TEXT)
		for k, bg in enumerate((BAR_DARK, BAR_LIGHT)):
			bx = x + k * 132
			d.rectangle((bx, 318, bx + 124, 390), fill=bg)
			comp.alpha_composite(i16, (bx + 8, 346))
			comp.alpha_composite(i32, (bx + 30, 338))
			comp.alpha_composite(scaled(i16, 3), (bx + 70, 330))
	comp.save(os.path.join(out, "comparativa.png"))


OUT_DIR = "assets/icon"


def write(n: int) -> None:
	"""Escribe el icono del boceto n: PNG de 256 (config/icon) y .ico de Windows con varios tamaños."""
	fn = SKETCHES[n - 1][1]
	i32, i16 = fn(32), fn(16)
	os.makedirs(OUT_DIR, exist_ok=True)
	scaled(i32, 8).save(os.path.join(OUT_DIR, "game_icon.png"))
	# cada tamaño del .ico sale de su dibujo escalado en enteros, nunca reducido
	frames = [i16, i32, scaled(i16, 3), scaled(i32, 2), scaled(i32, 4), scaled(i32, 8)]
	frames[-1].save(
		os.path.join(OUT_DIR, "game_icon.ico"),
		sizes=[(f.width, f.height) for f in frames],
		append_images=frames[:-1],
	)
	print("icono %d escrito en %s" % (n, OUT_DIR))


if __name__ == "__main__":
	if "--preview" in sys.argv:
		preview(sys.argv[sys.argv.index("--preview") + 1])
	elif "--write" in sys.argv:
		write(int(sys.argv[sys.argv.index("--write") + 1]))
	else:
		print(__doc__)
