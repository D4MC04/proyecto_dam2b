"""Tercera pasada: acabado."""
from v2 import *

PALS['negro'].update({'p': '17121f', 'q': '2c2438', 'r': '463a56', 's': '6c5c80',
   'e': '22101a', 'f': '48222e', 'g': 'e0902c', 'h': 'ffe08c', 'i': 'fff8dc', 'j': 'ffffff'})

def case_tones(top, ramp, trim, frame, lit, g):
    """Cargador del nivel 2 pintado, con filo de otra rampa."""
    bot = 2
    case = region(lambda a, v: 7 <= a <= 15 and top <= v <= bot and a - v <= 12 - top and a + v <= 12)
    win = region(lambda a, v: 8 <= a <= 12 and top + 3 <= v <= -3 and a - v <= 8 - top and a + v <= 8)
    tones = relief(case, ramp, half=False)
    for (u, v) in case:
        if v - u in (10, 11) and tones[(u, v)] != 'O': tones[(u, v)] = ramp[1]
    if trim:
        for (u, v) in case:
            if tones[(u, v)] == 'O': continue
            a = -u
            if v == top + 1: tones[(u, v)] = trim[3]
            elif a == 14 or a - v == 11 - top: tones[(u, v)] = trim[2]
            elif a + v == 11: tones[(u, v)] = trim[1]
    for (u, v) in win:
        for dx, dy in h.N4: tones[(u + dx, v + dy)] = 'O'
    for p in win: tones[p] = 'k'
    paint(g, tones)
    draw_rounds(g, win, frame, lit, -12)

def hub_piece(g, hub, kind, frame, lit):
    inner = {(u, v) for (u, v) in hub if all((u+dx, v+dy) in hub or u+dx >= 0 for dx, dy in h.N4)}
    for (u, v) in hub: g.set(u, v, 'O')
    for p, ch in relief(hub, METAL, 0).items(): g.set(*p, ch)
    vs = sorted({v for _, v in inner}); mid = (vs[0] + vs[-1]) // 2
    if kind == 'boton':
        for a in range(1, 5):
            for dv in (-1, 0, 1): g.set(-a, mid + dv, 'O')
        for a in range(1, 4): g.set(-a, mid, 'CD'[int(a > 1)] if a < 4 else 'O')
    if kind == 'lampara':
        for a in range(1, 5):
            for dv in (-1, 0, 1): g.set(-a, mid + dv, 'O')
        g.put(-3, mid, 'ghi' if lit else 'eff')

def luna3(frame, lit, half2=None, hub_kind='liso', mags=PAINT, trim=None, cv=5, rings=ACC):
    g = Grid(); c2 = 2 * cv
    body = region(lambda a, v: a <= 14 and -6 <= v <= c2 + 6 and a - v <= 12 and a + v <= 12 + c2)
    case_tones(-17, mags, trim, frame, lit, g)
    tones = relief(body, PAINT)
    if half2:
        low = relief(body, half2)
        for (u, v) in body:
            if v > cv + 2: tones[(u, v)] = low[(u, v)]
            elif v == cv + 2: tones[(u, v)] = 'O'
    paint(g, tones)
    slot, hub = ring_slot(cv)
    for (u, v) in slot:
        edge = not all((u + dx, v + dy) in slot or u + dx >= 0 for dx, dy in h.N4)
        a = -u
        s = a if v <= cv - 1 else (20 + v - cv if a >= 8 and v <= cv + 2 else 27 - a)
        g.set(u, v, h.light_tone(-s - frame, edge, lit))
    outline_hole(g, slot)
    hub_piece(g, hub, hub_kind, frame, lit)
    g.mirror()
    barrel(g, frame / 4, -21, 5, 4, rings=((2, 7, 3, rings), (7, 6, 2, rings), (11, 7, 3, rings)))
    g.close_outline()
    return g

def corazon3(frame, lit, rings=ACC, trim=GOLD, mtrim=GOLD, count=3, gap=.34):
    g = Grid()
    h.drum(g, lit)
    case_tones(-17, PAINT, mtrim, frame, lit, g)
    body = h.moon_mask()
    tones = relief(body, PAINT)
    if trim: rim(body, tones, trim)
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
    barrel(g, frame / 4, -21, 6, count, gap, core=core, rings=((2, 9, 3, rings), (8, 7, 2, rings), (13, 8, 2, rings)))
    g.close_outline()
    return g
