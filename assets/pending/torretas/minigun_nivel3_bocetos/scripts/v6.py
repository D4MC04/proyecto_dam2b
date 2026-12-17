"""Sexta pasada: luna redonda, cuello con el canal fijo, codo de la lira limpio."""
from v5 import *

def path_tone(k, edge, lit): return h.light_tone(k, edge, lit)

def ring_parts(W=13, cv=5):
    c2 = 2 * cv
    body = region(lambda a, v: a <= W and -6 <= v <= c2 + 6 and a - v <= 12 and a + v <= 12 + c2)
    out = region(lambda a, v: a <= W - 4 and -2 <= v <= c2 + 2 and a - v <= 7 and a + v <= 7 + c2)
    inn = region(lambda a, v: a <= W - 7 and 1 <= v <= c2 - 1 and a - v <= 3 and a + v <= 3 + c2)
    return body, out - inn, inn

def luna6(frame, lit, W=13, cv=5, kind='liso', mags=PAINT, hubr=METAL, trim=None):
    g = Grid()
    body, slot, hub = ring_parts(W, cv)
    case_tones(-17, mags, trim, frame, lit, g)
    t = relief(body, PAINT)
    if trim: rim(body, t, trim)
    paint(g, t)
    # recorrido: media vuelta de arriba a abajo = 24 pasos (6 balas por lado)
    pts = []
    for (u, v) in slot:
        ang = math.atan2(-(u + .5), -(v - cv))  # 0 arriba, pi abajo
        edge = not all((u + dx, v + dy) in slot or u + dx >= 0 for dx, dy in h.N4)
        s = ang / math.pi * 24
        g.set(u, v, h.light_tone(int(math.floor(-s + .5 - frame)), edge, lit))
    outline_hole(g, slot)
    paint(g, relief(hub, hubr, 0))
    if kind == 'lampara':
        for dy in (-1, 0, 1): g.put(-3, cv + dy, 'OOO')
        g.put(-2, cv, 'gi' if lit else 'ef')
    if kind == 'tuerca':
        for p, ch in relief(region(lambda a, v: a <= 3 and cv-2 <= v <= cv+2 and a + abs(v-cv) <= 4), ACC, 0).items(): g.set(*p, ch)
    g.mirror()
    barrel(g, frame / 4, -21, 5, 4, rings=((2, 7, 3, ACC), (7, 6, 2, ACC), (11, 7, 3, ACC)))
    g.close_outline()
    return g
