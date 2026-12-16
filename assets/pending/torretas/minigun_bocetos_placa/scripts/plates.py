"""Bocetos de placa de la Minigun. Reutiliza el generador del juego sin tocar el cañón."""
import sys, os
sys.path.insert(0,'scripts/tools')
import make_minigun as m
from PIL import Image
S=sys.argv[1]
m.PAL.update({'v':'2a0712','V':'6b0f26','k':'1c2130','K':'272c3a'})
O=m.octagon
N8=[(a,b) for a in(-1,0,1) for b in(-1,0,1) if a or b]
def side(x,y,c=15.5):
    """Cara del octógono: luz 2 (arriba/izq), 1 (media), 0 (abajo/der)."""
    dx,dy=x-c,y-c
    s=-(dx+dy)
    return s
def ring(g,outer,inner,tones,outline=True):
    """Marco de una pieza entre dos octógonos: cara según la luz; tones=(claro,medio,oscuro)."""
    M=outer-inner
    for (x,y) in M:
        edge=any((x+a,y+b) not in outer for a,b in m.N4)
        inn=any((x+a,y+b) in inner for a,b in m.N4)
        if edge or inn: g.put(x,y,'O');continue
        dx,dy=x-15.5,y-15.5
        s=dx+dy
        t=tones[0] if s<-9 else tones[2] if s>9 else tones[1]
        g.put(x,y,t)
def bevel(g,mask,face,light,dark):
    m.raised(g,mask,face,light,dark)

def inner_wine(g,inner,face='V',light='a',dark='z'):
    for (x,y) in inner:
        if any((x+a,y+b) not in inner for a,b in m.N4): g.put(x,y,'O');continue
        up=any((x+a,y+b) not in inner for a,b in((-1,0),(0,-1),(-1,-1)))
        dn=any((x+a,y+b) not in inner for a,b in((1,0),(0,1),(1,1)))
        g.put(x,y,light if up and not dn else dark if dn and not up else face)
def granate():
    g=m.Grid()
    i=O(5,5,26,26,8)
    ring(g,O(1,1,30,30,9),i,('3','2','1'))
    inner_wine(g,i)
    return g
def granate2():
    """Todo el blindaje granate: marco oscuro fino y centro de metal oscuro."""
    g=m.Grid()
    i=O(7,7,24,24,7)
    inner_wine(g,O(1,1,30,30,9))
    bevel(g,i,'1','2','k')
    return g
def canal():
    g=m.Grid()
    bevel(g,O(1,1,30,30,9),'1','2','K')
    c=O(5,5,26,26,8)
    for p in c: g.put(p[0],p[1],'O')
    c2=O(6,6,25,25,8)
    c3=O(7,7,24,24,8)
    for (x,y) in c2-c3: g.put(x,y,'a')
    for (x,y) in c3: g.put(x,y,'O')
    bevel(g,c3,'K','1','k')
    return g
def aletas(groove='O'):
    g=m.Grid()
    o=O(1,1,30,30,9); i=O(7,7,24,24,7)
    ring(g,o,i,('3','2','1'))
    def both(x,y,ch):
        for X in (x,31-x):
            for Y in (y,31-y):
                if (X,Y) in o-i: g.put(X,Y,ch)
    for x in (12,15):
        for y in range(2,7): both(x,y,groove)
    for y in (12,15):
        for x in range(2,7): both(x,y,groove)
    for d in (-4,0,4):
        for t in range(0,16):
            for e in (0,1):
                x=t+ (d+e)//2 ; 
        for x in range(2,14):
            y=x-d
            if 0<=y<16 : both(x,y,groove)
    bevel(g,i,'1','2','k')
    return g
def aletas_r(): return aletas('a')

m.PAL.update({'r':'7c1430','R':'5c0e24','s':'440a1a'})
def fring(g,outer,inner,tones,line=True):
    """Como ring, pero sin línea interior si line=False."""
    for (x,y) in outer-inner:
        edge=any((x+a,y+b) not in outer for a,b in m.N4)
        inn=line and any((x+a,y+b) in inner for a,b in m.N4)
        if edge or inn: g.put(x,y,'O');continue
        s=x+y-31
        g.put(x,y,tones[0] if s<-9 else tones[2] if s>9 else tones[1])
def g_granate():
    """Blindaje granate por caras dentro de un marco fino de metal; centro elevado de metal."""
    g=m.Grid()
    a=O(1,1,30,30,9);b=O(4,4,27,27,8);c=O(9,9,22,22,5)
    fring(g,a,b,('3','2','1'),False)
    fring(g,b,c,('r','R','s'),False)
    for (x,y) in b:
        if any((x+i,y+j) not in b for i,j in m.N4): g.put(x,y,'O')
    bevel(g,c,'1','2','K')
    return g
def g_canal():
    """Acero oscuro con un canal de luz apagada que da la vuelta entera junto al borde."""
    g=m.Grid()
    a=O(1,1,30,30,9);b=O(4,4,27,27,8);c=O(5,5,26,26,8);d=O(6,6,25,25,7)
    fring(g,a,b,('2','1','K'),False)
    for (x,y) in b: g.put(x,y,'O')
    ins=O(5,5,26,26,8); ins2=O(7,7,24,24,7)
    for (x,y) in ins-ins2: g.put(x,y,'a')
    for (x,y) in ins2: g.put(x,y,'O')
    bevel(g,ins2,'K','1','k')
    return g
def g_disip():
    """Disipador: corona de aletas de refrigeración en acero oscuro y disco elevado."""
    g=m.Grid()
    o=O(1,1,30,30,9); i=O(6,6,25,25,8)
    fring(g,o,i,('2','1','K'))
    def both(x,y,ch):
        for X in (x,31-x):
            for Y in (y,31-y):
                if (X,Y) in o-i: g.put(X,Y,ch)
    for q in (13,):
        for t in range(1,7): both(q,t,'O');both(t,q,'O')
    for t in range(2,14):
        for d in (-3,3):
            if 0<=t-d<16: both(t,t-d,'O')
    bevel(g,i,'1','2','K')
    return g
def g_marco():
    """Marco de metal de siempre y centro de acero oscuro: solo contraste, sin acento."""
    g=m.Grid()
    a=O(1,1,30,30,9);b=O(5,5,26,26,8)
    fring(g,a,b,('r','R','s'),False)
    for (x,y) in b: g.put(x,y,'O')
    bevel(g,b,'K','1','k')
    return g
P={'0_actual':m.plate,'granate':g_granate,'coraza':g_marco,'disipador':g_disip}
if __name__=='__main__':
    can=m.cannon(0).image()
    out=Image.new('RGBA',(len(P)*200,3*200),(24,10,18,255))
    for i,(n,f) in enumerate(P.items()):
        b=f().image(); b.save(f'{S}/b/{n}.png')
        u=b.copy();u.alpha_composite(can)
        r=b.resize((192,192),0); big=can.resize((192*2,192*2),0).rotate(-60,Image.NEAREST).resize((192,192),Image.BOX); r.alpha_composite(big)
        for k,t in enumerate((b.resize((192,192),0),u.resize((192,192),0),r)): out.alpha_composite(t,(i*200+4,k*200+4))
    out.save(S+'/plates.png')
