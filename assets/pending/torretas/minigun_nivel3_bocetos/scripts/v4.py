"""Cuarta pasada: siluetas cerradas y píxeles limpios."""
from v3 import *

def slot2():
    return {(x - 16, y - 17) for x, (t, b) in l.SLOT.items() for y in range(t, b + 1)}

# ---------------- 1. Luna llena: la media luna baja y se cierra en el tambor
def luna4(frame, lit, cv=5, trim=None, mags=PAINT, dr=METAL, wide=5):
    g = Grid(); c2 = 2 * cv
    body = region(lambda a, v: a <= 14 and -6 <= v <= c2 + 6 and a - v <= 12 and a + v <= 12 + c2)
    case_tones(-17, mags, trim, frame, lit, g)
    tones = relief(body, PAINT)
    if trim: rim(body, tones, trim)
    paint(g, tones)
    slot, hub = ring_slot(cv)
    for (u, v) in slot:
        edge = not all((u + dx, v + dy) in slot or u + dx >= 0 for dx, dy in h.N4)
        a = -u
        s = a if v <= cv - 1 else (20 + v - cv if a >= 8 and v <= cv + 2 else 27 - a)
        g.set(u, v, h.light_tone(-s - frame, edge, lit))
    outline_hole(g, slot)
    # tambor: llena el hueco de la luna y sale por abajo, donde nace la luz
    dmask = {(u, v) for (u, v) in hub} | region(lambda a, v: a <= wide + 1 and cv <= v <= 17 and a + v <= wide + 1 + 15)
    paint(g, relief(dmask, dr, 0))
    row = 10
    for dy in (-1, 0, 1): g.put(-5, row + dy, 'OOOOO')
    g.put(-4, row, 'ghhi' if lit else 'efff')
    g.mirror()
    barrel(g, frame / 4, -21, 5, 4, rings=((2, 7, 3, ACC), (7, 6, 2, ACC), (11, 7, 3, ACC)))
    g.close_outline()
    return g

# ---------------- 2. Lira: las puntas suben y la luna y los cargadores son una pieza
def lira4(frame, lit, trim=GOLD, top=-15):
    g = Grid()
    h.drum(g, lit)
    win = region(lambda a, v: 8 <= a <= 12 and top <= v <= 0 and a - v <= 11 - top)
    slot = {p for p in slot2() if p[0] >= -7}
    elbow = region(lambda a, v: 8 <= a <= 12 and 1 <= v <= 5 and a + v <= 15 and a - v >= 3)
    S = win | slot | elbow
    body = region(lambda a, v: 7 <= a <= 16 and top - 5 <= v <= 9 and a - v <= 15 - top and a + v <= 19 and a - v >= -2) \
         | {p for p in h.moon_mask() if p[1] >= 0}
    tones = relief(body, PAINT, half=True)
    if trim: rim(body, tones, trim)
    # canto interior de la pared: del cargador al cuello solo queda el contorno
    for (u, v) in body:
        if u == -7 and v < 0: tones[(u, v)] = 'O'
    paint(g, tones)
    cap = {p for p in h.moon_mask() if p[0] >= -7 and p[1] <= 4 and p not in S}
    ct = relief({p for p in h.moon_mask() if p[0] >= -7 and p[1] <= 4}, PAINT)
    if trim:
        for (u, v) in cap:
            if ct[(u, v)] != 'O' and (v == -5 or (u == -6 and v == -4)): ct[(u, v)] = trim[3]
    for p in cap:
        if p[1] < 0: g.set(*p, ct[p])
    for p in S: g.set(*p, 'k')
    outline_hole(g, S)
    draw_rounds(g, win, frame, lit, -12, phase=3)
    for (u, v) in elbow | slot:
        edge = not all((u + dx, v + dy) in S or u + dx >= 0 for dx, dy in h.N4)
        a = -u
        s = u + 2 if a - v <= 7 else v + 2
        g.set(u, v, h.light_tone(s - frame, edge, lit))
    g.mirror()
    R = trim or ACC
    barrel(g, frame / 4, -22, 5, 4, rings=((2, 7, 3, R), (7, 6, 2, R), (12, 6, 2, R)))
    g.close_outline()
    return g

# ---------------- 3. Corazón: la luz entra en el cuello y sale por el freno de boca
def corazon4(frame, lit, rings=ACC, trim=GOLD, count=3, gap=.36, top=-22):
    g = Grid()
    h.drum(g, lit)
    case_tones(-17, PAINT, trim, frame, lit, g)
    body = h.moon_mask()
    tones = relief(body, PAINT)
    if trim: rim(body, tones, trim)
    paint(g, tones)
    slot = slot2(); stem = region(lambda a, v: a <= 2 and -7 <= v <= -3); S = slot | stem
    for (u, v) in S:
        edge = not all((u + dx, v + dy) in S or u + dx >= 0 or v + dy < -6 for dx, dy in h.N4)
        s = u if (u, v) in slot else -1 - (v + 1)
        g.set(u, v, h.light_tone(s - frame, edge, lit))
    outline_hole(g, S)
    g.mirror()
    core = lambda u, v: h.light_tone(-v - frame, False, lit)
    barrel(g, frame / 4, top, 6, count, gap, core=core, rings=((9, 7, 2, rings), (14, 8, 2, rings)))
    # freno de boca: bloque con una rendija de luz de lado a lado
    R = rings; y = top + 2
    rows = ['O' + R[3]*8 + R[2]*7 + R[1] + 'O',
            'O' + R[2] + 'O'*14 + R[1] + 'O',
            'O' + R[2] + 'O' + ('gghhijjihhgg' if lit else 'eeffffffffee') + 'O' + R[1] + 'O',
            'O' + R[1] + 'O'*14 + R[0] + 'O',
            'O' + R[1] + R[0]*15 + 'O']
    g.put(-9, y - 1, 'OOO'); g.put(6, y - 1, 'OOO')
    for i, r in enumerate(rows): g.put(-9, y + i, r)
    g.put(-9, y + 5, 'O' * 18)
    g.close_outline()
    return g
