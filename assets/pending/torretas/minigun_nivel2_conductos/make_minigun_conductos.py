"""Referencia para la Minigun de nivel 2: la media luna de nivel 1 con conductos de luz a los lados del cuello.

Uso (desde la raíz del proyecto): python assets/pending/torretas/minigun_nivel2_conductos/make_minigun_conductos.py
Parte de scripts/tools/make_minigun.py y solo cambia los cartuchos por los conductos. Escribe junto a este
archivo la tira de 4 frames encendida y la apagada, y un GIF (reposo, disparo y vuelta al reposo).
"""
import os
import sys
from PIL import Image
sys.path.insert(0, 'scripts/tools')
import make_minigun as m

OUT = os.path.dirname(os.path.abspath(__file__)) + '/'
state = {'frame': 0, 'lit': True}


def conduits(g: m.Grid) -> None:
	"""Conducto: sale del hombro de la media luna, sube recto y dobla a 45° hasta el cuello. Sus balas de
	luz siguen las de la media luna, hacia los cañones."""
	for y in range(3, 18):
		light = 'z' if not state['lit'] else {0: 'c', 3: 'b'}.get((-y - state['frame']) % 4, 'a')
		x, column = (4, 'O4' + light * 2 + 'O') if y >= 8 else (12 - y, 'O4' + light * 3 + 'O')
		for i, ch in enumerate(column + 'OOOOO'):
			if x + i <= 10:
				g.put(x + i, y, ch)
	g.put(9, 3, 'OO')


def cannon(frame: int, lit: bool) -> Image.Image:
	state.update(frame=frame, lit=lit)
	return m.cannon(frame, lit).image()


m.cartridges = conduits
on = [cannon(f, True) for f in range(4)]
off = [cannon(f, False) for f in range(4)]
m.strip(on).save(OUT + 'cannon_sheet.png')
m.strip(off).save(OUT + 'cannon_off_sheet.png')
plate = m.plate().image()
gif = []
for i in range(60):
	spin = min(max((i - 12) / 6, 0), 1) if i < 42 else max(1 - (i - 42) / 8, 0)
	frame = i % 4 if spin > 0 else 0
	picture = Image.new('RGBA', (48, 48), (40, 16, 28, 255))
	picture.alpha_composite(plate, (8, 8))
	picture.alpha_composite(Image.blend(off[frame], on[frame], spin), (8, 8))
	gif.append(picture.convert('RGB').resize((384, 384), Image.NEAREST))
gif[0].save(OUT + 'conductos.gif', save_all=True, append_images=gif[1:], duration=80, loop=0)
