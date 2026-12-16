"""Láminas GIF de los bocetos de la Minigun: escena en el juego (×2) disparando a una fila de Darts y la
torreta ampliada ×6, más una comparativa. Uso: python make_gifs.py <raiz_proyecto> <salida>"""
import math
import sys
from PIL import Image, ImageDraw, ImageFont
import minigun_sketch as ms

ROOT, OUT = sys.argv[1], sys.argv[2]
T = ROOT + '/assets/sprites/turrets/'
DT = 0.02
SW, SH = 80, 136           # escena a ×1
TX, TY = 40, 116           # centro de la torreta en la escena
SC_SCENE, SC_BIG = 2, 6
BG = (12, 14, 30, 255)


def load(p):
	return Image.open(p).convert('RGBA')


def strip(img, n):
	w = img.width // n
	return [img.crop((i * w, 0, i * w + w, img.height)) for i in range(n)]


flash = strip(load(T + 'minigun/minigun_flash_sheet.png'), 3)
bullet = strip(load(T + 'minigun/minigun_bullet_sheet.png'), 2)
impact = strip(load(T + 'minigun/minigun_impact_sheet.png'), 4)
dart = [load(ROOT + f'/assets/sprites/enemies/dart/dart_{i}.png').rotate(180) for i in range(3)]
plat = load(ROOT + '/assets/tilesets/espacio/espacio_casillas_torreta.png').crop((0, 0, 32, 32))
back = load(ROOT + '/assets/sprites/backgrounds/espacio/fondo_nebulosa.png').crop((280, 90, 280 + SW, 90 + SH))
font = ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', 15)
font_s = ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf', 12)


def simulate():
	"""Devuelve una lista de estados por frame: fase de giro, fogonazo, balas, impactos y naves."""
	ships = [{'y': -6.0 - i * 34, 'hp': hp, 'alive': True} for i, hp in enumerate((3, 5, 9))]
	t, spin, phase, shots, next_shot = 0.0, 0.0, 0.0, 0, 0.0
	bullets, impacts, frames = [], [], []
	flash_t = -1.0
	ended_at = None
	while True:
		alive = [s for s in ships if s['alive']]
		target = t >= 0.4 and alive
		if target:
			spin = min(1.0, spin + DT / 0.35)
		else:
			spin = max(0.0, spin - DT / 0.6)
		cooldown = 0.4 + (0.05 - 0.4) * min(shots / 15.0, 1.0) ** 2
		scale = min(5.0, spin * 0.4 / cooldown)
		phase += 12 * scale * DT
		if target and spin >= 1.0 and t >= next_shot:
			bullets.append([TY - 13 - 4.0])
			shots += 1
			next_shot = t + cooldown
			flash_t = t
		for s in ships:
			if s['alive']:
				s['y'] += 22 * DT
		for b in bullets[:]:
			b[0] -= 400 * DT
			front = [s for s in ships if s['alive']]
			hit = max(front, key=lambda s: s['y']) if front else None
			if hit and b[0] <= hit['y'] + 7:
				bullets.remove(b)
				impacts.append([TX, hit['y'] + 7, t, 1])
				hit['hp'] -= 1
				if hit['hp'] <= 0:
					hit['alive'] = False
					impacts.append([TX, hit['y'], t, 2])
			elif b[0] < -10:
				bullets.remove(b)
		impacts = [i for i in impacts if t - i[2] < 0.2]
		frames.append({'phase': phase, 'spin': spin, 'flash': t - flash_t if flash_t >= 0 else 99,
				'bullets': [b[0] for b in bullets], 'impacts': [list(i) for i in impacts],
				'ships': [(s['y']) for s in ships if s['alive']], 't': t})
		t += DT
		if not alive and spin == 0.0 and ended_at is None:
			ended_at = t
		if ended_at is not None and t - ended_at > 0.4:
			break
	# Cierra el bucle: la fase final se lleva al múltiplo de 4 más cercano por arriba, repartiendo el
	# ajuste en el frenado (así el último frame enlaza con el primero, que es el de reposo)
	end = frames[-1]['phase']
	extra = (4 - end % 4) % 4
	stop = [i for i, f in enumerate(frames) if f['spin'] < 1.0 and f['t'] > 1.0]
	start = stop[0] if stop else len(frames) - 1
	n = len(frames) - start
	for k, f in enumerate(frames[start:]):
		f['phase'] += extra * min(1.0, (k + 1) / max(1, n - 20))
	return frames


def turret_img(base, cannons, f):
	idx = int(f['phase']) % 4
	im = base.copy()
	im.alpha_composite(cannons[idx])
	return im


def flash_img(f):
	ft = f['flash']
	if ft < 0.1:
		return flash[min(2, int(ft / 0.034))]
	return None


MUZZLE = {1: 3, 2: 1, 3: 1}
CUR = {'m': 3}


def scene(base, cannons, f):
	im = back.copy()
	im.alpha_composite(plat, (TX - 16, TY - 16))
	im.alpha_composite(turret_img(base, cannons, f), (TX - 16, TY - 16))
	fl = flash_img(f)
	if fl:
		im.alpha_composite(fl, (TX - 8, TY - 16 + CUR['m'] - 11))
	for y in f['ships']:
		if y > -20:
			im.alpha_composite(dart[int(f['t'] * 10) % 3], (TX - 12, int(round(y)) - 12))
	for by in f['bullets']:
		im.alpha_composite(bullet[int(f['t'] * 12) % 2], (TX - 2, int(round(by)) - 4))
	for (x, y, t0, kind) in f['impacts']:
		k = min(3, int((f['t'] - t0) / 0.05))
		spr = impact[k]
		if kind == 2:
			spr = spr.resize((32, 32), Image.NEAREST)
		im.alpha_composite(spr, (int(x) - spr.width // 2, int(round(y)) - spr.height // 2))
	return im


def big(base, cannons, f):
	im = Image.new('RGBA', (32, 40), (0, 0, 0, 0))
	im.alpha_composite(turret_img(base, cannons, f), (0, 8))
	fl = flash_img(f)
	if fl:
		im.alpha_composite(fl, (8, 8 + CUR['m'] - 11))
	return im.resize((32 * SC_BIG, 40 * SC_BIG), Image.NEAREST)


def refs_row():
	"""Referencias a ×2 sobre el fondo: Minigun y Minigun pesada actuales, Cañón doble y Lanzacohetes."""
	items = [('minigun', 'minigun_full_up.png'), ('minigun_fusion', 'minigun_full_up.png'),
			('turret_fusion', 't1_full_up.png'), ('turret2', 't2_full_up.png')]
	im = back.crop((0, 0, 4 * 34 + 2, 36)).copy() if back.width >= 138 else Image.new('RGBA', (138, 36), BG)
	bg = load(ROOT + '/assets/sprites/backgrounds/espacio/fondo_nebulosa.png').crop((40, 40, 40 + 4 * 34 + 2, 76))
	for i, (d, n) in enumerate(items):
		bg.alpha_composite(load(T + d + '/' + n), (2 + i * 34, 2))
	return bg


def sheet(num, name, desc, base, cannons, frames):
	refs = refs_row().resize((138 * 2, 36 * 2), Image.NEAREST)
	W = SW * SC_SCENE + 16 + max(32 * SC_BIG, refs.width) + 16
	H = max(SH * SC_SCENE + 40, 32 + 40 * SC_BIG + 38 + 72 + 8)
	out = []
	for f in frames:
		im = Image.new('RGBA', (W, H), BG)
		d = ImageDraw.Draw(im)
		d.text((8, 8), f'{num}. {name}', font=font, fill=(255, 200, 144, 255))
		d.text((8 + 160, 10), desc, font=font_s, fill=(150, 162, 182, 255))
		im.alpha_composite(scene(base, cannons, f).resize((SW * SC_SCENE, SH * SC_SCENE), Image.NEAREST), (8, 32))
		x2 = 8 + SW * SC_SCENE + 16
		im.alpha_composite(big(base, cannons, f), (x2, 32))
		d.text((x2, 32 + 40 * SC_BIG + 6), 'Referencias (×2): Minigun, pesada,', font=font_s, fill=(150, 162, 182, 255))
		d.text((x2, 32 + 40 * SC_BIG + 20), 'Cañón doble, Lanzacohetes', font=font_s, fill=(150, 162, 182, 255))
		im.alpha_composite(refs, (x2, 32 + 40 * SC_BIG + 38))
		out.append(im.convert('RGB').quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE))
	return out


def save_gif(frames, path, ms_per=20):
	frames[0].save(path, save_all=True, append_images=frames[1:], duration=ms_per, loop=0, disposal=1)


if __name__ == '__main__':
	sim = simulate()
	descs = {1: 'cajas de cinta a los lados', 2: 'camisa ventilada y radiadores', 3: 'horquilla con brazos de munición'}
	all_sets = []
	for num, name, fb, fc in ms.SKETCHES:
		base = fb().image()
		cannons = [fc(i).image() for i in range(4)]
		all_sets.append((num, name, base, cannons))
		CUR['m'] = MUZZLE[num]
		frames = sheet(num, name, descs[num], base, cannons, sim)
		save_gif(frames, f'{OUT}/boceto_{num}_{name.lower()}.gif')
		print('frames', len(frames))
	# Comparativa: los tres a ×2 sobre su asteroide y a ×6, girando a tope
	comp = []
	for k in range(16):
		W = 3 * (32 * SC_BIG + 24) + 8
		im = Image.new('RGBA', (W, 32 * SC_BIG + 130), BG)
		d = ImageDraw.Draw(im)
		for i, (num, name, base, cannons) in enumerate(all_sets):
			x = 8 + i * (32 * SC_BIG + 24)
			t = base.copy()
			t.alpha_composite(cannons[k % 4])
			d.text((x, 8), f'{num}. {name}', font=font, fill=(255, 200, 144, 255))
			im.alpha_composite(t.resize((32 * SC_BIG, 32 * SC_BIG), Image.NEAREST), (x, 30))
			small = load(ROOT + '/assets/sprites/backgrounds/espacio/fondo_nebulosa.png').crop((100 + i * 40, 60, 140 + i * 40, 100))
			small.alpha_composite(plat, (4, 4))
			small.alpha_composite(t, (4, 4))
			im.alpha_composite(small.resize((80, 80), Image.NEAREST), (x + 56, 32 * SC_BIG + 40))
		comp.append(im.convert('RGB').quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE))
	save_gif(comp, f'{OUT}/comparativa.gif', 40)
	# Fotogramas sueltos para revisar
	for num, name, base, cannons in all_sets:
		CUR['m'] = MUZZLE[num]
		fr = sheet(num, name, '', base, cannons, [sim[i] for i in (0, 40, 90, 140)])
		strip_im = Image.new('RGB', (fr[0].width * 2, fr[0].height * 2))
		for j, f in enumerate(fr):
			strip_im.paste(f.convert('RGB'), ((j % 2) * fr[0].width, (j // 2) * fr[0].height))
		strip_im.save(f'{OUT}/check_{num}.png')
