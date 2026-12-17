"""Minigun nivel 2, ronda 2. Lienzo 44x48, centro de la placa entre (21,22) y (23,24)."""
import math,sys
from PIL import Image
W,H=44,52; CX,CY=22,27
N4=((1,0),(-1,0),(0,1),(0,-1))
BASE={'O':'0c0e16','1':'343a4a','2':'606a7c','3':'96a2b6','4':'d2dceb','k':'1c202c'}
# luz: e apagada oscura, f apagada, g borde, h principal, i claro, j casi blanco. pintura: p q r s (oscuro a claro)
LIME=dict(e='141c08',f='2a3c0c',g='5a8a10',h='b4f01e',i='e6ff8c',j='fcffe6')
IVORY=dict(e='22101a',f='48222e',g='d08a48',h='ffdc8c',i='fff3cc',j='ffffff')
MINT=dict(e='06201e',f='0c4440',g='12907e',h='2af5c4',i='a8ffe8',j='f2fffb')
REDL=dict(e='24060f',f='4a0a1c',g='961432',h='ff3c5a',i='ffaabe',j='fff0f4')
CRIM=dict(p='3c0a18',q='6e1226',r='a81e38',s='e0485a')
GUN=dict(p='1c202c',q='343a4a',r='4a5266',s='7c889c')
class G:
    def __init__(s): s.r=[['.']*W for _ in range(H)]
    def set(s,u,v,c):
        x,y=u+CX,v+CY
        if c!='.' and 0<=x<W and 0<=y<H: s.r[y][x]=c
    def put(s,u,v,t):
        for i,c in enumerate(t): s.set(u+i,v,c)
    def get(s,u,v):
        x,y=u+CX,v+CY
        return s.r[y][x] if 0<=x<W and 0<=y<H else '.'
    def mirror(s,dark={'4':'3','3':'2','s':'r'}):
        """mitad izquierda (u<0) a la derecha"""
        for y in range(H):
            for x in range(CX): c=s.r[y][x]; s.r[y][W-1-x]=dark.get(c,c)
    def outline(s):
        src=[r[:] for r in s.r]
        for y in range(H):
            for x in range(W):
                if src[y][x]=='.' and any(0<=x+a<W and 0<=y+b<H and src[y+b][x+a] not in '.O' for a,b in N4): s.r[y][x]='O'
    def img(s,pal):
        P={**BASE,**pal}; im=Image.new('RGBA',(W,H)); p=im.load()
        for y in range(H):
            for x in range(W):
                c=s.r[y][x]
                if c!='.': h=P[c]; p[x,y]=(int(h[:2],16),int(h[2:4],16),int(h[4:],16),255)
        return im
def region(f,u0=-22,u1=0,v0=-27,v1=25): return {(u,v) for u in range(u0,u1) for v in range(v0,v1) if f(u,v)}
def relief(g,m,t='1234',top=1,left=1,bot=1,half=True):
    """pieza en relieve: contorno, canto claro arriba/izq., cara y canto oscuro abajo. half: la pieza sigue en u>=0"""
    inside=lambda p:p in m or (half and p[0]>=0 and (-1-p[0],p[1]) in m)
    for (u,v) in m:
        if not all(inside((u+a,v+b)) for a,b in N4): g.set(u,v,'O');continue
        up=min((k for k in range(1,6) if not inside((u,v-k))),default=9)-1
        dn=min((k for k in range(1,6) if not inside((u,v+k))),default=9)-1
        lf=min((k for k in range(1,6) if not inside((u-k,v))),default=9)-1
        c=t[3] if up<=top else t[2] if lf<=left or up<=top+1 else t[0] if dn<=bot else t[1]
        g.set(u,v,c)
def E(k,lat,lit):
    """luz con balas: k mod 4 en la dirección de avance; lat 0 centro, 1 borde"""
    if not lit: return 'f' if lat==0 else 'e'
    return {0:'ji',3:'ih'}.get(k%4,'hg')[lat]
def lane(g,cells,lit,box=True):
    """cells {(u,v):(k,lat)} con contorno"""
    if box:
        for (u,v) in cells:
            for a,b in N4:
                if (u+a,v+b) not in cells and u+a<0: g.set(u+a,v+b,'O')
    for (u,v),(k,l) in cells.items(): g.set(u,v,E(k,l,lit))
def tubes(g,v0,v1,hw,n,spin,gap=.28):
    """haz de n tubos gordos de semiancho hw (sin contorno)"""
    for v in range(v0,v1):
        g.set(-hw-1,v,'O'); g.set(hw,v,'O')
        for u in range(-hw,hw):
            q=(u+.5)/hw; a=math.asin(q); l=(a/math.tau*n+spin)%1
            if l<gap: g.set(u,v,'O');continue
            t=(l-gap)/(1-gap)
            if v==v0: g.set(u,v,'O' if abs(t-.5)<.34 else '2'); continue
            L=.9-2*abs(t-.35)-.6*q
            g.set(u,v,'4' if L>.75 else '3' if L>.3 else '2' if L>-.15 else '1')
def oct(a,c): # octógono centrado: |u|,|v| <= a ; suma <= c (medidas a centro de píxel)
    return lambda u,v:(abs(u+.5)<=a and abs(v+.5)<=a and abs(u+.5)+abs(v+.5)<=c)
def ringtone(u,v):
    s=u+v+1
    return '3' if s<-9 else '1' if s>9 else '2'
def full(f): return {(u,v) for u in range(-22,22) for v in range(-24,24) if f(u,v)}


def ringband(g,v,w,t='1234',h=3):
    """aro que rodea un cilindro: canto claro, cara y sombra, con la luz a la izquierda"""
    n=2*w-2
    rows=[t[3]*(n//2-1)+t[2]*(n-(n//2-1)-2)+t[1]*2, t[2]+t[1]*(n-3)+t[0]*2, t[1]+t[0]*(n-1)]
    if h==2: rows=[rows[0],rows[2]]
    if h==4: rows=[rows[0],rows[1],rows[1],rows[2]]
    for k,r in enumerate(rows): g.put(-w,v+k,'O'+r+'O')
    for u in range(-w+1,w-1): 
        g.set(u,v-1,'O'); g.set(u,v+len(rows),'O')
def baseplate(g,paint=False):
    """placa de nivel 2: canto de metal, canal con ocho tramos de color y plataforma"""
    for (u,v) in full(oct(14.5,20.5)): g.set(u,v,'O' if not oct(13.5,19.5)(u,v) else ringtone(u,v))
    for p in full(oct(11.5,16.5)): g.set(*p,'O')
    for (u,v) in full(oct(10.5,15.5)):
        a,b=abs(u+.5),abs(v+.5); hi,lo=max(a,b),min(a,b)
        on=lo<3.6 or abs(a-b)<3.2
        g.set(u,v,'g' if on else 'f')
    for p in full(oct(8.5,12.5)): g.set(*p,'O')
    for p in full(oct(7.5,11.5)): g.set(*p,'1')
def path_lane(pts,th,k0,fr,L):
    pass
def muzzle(g,v0,hw,fr,rw,t='1234',h=3,n=4,ln=4):
    """puntas de los tubos asomando por delante de la corona"""
    tubes(g,v0,v0+ln,hw-1,n,fr/4,.3); g.put(-hw+1,v0-1,'O'*(2*hw-2)); ringband(g,v0+ln,rw,t,h)
# ============================================================ 1 HÉLICE
def helice(fr,lit=True):
    g=G()
    # cuna en U: la media luna, dada la vuelta, abraza el rotor
    A=lambda u:-u
    cradle=region(lambda u,v: A(u)<=17 and -10<=v<=18 and A(u)+v<=28 and v-(-A(u))>=2 and A(u)-v<=22 and (A(u)>=8 or v>=7))
    horn=region(lambda u,v: 12<=A(u)<=17 and -17+(17-A(u))<=v<=0)
    cradle=(cradle-{p for p in cradle if -p[0]-p[1]>20 and -p[0]<12})|horn
    relief(g,cradle,top=1,left=1,bot=1)
    for v in range(-13,-6):
        for u in range(-17,-11):
            if g.get(u,v)=='2' and g.get(u+1,v)=='O': g.set(u,v,'1')
    c={}
    for u in range(-8,0):
        for i in range(3): c[(u,11+i)]=(-u-fr+1,0 if i==1 else 1)
    for d in range(0,4):            # tramo de 45°: 4 px por columna
        for i in range(4): c[(-9-d,10-d+i)]=(9+d-fr+1,0 if i in(1,2) else 1)
    for v in range(-4,8):
        for i in range(3):
            if (-13+i,v) not in c: c[(-13+i,v)]=(13+(7-v)-fr+1,0 if i==1 else 1)
    for d in range(0,4):
        for i in range(4):
            p=(-12+d,-5-d+i)
            if p not in c: c[p]=(25+d-fr+1,0 if i in(1,2) else 1)
    lane(g,c,lit)
    g.mirror()
    hw=7
    for v in range(-17,7):
        g.set(-hw-1,v,'O'); g.set(hw,v,'O')
        for u in range(-hw,hw):
            q=(u+.5)/hw; row=(v+(u+20)//2+2*fr)%8
            if row in(0,4): c='O'
            elif row in(1,2,3):
                if not lit: c='f' if abs(q)<.75 else 'e'
                else: c='j' if -.6<q<.1 and row==2 else 'i' if -.75<q<.3 else 'h' if abs(q)<.88 else 'g'
            else:
                L=.75-abs(q+.35)*1.1-(row-5)*.12; c='4' if L>.6 else '3' if L>.28 else '2' if L>-.25 else '1'
            g.set(u,v,c)
    muzzle(g,-24,7,fr,9); ringband(g,6,9,h=2)
    g.outline(); return g
def helice_plate():
    g=G(); baseplate(g); return g
# ============================================================ 2 COLECTOR
def capsule(g,u0,v0,w,h,lit,half=False,k=0):
    """depósito: culote de metal abajo y cristal con luz arriba; esquinas cortadas"""
    for a in range(-1,w+1):
        for b in range(-1,h+1):
            if (a in(-1,w) and b in(-1,h)): continue
            if u0+a<0: g.set(u0+a,v0+b,'O')
    for a in range(w):
        for b in range(h):
            if u0+a>=0: continue
            if (a in(0,w-1)) and b in(0,h-1) and not(half and a==w-1): g.set(u0+a,v0+b,'O'); continue
            if b>=h-2: c=('4' if a<2 else '3') if b==h-2 else '2'
            elif b==h-3: c='O'
            else:
                e=a==0 or (a==w-1 and not half) or b==h-4
                core=1<=a<=(w-1 if half else w-2) and 1<=b<=h-5
                c=('e' if e else 'f') if not lit else 'g' if e else ('j' if a==1 and b<=2 or (k%4==0 and b<=3 and a<=2) else 'i' if k%4 in(0,3) else 'h') if core else 'h'
            g.set(u0+a,v0+b,c)
def colector(fr,lit=True):
    g=G(); A=lambda u:-u
    body=region(lambda u,v:-8<=v<=10 and A(u)<=(8 if v<-5 else min(16,8+v+5)) and A(u)+v<=22)
    relief(g,body,'pqrs',top=1,left=1,bot=1)
    L0={};L1={};L2={}
    for v in range(-8,9): L0[(-1,v)]=(-v-fr,0)
    for v in range(-8,7):
        x=max(3,min(7,3+(v+3)))
        for i in (0,1): L1[(-x-1+i,v)]=(-v-fr,0 if i==1 else 1)
    for v in range(-8,3):
        x=max(6,min(13,6+(v+7)))
        for i in (0,1): L2[(-x-1+i,v)]=(-v-fr,0 if i==1 else 1)
    for c in (L2,L1,L0): lane(g,c,lit)
    # cantos de luz en las planchas entre conductos
    for (u,v) in list(body):
        if g.get(u,v)=='q' and g.get(u-1,v)=='O' and v>-3: g.set(u,v,'r')
    capsule(g,-17,2,6,8,lit,k=-2-fr); capsule(g,-10,6,5,8,lit,k=-6-fr); capsule(g,-3,9,3,8,lit,True,k=-9-fr)
    g.mirror()
    tubes(g,-23,-8,6,4,fr/4,.28); g.put(-7,-24,'O'*14)
    ringband(g,-19,8,'pqrs',4); ringband(g,-10,9,'pqrs',3)
    g.outline(); return g
def colector_plate():
    g=G(); baseplate(g); return g
# ============================================================ 3 RODILLO
def rodillo(fr,lit=True):
    g=G(); A=lambda u:-u
    # capó: mete las balas en el cañón
    hood=region(lambda u,v:-9<=v<=2 and A(u)<=min(16,9+v+9))
    relief(g,hood,top=1,left=1,bot=1)
    # rodillo en forma de tonel: siete pistas de balas
    v0=7
    half=lambda a:8 if a<=8 else 7 if a<=12 else 6 if a<=14 else 5 if a==15 else 4
    for a in range(1,18):
        h=half(a)
        for v in range(v0-h,v0+h+1): g.set(-a,v,'O')
    for a,tt in ((16,'4321'),(15,'3211')):
        h=half(a)-1 if a==16 else half(a)
        for v in range(v0-h,v0+h+1):
            d=(v-v0)/h; g.set(-a,v,tt[0] if d<-.5 else tt[1] if d<.1 else tt[2] if d<.6 else tt[3])
    for n,(u0,w) in enumerate(((-2,2),(-6,3),(-10,3),(-14,3))):
        R=half(-u0)-1
        for v in range(v0-R,v0+R+1):
            y=(v-v0)/(R+.5); a=math.asin(y)/math.pi*4.0
            k=(a+fr/4+(n%2)*.5)%1; on=.2<k<.82; edge=abs(y)>.74; mid=.36<k<.66
            if w==2: # pista central de 4 px
                c=('ij' if mid and not edge else 'hi' if not edge else 'gh') if lit and on else ('ff' if on else 'ee')
            elif lit: c=('iji' if mid and not edge else 'hih' if not edge else 'ghg') if on else 'eee'
            else: c='fff' if on else 'eee'
            g.put(u0,v,c)
    g.mirror()
    # yugo que sujeta el rodillo
    muzzle(g,-24,7,fr,9)
    tubes(g,-16,-9,6,4,fr/4,.28); ringband(g,-9,9,h=3)
    for i,c in enumerate('ghijjihg' if lit else 'effffffe'): g.set(-4+i,-3,c); g.set(-4+i,-4,'O'); g.set(-4+i,-2,'O')
    g.set(-5,-3,'O'); g.set(4,-3,'O')
    g.outline(); return g
def rodillo_plate():
    g=G(); baseplate(g); return g
def mount(b,c):
    im=b.copy(); im.alpha_composite(c); return im
PALS={'lima':{**LIME,**GUN},'marfil':{**IVORY,**CRIM},'menta':{**MINT,**GUN},'rojo':{**REDL,**CRIM}}
DES=[('helice',helice,helice_plate,'lima'),('colector',colector,colector_plate,'marfil'),('rodillo',rodillo,rodillo_plate,'menta')]
if __name__=='__main__':
    K=9; o=Image.new('RGBA',(3*W*K,2*H*K+100),(24,22,44,255))
    for j,lit in enumerate((True,False)):
        for i,(n,f,p,c) in enumerate(DES):
            t=mount(p().img(PALS[c]),f(1,lit).img(PALS[c]))
            o.alpha_composite(t.resize((W*K,H*K),0),(i*W*K,j*H*K)); o.alpha_composite(t.resize((W*2,H*2),0),(i*W*K+30+j*120,2*H*K))
    o.save(sys.argv[1])
