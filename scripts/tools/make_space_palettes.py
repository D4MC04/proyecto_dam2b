# Genera las variantes de color del fondo de los niveles (ver BackgroundPalette) a partir de las
# imágenes Violeta de assets/sprites/backgrounds/espacio/:
#   fondo_nebulosa_tall_turquesa.png, fondo_nebulosa_tall_granate.png (640x544)
#   planeta_gigante_turquesa.png, planeta_gigante_granate.png (224x224)
# Cada tono de la nebulosa y del planeta se cambia por el suyo en la paleta; las rocas sueltas de
# la nebulosa conservan brillo y saturación y toman el tono de la paleta.
#
# Uso: python scripts/tools/make_space_palettes.py
import colorsys
from pathlib import Path

from PIL import Image

FOLDER = Path(__file__).resolve().parents[2] / "assets/sprites/backgrounds/espacio"
# Tonos de la Violeta: fondo (2 oscuros y la base), familia azul y familia morada
NEBULA_SOURCE = ["#0b0e1d", "#0c0c20", "#0a1226", "#0e1c36", "#122644", "#14102e", "#1e163e", "#2a1e50"]
PLANET_SOURCE = ["#100e20", "#16122a", "#1e1836", "#282044", "#362c56", "#5a508c"]
PALETTES = {
	"turquesa": {
		"nebula": ["#061117", "#07131a", "#06141a", "#0a1e2a", "#0d2834", "#0b2026", "#0f2c2f", "#143a39"],
		"planet": ["#08141a", "#0b1c22", "#0f252b", "#143238", "#1b4048", "#3a6e74"],
		"hue": 188,
	},
	"granate": {
		"nebula": ["#0f080c", "#12080e", "#140a10", "#1c0c1c", "#24102a", "#240d15", "#31111c", "#401624"],
		"planet": ["#150a0e", "#1d0d13", "#27111a", "#331723", "#431e2e", "#74384c"],
		"hue": 345,
	},
}


def rgb(hex_color: str) -> tuple:
	return tuple(int(hex_color[i:i + 2], 16) for i in (1, 3, 5))


def recolor(image: Image.Image, source: list, target: list, hue: int) -> Image.Image:
	table = {rgb(a): rgb(b) for a, b in zip(source, target)}
	pixels = image.load()
	for y in range(image.height):
		for x in range(image.width):
			r, g, b, a = pixels[x, y]
			if a == 0:
				continue
			if (r, g, b) in table:
				pixels[x, y] = table[(r, g, b)] + (a,)
			else:
				_, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
				nr, ng, nb = colorsys.hsv_to_rgb(hue / 360, s, v)
				pixels[x, y] = (round(nr * 255), round(ng * 255), round(nb * 255), a)
	return image


for name, palette in PALETTES.items():
	nebula = Image.open(FOLDER / "fondo_nebulosa_tall.png").convert("RGBA")
	recolor(nebula, NEBULA_SOURCE, palette["nebula"], palette["hue"]).save(FOLDER / f"fondo_nebulosa_tall_{name}.png")
	planet = Image.open(FOLDER / "planeta_gigante.png").convert("RGBA")
	recolor(planet, PLANET_SOURCE, palette["planet"], palette["hue"]).save(FOLDER / f"planeta_gigante_{name}.png")
	print(name, "ok")
