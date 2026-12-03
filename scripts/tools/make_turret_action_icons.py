"""Genera los iconos de Mejorar y Vender del recuadro de la torreta (TurretActions).

Uso (desde la raíz del proyecto):
	python scripts/tools/make_turret_action_icons.py
	python scripts/tools/make_turret_action_icons.py --preview=<carpeta>   # escribe ahí en vez de en assets/ui/

Iconos de 18x18 con contorno de 1 px #0c0e16 y sombreado plano por bloques (luz arriba a la izquierda):
- upgrade.png: flecha gruesa hacia arriba en la rampa verde.
- upgrade_off.png: la misma flecha en gris apagado (Mejorar sin dinero).
- sell_closed.png: papelera roja con tapa, asa y tres ranuras.
- sell_open.png: la misma papelera con la tapa levantada y el asa (espera el segundo clic).
"""
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT_DIR = os.path.join(ROOT, "assets", "ui")

SIZE = 18
OUTLINE = "#0c0e16"
# Rampas de sombra a luz.
GREEN = ["#1c7440", "#3cb860", "#c4f5d0"]
RED = ["#961432", "#ff3c5a", "#ffaabe"]
OFF = ["#262c3a", "#3a4254", "#4c566a"]


class Canvas:
	def __init__(self) -> None:
		self.pixels: dict = {}

	def box(self, x: int, y: int, w: int, h: int, color: str) -> None:
		for j in range(y, y + h):
			for i in range(x, x + w):
				self.pixels[(i, j)] = color

	# Contorno de 1 px alrededor de todo lo pintado (sin diagonales).
	def outline(self) -> None:
		for (x, y) in list(self.pixels):
			for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
				self.pixels.setdefault((x + dx, y + dy), OUTLINE)

	def save(self, path: str, remap: dict | None = None) -> None:
		image = Image.new("RGBA", (SIZE, SIZE))
		for (x, y), color in self.pixels.items():
			assert 0 <= x < SIZE and 0 <= y < SIZE, (path, x, y)
			color = (remap or {}).get(color, color)
			image.putpixel((x, y), tuple(int(color[i:i + 2], 16) for i in (1, 3, 5)) + (255,))
		image.save(path)


# Flecha simétrica respecto a x = 9: punta de 7 filas que se ensancha 1 px por lado y fila, y tallo.
def arrow(ramp: list) -> Canvas:
	c = Canvas()
	cx, top, half, stem = 9, 1, 7, 3
	for k in range(half):
		n = k + 1
		for i in range(cx - n, cx + n):
			c.box(i, top + k, 1, 1, ramp[2] if i < cx - n + 2 and k else ramp[1] if i < cx + n - 2 else ramp[0])
	c.box(cx - half, top + half - 1, half * 2, 1, ramp[0])
	for j in range(top + half, SIZE - 2):
		for i in range(cx - stem, cx + stem):
			c.box(i, j, 1, 1, ramp[2] if i < cx - stem + 2 else ramp[1] if i < cx + stem - 2 else ramp[0])
	c.box(cx - stem, SIZE - 3, stem * 2, 1, ramp[0])
	c.outline()
	return c


def trash(ramp: list, opened: bool) -> Canvas:
	c = Canvas()
	# Cubo de 12 px que se estrecha 1 px por lado en las 4 filas de abajo.
	for k in range(9):
		ins = 1 if k >= 5 else 0
		x0, x1 = 3 + ins, 15 - ins
		for i in range(x0, x1):
			c.box(i, 8 + k, 1, 1, ramp[2] if i < x0 + 2 else ramp[0] if i >= x1 - 2 else ramp[1])
	for x in (5, 8, 11):
		c.box(x, 10, 2, 4, OUTLINE)
	if not opened:
		c.box(1, 4, 16, 3, ramp[1])
		c.box(1, 4, 16, 1, ramp[2])
		c.box(1, 6, 16, 1, ramp[0])
		c.box(6, 1, 6, 1, ramp[2])
		c.box(6, 2, 1, 2, ramp[2])
		c.box(11, 2, 1, 2, ramp[0])
	else:
		# Tapa de 3 filas, como la cerrada, levantada en diagonal 1:6 con la bisagra a la izquierda,
		# y el asa encima, más cerca de la bisagra para que no se junte con la tapa.
		for i in range(16):
			y = 6 - i // 6
			c.box(1 + i, y - 2, 1, 1, ramp[2])
			c.box(1 + i, y - 1, 1, 1, ramp[1])
			c.box(1 + i, y, 1, 1, ramp[0])
		c.box(4, 1, 6, 1, ramp[2])
		c.box(4, 2, 1, 2, ramp[2])
		c.box(9, 2, 1, 1, ramp[0])
	c.outline()
	return c


def main() -> None:
	out = OUT_DIR
	for arg in sys.argv[1:]:
		if arg.startswith("--preview="):
			out = arg.split("=", 1)[1]
	os.makedirs(out, exist_ok=True)
	arrow(GREEN).save(os.path.join(out, "upgrade.png"))
	arrow(GREEN).save(os.path.join(out, "upgrade_off.png"), dict(zip(GREEN, OFF)))
	trash(RED, False).save(os.path.join(out, "sell_closed.png"))
	trash(RED, True).save(os.path.join(out, "sell_open.png"))


if __name__ == "__main__":
	main()
