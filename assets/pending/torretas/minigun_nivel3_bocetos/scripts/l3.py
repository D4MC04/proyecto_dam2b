"""Bocetos de la Minigun de nivel 3, sobre las piezas de make_minigun_heavy.py (nivel 2).
Coordenadas (u, v) desde el centro de la placa; mitad izquierda y reflejo, como allí."""
import sys, math, os
sys.path.insert(0, 'scripts/tools')
import make_minigun_heavy as h
import make_minigun as l
h._ease, h._stamp, h._framed = h.ease, h.stamp, h.framed
from PIL import Image
from contextlib import contextmanager

TAU = math.tau
Grid, region, relief = h.Grid, h.region, h.relief
BASE = dict(h.PAL)
# t1..t4 = segunda pintura: 'A' 'B' 'C' 'D'; tercer metal: 'W' 'X' 'Y' 'Z'
RED = {'A': '3c0a18', 'B': '6e1226', 'C': 'a81e38', 'D': 'e0485a'}
h.RIGHT.update({'D': 'C', 'Z': 'Y'})
ACC = 'ABCD'; GOLD = 'WXYZ'; METAL = '1234'; PAINT = 'pqrs'

PALS = {
 # 1: la luz marfil del nivel 2 pasa a ser la pintura; la luz, al rojo vivo
 'marfil': {'p': '6a4a44', 'q': 'b09078', 'r': 'e6d2ae', 's': 'fffaea', **RED,
            'W':'5a3418','X':'a06a30','Y':'e0a850','Z':'ffe29a',
            'e': '2a0812', 'f': '5a1020', 'g': 'c81432', 'h': 'ff4632', 'i': 'ffc08c', 'j': 'ffffff'},
 # 2: obsidiana con filo carmesí
 'obsidiana': {'p': '14101c', 'q': '2c2434', 'r': '463a50', 's': '7c6c88', **RED,
            'W':'5a3418','X':'a06a30','Y':'e0a850','Z':'ffe29a',
            'e': '2c0c10', 'f': '5c2018', 'g': 'e0401c', 'h': 'ffa03c', 'i': 'ffe6a0', 'j': 'ffffff'},
 # 3: carmesí y oro, luz blanca azulada
 'oro': {'p': '3c0a18', 'q': '6e1226', 'r': 'a81e38', 's': 'e0485a', **RED,
            'W':'5a3418','X':'a86c28','Y':'e8ac48','Z':'ffe8a0',
            'e': '141c34', 'f': '243658', 'g': '3c78dc', 'h': '8cd2ff', 'i': 'd8f4ff', 'j': 'ffffff'},
}

def to_img(g, pal):
    h.PAL.clear(); h.PAL.update(BASE); h.PAL.update(PALS[pal] if isinstance(pal, str) else pal)
    im = g.image(); h.PAL.clear(); h.PAL.update(BASE); return im

def paint(g, tones, dv=0):
    for (u, v), ch in tones.items(): g.set(u, v + dv, ch)

def light_ball(k, edge, lit):
    return h.light_tone(k, edge, lit)

def outline_hole(g, hole, inside=None):
    for (u, v) in hole:
        for dx, dy in h.N4:
            q = (u + dx, v + dy)
            if q not in hole and q[0] < 0: g.set(q[0], q[1], 'O')

# ------------------------------------------------------------------ cuello general
def barrel(g, spin, top=-22, half=5, count=4, gap=.26, rings=(), core=None, cap=None, bottom=-6, ramp=METAL):
    """Haz de tubos como el del nivel 2, con parámetros. core(v) -> carácter del hueco entre tubos."""
    rest = gap / 2
    neck = Grid()
    for v in range(top + 1, bottom):
        mouths = v == top + 1
        neck.set(-half - 1, v, 'O'); neck.set(half, v, 'O')
        for u in range(-half, half):
            side = (u + .5) / half
            local = (math.asin(side) / TAU * count + rest + spin) % 1
            t = (local - gap) / (1 - gap)
            if mouths:
                edge = u in (-half, half - 1)
                neck.set(u, v, '31'[int(u > 0)] if edge else 'O' if abs(t - .5) < .3 else '2'); continue
            if local < gap:
                neck.set(u, v, core(u, v) if core else 'O'); continue
            tone = .9 - 2 * abs(t - .35) - .6 * side
            neck.set(u, v, ramp[3] if tone > .75 else ramp[2] if tone > .3 else ramp[1] if tone > -.15 else ramp[0])
    n = 2 * half
    neck.put(-half - 1, top, 'O' + '4' * (n // 2 - 2) + '3' * (n // 2) + '22' + 'O')
    neck.put(-half, top - 1, 'O' * n)
    for (off, hw, height, rp) in rings: h.ring(neck, top + off, hw, rp, height)
    h._stamp(g, neck, 0, bottom)

def magazine(g, frame, lit, top=-17, n=3, ramp=METAL, trim=None):
    """Cargador del nivel 2 con n balas."""
    bot = 2
    case = region(lambda a, v: 7 <= a <= 15 and top <= v <= bot and a - v <= 12 - top and a + v <= 12)
    win = region(lambda a, v: 8 <= a <= 12 and top + 3 <= v <= -3 and a - v <= 8 - top and a + v <= 8)
    tones = relief(case, ramp, half=False)
    for (u, v) in win:
        for dx, dy in h.N4: tones[(u + dx, v + dy)] = 'O'
    for p in win: tones[p] = 'k'
    for (u, v) in case:
        if v - u in (10, 11) and tones[(u, v)] != 'O': tones[(u, v)] = ramp[1]
    paint(g, tones)
    for (u, v) in win:
        k = (v - frame + 2) % 4
        if k < 3: g.set(u, v, (h.ROUND_LIT if lit else h.ROUND_OFF)[k][u + 12])

# ------------------------------------------------------------------ 1. Luna llena
def ring_slot(cv=5):
    """Ranura cerrada: la del nivel 2 por arriba y su espejo por abajo (eje en la fila cv)."""
    c2 = 2 * cv
    out = region(lambda a, v: a <= 10 and -2 <= v <= c2 + 2 and a - v <= 7 and a + v <= 7 + c2)
    inn = region(lambda a, v: a <= 7 and 1 <= v <= c2 - 1 and a - v <= 3 and a + v <= 3 + c2)
    return out - inn, inn

def ring_order(slot, cv):
    """Distancia recorrida por la ranura: 0 en el centro de arriba, crece hacia el de abajo."""
    o = {}
    for (u, v) in slot:
        a = -u
        if v <= cv: o[(u, v)] = a if a < 9 or v < 3 else a          # arriba: por columnas, como en el nivel 2
        else: o[(u, v)] = None
    return o

def luna(frame, lit):
    g = Grid(); cv = 5
    body = region(lambda a, v: a <= 14 and -6 <= v <= 2 * cv + 6 and a - v <= 12 and a + v <= 12 + 2 * cv)
    top = h.moon_mask()
    low = body - top
    magazine(g, frame, lit, -17, 3, METAL)
    # media luna de abajo: de metal, comparte contorno con la de arriba
    full = relief(body, METAL)
    paint(g, full)
    paint(g, relief(top, PAINT))
    slot, hub = ring_slot(cv)
    for (u, v), ch in relief(region(lambda a, v: (-a, v) in hub), METAL, 0).items(): g.set(u, v, ch)
    for (u, v) in slot:
        edge = not all((u + dx, v + dy) in slot or u + dx >= 0 for dx, dy in h.N4)
        a = -u
        if v <= cv - 1: s = a
        else: s = 20 + v - cv if a >= 8 and v <= cv + 2 else 27 - a
        g.set(u, v, h.light_tone(-s - frame if v <= cv - 1 else -s - frame, edge, lit))
    outline_hole(g, slot)
    g.mirror()
    barrel(g, frame / 4, -20, 5, 4, rings=((2, 7, 3, ACC), (7, 6, 2, ACC), (11, 7, 3, ACC)))
    g.close_outline()
    return g

def sheet(items, S, out, cols=None):
    cols = cols or len(items); W, H = h.WIDTH, h.HEIGHT
    rows = (len(items) + cols - 1) // cols
    im = Image.new('RGBA', (cols * W * S, rows * H * S), (20, 18, 40, 255))
    for i, t in enumerate(items):
        im.alpha_composite(t.resize((W * S, H * S), 0), (i % cols * W * S, i // cols * H * S))
    im.save(out)

def full(fn, pal, frame, lit, plate=None):
    p = (plate or h.plate)().image(); p.alpha_composite(to_img(fn(frame, lit), pal)); return p

def lvl2(frame, lit):
    p = h.plate().image(); p.alpha_composite(h.cannon(frame, lit).image()); return p

# ------------------------------------------------------------------ 2. Revólver
def octo(u0, v0, u1, v1, cut):
    return {(u, v) for u in range(u0, u1 + 1) for v in range(v0, v1 + 1)
            if (u-u0)+(v-v0) >= cut and (u1-u)+(v-v0) >= cut and (u-u0)+(v1-v) >= cut and (u1-u)+(v1-v) >= cut}

def stamp(g, p):
    for y, row in enumerate(p.rows):
        for x, ch in enumerate(row):
            if ch != '.': g.rows[y][x] = ch

def bevel(mask, ramp, depth=1):
    """Anillo de bisel seguido: claro arriba e izquierda, oscuro abajo y derecha."""
    out = {}
    for (u, v) in mask:
        if not all((u+dx, v+dy) in mask for dx, dy in h.N4): out[(u, v)] = 'O'; continue
        ul = any((u-k, v) not in mask or (u, v-k) not in mask for k in range(1, depth+1)) or (u-1, v-1) not in mask
        dr = any((u+k, v) not in mask or (u, v+k) not in mask for k in range(1, depth+1)) or (u+1, v+1) not in mask
        out[(u, v)] = ramp[2] if ul and not dr else ramp[0] if dr and not ul else ramp[1]
    return out

CV = 7
def cylinder(frame, lit, ramp=PAINT):
    g = Grid()
    disk = octo(-10, CV-10, 9, CV+9, 6)
    for p, ch in bevel(disk, ramp).items(): g.set(*p, ch)
    pit = octo(-8, CV-8, 7, CV+7, 5)
    for p in pit: g.set(*p, 'O')
    pit2 = octo(-7, CV-7, 6, CV+6, 4)
    for p in pit2: g.set(*p, 'k')
    for i in range(6):
        a = TAU * (i + frame / 4) / 6
        cx, cy = round(math.sin(a) * 5), round(CV - math.cos(a) * 5)
        rows = ('.gh.', 'gijh', 'hjjh', '.hh.') if lit else ('.43.', '4ff2', '3fe2', '.21.')
        for y, r in enumerate(rows): g.put(cx - 2, cy - 2 + y, r)
    for p, ch in bevel(octo(-3, CV-3, 2, CV+2, 2), METAL).items(): g.set(*p, ch)
    return g

def revolver(frame, lit):
    g = Grid()
    magazine(g, frame, lit)
    h.moon(g, frame, lit)
    g.mirror()
    barrel(g, frame / 4, -20, 5, 4, rings=((2, 7, 3, ACC), (7, 6, 2, ACC), (11, 7, 2, ACC)))
    out = cylinder(frame, lit, METAL); stamp(out, g); out.close_outline()
    return out

# ------------------------------------------------------------------ 3. Corazón (la luz sube por el cuello)
def corazon(frame, lit):
    g = Grid()
    h.drum(g, lit)
    magazine(g, frame, lit)
    h.moon(g, frame, lit)
    # la ranura se abre hacia el cuello
    for v in range(-6, -2):
        for u in (-3, -2, -1): g.set(u, v, h.light_tone(-v + 2 - frame, u == -3, lit))
        g.set(-4, v, 'O')
    g.mirror()
    core = lambda u, v: h.light_tone(-v - frame, False, lit)
    barrel(g, frame / 4, -21, 6, 3, .34, core=core, rings=((3, 9, 3, ACC), (9, 7, 2, ACC), (13, 8, 2, ACC)))
    g.close_outline()
    return g

PALS['negro'] = {**PALS['obsidiana'], 'p': '100c16', 'q': '2a2232', 'r': '43384e', 's': 'e8ac48',
   'e': '22101a', 'f': '48222e', 'g': 'd08a48', 'h': 'ffdc8c', 'i': 'fff3cc', 'j': 'ffffff'}
PALS['negrorojo'] = {**PALS['obsidiana'], 'p': '100c16', 'q': '2a2232', 'r': '43384e', 's': 'e8ac48',
   'e': '24060f', 'f': '4a0a1c', 'g': 'c01438', 'h': 'ff4a4a', 'i': 'ffc8b0', 'j': 'ffffff'}

# ------------------------------------------------------------------ 2b. Lira (las puntas suben y abrazan los cargadores)
def lira(frame, lit, top=-17, ramp=PAINT):
    g = Grid()
    h.drum(g, lit)
    win = region(lambda a, v: 9 <= a <= 13 and top <= v <= 0 and a - v <= 13 - top - 1)
    slot = {p for p in ((x - 16, y - 17) for x, (t, b) in l.SLOT.items() for y in range(t, b + 1)) if p[0] >= -8}
    elbow = region(lambda a, v: 9 <= a <= 13 and 1 <= v <= 6 and a + v <= 16 and v >= 1) - {(-9, 1)}
    S = win | slot | elbow
    body = h.moon_mask() | region(lambda a, v: 9 <= a <= 17 and top - 4 <= v <= 10 and a - v <= 17 - top + 1 and a + v <= 24) \
         | region(lambda a, v: a == 8 and top - 4 <= v <= 0)
    paint(g, relief(body, ramp))
    for p in S: g.set(*p, 'k')
    outline_hole(g, S)
    for (u, v) in win:
        k = (v - frame + 2) % 4
        if k < 3: g.set(u, v, (h.ROUND_LIT if lit else h.ROUND_OFF)[k][u + 13])
    for (u, v) in elbow | slot:
        edge = not all((u + dx, v + dy) in S or u + dx >= 0 for dx, dy in h.N4)
        s = u if u >= -10 else -10 - (4 - v)
        g.set(u, v, h.light_tone(s - frame, edge, lit))
    g.mirror()
    barrel(g, frame / 4, -21, 5, 4, rings=((2, 7, 3, ACC), (8, 6, 2, ACC), (12, 7, 2, ACC)))
    g.close_outline()
    return g
