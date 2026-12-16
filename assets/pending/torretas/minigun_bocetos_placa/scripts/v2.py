"""Minigun v2: media luna de tramos rectos, prótesis y placa con plataforma."""
import sys
sys.path.insert(0,'scripts/tools')
import make_minigun as m
from PIL import Image
S=sys.argv[1]
m.PAL.update({'P':'7c1430','Q':'5c0e24','R':'440a1a','v':'24060f','r':'6e1230','k':'1c2130','K':'272c3a'})
G=m.Grid; N4=m.N4; O=m.octagon
def outline_fill(g,mask,ch):
    for (x,y) in mask: g.put(x,y,'O' if any((x+a,y+b) not in mask and x+a<16 for a,b in N4) else ch(x,y))
# --- cuerpo: plano en el centro, hombro a 45 y ala vertical
TOP={**{x:11 for x in range(10,16)},**{x:21-x for x in range(3,10)},2:19}
BOT={**{x:22 for x in range(12,16)},**{x:34-x for x in range(8,12)},**{x:26 for x in range(3,8)},2:25}
def body(g):
    mask={(x,y) for x in TOP for y in range(TOP[x],BOT[x]+1)}
    def tone(x,y):
        t=y-TOP[x]; b=BOT[x]-y
        diag=3<x<10
        if t<=(2 if diag else 1): return '4'
        if x==3 or t<=(3 if diag else 2): return '3'
        if b==1 and not 7<x<12: return '1'
        return '2'
    outline_fill(g,mask,tone)
STOP={**{x:15 for x in range(11,16)},**{x:26-x for x in range(6,11)}}
def slot(g,frame,on=True):
    for x,y in STOP.items():
        h=3 if x>=11 else 4
        k=(x-frame)%4
        col={0:'cwc',3:'bcb'}.get(k,'aba') if on else 'vzz'
        if h==4: col={'cwc':'cwwc','bcb':'bccb','aba':'abba','vzz':'vzzz'}[col]
        if x==6: col=col[:3]
        g.put(x,y,'O')
        for i,ch in enumerate(col): g.put(x,y+1+i,ch)
        g.put(x,y+1+len(col),'O')
    for y in range(STOP[6],STOP[6]+5): g.put(5,y,'O')
def drum(g):
    """Tambor de munición bajo la media luna: tres celdas, con una franja apagada en las de los lados."""
    for x in range(9,16):
        col='O43221O' if x>9 else '.OOOOO.'
        for i,ch in enumerate(col): g.put(x,22+i,ch)
    for y in range(23,28): g.put(13,y,'O')
    if DRUM_RED: g.put(10,25,'aaa')
DRUM_RED=True
def pistons(g):
    """Amortiguadores a los lados del cuello: una camisa de 2 px con una junta, del aro de en medio al hombro."""
    g.put(7,4,'OOOO')
    for y in range(5,13): g.put(7,y,'O32O')
    g.put(8,5,'43')
    g.put(7,8,'OOOO')
def cannon(frame,on=True,extra=True):
    g=G()
    if extra: drum(g); pistons(g)
    body(g)
    slot(g,frame,on)
    m.mirror(g)
    m.neck(g,frame/4)
    m.close_outline(g)
    return g
def ringlight(g,outer,inner,tones):
    for (x,y) in outer-inner:
        if any((x+a,y+b) not in outer for a,b in N4): g.put(x,y,'O');continue
        s=x+y-31; g.put(x,y,tones[0] if s<-9 else tones[2] if s>9 else tones[1])
def disk(r): return {(x,y) for x in range(32) for y in range(32) if (x-15.5)**2+(y-15.5)**2<=r*r}
def surf(g,mask,face='1',light='2',dark='K'):
    """Superficie elevada: contorno, bisel y sombra sobre la base."""
    for (x,y) in mask:
        for q in ((x+1,y+1),(x+1,y),(x,y+1)):
            if q not in mask and g.get(*q) not in '.O': g.put(q[0],q[1],'1')
    m.raised(g,mask,face,light,dark)
def sym(g,pts):
    for (x,y,ch) in pts:
        for X in (x,31-x):
            for Y in (y,31-y): g.put(X,Y,ch)
def p1():
    """Plataforma octogonal con esquineras de luz apagada que doblan con ella."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    o=O(4,4,27,27,7); surf(g,o)
    i=O(5,5,26,26,7); j=O(6,6,25,25,7); k=O(7,7,24,24,7)
    for (x,y) in i-k:
        d=min(abs(x-15.5),abs(y-15.5))
        if d>3.6: g.put(x,y,'a' if (x,y) not in j or True else 'O')
    for (x,y) in k:
        if any((x+a,y+b) not in k for a,b in N4): g.put(x,y,'O')
    return g
def p2():
    """Plato giratorio redondo: canal oscuro con ocho tramos de luz y disco elevado."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    for p in disk(12.3): g.put(*p,'O')
    import math
    for (x,y) in disk(11.4)-disk(9.6):
        a=(math.degrees(math.atan2(y-15.5,x-15.5))+360)%45
        g.put(x,y,'a' if 8<a<37 else '1')
    surf(g,disk(9.4))
    return g
def p3():
    """Garras: cuatro bloques a 45 que sujetan una plataforma oscura a la base."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    surf(g,O(5,5,26,26,7))
    pts=[]
    for x in range(16):
        for y in range(16):
            s_,d=x+y,abs(x-y)
            if 10<=s_<=17 and d<=5:
                edge=s_ in(10,17) or d==5
                pts.append((x,y,'O' if edge else 'a' if 13<=s_<=14 and d<=3 else '3' if s_<13 else '2'))
    sym(g,pts)
    return g
def p4():
    """Superficie con la forma de la torreta: cuatro brazos hasta el borde y luz en las esquinas."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    sq=O(8,4,23,27,3)|O(4,8,27,23,3)
    surf(g,sq)
    pts=[]
    for x in range(16):
        for y in range(16):
            pass
    sym(g,[(x,y,'a') for x,y in ((9,7),(9,8),(8,9),(7,9),(10,6),(6,10),(9,6),(6,9),(8,8))])
    return g
def p5():
    """Base, canal oscuro octogonal con una barra de luz por esquina y plataforma elevada."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    o=O(4,4,27,27,8)
    for p in o: g.put(*p,'O')
    for (x,y) in O(5,5,26,26,8)-O(7,7,24,24,8):
        d=abs(abs(x-15.5)-abs(y-15.5))
        g.put(x,y,'a' if d<=4.5 else 'O' if d<=5.5 else '1')
    surf(g,O(7,7,24,24,7))
    return g
def p6(center='1'):
    """Base de metal con la luz alrededor, un faro apagado en cada chaflán y plataforma elevada oscura."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    surf(g,O(5,5,26,26,7),center,'2','K')
    pts=[]
    for x in range(16):
        for y in range(16):
            s_,d=x+y,abs(x-y)
            if 12<=s_<=15 and d<=8-(s_ in(12,15)):
                inside=13<=s_<=14 and d<=6
                pts.append((x,y,'a' if inside else 'O'))
    sym(g,pts)
    return g
def p8(face='1',stop=True,two=True,cutp=7):
    """Base + plataforma octogonal con una esquinera de luz apagada que dobla en cada esquina y un tope en cada lado."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    o=O(4,4,27,27,cutp); surf(g,o,face,'2','K')
    l1=O(5,5,26,26,cutp)-O(6,6,25,25,cutp); l2=O(6,6,25,25,cutp)-O(7,7,24,24,cutp); l3=O(7,7,24,24,cutp)-O(8,8,23,23,cutp)
    far=lambda x,y:min(abs(x-15.5),abs(y-15.5))
    for (x,y) in l1:
        if far(x,y)>4: g.put(x,y,'a')
        elif far(x,y)>3: g.put(x,y,'O')
    for (x,y) in l2:
        if far(x,y)>4: g.put(x,y,'a' if two else 'O')
        elif far(x,y)>3: g.put(x,y,'O')
    if two:
        for (x,y) in l3:
            if far(x,y)>3: g.put(x,y,'O')
    return g
def p9():
    g=p8(cutp=6,two=False); return g
def p10():
    """Como p8 con la superficie del gris del cañón y un tope de metal claro en cada lado."""
    g=p8()
    for (x,y,s_) in ((12,3,'O333332O'),(12,4,'O322221O'),(12,5,'O211111O'),(12,6,'OOOOOOOO')):
        g.put(x,y,s_); g.put(x,31-y,s_)
        for i,ch in enumerate(s_): g.put(y,x+i,ch); g.put(31-y,x+i,ch)
    return g
def p11(face='1',light='2',dark='K',arm=4,cen=8,slit=False):
    """Base con la luz alrededor; encima, plataforma de cuatro brazos (lo que sujeta la torreta) y entre
    los brazos cuatro planchas granates."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    pit=O(4,4,27,27,8)
    for p in pit: g.put(*p,'O')
    plat=O(cen,cen,31-cen,31-cen,4)|{(x,y) for (x,y) in pit if min(abs(x-15.5),abs(y-15.5))<arm}
    surf(g,plat,face,light,dark)
    inner=O(5,5,26,26,8)
    for sx in(-1,1):
        for sy in(-1,1):
            pan={(x,y) for (x,y) in inner if (x-15.5)*sx>0 and (y-15.5)*sy>0 and (x,y) not in plat and all((x+a,y+b) not in plat for a,b in N4)}
            for (x,y) in pan:
                up=any((x+a,y+b) not in pan for a,b in((-1,0),(0,-1)))
                dn=any((x+a,y+b) not in pan for a,b in((1,0),(0,1)))
                g.put(x,y,'P' if up and not dn else 'R' if dn and not up else 'Q')
    return g
def p12(): return p11('2','3','1')
def p13(): return p11('2','3','1',arm=3,cen=9)
def p14(face='1',light='2',dark='K',arm=4,diag=21,tone=('a','P','Q'),cutp=7):
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    pit=O(4,4,27,27,cutp); inn=O(5,5,26,26,cutp)
    for p in pit: g.put(*p,'O')
    def q(x,y): return min(x,31-x)+min(y,31-y)
    plat={(x,y) for (x,y) in pit if min(abs(x-15.5),abs(y-15.5))<arm or q(x,y)>=diag}
    pan=inn-plat
    for (x,y) in pan:
        up=(x-1,y) not in pan or (x,y-1) not in pan
        dn=(x+1,y) not in pan or (x,y+1) not in pan
        g.put(x,y,tone[0] if up and not dn else tone[2] if dn and not up else tone[1])
    m.raised(g,plat,face,light,dark)
    return g
def p15(): return p14('2','3','1')
def p16(): return p14('1','3','K',arm=5,diag=19,tone=('a','a','P'))
def p17(face='1',light='2',dark='K',tone=('a','P'),joint='O',out=4,c0=8):
    """Base, corona con una barra de luz apagada por cara (se ve igual en cualquier giro) y plataforma elevada."""
    g=G(); ringlight(g,O(1,1,30,30,9),set(),('3','2','1'))
    def oc(i,c): return O(out+i,out+i,31-out-i,31-out-i,c)
    pit=oc(0,c0)
    for (x,y) in pit:
        for q in ((x+1,y+1),(x+1,y),(x,y+1)):
            if q not in pit and g.get(*q) not in '.O': g.put(q[0],q[1],'1')
    for p in pit: g.put(*p,'O')
    A,B,C=oc(1,c0),oc(2,c0),oc(3,c0-1)
    for (x,y) in A-C:
        u,v=abs(x-15.5),abs(y-15.5)
        if min(u,v)<2.6: side=True
        elif abs(u-v)<4.6: side=True
        else: side=False
        ch=tone[0] if (x,y) not in B else tone[1]
        g.put(x,y,ch if side else joint)
    m.raised(g,C,face,light,dark)
    return g
def p18(): return p17('2','3','1',joint='1')
def p19(): return p17(joint='2',tone=('a','a'))
def cut(im,k=8):
    """Amplía xk recortando las escaleras de 45 grados a línea recta (lo que haría el shader al girar)."""
    P=im.load();w,h=im.size;T=(0,0,0,0)
    g=lambda x,y:P[x,y] if 0<=x<w and 0<=y<h else T
    out=im.resize((w*k,h*k),0);q=out.load()
    for y in range(h):
        for x in range(w):
            p=g(x,y)
            for sx in(-1,1):
                for sy in(-1,1):
                    a,c=g(x+sx,y),g(x,y+sy)
                    if a!=c or a==p: continue
                    if not(g(x+sx,y-sy)==p or g(x-sx,y+sy)==p): continue
                    if g(x-sx,y)==a or g(x,y-sy)==a: continue
                    for j in range(k//2):
                        for i in range(k//2-j):
                            X=i if sx<0 else k-1-i;Y=j if sy<0 else k-1-j
                            q[x*k+X,y*k+Y]=a
    return out
PL={'p17':p17,'p18':p18,'p19':p19}
def turn(b,c,a,px,smooth=True):
    """Torreta a px de pantalla por píxel, con el cañón girado a grados."""
    r=b.resize((32*px,32*px),0)
    if a==0: r.alpha_composite(c.resize((32*px,32*px),0)); return r
    u=cut(c,16) if smooth else c.resize((512,512),0)
    u=u.convert('RGBa').rotate(a,Image.BICUBIC).resize((32*px,32*px),Image.BOX).convert('RGBA')
    r.alpha_composite(u); return r
if __name__=='__main__':
    K=8;W=32*K
    old=m.cannon(0).image()
    c=cannon(0).image(); off=cannon(0,False).image()
    out=Image.new('RGBA',(W*6,W*4),(40,16,28,255))
    rows=[('old',m.plate().image(),old,old,False)]+[(n,f().image(),c,off,True) for n,f in PL.items()]
    for j,(n,b,c_,o_,sm) in enumerate(rows):
        for i,t in enumerate((b.resize((W,W),0),turn(b,o_,0,K),turn(b,c_,0,K),turn(b,c_,-35,K,sm),turn(b,c_,-70,K,sm),turn(b,c_,150,K,sm))): out.alpha_composite(t,(i*W,j*W))
        for i,(cc,a) in enumerate(((o_,0),(c_,0),(c_,-35),(c_,-70),(c_,150))):
            pass
    out.save(S+'/v2.png')
