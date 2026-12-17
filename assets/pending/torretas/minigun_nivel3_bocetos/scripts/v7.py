"""Séptima pasada."""
from v6 import *

def luna7(frame, lit, W=13, cv=5, arms=None, lamp=3, mags=PAINT, hubr=METAL, off=0):
    g = Grid()
    body, slot, hub = ring_parts(W, cv)
    case_tones(-17, mags, None, frame, lit, g)
    paint(g, relief(body, PAINT))
    for (u, v) in slot:
        ang = math.atan2(-(u + .5), -(v - cv))
        edge = not all((u + dx, v + dy) in slot or u + dx >= 0 for dx, dy in h.N4)
        g.set(u, v, h.light_tone(int(math.floor(-ang / math.pi * 24 + .5 - frame)) + off, edge, lit))
    outline_hole(g, slot)
    paint(g, relief(hub, hubr, 0))
    if arms:
        for (u, v) in slot | {(x, y) for x in range(-W, 0) for y in range(-2, 13)}:
            a, d = -u, abs(v - cv)
            if (v < cv and 'a' not in arms) or (v > cv and 'b' not in arms) or not 5 <= a <= 9: continue
            c = a - d
            up = v < cv
            if c in (3, 4) and a + d >= 8: g.set(u, v, ('3' if (c == 3) == up else '2') if up else ('2' if c == 4 else '1'))
            elif c in (2, 5) and (u, v) in slot: g.set(u, v, 'O')
    if lamp:
        for dy in (-1, 0, 1): g.put(-lamp - 1, cv + dy, 'O' * (lamp + 1))
        g.put(-lamp, cv, ('g' + 'h' * (lamp - 2) + 'i') if lit else 'e' + 'f' * (lamp - 1))
    g.mirror()
    barrel(g, frame / 4, -21, 5, 4, rings=((2, 7, 3, ACC), (7, 6, 2, ACC), (11, 7, 3, ACC)))
    g.close_outline()
    return g

def lira7(frame, lit, trim=GOLD, top=-15, ph=3):
    """Como lira4, con el codo recto: el cargador baja hasta el fondo y la ranura del arco sale de él."""
    g = lira4(frame, lit, trim, top)
    win = {(u, v) for u in range(-12, -7) for v in range(0, 6) if -u + v <= 15 and not (-u - v < 3)}
    for (u, v) in win:
        a = -u
        for s in (1, -1):
            x = u if s == 1 else -1 - u
            if a - v >= 8 or (a >= 11):                       # sigue bajando: bandas horizontales
                k = (v + 2 - frame)
            else: k = (u + 2 - frame)
            inS = lambda p: (p in win) or p[1] < 0 or p in slot2()
            edge = not all(inS((u + dx, v + dy)) for dx, dy in h.N4)
            g.set(x, v, h.light_tone(k, edge, lit))
    for s in (-6, 5): g.set(s, -3, 'O')
    return g

def corazon7(frame, lit, rings=ACC, trim=GOLD, top=-22, count=4, gap=.3, paintm=PAINT):
    """Canal fijo de luz en el centro del cuello, con los tubos girando a los lados."""
    g = corazon4(frame, lit, rings, trim, count, gap, top)
    tip = top + 1
    ringrows = {top + 9, top + 10, top + 14, top + 15}
    gg = Grid(); h.barrel  # noqa
    for v in range(top + 8, -6):
        if v in ringrows: continue
        for u in range(-6, 6):
            side = (u + .5) / 6
            local = (math.asin(side) / TAU * count + gap / 2 + frame / 4) % 1
            t = (local - gap) / (1 - gap)
            if local < gap: ch = 'O'
            else:
                tone = .9 - 2 * abs(t - .35) - .6 * side
                ch = '4' if tone > .75 else '3' if tone > .3 else '2' if tone > -.15 else '1'
            g.set(u, v, ch)
        g.set(-3, v, 'O'); g.set(2, v, 'O')
        for u in (-2, -1, 0, 1): g.set(u, v, h.light_tone(-v - frame, u in (-2, 1), lit))
    # la boca: la misma luz sale por el centro de la tapa
    g.put(-6, tip, '3222O' + ('hiih' if False else ('hjjh' if lit else 'effe'))[0:0])
    g.put(-6, tip, '322O' + ('hjjh' if lit else 'effe') + 'O221')
    return g
