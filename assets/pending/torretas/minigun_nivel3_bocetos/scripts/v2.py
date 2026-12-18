"""Segunda pasada: los tres bocetos afinados."""
from l3 import *
import l3

# Oro en el metal de los aros y cantos: rampa WXYZ. Relieve con canto de otra rampa
def rim(mask, tones, ramp, half=True):
    """Filo de 1 px junto al contorno exterior, en otra rampa: claro arriba y a la izquierda, oscuro abajo."""
    inside = lambda u, v: (u, v) in mask or (half and u >= 0 and (-1 - u, v) in mask)
    for (u, v) in mask:
        if tones.get((u, v)) == 'O': continue
        o = lambda du, dv: not inside(u + 2*du, v + 2*dv) if not (du and dv) else not inside(u+du*1, v+dv*1)
        up = not inside(u, v-2) or (not inside(u-1, v-1))
        lf = not inside(u-2, v)
        dn = not inside(u, v+2) or (not inside(u-1, v+1))
        if up: tones[(u, v)] = ramp[3]
        elif dn: tones[(u, v)] = ramp[1]
        elif lf: tones[(u, v)] = ramp[2]
    return tones

def draw_rounds(g, win, frame, lit, left, phase=2):
    for (u, v) in win:
        k = (v - frame + phase) % 4
        if k < 3: g.set(u, v, (h.ROUND_LIT if lit else h.ROUND_OFF)[k][u - left])

# ---- B. Lira v2: cuernos con hombrera en 45°, cintura entre cargador y tambor
def lira2(frame, lit, ramp=PAINT, gold=True, top=-15):
    g = Grid()
    h.drum(g, lit)
    win = region(lambda a, v: 9 <= a <= 13 and top <= v <= 0 and a - v <= 12 - top)
    slot = {p for p in ((x - 16, y - 17) for x, (t, b) in l.SLOT.items() for y in range(t, b + 1)) if p[0] >= -8}
    elbow = region(lambda a, v: 9 <= a <= 13 and 1 <= v <= 5 and a + v <= 15 and a - v >= 4)
    S = win | slot | elbow
    body = h.moon_mask() | region(lambda a, v: 7 <= a <= 17 and top - 5 <= v <= 9 and a - v <= 16 - top and a + v <= 18 and a - v >= 0) \
         | region(lambda a, v: 7 <= a <= 8 and -5 <= v <= 0)
    tones = relief(body, ramp)
    if gold: rim(body, tones, GOLD)
    paint(g, tones)
    for p in S: g.set(*p, 'k')
    outline_hole(g, S)
    draw_rounds(g, win, frame, lit, -13, phase=3)
    for (u, v) in elbow | slot:
        edge = not all((u + dx, v + dy) in S or u + dx >= 0 for dx, dy in h.N4)
        s = u if u >= -10 else -10 - (3 - v)
        g.set(u, v, h.light_tone(s - frame, edge, lit))
    g.mirror()
    barrel(g, frame / 4, -22, 5, 4, rings=((2, 7, 3, GOLD if gold else ACC), (7, 6, 2, GOLD if gold else ACC), (12, 6, 2, GOLD if gold else ACC)))
    g.close_outline()
    return g

# ---- A. Luna v2
def luna2(frame, lit, ramp=PAINT, gold=None, cv=5):
    g = Grid()
    c2 = 2 * cv
    body = region(lambda a, v: a <= 14 and -6 <= v <= c2 + 6 and a - v <= 12 and a + v <= 12 + c2)
    magazine(g, frame, lit, -17, 3, METAL)
    tones = relief(body, ramp)
    if gold: rim(body, tones, gold)
    paint(g, tones)
    slot, hub = ring_slot(cv)
    for (u, v) in slot:
        edge = not all((u + dx, v + dy) in slot or u + dx >= 0 for dx, dy in h.N4)
        a = -u
        s = a if v <= cv - 1 else (20 + v - cv if a >= 8 and v <= cv + 2 else 27 - a)
        g.set(u, v, h.light_tone(-s - frame, edge, lit))
    outline_hole(g, slot)
    # tambor: rodillo con nervios que pasan con el giro
    for (u, v) in hub:
        g.set(u, v, 'O')
    g.mirror()
    inner = {(u, v) for (u, v) in hub if all((u+dx, v+dy) in hub or u+dx >= 0 for dx, dy in h.N4)}
    inner |= {(-1-u, v) for (u, v) in inner}
    vs = sorted({v for _, v in inner})
    half = max(u for u, _ in inner) + 1
    for (u, v) in inner:
        side = (u + .5) / half
        t = (math.asin(side) / TAU * 10 + frame / 4 + .15) % 1
        rib = t < .3
        row = v - vs[0]; n = len(vs)
        base = 3 if row == 0 else 2 if row <= 1 else 0 if row == n - 1 else 1
        if side > .3: base = max(0, base - (1 if row < n-1 else 0)) if row else 2
        g.set(u, v, 'O' if rib and 0 < row < n - 1 else METAL[base])
    barrel(g, frame / 4, -21, 5, 4, rings=((2, 7, 3, gold or ACC), (7, 6, 2, gold or ACC), (11, 7, 3, gold or ACC)))
    g.close_outline()
    return g

# ---- C. Corazón v2: freno de boca, cuello de 12 y tres tubos con la luz entre medias
def corazon2(frame, lit, ramp=PAINT, gold=GOLD, count=3, gap=.34):
    g = Grid()
    h.drum(g, lit)
    magazine(g, frame, lit)
    body = h.moon_mask()
    tones = relief(body, ramp)
    if gold: rim(body, tones, gold)
    paint(g, tones)
    slot = {(x - 16, y - 17) for x, (t, b) in l.SLOT.items() for y in range(t, b + 1)}
    stem = region(lambda a, v: a <= 2 and -7 <= v <= -3)
    S = slot | stem
    for (u, v) in S:
        edge = not all((u + dx, v + dy) in S or u + dx >= 0 or v + dy < -6 for dx, dy in h.N4)
        s = u if (u, v) in slot else -1 - (v + 1)
        g.set(u, v, h.light_tone(s - frame, edge, lit))
    outline_hole(g, S)
    g.mirror()
    core = lambda u, v: h.light_tone(-v - frame, False, lit)
    barrel(g, frame / 4, -21, 6, count, gap, core=core, rings=((2, 9, 3, gold or ACC), (8, 7, 2, gold or ACC), (13, 8, 2, gold or ACC)))
    g.close_outline()
    return g
