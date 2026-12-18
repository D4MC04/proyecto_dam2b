"""GIF de los bocetos de nivel 3: arriba, los tres niveles ampliados (x6) en reposo y disparando; abajo, a tamaño de
juego (x2) contra una fila de Darts. Uso: gifs.py <scratch> [num]"""
import sys, math, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fin import *
import numpy as np
from PIL import ImageDraw, ImageFont
OUT = sys.argv[1] + '/out'; os.makedirs(OUT, exist_ok=True); DT = .02
L = lambda p: Image.open(p).convert('RGBA')
def strip(im, n): return [im.crop((i*im.width//n, 0, (i+1)*im.width//n, im.height)) for i in range(n)]
T = 'assets/sprites/turrets/'
W, H, CX, CY = h.WIDTH, h.HEIGHT, h.CENTER_X, h.CENTER_Y
def canv(im):
    c = Image.new('RGBA', (W, H)); c.alpha_composite(im, (CX - im.width//2, CY - im.height//2)); return c
def game(d):
    return ([canv(i) for i in strip(L(T+d+'/minigun_cannon_sheet.png'), 4)], [canv(i) for i in strip(L(T+d+'/minigun_cannon_off_sheet.png'), 4)],
            canv(L(T+d+'/minigun_base.png')), strip(L(T+d+'/minigun_flash_sheet.png'), 3), strip(L(T+d+'/minigun_bullet_sheet.png'), 2), strip(L(T+d+'/minigun_impact_sheet.png'), 4))
def sketch(fn, pal):
    P = dict(BASE); P.update(PALS[pal])
    on = [to_img(fn(f, True), pal) for f in range(4)]; off = [to_img(fn(f, False), pal) for f in range(4)]
    h.PAL.clear(); h.PAL.update(P)
    r = (on, off, h.plate().image(), [h.from_rows(q, 16, 16, 2, h.FLASH_BOTTOM - len(q)) for q in h.FLASH], [h.from_rows(q, 6, 12, 0, 1) for q in h.BULLET], h.impact_frames())
    h.PAL.clear(); h.PAL.update(BASE); return r
DART = [L(f'assets/sprites/enemies/dart/dart_{i}.png') for i in range(3)]
PAD = L('assets/tilesets/espacio/espacio_casillas_torreta.png').crop((0, 0, 32, 32))
BACK = L('assets/sprites/backgrounds/espacio/fondo_nebulosa.png')
F = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/segoeui%s.ttf' % ('b' if b else ''), s)
src = open('assets/pending/torretas/minigun_nivel2_bocetos/scripts/gif3.py', encoding='utf8').read()
exec(src[src.index('def rot('):src.index('class Tur')])   # el mismo giro que en el juego
exec(src[src.index('def spr('):src.index('def flash(')])
class Tur:
    def __init__(s, lvl, x, y, data, muz, cd):
        s.on, s.off, s.plate, s.fx, s.bul, s.imp = data
        s.lvl, s.x, s.y, s.muz, s.cd = lvl, x, y, muz, cd; s.cache = {}
        s.ang = s.spin = s.phase = s.next = 0.; s.heat = s.shots = 0; s.fl = 99.
    def img(s, st, S, rotate=True):
        k = (st['p'], round(st['s']*6), round(st['a']/2)*2 if rotate else 0, S)
        if k not in s.cache: s.cache[k] = rot(Image.blend(s.off[k[0]], s.on[k[0]], k[1]/6), k[2], S)
        return s.cache[k]
SW, SH, B = 414, 124, 6
N = 450
def sim(turs):
    for lp in range(2):
        rec = []; t = 0.; bul = []; imp = []
        ships = [{'d': -20-46*i, 'hp': hp} for i, hp in enumerate((30, 40, 60, 60, 70))]
        for s in turs: s.heat = 0; s.next = 0
        pos = lambda sh: (sh['d'], 30 + 10*math.sin(sh['d']/40))
        for fr in range(N):
            if t > .4:
                for sh in ships: sh['d'] += 80*DT
            stt = []
            for s in turs:
                vis = [q for q in ships if q['hp'] > 0 and 6 < q['d'] < SW-4 and math.hypot(q['d']-s.x, pos(q)[1]-s.y) < 120 and fr < N-85]
                tg = min(vis, key=lambda q: abs(q['d']-s.x)) if vis else None
                want = s.ang
                if tg: px, py = pos(tg); want = math.degrees(math.atan2(px+3-s.x, s.y-py))
                elif fr > N-70: want = 0
                s.ang += max(-5, min(5, want-s.ang))
                s.spin = min(1, s.spin+DT/s.cd[2]) if tg else max(0, s.spin-DT/.6)
                cd = s.cd[0]+(s.cd[1]-s.cd[0])*min(s.heat/14, 1)**2
                s.phase += 12*min(5, s.spin*s.cd[0]/cd)*DT
                if not tg and s.spin == 0: s.phase = 0.
                s.fl += DT
                if tg and s.spin >= 1 and t >= s.next and abs(want-s.ang) < 4:
                    my = s.muz; th = math.radians(s.ang)
                    bul.append({'x': s.x-my*math.sin(th), 'y': s.y+my*math.cos(th), 't': tg, 's': s, 'a': s.ang}); s.shots += 1; s.heat += 1; s.next = t+cd; s.fl = 0.
                stt.append({'p': int(s.phase) % 4, 's': s.spin, 'a': s.ang, 'f': s.fl})
            for b in bul[:]:
                px, py = pos(b['t']); dx, dy = px-b['x'], py-b['y']; D = math.hypot(dx, dy); st = 400*DT
                if D <= st+5:
                    bul.remove(b)
                    if b['t']['hp'] > 0:
                        b['t']['hp'] -= 1; imp.append((b['x']+dx*(D-4)/D, b['y']+dy*(D-4)/D, t, 1, b['s']))
                        if b['t']['hp'] <= 0: imp.append((px, py, t, 2, b['s']))
                else: b['x'] += dx/D*st; b['y'] += dy/D*st; b['a'] = math.degrees(math.atan2(dx, -dy))
            imp = [i for i in imp if t-i[2] < .2]
            rec.append({'t': t, 'tur': stt, 'b': [dict(b) for b in bul], 'i': list(imp), 'sh': [pos(q) for q in ships if q['hp'] > 0 and q['d'] > -20 and q['d'] < SW+20]})
            t += DT
    return rec
def flash(dst, s, st, S, ox, oy, ang):
    if st['f'] < .1:
        th = math.radians(ang); my = s.muz
        spr(dst, s.fx[min(2, int(st['f']/.034))], ox-my*math.sin(th), oy+my*math.cos(th), S, ang)
BG = (14, 14, 30, 255)
def frame(turs, r, bg, name, sub):
    S = 2; sc = bg.copy()
    for (x, y) in r['sh']: spr(sc, DART[int(r['t']*10) % 3], x, y, S, 90+math.degrees(math.atan(10/40*math.cos(x/40))))
    for s, st in zip(turs, r['tur']):
        c = s.img(st, S); sc.alpha_composite(c, (s.x*S-c.width//2, s.y*S-c.height//2)); flash(sc, s, st, S, s.x, s.y, st['a'])
    for b in r['b']: spr(sc, b['s'].bul[int(r['t']*12) % 2], b['x'], b['y'], S, b['a'])
    for (x, y, t0, k, s) in r['i']:
        im = s.imp[min(3, int((r['t']-t0)/.05))]; im = im.resize((32, 32), 0) if k == 2 else im; spr(sc, im, x, y, S)
    bh = 56; im = Image.new('RGBA', (SW*2, SH*2+36+bh*B), BG); d = ImageDraw.Draw(im)
    d.text((10, 6), name, font=F(18), fill=(255, 226, 170, 255)); d.text((10+d.textlength(name, font=F(18))+12, 9), sub, font=F(14, False), fill=(160, 172, 192, 255))
    for i, (s, st) in enumerate(zip(turs, r['tur'])):
        bw = SW*2//3; big = Image.new('RGBA', (bw, bh*B), (24, 22, 44, 255)); ox, oy = bw//B//2, 34
        p = s.plate.resize((W*B, H*B), 0); big.alpha_composite(p, (ox*B-CX*B, oy*B-CY*B))
        c = s.img(st, B, False); X, Y = ox*B-c.width//2, oy*B-c.height//2
        big.alpha_composite(c.crop((max(0, -X), max(0, -Y), c.width, c.height)), (max(0, X), max(0, Y)))
        flash(big, s, st, B, ox, oy, 0)
        im.alpha_composite(big, (i*bw, 36)); ImageDraw.Draw(im).text((i*bw+10, 40), 'Nivel %d' % s.lvl, font=F(14), fill=(160, 172, 192, 255))
    im.alpha_composite(sc, (0, 36+bh*B)); return im.convert('RGB')
TXT = {'luna': ('1. Herradura', 'la media luna se cierra sobre el tambor'),
       'lira': ('2. Lira', 'las puntas suben: luna y cargadores son una pieza'),
       'corazon': ('3. Corazón', 'la luz sube por el cuello hasta el freno de boca')}
def build(i):
    n, pal, fn, m = SK[i]
    turs = [Tur(1, 72, 84, game('minigun'), -17, (.4, .05, .35)), Tur(2, 207, 84, game('minigun_fusion'), -20, (.3, .04, .3)),
            Tur(3, 342, 84, sketch(fn, pal), m[1], (.25, .035, .275))]
    rec = sim(turs); bg = BACK.crop((200, 40, 200+SW, 40+SH)).copy()
    for s in turs: bg.alpha_composite(PAD, (s.x-16, s.y-16)); bg.alpha_composite(s.plate, (s.x-CX, s.y-CY))
    bg = bg.resize((SW*2, SH*2), 0)
    fr = [frame(turs, r, bg, *TXT[n]) for r in rec]
    pl = Image.new('RGB', (fr[0].width, fr[0].height*7))
    for j, k in enumerate((0, 60, 110, next(i for i, r in enumerate(rec) if .3 < r['tur'][2]['s'] < .6), next(i for i, r in enumerate(rec) if r['tur'][2]['s'] > .8), 250, 300)): pl.paste(fr[k], (0, j*fr[0].height))
    q = pl.quantize(255, Image.Quantize.MEDIANCUT, dither=0); g = [f.quantize(palette=q, dither=0) for f in fr]
    g[0].save(f'{OUT}/boceto_{i+1}.gif', save_all=True, append_images=g[1:], duration=20, loop=0)
    c = Image.new('RGB', (fr[0].width*2, fr[0].height*2))
    for j, k in enumerate((0, 180, 250, 300)): c.paste(g[k].convert('RGB'), (j % 2*fr[0].width, j//2*fr[0].height))
    c.save(f'{OUT}/check_{i+1}.png'); print(n, len(g), os.path.getsize(f'{OUT}/boceto_{i+1}.gif')//1024, 'KB', [s.shots for s in turs])
if __name__ == '__main__':
    for i in ([int(sys.argv[2])] if len(sys.argv) > 2 else range(3)): build(i)
