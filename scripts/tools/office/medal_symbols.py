# Símbolos de las medallas de logros: el grande de cada medalla de la vitrina (gen_right.py) y el
# pequeño del aviso (assets/ui/achievements/<id>.png). Todos en la rampa ámbar, que en el juego pasa al
# metal de la fase (AchievementTint): un solo color, con relieve (luz arriba a la izquierda), al menos
# 3 px de aire hasta el canto y centrados. `python medal_symbols.py` dice los márgenes de cada uno.
# Lienzo del símbolo: 32x32, el esmalte del disco; el centro cae entre los píxeles 15 y 16.
import math
import os
from PIL import Image
from pixkit import A0, A1, A2, A3, A4, OUT, ROOT

N = 32
GOLD = [A0, A1, A2, A3, A4]
ICON_DIR = os.path.join(ROOT, "assets", "ui", "achievements")


class Sym:
    """Dibujo por piezas: cada una lleva su contorno de 1 px y un tono (0-4) por píxel."""

    def __init__(self):
        self.p = {}

    def part(self, mask, shade=None):
        shade = shade or edge
        for x, y in mask:
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if (x + a, y + b) not in mask:
                    self.p[x + a, y + b] = OUT
        for q in mask:
            self.p[q] = GOLD[shade(q[0], q[1], mask)]


def bevel(x, y, m, hi=3, mid=2, lo=1):
    """Bisel simple: canto claro arriba y a la izquierda, oscuro abajo y a la derecha."""
    lit = (x - 1, y) not in m or (x, y - 1) not in m
    dark = (x + 1, y) not in m or (x, y + 1) not in m
    return mid if lit and dark else hi if lit else lo if dark else mid


def where(f):
    """Píxeles que cumplen f(u, v), con u y v medidos desde el centro del disco."""
    return {(x, y) for x in range(N) for y in range(N) if f(x - 15.5, y - 15.5)}


def text(rows, x0, y0, ch="#"):
    """Píxeles de una plantilla de texto puesta en (x0, y0)."""
    return {(x0 + i, y0 + j) for j, r in enumerate(rows) for i, c in enumerate(r) if c in ch}


def chevrons():
    s=Sym()
    for top in (6,15):
        m={};
        for x in range(8,24):
            k=int(abs(x-15.5)-.5); t0=top+(k+1)//2
            for t in range(5): m[x,t0+t]=t
        def sh(x,y,_,m=m):
            t=m[x,y]; L=x<16
            return ([4,3,3,2,1] if L else [3,2,2,1,1])[t]
        s.part(set(m),sh)
    return s

def hacker():
    s=Sym(); m={}
    for j in range(14):
        k=min(j,13-j); 
        for t in range(6): m[6+k+t,9+j]=(j<7,t)
    def sh(x,y,_):
        up,t=m[x,y]
        # Dos caras por brazo, con la arista por el medio del trazo.
        return [2,2,2,3,3,4][t] if up else [4,3,3,1,1,1][t]
    s.part(set(m),sh)
    bar={(x,y) for x in range(17,26) for y in range(19,23)}
    s.part(bar,lambda x,y,_:[4,3,2,1][y-19])
    return s

def skull():
    h=["......hhhh","....hhhhhh","...hhhhhhh","..hhhhhhhh",".hhhhhhhhh",".hhhhhhhhh","hhhhhhhhhh","hhhhhhhhhh","hhhhhhhhhh","hhhhhhhhhh","hhhhhhhhhh",".hhhhhhhhh","..hhhhhhhh","..hhhhhhhh","...hhhhhhh","...hhhhhhh","...hhhhhhh","...hhhhhhh"]
    rows=[r+r[::-1] for r in h]; m=text(rows,6,7,'h'); s=Sym()
    def sh(x,y,mm):
        u,v=(x-15.5)/10.5,(y-15)/9.5
        if y<=17:
            z=math.sqrt(max(0,1-min(1,u*u+v*v))); l=-.55*u-.62*v+.5*z
            return 4 if l>.86 else 3 if l>.55 else 2 if l>.08 else 1
        return 3 if x<11 else 1 if x>20 else 2
    s.part(m,sh)
    # Cuencas hundidas: hueco oscuro y, debajo y a la derecha, el canto que recibe la luz.
    for x0 in (8,18):
        eye=text([".####.","######","######","######",".####."],x0,13)
        for x,y in eye: s.p[x,y]=OUT
        for x in range(x0+1,x0+5): s.p[x,18]=A3
        for x in range(x0+1,x0+5): s.p[x,12]=A1
    for x,y in text([".##.","####"],14,18): s.p[x,y]=OUT
    # Pómulos y dientes: cada diente con su luz a la izquierda.
    for x in range(9,23): s.p[x,20]=A1 if x>18 else A2
    for x in (11,14,17,20):
        for y in (22,23,24): s.p[x,y]=OUT
    return s

def crown():
    # Lisa: tres puntas y el aro, sin gemas.
    rows=["........##........",
          ".......####.......",
          ".......####.......",
          "##.....####.....##",
          "##....######....##",
          "###...######...###",
          "####.########.####",
          "##################",
          "##################",
          "##################",
          "##################"]
    s=Sym(); m=text(rows,7,7)
    def sh(x,y,mm):
        l=(x-1,y) not in mm; r=(x+1,y) not in mm; c=x-7; h=y-7
        if h<=6 and l: return 4
        if h<=6 and r: return 1
        # Cada punta, una cara de luz y otra de sombra que bajan hasta el aro.
        return 3 if c<3 or 6<=c<9 else 1 if c>=15 else 2
    s.part(m,sh)
    s.part({(x,y) for x in range(7,25) for y in range(19,23)},lambda x,y,_:[4,3,2,1][y-19])
    return s

def euro():
    s=Sym()
    # Trazo de grosor constante hasta las puntas: 3 px en las curvas y 4 en el lomo.
    h=[".....########..","...############","..#############",".#####......###",".####..........","####...........","####...........","####...........","####..........."]
    bars={(x,y) for y in (13,14,17,18) for x in range(6,19)}
    s.part(text(h+h[::-1],9,7)|bars,edge)
    return s
def edge(x,y,m):
    u=(x,y-1) not in m; d=(x,y+1) not in m; l=(x-1,y) not in m; r=(x+1,y) not in m
    if (u or l) and not(d or r): return 4 if u and y<10 else 3
    if (d or r) and not(u or l): return 1
    return 3 if (u or l) else 2

def tools(hs=7,d0=7,d1=13,c=5,R=5.3,nw=2,hw=3,tail=15):
    s=Sym()
    S=lambda x,y:x+y-31; D=lambda x,y:x-y
    # Llave: de abajo a la derecha a la boca abierta de arriba a la izquierda.
    w=where(lambda u,v:(abs(u-v)<=hw and -9<=u+v<=tail) or (math.hypot(u+c,v+c)<=R and not(abs(u-v)<=nw and u+v<-2*c+1)))
    s.part(w,lambda x,y,m:(3 if D(x,y)>=1 else 2 if D(x,y)>=-1 else 1) if S(x,y)>-3 else bevel(x,y,m,3,3,1) if S(x,y)<-2*c else bevel(x,y,m,3,2,1))
    h=where(lambda u,v:abs(u+v)<=hw and -tail<=u-v<=8)
    s.part(h,lambda x,y,m:3 if S(x,y)<=-1 else 2 if S(x,y)<=1 else 1)
    hd=where(lambda u,v:d0<=(u-v)<=d1 and abs(u+v)<=hs)
    s.part(hd,lambda x,y,m:4 if D(x,y)>=d1-1 and S(x,y)<hs-4 else 1 if D(x,y)<=d0+1 or S(x,y)>=hs-1 else 3 if S(x,y)<0 else 2)
    return s

def cup():
    s=Sym()
    for sg in (-1,1):
        s.part(where(lambda u,v:1.6<math.hypot(u-sg*6.5,v+4)<=3.7),lambda x,y,m,sg=sg:(4 if y<10 else 3 if x<9 else 2) if sg<0 else (3 if y<10 else 1 if x>22 else 2))
    col=lambda x,a,b:[4,3,3,2,2,1][min(5,int((x-a)*6/(b-a+1)))]
    foot=text(["....####....","....####....","...######...","..########.."],10,19)
    s.part(foot,lambda x,y,m:col(x,12,19) if y<22 else 3 if x<15 else 2 if x<18 else 1)
    bowl=text(["############","############","############","############","############",".##########.",".##########.","..########..","...######..."],10,10)
    s.part(bowl,lambda x,y,m:col(x,10,21))
    s.part({(x,y) for x in range(9,23) for y in (7,8)},lambda x,y,m:(4 if x<18 else 3) if y==7 else (3 if x<14 else 2 if x<20 else 1))
    s.part({(x,y) for x in range(11,21) for y in (23,24)},lambda x,y,m:(4 if x<15 else 3) if y==23 else (2 if x<18 else 1))
    return s

def shield():
    s=Sym()
    h=["....####","########","########","########","########","########","########","########","########",".#######",".#######","..######","..######","...#####","....####",".....###","......##",".......#"]
    m=text([r+r[::-1] for r in h],8,8)
    er=lambda q:{p for p in q if all((p[0]+a,p[1]+b) in q for a,b in((1,0),(-1,0),(0,1),(0,-1)))}
    i1=er(m); i2=er(i1); i3=er(i2)
    def sh(x,y,_):
        L=x<16
        if (x,y) not in i2: # marco
            return (4 if y<10 else 3) if L else (3 if y<10 else 1)
        if (x,y) not in i3: return 1 if L else 0
        return 3 if L else 2
    s.part(m,sh)
    return s

def star(R=11.2, r=5.0, cy=0.0, foot=(7.6, 11.0), crotch=5.6):
    # Las dos patas de abajo se alargan un poco: con las medidas exactas, en tan pocos píxeles se ven más cortas.
    s = Sym()
    P = []
    for k in range(10):
        a = -math.pi / 2 + k * math.pi / 5
        q = R if k % 2 == 0 else r
        P.append((q * math.cos(a), q * math.sin(a)))
    P[4], P[6], P[5] = foot, (-foot[0], foot[1]), (0, crotch)

    def inside(u, v):
        c = False
        for i in range(10):
            (x1, y1), (x2, y2) = P[i], P[i - 1]
            if (y1 > v) != (y2 > v) and u < (x2 - x1) * (v - y1) / (y2 - y1) + x1:
                c = not c
        return c
    m = where(lambda u, v: inside(-abs(u), v - cy))
    angles = [math.atan2(p[1], p[0]) % (2 * math.pi) for p in P]

    def shade(x, y, _):
        a = math.atan2(y - 15.5 - cy, x - 15.5) % (2 * math.pi)
        # Diez caras, dos por punta: cada una con un tono según mire a la luz.
        for k in range(10):
            a0, a1 = angles[k], angles[(k + 1) % 10]
            if (a - a0) % (2 * math.pi) < (a1 - a0) % (2 * math.pi):
                return [2, 3, 1, 2, 1, 2, 1, 3, 2, 4][k]
        return 2
    s.part(m, shade)
    return s

def bolt():
    rows=["......#######.",".....#######..",".....#######..","....#######...","....#######...","...#######....","...#######....","..###########.","..##########..",".##########...",".....#####....","....#####.....","....####......","...####.......","...###........","..###.........","..##..........","..#..........."]
    s=Sym(); m=text(rows,9,7)
    def sh(x,y,mm):
        a=x
        while (a-1,y) in mm: a-=1
        b=x
        while (b+1,y) in mm: b+=1
        if (x,y-1) not in mm and x>a+1: return 4 if y in(7,) else 3
        t=(x-a)/(b-a+1)
        return 4 if x==a else 1 if x==b or (x,y+1) not in mm and y in (15,16) else 3 if t<.5 else 2
    s.part(m,sh)
    return s

def check():
    s=Sym(); m={}
    for i in range(16):
        x=8+i; k=i-5; top=(16+k) if k<0 else 16-k
        for t in range(6): m[x,top+t+2]=(k<0,t)
    s.part(set(m),lambda x,y,_:([3,3,3,1,1,1] if m[x,y][0] else [4,3,3,2,2,1])[m[x,y][1]])
    return s


# id del logro -> su símbolo.
SYMBOLS = {"wins": cup, "three_stars": shield, "kills": skull, "turrets": tools, "upgrades": chevrons,
           "grand_admiral": crown, "max_turrets": star, "sold": euro, "powers": bolt,
           "perfect_waves": check, "hacker": hacker}

# Los del aviso, a su tamaño: cada cifra es un tono de la rampa y el punto, transparente.
ICONS = {
    "wins": ["..44443333..",
             "4.43332221.1",
             "4.43332221.1",
             ".3433322211.",
             "...433221...",
             "....3321....",
             ".....32.....",
             ".....32.....",
             "...433221...",
             "..33222111.."],
    "three_stars": ["4444433333",
                    "4133322201",
                    "4133322201",
                    "4133322201",
                    "4133322201",
                    "4133322201",
                    ".41332201.",
                    ".41332201.",
                    "..413201..",
                    "...4321...",
                    "....31...."],
    "kills": ["...444333...",
              "..44433332..",
              ".4443333222.",
              "443333332221",
              "3...3322...1",
              "3...3322...1",
              "3...3..2...1",
              ".3333..2211.",
              "..33.22.11..",
              "..33.22.11.."],
    "turrets": ["..33....44..",
                "...33..4433.",
                "3..33.343322",
                "33333..33221",
                ".3332.332.1.",
                "....332.....",
                "...332.2....",
                "..332.332...",
                ".332...332..",
                "332.....332.",
                "21.......21."],
    "upgrades": ["....43....",
                 "..443322..",
                 "4433322211",
                 "332....211",
                 "2........1",
                 "..........",
                 "....43....",
                 "..443322..",
                 "4433322211",
                 "332....211",
                 "2........1"],
    "grand_admiral": [".....43.....",
                      ".....43.....",
                      "4...4321...1",
                      "43..4321..31",
                      "433433223221",
                      "433333222211",
                      "433333222211",
                      "............",
                      "444444433333",
                      "222222211111"],
    "max_turrets": [".....43.....",
                    ".....43.....",
                    "....4432....",
                    "333344323332",
                    ".2233433221.",
                    "..22332211..",
                    "..11232221..",
                    ".1112..2211.",
                    ".112....221.",
                    ".11......21."],
    "sold": ["....444433",
             "..33333321",
             ".333....11",
             ".32.......",
             "3333333...",
             ".32.......",
             ".32.......",
             "3333333...",
             ".32.......",
             ".333....33",
             "..33333321",
             "....222211"],
    "powers": ["...44443",
               "...4332.",
               "..43321.",
               "..4332..",
               ".43321..",
               ".4333332",
               "4333321.",
               "...4321.",
               "..4321..",
               "..421...",
               ".421....",
               ".41....."],
    "perfect_waves": ["...........4",
                      "..........43",
                      ".........433",
                      "3.......4332",
                      "33.....4332.",
                      "333...4332..",
                      "1333.4332...",
                      ".1334332....",
                      "..13332.....",
                      "...132......"],
    "hacker": ["233.........",
               ".233........",
               "..234.......",
               "...234......",
               "...421......",
               "..421.......",
               ".421..444444",
               "421...222222"],
}


def write_icons():
    """Los iconos del aviso: 16x16, transparentes y centrados."""
    for ach_id, rows in ICONS.items():
        im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
        x0, y0 = (16 - len(rows[0])) // 2, (16 - len(rows)) // 2
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != ".":
                    im.putpixel((x0 + x, y0 + y), tuple(GOLD[int(ch)]))
        im.save(os.path.join(ICON_DIR, ach_id + ".png"))


def margins(sym):
    """Hueco a cada lado del lienzo y aire hasta el canto (radio 15,8), contando el contorno."""
    ink = [q for q in sym.p if sym.p[q] != OUT]
    xs, ys = [q[0] for q in ink], [q[1] for q in ink]
    air = 15.8 - max(math.hypot(x - 15.5, y - 15.5) + 0.5 for x, y in sym.p)
    return "izq %d der %d arriba %d abajo %d aire %.1f" % (min(xs), 31 - max(xs), min(ys), 31 - max(ys), air)


if __name__ == "__main__":
    for name, draw in SYMBOLS.items():
        print(name, margins(draw()))
