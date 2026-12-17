"""Quinta pasada."""
from v4 import *

def luna5(frame, lit, cv=5, kind='pildora', mags=PAINT):
    g = Grid(); c2 = 2 * cv
    body = region(lambda a, v: a <= 14 and -6 <= v <= c2 + 6 and a - v <= 12 and a + v <= 12 + c2)
    case_tones(-17, mags, None, frame, lit, g)
    paint(g, relief(body, PAINT))
    slot, hub = ring_slot(cv)
    for (u, v) in slot:
        edge = not all((u + dx, v + dy) in slot or u + dx >= 0 for dx, dy in h.N4)
        a = -u
        s = a if v <= cv - 1 else (20 + v - cv if a >= 8 and v <= cv + 2 else 27 - a)
        g.set(u, v, h.light_tone(-s - frame, edge, lit))
    outline_hole(g, slot)
    if kind == 'pildora': D = hub; row = 5
    if kind == 'ojal': D = hub | region(lambda a, v: 9 <= v <= 17 and a <= 5 + max(0, min(2, v - 12)) and a + v <= 23); row = 6
    if kind == 'grapa': D = hub | region(lambda a, v: 9 <= v <= 17 and a <= 4); row = 5
    if kind == 'ancho': D = hub | region(lambda a, v: a <= 8 and 5 <= v <= 17 and a + v <= 23); row = 11
    paint(g, relief(D, METAL, 0))
    n = 4 if kind == 'ancho' else 3
    for dy in (-1, 0, 1): g.put(-n - 1, row + dy, 'O' * (n + 1))
    g.put(-n, row, ('g' + 'h' * (n - 2) + 'i') if lit else 'e' + 'f' * (n - 1))
    g.mirror()
    barrel(g, frame / 4, -21, 5, 4, rings=((2, 7, 3, ACC), (7, 6, 2, ACC), (11, 7, 3, ACC)))
    g.close_outline()
    return g

def corazon5(frame, lit, fijo=False, rings=ACC, trim=GOLD, count=3, gap=.36, top=-22):
    g = corazon4(frame, lit, rings, trim, count, gap, top)
    if fijo:
        for v in range(top + 8, -6):
            if g.get(-1, v) in ACC or g.get(-3, v) in ACC: continue
            if any(g.get(u, v) in ACC for u in (-6, -5)): continue
            g.put(-3, v, 'O'); g.put(2, v, 'O')
            for u in (-2, -1, 0, 1): g.set(u, v, h.light_tone(-v - frame, u in (-2, 1), lit))
    return g
