"""Bocetos del sobrecalentamiento de la Ametralladora. Uso (raíz del proyecto): heat.py <salida> <1|2|3|comp>"""
import sys, math, os, random
sys.path.insert(0, 'scripts/tools')
import make_minigun as light, make_minigun_heavy as heavy, make_minigun_level3 as l3
import numpy as np
from PIL import Image, ImageDraw, ImageFont
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
L = lambda p: Image.open(p).convert('RGBA')
W, H, CX, CY = heavy.WIDTH, heavy.HEIGHT, heavy.CENTER_X, heavy.CENTER_Y
src = open('assets/pending/torretas/minigun_nivel2_bocetos/scripts/gif3.py', encoding='utf8').read()
exec(src[src.index('def rot('):src.index('class Tur')])
exec(src[src.index('def spr('):src.index('def flash(')])
hx = lambda c: np.array([int(c[i:i+2], 16) for i in (0, 2, 4)], float)
clamp = lambda x, a=0., b=1.: max(a, min(b, x))
smooth = lambda x: (lambda q: q*q*(3-2*q))(clamp(x))
def strip(im, n): return [im.crop((i*im.width//n, 0, (i+1)*im.width//n, im.height)) for i in range(n)]

# ------------------------------------------------ piezas reales de cada nivel, con el cuello metido `drop` filas
NECK_DROP = {1: 8, 2: 8, 3: 11}
def pieces(lvl, frame, lit, drop):
    """(cañón completo, solo el cuello) como matrices de caracteres de W x H con la placa centrada."""
    if lvl == 1:
        g = light.Grid(); light.drum(g, lit); light.cartridges(g); light.fill_body(g); light.light_slot(g, frame, lit); light.mirror(g)
        n = light.Grid(); light.neck(n, frame/4, lit)
        only = light.Grid()
        for y in range(12 - drop):
            for x in range(32): only.rows[y+drop][x] = n.rows[y][x]
        for y in range(12):
            for x in range(32):
                if only.rows[y][x] != '.': g.rows[y][x] = only.rows[y][x]
        light.close_outline(g)
        def big(q):
            b = heavy.Grid()
            for y in range(32): b.put(-16, y-17, ''.join(q.rows[y]))
            return np.array(b.rows)
        return big(g), big(only), light.PAL
    top, rings, pal = (heavy.BARREL_TOP, heavy.RINGS, heavy.PAL) if lvl == 2 else (l3.BARREL_TOP, l3.RINGS, l3.PAL)
    if lvl == 2:
        g = heavy.Grid(); heavy.drum(g, lit); heavy.magazine(g); heavy.rounds(g, frame, lit); heavy.moon(g, frame, lit); g.mirror()
    else: g = l3.body(frame, lit)
    only = heavy.Grid(); heavy.barrel(only, frame/4, drop, top, rings)
    heavy.barrel(g, frame/4, drop, top, rings); g.close_outline()
    return np.array(g.rows), np.array(only.rows), pal
def colorize(chars, pal):
    out = np.zeros((H, W, 4))
    for ch in np.unique(chars):
        if ch != '.': out[chars == ch] = [*hx(pal[ch]), 255]
    return out
TONE = {**{c: i for i, c in enumerate('1234')}, **{c: i for i, c in enumerate('pqrs')}, 'v': 0, 'z': 1, 'a': 0, 'b': 1}
YY, XX = np.mgrid[0:H, 0:W]
def dist(mask, r=4):
    d = np.full((H, W), 99.)
    for dy in range(-r, r+1):
        for dx in range(-r, r+1):
            q = np.zeros_like(mask); ys, xs = np.nonzero(mask); ys, xs = ys+dy, xs+dx
            ok = (ys >= 0) & (ys < H) & (xs >= 0) & (xs < W); q[ys[ok], xs[ok]] = True
            d[q] = np.minimum(d[q], math.hypot(dx, dy))
    return d
class Geo:
    cache = {}
    def __init__(s, lvl, frame, drop):
        on, neck, pal = pieces(lvl, frame, True, drop); off, _, _ = pieces(lvl, frame, False, drop)
        s.on, s.off, s.neck = colorize(on, pal), colorize(off, pal), neck != '.'
        s.tone = np.full((H, W), -1); s.ring = np.isin(neck, list('pqrs'))
        for c, i in TONE.items(): s.tone[neck == c] = i
        ys = np.nonzero(s.neck.any(1))[0]; s.top, s.bottom = ys[0], ys[-1]
        s.gap = np.zeros((H, W), bool)
        for y in ys[1:]:
            xs = np.nonzero(s.neck[y])[0]; s.gap[y, xs[0]+1:xs[-1]] = neck[y, xs[0]+1:xs[-1]] == 'O'
        s.mouth = np.zeros((H, W), bool); s.mouth[s.top+1:s.top+3] = s.gap[s.top+1:s.top+3]
        s.metal = (off != '.') & (off != 'O')
        s.ndist = dist(s.neck); s.nedge = s.neck & ~s.gap & (neck == 'O')
        half = l3.light_hollow() if lvl == 3 else l3.slot_mask()
        s.slot = np.zeros((H, W), bool); s.path = np.zeros((H, W))
        for (u, v) in half:
            a = -u-.5; p = a if lvl < 3 or a < 8.6 else 8.5+(5-v)*.9
            for uu in (u, -1-u): s.slot[v+CY, uu+CX] = True; s.path[v+CY, uu+CX] = p
        s.pmax = s.path.max()+.6
        sl = s.slot; pad = np.pad(sl, 1)
        s.sedge = sl & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
        s.top_edge = sl & ~pad[:-2, 1:-1]
        s.sdist = [dist(sl & (s.path < k)) for k in range(0, 14)]
        s.ball = sl & np.isin(on, list('wj'))
        s.lamp = np.zeros((H, W), bool)
        lamp = (off != on) & (YY > CY+7) & ~sl; s.lamp = lamp
    @classmethod
    def get(c, *k):
        if k not in c.cache: c.cache[k] = c(*k)
        return c.cache[k]

# ------------------------------------------------ calor
METAL_STOPS = [(.34, ('54161c', '86221e', 'b43a24', 'd65c34')), (.67, ('a02c12', 'dc5216', 'ff8228', 'ffb050')), (1., ('e0560e', 'ff9428', 'ffcc5c', 'fff4c4'))]
GAP_STOPS = [(.34, '240c12'), (.67, '4c120e'), (1., '8a2408')]
ORANGE = hx('ff7326')
WARM = hx('ffa060')
def warm(img, m, k):
    """Tiñe de naranja los píxeles de m sin cambiar su brillo, como si les llegara la luz."""
    c = img[m, :3]; lum = (c@np.array([.3, .59, .11]))/(WARM@np.array([.3, .59, .11]))
    img[m, :3] = c+(np.clip(lum[:, None]*WARM, 0, 255)-c)*(k if np.isscalar(k) else k[:, None])
def ramp(stops, T, base):
    prev, c0 = 0., base
    for s, c in stops:
        if T <= s: return c0+(c-c0)*(T-prev)/(s-prev)
        prev, c0 = s, c
    return c0
def heat_neck(g, img, temp, flash=0., glow_mouth=False):
    """Pone el cuello al rojo: temp(d) da la temperatura de cada fila (d = 0 en la punta, 1 en la campana)."""
    span = max(1, g.bottom-g.top)
    for y in range(g.top, g.bottom+1):
        T = round(clamp(temp((y-g.top)/span))*24)/24
        if T <= 0: continue
        for x in np.nonzero(g.neck[y])[0]:
            k = g.tone[y, x]
            if k >= 0:
                c = ramp([(s, hx(r[k])) for s, r in METAL_STOPS], T*(.8 if g.ring[y, x] else 1), img[y, x, :3])
                img[y, x, :3] = c+(255-c)*flash*.7
            elif glow_mouth and g.mouth[y, x]: img[y, x, :3] += (hx('c8460e')-img[y, x, :3])*T
            elif g.gap[y, x]: img[y, x, :3] = ramp([(s, hx(r)) for s, r in GAP_STOPS], T*(.55 if g.mouth[y, x] else 1), img[y, x, :3])
def neck_light(g, img, temp):
    """Luz del cuello en las piezas de al lado y halo de 2 px pegado a su silueta, por debajo."""
    span = max(1, g.bottom-g.top); under = np.zeros((H, W, 4)); under[..., :3] = hx('ff6420')
    T = np.array([clamp(temp(clamp((y-g.top)/span))) for y in range(H)])[:, None]*np.ones((1, W))
    near = ~g.neck & g.metal & (YY <= g.bottom+4)
    for lo, hi, k in ((0, 1.5, .7), (1.5, 2.3, .6), (2.3, 3.2, .32)):
        m = near & (g.ndist > lo) & (g.ndist <= hi)
        warm(img, m, k*T[m])
    above = YY <= g.bottom
    under[..., 3] = np.where(g.ndist <= 1.5, 96, np.where(g.ndist <= 2.3, 52, np.where(g.ndist <= 3.2, 22, 0)))*T*above
    return under
VALVE = {1: (13, 3, 5), 2: (13, -9, -6), 3: (15, -9, -6)}
def valve(g, img, lvl, T):
    """Rendija al rojo en el canto de cada lado, por donde sale el vapor."""
    a, v0, v1 = VALVE[lvl]
    if T <= 0: return
    for v in range(v0, v1+1):
        for u in (-a, a-1):
            c = hx(('ffb84c' if v0 < v < v1 else 'f06a1e')); q = img[v+CY, u+CX, :3]; q += (c-q)*T
LAVA = [(0., ('3c0e12', '5c1612', '7c2014', '9c3018')), (.35, ('8a1e14', 'b8321a', 'dc5420', 'f07e30')), (.7, ('cc3c14', 'f46a20', 'ff9c38', 'ffd070')), (1., ('f4581a', 'ff9230', 'ffd060', 'fff8d8'))]
def lava(T, k):
    T = clamp(T)
    for (a, r), (b, q) in zip(LAVA, LAVA[1:]):
        if T <= b: return hx(r[k])+(hx(q[k])-hx(r[k]))*(T-a)/(b-a)
def melt(g, img, level, T, t, flash, stopped):
    """Ranura llena de luz fundida hasta `level` (0 a 1) del recorrido, del centro a las puntas."""
    edge = level*g.pmax
    if level <= 0: return
    for y, x in zip(*np.nonzero(g.slot)):
        s = g.path[y, x]
        if s > edge: continue
        wave = math.sin(s*1.25-t*5.5)+.8*math.sin(s*.7+t*3.4)
        k = 2 if wave > .35 else 1
        if g.sedge[y, x]: k -= 1
        elif wave > 1.15: k = 3
        if s > edge-1 and level < .999: k = 3 if not g.sedge[y, x] else 2
        if not stopped and g.ball[y, x]: k = 3
        c = lava(T, max(k, 0)); img[y, x, :3] = c+(255-c)*flash
    d = g.sdist[min(13, int(edge+.5))]
    for lo, hi, k in ((0, 1.5, .6), (1.5, 2.3, .65), (2.3, 3.2, .3)):
        m = g.metal & ~g.slot & ~g.neck & (d > lo) & (d <= hi)
        warm(img, m, k*T*min(1, level*2))
    if stopped:
        for y, x in zip(*np.nonzero(g.lamp)):
            c = lava(T, 2 if abs(x-CX+.5) < 2 else 1); img[y, x, :3] = c

# ------------------------------------------------ humo y vapor: nube de discos de píxel con tres tonos
def disc(n):
    cut = {1: 0, 2: 0, 3: 1, 4: 1, 5: 1, 6: 2, 7: 2, 8: 3, 9: 3}[n]
    return [(x, y) for y in range(n) for x in range(n) if min(x, n-1-x)+min(y, n-1-y) >= cut]
def cloud(w, h, puffs, tones, alpha):
    """Una sola nube con todos los discos: sombra, cuerpo y luz arriba a la izquierda. puffs: (x, y, diámetro)."""
    out = np.zeros((h, w, 4), 'uint8')
    for tone, shrink, off in ((0, 0, 0), (1, 1, 0), (2, 3, 1)):
        for (x, y, n) in puffs:
            m = n-shrink
            if m < 1 or (tone == 2 and n < 4): 
                if not (tone == 1 and n == 1): continue
                m = 1
            x0, y0 = round(x-n/2)+off, round(y-n/2)+off
            for dx, dy in disc(m):
                if 0 <= x0+dx < w and 0 <= y0+dy < h: out[y0+dy, x0+dx] = [*tones[tone], alpha]
    return Image.fromarray(out, 'RGBA')
STEAM = [tuple(int(v) for v in hx(c)) for c in ('8a94ac', 'c2cad8', 'f0f4fa')]
SMOKE = [tuple(int(v) for v in hx(c)) for c in ('565a70', '7e849a', 'aab0c2')]
def size_at(kind, a):
    if kind == 'jet': return [2, 2, 3, 4, 5, 6, 5, 4, 2][min(8, int(a*9))]
    if kind == 'leak': return [2, 3, 3, 3, 2, 1][min(5, int(a*6))]
    return [1, 2, 2, 3, 3, 4, 3, 2, 1][min(8, int(a*9))]
LIFE = {'jet': .4, 'leak': .36, 'smoke': .85, 'ember': .5, 'spark': .5}

# ------------------------------------------------ simulación
DT, N = .03, 256
OH, PARADA = 4.2, {1: 2.5, 2: 2., 3: 1.5}
CDS = {1: (.35, .05, .35), 2: (.3, .04, .3), 3: (.25, .03, .25)}
MUZ = {1: -17, 2: -20, 3: -23}; DIRS = {1: 'minigun', 2: 'minigun_fusion', 3: 'minigun_level3'}
T = 'assets/sprites/turrets/'
DART = [L(f'assets/sprites/enemies/dart/dart_{i}.png') for i in range(3)]
PAD = L('assets/tilesets/espacio/espacio_casillas_torreta.png').crop((0, 0, 32, 32))
BACK = L('assets/sprites/backgrounds/espacio/fondo_nebulosa.png')
F = lambda s, b=True: ImageFont.truetype('C:/Windows/Fonts/segoeui%s.ttf' % ('b' if b else ''), s)
class Tur:
    def __init__(s, lvl, x, y, mode, fixed=None):
        s.lvl, s.x, s.y, s.mode, s.fixed = lvl, x, y, mode, fixed
        d = T+DIRS[lvl]; b = L(T+DIRS[min(lvl, 2)]+'/minigun_base.png')
        s.plate = Image.new('RGBA', (W, H)); s.plate.alpha_composite(b, (CX-16, CY-16))
        s.fx = strip(L(d+'/minigun_flash_sheet.png'), 3); s.bul = strip(L(d+'/minigun_bullet_sheet.png'), 2); s.imp = strip(L(d+'/minigun_impact_sheet.png'), 4)
        s.ang = fixed or 0.; s.spin = s.phase = s.next = 0.; s.fl = 99.; s.cache = {}; s.tgt = None
        s.parts = {0: [], 1: []}; s.debt = {}; s.rnd = random.Random(5+lvl)
    def status(s, t):
        """(calor, avance de la Parada o None)"""
        par = PARADA[s.lvl]
        if t < OH: return clamp(t/OH)**1.35, None
        if t < OH+par: return 1., (t-OH)/par
        return clamp((t-OH-par)/OH)**1.35, None
    def temp(s, heat, p):
        """Temperatura del cuello según d (0 punta, 1 campana)."""
        if p is None: return lambda d: 1.75*heat-.12-1.05*d
        return lambda d: min(1., (1-p)*1.9-.62*d*min(1, p*3))*(1-smooth((p-.86)/.14))
    def canvas(s, st):
        heat, p, t, m = st['h'], st['p'], st['t'], s.mode
        drop = 0
        if m == 2 and p is not None:
            par = PARADA[s.lvl]; sec = p*par; full = NECK_DROP[s.lvl]
            drop = round(full*min(smooth(sec/.16), smooth((par-sec)/.26)))
        g = Geo.get(s.lvl, st['f'], drop); a = st['s']
        img = g.off+(g.on-g.off)*round(a*8)/8; img[..., 3] = g.on[..., 3]; under = None
        if drop:
            full0 = Geo.get(s.lvl, st['f'], 0); hole = full0.neck & ~g.neck & (img[..., 3] == 0) & (np.array(s.plate)[..., 3] > 0)
            img[hole] = [*hx('1c202c'), 255]
        flash = 0 if p is None else clamp(1-p*PARADA[s.lvl]/.12)
        if m == 1:
            f = s.temp(heat, p); heat_neck(g, img, f, flash); under = neck_light(g, img, f)
        elif m == 2:
            f0 = s.temp(heat, p); f = (lambda d: .62*f0(d)) if p is None else (lambda d: .95*f0(d*.4+.1)); heat_neck(g, img, f, flash*.6, drop > 2); under = neck_light(g, img, f); valve(g, img, s.lvl, clamp((heat-.4)*1.2) if p is None else 1-smooth((p-.6)/.35))
        elif m == 3:
            if p is None: melt(g, img, clamp(heat*1.04-.04), .35+.6*heat, t, 0, False)
            else: melt(g, img, 1-p, 1-.6*p, t, flash, True)
        elif m == 0:
            tint = np.array([1, 1, 1.])+(np.array([1., .3, .2])-1)*heat
            if p is not None: tint = np.array([2.5, .6, .3]) if (1-p)*PARADA[s.lvl] % .24 < .12 else np.array([1., .3, .2])
            img[..., :3] = np.clip(img[..., :3]*tint, 0, 255)
        out = Image.fromarray(np.clip(img+.5, 0, 255).astype('uint8'), 'RGBA')
        if under is not None:
            u = Image.fromarray(np.clip(under, 0, 255).astype('uint8'), 'RGBA'); u.alpha_composite(out); out = u
        return out
    def emit(s, st, view, ang):
        """Partículas nuevas de este paso (en el mundo) y avance de las que hay. view 0: ampliada; 1: en la escena."""
        P = s.parts[view]; heat, p, t = st['h'], st['p'], st['t']; par = PARADA[s.lvl]
        for q in P: q['x'] += q['vx']*DT; q['y'] += q['vy']*DT; q['vx'] *= q['drag']; q['vy'] *= q['drag']; q['a'] += DT
        P[:] = [q for q in P if q['a'] < LIFE[q['k']]*q['l']]
        th = math.radians(ang); fw = (math.sin(th), -math.cos(th)); rt = (math.cos(th), math.sin(th))
        def add(kind, u, v, au, sp, drag=.9, jit=0, l=1.):
            r = math.radians(au+s.rnd.uniform(-jit, jit)); dx, dy = math.sin(r), math.cos(r)
            vx, vy = rt[0]*dx+fw[0]*dy, rt[1]*dx+fw[1]*dy
            P.append({'x': rt[0]*u-fw[0]*v, 'y': rt[1]*u-fw[1]*v, 'vx': vx*sp, 'vy': vy*sp, 'k': kind, 'a': 0., 'drag': drag, 'l': l, 'w': s.rnd.random()*6})
        def rate(name, r):
            k = (name, view); s.debt[k] = s.debt.get(k, 0)+r*DT; n = int(s.debt[k]); s.debt[k] -= n; return n
        if s.mode == 1:
            k = clamp((heat-.7)/.3)*.6 if p is None else 1-.75*smooth((p-.3)/.6)
            for _ in range(rate('smoke', 24 if k > 0 and (p is None or p < .88) else 0)):
                for side in (-1, 1): add('smoke', side*(2 if s.lvl == 1 else 3), MUZ[s.lvl]-1, 4, 24, .975, 0, .45+.55*k); P[-1].update(w=t*8+.5*side, z=k)
        elif s.mode == 2:
            a, v0, v1 = VALVE[s.lvl]; vy = (v0+v1)/2; out = a+1.5
            if p is None:
                for _ in range(rate('leak', max(0, heat-.45)*22)):
                    for side in (-1, 1): add('leak', side*out, vy, side*88, 34, .9, 6)
            else:
                sec = p*par; left = par-sec
                blast = sec < .55*min(1, par/2); puff = not blast and left > .4 and (sec % .4) < .12
                if .03 < sec and (blast or puff):
                    for _ in range(rate('jet', 70 if blast else 40)):
                        for side in (-1, 1): add('jet', side*out, vy+s.rnd.uniform(-.8, .8), side*88, (44 if blast else 34)*s.rnd.uniform(.8, 1.1), .95, 11 if blast else 5, 1 if blast else .9)
        elif s.mode == 3 and p is not None:
            for _ in range(rate('smoke', 24 if p < .85 else 0)): add('smoke', 0, MUZ[s.lvl]-1, 4, 22, .975, 0, .5+.4*(1-p)); P[-1].update(w=t*8, z=.35+.4*(1-p))
        elif s.mode == 0:
            for _ in range(rate('spark', heat*heat*30+(60 if p is not None else 0))): add('spark', 0, MUZ[s.lvl], s.rnd.uniform(0, 360), s.rnd.uniform(15, 40), 1.)
        return [dict(q) for q in P]
def draw_parts(dst, parts, ox, oy, S):
    """Humo y vapor sin girar, en la rejilla de píxeles del juego."""
    for kinds, tones, alpha in ((('smoke',), SMOKE, 205), (('jet', 'leak'), STEAM, 225)):
        ps = []
        for q in parts:
            if q['k'] in kinds:
                wob = min(2.6, q['a']*5)*math.sin(q['w']) if q['k'] == 'smoke' else 0
                n = size_at(q['k'], q['a']/(LIFE[q['k']]*q['l'])); n = max(1, round(n*(.5+.5*q['z']))) if 'z' in q else n
                ps.append((40+q['x']+wob, 60+q['y'], n))
        if ps:
            c = cloud(80, 100, ps, tones, alpha).resize((80*S, 100*S), 0); paste(dst, c, round((ox-40)*S), round((oy-60)*S))
    d = ImageDraw.Draw(dst)
    for q in parts:
        if q['k'] in ('ember', 'spark'):
            k = q['a']/LIFE[q['k']]; c = ('#fff1a0', '#ffa040', '#e0402a')[min(2, int(k*3))]
            x, y = round((ox+round(q['x']))*S), round((oy+round(q['y']))*S); d.rectangle((x, y, x+S-1, y+S-1), fill=c)
def paste(dst, im, x, y):
    b = (max(0, -x), max(0, -y), min(im.width, dst.width-x), min(im.height, dst.height-y))
    if b[2] > b[0] and b[3] > b[1]: dst.alpha_composite(im.crop(b), (max(0, x), max(0, y)))
SW, SH, SP = 414, 124, 46; SPEED = SP*10/(N*DT)
def sim(turs):
    """Dos vueltas, se graba la segunda: las naves van en fila sin fin y el bucle cierra."""
    pos = lambda d: (d, 30+8*math.sin(d/40)); bul = []; imp = []
    for lp in range(2):
        rec = []
        for s in turs: s.next = 0; s.ids = None
        for fr in range(N):
            t = fr*DT; ships = {k: SPEED*(t+lp*N*DT)-k*SP for k in range(-10, 24)}; stt = []
            for s in turs:
                heat, p = s.status(t); tg = None
                if s.fixed is None:
                    if s.tgt is None or ships.get(s.tgt, 999)-s.x > 62: s.tgt = min(ships, key=lambda k: abs(ships[k]-s.x+30))
                    tg = s.tgt; px, py = pos(ships[tg]); want = math.degrees(math.atan2(px+3-s.x, s.y-py))
                    if p is None: s.ang += clamp(want-s.ang, -6, 6)
                else: want = s.ang
                fire = p is None; s.spin = clamp(s.spin+(DT/CDS[s.lvl][2] if fire else -DT/.6))
                q = clamp(heat/.3); cd = CDS[s.lvl][0]+(CDS[s.lvl][1]-CDS[s.lvl][0])*q*q
                sp = 12*min(5, s.spin*CDS[s.lvl][0]/cd)
                if not fire and int(s.phase) % 4: sp = max(sp, 4.8)
                s.phase += min(sp, 33*.9)*DT
                if not fire and s.spin == 0 and int(s.phase) % 4 == 0: s.phase = 0.
                s.fl += DT
                if fire and s.spin >= 1 and t >= s.next and abs(want-s.ang) < 5:
                    th = math.radians(s.ang); m = MUZ[s.lvl]; s.next = t+cd; s.fl = 0.
                    if tg is not None: bul.append({'x': s.x-m*math.sin(th), 'y': s.y+m*math.cos(th), 't': tg, 's': s, 'a': s.ang})
                st = {'f': int(s.phase) % 4, 's': s.spin, 'a': s.ang, 'fl': s.fl, 'h': heat, 'p': p, 't': t}
                st['big'] = s.emit(st, 0, 0.); st['small'] = s.emit(st, 1, s.ang); stt.append(st)
            for b in bul[:]:
                if b['t'] not in ships: bul.remove(b); continue
                px, py = pos(ships[b['t']]); dx, dy = px-b['x'], py-b['y']; D = math.hypot(dx, dy); step = 400*DT
                if D <= step+5: bul.remove(b); imp.append([b['x']+dx*(D-4)/max(D, 1), b['y']+dy*(D-4)/max(D, 1), 0., b['s']])
                else: b['x'] += dx/D*step; b['y'] += dy/D*step; b['a'] = math.degrees(math.atan2(dx, -dy))
            imp = [[a, b, c+DT, d] for a, b, c, d in imp if c < .17]
            rec.append({'t': t, 'tur': stt, 'b': [dict(b) for b in bul], 'i': [list(i) for i in imp], 'sh': [pos(d) for d in ships.values() if -20 < d < SW+20]})
        for b in bul: b['t'] -= 10
        for s in turs: s.tgt = None if s.tgt is None else s.tgt
        if lp == 0:
            for b in bul: b['t'] += 10
    return rec
def flash(dst, s, st, S, ox, oy, ang):
    if st['fl'] < .1 and st['p'] is None:
        th = math.radians(ang); m = MUZ[s.lvl]; spr(dst, s.fx[min(2, int(st['fl']/.034))], ox-m*math.sin(th), oy+m*math.cos(th), S, ang)
BG = (14, 14, 30, 255); B = 5; BH = 64; OY = 44
NAMES = {0: 'Ahora', 1: '1. Al rojo vivo', 2: '2. Cañón recogido', 3: '3. Luz fundida'}
SUBS = {1: 'los tubos se ponen incandescentes y se van enfriando; un hilo de humo en la boca',
        2: 'el cañón se esconde en la torreta y suelta el calor en chorros de vapor por los lados',
        3: 'la luz de la media luna se funde y se vacía: lo que queda es lo que falta de Parada'}
ROMAN = {1: 'I', 2: 'II', 3: 'III'}
def panel(s, st, bw, title):
    big = Image.new('RGBA', (bw, BH*B), (24, 22, 44, 255)); ox = bw//B/2
    ox = int(ox); big.alpha_composite(s.plate.resize((W*B, H*B), 0), ((ox-CX)*B, (OY-CY)*B))
    paste(big, s.canvas(st).resize((W*B, H*B), 0), (ox-CX)*B, (OY-CY)*B)
    flash(big, s, st, B, ox, OY, 0)
    if s.mode == 0: old_glow(big, s, st, ox, OY+MUZ[s.lvl], B)
    d = ImageDraw.Draw(big); d.text((10, 4), title, font=F(15), fill=(190, 200, 220, 255))
    txt, col = ('Calentamiento', (160, 172, 192, 255)) if st['p'] is None else ('Parada  %.1f s' % ((1-st['p'])*PARADA[s.lvl]), (255, 170, 90, 255))
    d.text((bw-10-d.textlength(txt.replace('.', ','), font=F(14, False)), 5) if bw > 230 else (10, 22), txt.replace('.', ','), font=F(14, False), fill=col); return big
def old_glow(dst, s, st, x, y, S):
    g = st['h'] if st['p'] is None else .8+.2*math.sin(st['t']*12)
    if g <= 0: return
    r = 4+10*g
    for rr, a in ((r, .175*g), (r*.6, .35*g)):
        o = Image.new('RGBA', dst.size); ImageDraw.Draw(o).ellipse(((x-rr)*S, (y-rr)*S, (x+rr)*S, (y+rr)*S), fill=(255, 115, 38, round(a*255))); dst.alpha_composite(o)
def scene(turs, r, bg):
    S = 2; sc = bg.copy()
    for (x, y) in r['sh']: spr(sc, DART[int(r['t']/.12) % 3], x, y, S, 90+round(math.degrees(math.atan(8/40*math.cos(x/40))/6))*6)
    for s, st in zip(turs, r['tur']):
        c = rot(s.canvas(st), round(st['a']), S); paste(sc, c, s.x*S-c.width//2, s.y*S-c.height//2); flash(sc, s, st, S, s.x, s.y, st['a'])
        if s.mode == 0: th = math.radians(st['a']); old_glow(sc, s, st, s.x-MUZ[s.lvl]*math.sin(th), s.y+MUZ[s.lvl]*math.cos(th), S)
    for b in r['b']: spr(sc, b['s'].bul[int(r['t']*12) % 2], b['x'], b['y'], S, b['a'])
    for (x, y, age, s) in r['i']: spr(sc, s.imp[min(3, int(age/.05))], x, y, S)
    for s, st in zip(turs, r['tur']): draw_parts(sc, st['small'], s.x, s.y, S)
    return sc
def background(turs):
    bg = BACK.crop((200, 40, 200+SW, 40+SH)).copy()
    for s in turs: bg.alpha_composite(PAD, (s.x-16, s.y-16)); bg.alpha_composite(s.plate, (s.x-CX, s.y-CY))
    return bg.resize((SW*2, SH*2), 0)
def save(fr, name, checks):
    pick = fr[::max(1, len(fr)//14)]; pl = Image.new('RGB', (fr[0].width, fr[0].height*len(pick)))
    for j, f in enumerate(pick): pl.paste(f, (0, j*f.height))
    q = pl.quantize(255, Image.Quantize.MEDIANCUT, dither=0); g = [f.quantize(palette=q, dither=0) for f in fr]
    g[0].save(f'{OUT}/{name}.gif', save_all=True, append_images=g[1:], duration=30, loop=0)
    for n, ks in checks.items():
        c = Image.new('RGB', (fr[0].width*2, fr[0].height*((len(ks)+1)//2)))
        for j, k in enumerate(ks): c.paste(g[k].convert('RGB'), (j % 2*fr[0].width, j//2*fr[0].height))
        c.save(f'{OUT}/{name}_{n}.png')
    print(name, len(g), os.path.getsize(f'{OUT}/{name}.gif')//1024, 'KB')
def build(mode):
    turs = [Tur(i+1, x, 88, mode) for i, x in enumerate((72, 207, 342))]; rec = sim(turs); bg = background(turs); fr = []
    for r in rec:
        im = Image.new('RGBA', (SW*2, SH*2+36+BH*B), BG); d = ImageDraw.Draw(im); n = NAMES[mode]
        d.text((10, 5), n, font=F(18), fill=(255, 226, 170, 255)); d.text((22+d.textlength(n, font=F(18)), 9), SUBS[mode], font=F(14, False), fill=(160, 172, 192, 255))
        for i, (s, st) in enumerate(zip(turs, r['tur'])): im.alpha_composite(panel(s, st, SW*2//3, 'Ametralladora '+ROMAN[s.lvl]), (i*SW*2//3, 36))
        for i, (s, st) in enumerate(zip(turs, r['tur'])): draw_parts(im, st['big'], i*SW*2//3/B+SW*2//3//B//2, 36/B+OY, B)
        im.alpha_composite(scene(turs, r, bg), (0, 36+BH*B)); fr.append(im.convert('RGB'))
    save(fr, 'boceto_%d' % mode, {'a': (70, 115, 139, 141), 'b': (146, 158, 175, 188), 'c': (200, 212, 220, 226)})
def comp():
    global B; B = 4
    turs = [Tur(1, 54+i*102, 88, m) for i, m in enumerate((0, 1, 2, 3))]; rec = sim(turs); bg = background(turs); fr = []; bw = 204
    for r in rec:
        im = Image.new('RGBA', (bw*4+12, SH*2+BH*B), BG)
        for i, (s, st) in enumerate(zip(turs, r['tur'])): im.alpha_composite(panel(s, st, bw, NAMES[s.mode]), (i*(bw+4), 0))
        for i, (s, st) in enumerate(zip(turs, r['tur'])): draw_parts(im, st['big'], i*(bw+4)/B+bw//B//2, OY, B)
        im.alpha_composite(scene(turs, r, bg), (0, BH*B)); fr.append(im.convert('RGB'))
    save(fr, 'comparativa', {'a': (115, 146, 175, 212)})
if __name__ == '__main__':
    comp() if sys.argv[2] == 'comp' else build(int(sys.argv[2]))
