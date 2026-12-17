"""Bocetos finales de la Minigun de nivel 3: luna, lira y corazon."""
from v7 import *

def flow(g, S, path, frame, lit, off=0):
    """Luz con balas que corren por `path` (lista de casillas, del origen al destino), una cada 4, 1 px por frame."""
    inS = lambda u, v: (u, v) in S or (u >= 0 and (-1 - u, v) in S)
    for (u, v) in S:
        edge = not all(inS(u + dx, v + dy) for dx, dy in h.N4)
        g.set(u, v, ('g' if edge else 'h') if lit else ('e' if edge else 'f'))
    if not lit: return
    for i, (u, v) in enumerate(path):
        if (i - frame - off) % 4: continue
        for dx, dy in h.N4:
            if (u + dx, v + dy) in S: g.set(u + dx, v + dy, 'i')
    for i, (u, v) in enumerate(path):
        if (i - frame - off) % 4 == 0 and (u, v) in S: g.set(u, v, 'j')

def case(g, frame, lit, ramp, trim=None, top=-17, dx=0):
    """Cargador del nivel 2, pintado y corrido dx hacia fuera."""
    bot = 2; n = dx
    cs = region(lambda a, v: 7+n <= a <= 15+n and top <= v <= bot and a-n - v <= 12 - top and a-n + v <= 12)
    win = region(lambda a, v: 8+n <= a <= 12+n and top + 3 <= v <= -3 and a-n - v <= 8 - top and a-n + v <= 8)
    t = relief(cs, ramp, half=False)
    for (u, v) in cs:
        if v - u - n in (10, 11) and t[(u, v)] != 'O': t[(u, v)] = ramp[1]
        if trim and t[(u, v)] != 'O':
            a = -u - n
            t[(u, v)] = trim[3] if v <= top + 2 else trim[1] if a + v >= 10 and v > -4 else trim[2]
    for (u, v) in win:
        for ddx, dy in h.N4: t[(u + ddx, v + dy)] = 'O'
    for p in win: t[p] = 'k'
    paint(g, t); draw_rounds(g, win, frame, lit, -12 - n)

def lamp(g, row, n, lit):
    for dy in (-1, 0, 1): g.put(-n - 1, row + dy, 'O' * (n + 1))
    g.put(-n, row, ('g' + 'h' * (n - 2) + 'i') if lit else 'e' + 'f' * (n - 1))

# ------------------------------------------------------------------ 1. Luna llena
def luna(frame, lit, hk='tambor2'):
    g = Grid(); cv = 5
    body, slot, hub = ring_parts(13, cv)
    case(g, frame, lit, PAINT)
    paint(g, relief(body, PAINT))
    path = [(-a, 11) for a in range(1, 6)] + [(-6, 10), (-7, 9)] + [(-8, v) for v in range(8, 1, -1)] \
         + [(-7, 1), (-6, 0)] + [(-a, -1) for a in range(5, 0, -1)]
    flow(g, slot, path, frame, lit, 2)
    outline_hole(g, slot)
    if hk == 'lamp': paint(g, relief(hub, METAL, 0)); lamp(g, cv, 3, lit)
    if hk[:6] == 'tambor':
        D = hub | region(lambda a, v: 8 <= v <= 17 and a <= max(6, min(8, v - 4)) and a + v <= 23)
        paint(g, relief(D, METAL, 0)); lamp(g, 13, 4, lit)
        if hk == 'tambor2':   # tapa pintada en la cabeza del tambor
            for (u, v) in region(lambda a, v: a <= 4 and 3 <= v <= 8): g.set(u, v, 'O')
            for p, ch in relief(region(lambda a, v: a <= 4 and 3 <= v <= 8), ACC, 0).items(): g.set(*p, ch)
    if hk == 'rojo': paint(g, relief(hub, ACC, 0))
    if hk == 'tapa':
        paint(g, relief(hub, METAL, 0))
        cap = region(lambda a, v: a <= 4 and cv - 2 <= v <= cv + 2)
        for (u, v) in cap: g.set(u, v, 'O')
        for (u, v) in region(lambda a, v: a <= 3 and cv - 1 <= v <= cv + 1): g.set(u, v, 'DCB'[v - cv + 1])
    if hk == 'doble':
        paint(g, relief(hub, ACC, 0)); lamp(g, cv, 3, lit)
    g.mirror()
    barrel(g, frame / 4, -21, 5, 4, rings=((2, 7, 3, ACC), (7, 6, 2, ACC), (11, 7, 3, ACC)))
    g.close_outline(); return g

# ------------------------------------------------------------------ 2. Lira
def lira(frame, lit, top=-15):
    g = lira4(0, False, GOLD, top)
    half = Grid()
    win = region(lambda a, v: 8 <= a <= 12 and top <= v <= 0 and a - v <= 11 - top)
    S = {p for p in slot2() if p[0] >= -7} | region(lambda a, v: 8 <= a <= 12 and 1 <= v <= 5 and a + v <= 15 and a - v >= 3)
    for p in win: half.set(*p, 'k')
    draw_rounds(half, win, frame, lit, -12, phase=3)
    path = [(-10, 1), (-10, 2), (-10, 3), (-9, 4), (-8, 3), (-7, 2), (-6, 1), (-5, 0)] + [(-a, -1) for a in range(4, 0, -1)]
    flow(half, S, path, frame, lit, 1)
    half.mirror(); stamp(g, half)
    # luz del tambor y cuello de este frame
    if lit: g.put(-4, 9, 'ghhiihhg'[0:8])
    R = GOLD
    barrel(g, frame / 4, -22, 5, 4, rings=((2, 7, 3, R), (7, 6, 2, R), (12, 6, 2, R)))
    for s in (-6, 5): g.set(s, -3, 'O')
    g.close_outline(); return g

# ------------------------------------------------------------------ 3. Corazón
def corazon(frame, lit, rings=ACC, trim=GOLD):
    g = Grid(); h.drum(g, lit)
    case(g, frame, lit, PAINT, trim, dx=1)
    body = h.moon_mask(); t = relief(body, PAINT); rim(body, t, trim); paint(g, t)
    stem = region(lambda a, v: a <= 2 and -15 <= v <= -3)
    S = slot2() | stem
    path = [(-10, 4), (-9, 4), (-8, 3), (-7, 2), (-6, 1), (-5, 0), (-4, -1), (-3, -1), (-2, -2)] + [(-1, v) for v in range(-3, -16, -1)]
    L = Grid(); flow(L, S, path, frame, lit)
    stamp(g, L); outline_hole(g, slot2())
    for v in range(-6, -2):
        g.set(-3, v, 'O')
    g.mirror()
    # cuello: un haz a cada lado del canal de luz
    H = 7; R = rings
    for v in range(-15, -6):
        g.set(-H - 1, v, 'O'); g.set(H, v, 'O')
        for u in [*range(-H, -3), *range(3, H)]:
            side = (u + .5) / H
            loc = (math.asin(side) / TAU * 5 + .13 + frame / 4) % 1
            if loc < .26: ch = 'O'
            else:
                q = (loc - .26) / .74; tone = .9 - 2 * abs(q - .35) - .6 * side
                ch = '4' if tone > .75 else '3' if tone > .3 else '2' if tone > -.15 else '1'
            g.set(u, v, ch)
        g.set(-3, v, 'O'); g.set(2, v, 'O')
    h.ring(g, -8, 9, R, 2)
    # freno de boca, con una rendija de lado a lado, y la tapa con la salida de la luz
    y = -20; B = 10
    g.put(-B, y - 1, 'O' * (2 * B))
    rows = ['O' + R[3]*9 + R[2]*8 + R[1] + 'O', 'O' + R[2] + 'O'*16 + R[1] + 'O',
            'O' + R[2] + 'O' + ('gghhiijjiihhgg' if lit else 'eeffffffffffee') + 'O' + R[1] + 'O',
            'O' + R[1] + 'O'*16 + R[0] + 'O', 'O' + R[1]*2 + R[0]*16 + 'O']
    for i, r in enumerate(rows): g.put(-B, y + i, r)
    g.put(-B, y + 5, 'O' * (2 * B))
    g.put(-6, -23, 'O' * 12); g.put(-7, -22, 'O' + '44433333' + '3322' + 'O'); g.put(-7, -21, 'O' + '322O' + ('hjjh' if lit else 'effe') + 'O221' + 'O')
    g.close_outline(); return g

SK = [('luna', 'marfil', luna, (0, -22)), ('lira', 'oro', lira, (0, -23)), ('corazon', 'negro', corazon, (0, -23))]
