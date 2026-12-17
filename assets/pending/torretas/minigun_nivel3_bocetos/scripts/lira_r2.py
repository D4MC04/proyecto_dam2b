"""Lira, ronda 2: la envoltura es el hueco de las balas ensanchado por igual, y va en la paleta del Corazón."""
from fin import *

TOP, BOT, IN, OUT_ = -16, 5, 8, 12      # hueco: filas y columnas (distancia al eje)
CUT = 2                                  # peldaños de sus esquinas de fuera, arriba y abajo
WALL = 4                                 # contorno, pintura, filo y contorno

def hollow():
    """Hueco por donde bajan las balas: la misma escalera en las dos esquinas de fuera."""
    return region(lambda a, v: IN <= a <= OUT_ and TOP <= v <= BOT and a - v <= OUT_ - TOP - CUT
                  and a + v <= OUT_ + BOT - CUT and (v < 1 or a - v >= 3))

def lira_r2(frame, lit, rings=ACC, heavy=True):
    g = Grid(); h.drum(g, lit)
    win = {p for p in hollow() if p[1] <= 0}
    low = {p for p in hollow() if p[1] > 0} | {p for p in slot2() if p[0] >= -7}
    S = win | low
    A, T, B = OUT_ + WALL, TOP - WALL, BOT + WALL
    d = 6                                # lo que crece la escalera en diagonal para que la pared mida lo mismo
    su, sd = OUT_ - TOP - CUT + d, OUT_ + BOT - CUT + d
    body = region(lambda a, v: 7 <= a <= A and T <= v <= B and a - v <= su and a + v <= sd and (v < 1 or a - v >= -2)) \
         | {p for p in h.moon_mask() if p[1] >= 0 and p[0] >= -8}
    inB = lambda u, v: (u, v) in body or (u >= 0 and (-1 - u, v) in body)
    edge = {p for p in body if not all(inB(p[0]+dx, p[1]+dy) for dx, dy in h.N4)}
    for (u, v) in body:
        a = -u
        near = [(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if (u+dx, v+dy) in edge or (u+dx >= 0 and (-1-u-dx, v+dy) in edge)]
        if not heavy: near = [q for q in near if 0 in q]
        if (u, v) in edge: ch = 'O'
        elif near and not (a == 8 and T + 1 < v < 0):
            up, dn = a - v >= su - 2 or v == T + 1, v > 0 and (a + v >= sd - 2 or v == B - 1 or a < 12)
            ch = 'Z' if up else 'X' if dn else 'Y'
        else: ch = 'r' if v <= T + 2 or a - v >= su - 4 else 'q'
        g.set(u, v, ch)
    for v in range(T, 1): g.set(-7, v, 'O')
    for p in S: g.set(*p, 'k')
    outline_hole(g, S)
    # cuello de la luna: canto de oro y pintura entre el cañón y la ranura
    g.put(-7, -6, 'OOOOOOO'); g.put(-7, -5, 'OZZZZZZ'); g.put(-7, -4, 'Orrrrrr'); g.put(-7, -3, 'OOOOOOO')
    draw_rounds(g, win, frame, lit, -12, phase=3)
    path = [(-10, 1), (-10, 2), (-10, 3), (-9, 4), (-8, 3), (-7, 2), (-6, 1), (-5, 0)] + [(-a, -1) for a in range(4, 0, -1)]
    flow(g, low, path, frame, lit, 1)
    g.mirror()
    barrel(g, frame / 4, -22, 5, 4, rings=((2, 7, 3, rings), (7, 6, 2, rings), (12, 6, 2, rings)))
    g.close_outline(); return g
