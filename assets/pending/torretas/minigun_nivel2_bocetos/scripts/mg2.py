"""Bocetos de la Minigun de nivel 2. Coordenadas = las del nivel 1 (cañón); lienzo con margen M."""
import sys, math
sys.path.insert(0,'scripts/tools')
import make_minigun as m
from PIL import Image
M=4; W=H=40
PAL=dict(m.PAL); RIGHT=m.RIGHT; N4=m.N4
class G:
    def __init__(s): s.r=[['.']*W for _ in range(H)]
    def put(s,x,y,t):
        for i,c in enumerate(t):
            if c!='.' and 0<=x+i+M<W and 0<=y+M<H: s.r[y+M][x+i+M]=c
    def get(s,x,y): return s.r[y+M][x+M] if 0<=x+M<W and 0<=y+M<H else '.'
    def img(s):
        im=Image.new('RGBA',(W,H));p=im.load()
        for y in range(H):
            for x in range(W):
                if s.r[y][x]!='.': p[x,y]=m.rgba(PAL[s.r[y][x]])
        return im
    def mirror(s):
        for y in range(H):
            for x in range(W//2): c=s.r[y][x]; s.r[y][W-1-x]=RIGHT.get(c,c)
    def outline(s):
        src=[r[:] for r in s.r]
        for y in range(H):
            for x in range(W):
                if src[y][x]=='.' and any(0<=x+a<W and 0<=y+b<H and src[y+b][x+a] not in '.O' for a,b in N4): s.r[y][x]='O'
class Off:  # adaptador para reutilizar tube_row del nivel 1
    def __init__(s,g,dx=0): s.g=g;s.dx=dx
    def put(s,x,y,t): s.g.put(x+s.dx,y,t)
def cols(top,bot): return {(x,y) for x in top for y in range(top[x],bot[x]+1)}
def rng(a,b,f): return {x:f(x) for x in range(a,b+1)}
def hull(g,mask,shade):
    """contorno + sombreado; shade(x,y,t,b) -> tono"""
    for x,y in mask:
        if not all((x+a,y+b) in mask or x+a>=16 for a,b in N4): g.put(x,y,'O');continue
        t=0
        while (x,y-t) in mask: t+=1
        b=0
        while (x,y+b) in mask: b+=1
        g.put(x,y,shade(x,y,t-1,b-1))
BULLET={0:'cwc',3:'bcb'}
def lightcol(g,x,y,n,k,lit,cap=False):
    """columna de luz con contorno arriba y abajo; n = filas de luz"""
    c='vzz' if not lit else BULLET.get(k%4,'aba')
    if n==4: c=c[:2]+c[1:]
    if n==2: c=c[1:]
    g.put(x,y-1,'O')
    for i,h in enumerate(c[:n]): g.put(x,y+i,h)
    g.put(x,y+n,'O')
def body1(g):
    o=m.Grid(); m.fill_body(o)
    for y in range(32):
        for x in range(16): g.put(x,y,o.rows[y][x])
def slot1(g,f,lit):
    o=m.Grid(); m.light_slot(o,f,lit)
    for y in range(32):
        for x in range(16): g.put(x,y,o.rows[y][x])
def drum1(g,lit):
    o=m.Grid(); m.drum(o,lit)
    for y in range(32):
        for x in range(16): g.put(x,y,o.rows[y][x])
def neck(g,spin,lit,top=-1,rings=((0,14),(4,12),(7,12)),red=9):
    g.put(11,top-1,'O'*10)
    for y in range(top,12): m.tube_row(Off(g),y,spin,y==top,11,20,6,0.3)
    for y,w in rings:
        x=16-w//2; n=w-2
        g.put(x,y,'O4'+'3'*(n-3)+'21O'); g.put(x,y+1,'O2'+'1'*(n-1)+'O')
    g.put(10,red,'O43abbbba21O' if lit else 'O43vzzzzv21O'); g.put(10,red+1,'O2111111111O')
def plate1(): 
    im=Image.new('RGBA',(W,H)); im.alpha_composite(m.plate().image(),(M,M+1)); return im


def paint_light(g,L,lit):
    """L: {(x,y): (k, lateral)}; lateral 0 = centro, 1 = borde. Contorno alrededor en cruz."""
    for (x,y) in L:
        for a,b in N4:
            if (x+a,y+b) not in L and x+a<16: g.put(x+a,y+b,'O')
    top={}
    for (x,y),(k,l) in L.items():
        if not lit: c='v' if (x,y-1) not in L else 'z'
        else: c={0:'wc',3:'cb'}.get(k%4,'ba')[l]
        g.put(x,y,c)
def band(L,x,y,n,k):
    """columna de n filas: bordes = 1, centro = 0"""
    for i in range(n): L[(x,y+i)]=(k,1 if i in(0,n-1) else 0)
def cart(g,ys,x=7):
    for y in ys:
        for k in range(-1,3): g.put(x-1,y+k,'OOOOO')
    for y in ys: g.put(x,y,'a43'); g.put(x,y+1,'a32')
BODY=cols(m.BODY_TOP,m.BODY_BOTTOM)
def sh(wide,left=None):
    def f(x,y,t,b):
        e=2 if wide(x) else 1
        if t<=e: return '4'
        if t<=e+1 or x==left: return '3'
        return '1' if b==1 else '2'
    return f
NECK=dict(top=-2,rings=((-1,14),(3,12),(6,12)))
# ------------------------------------------------ A: Garras (X)
def A(f,lit=True):
    g=G(); drum1(g,lit); cart(g,(2,5,8))
    up={(x,y) for x in range(0,11) for y in range(0,22) if 3<=y-x<=13 and x+y<=26}
    low={(x,y) for x in range(0,11) for y in range(12,36) if 21<=x+y<=33 and y-x>=10}
    mid={(x,y) for x in range(8,16) for y in range(11,22)}
    hull(g,up|low|mid,sh(lambda x:x<10,1))
    L={}
    for x in range(3,11): band(L,x,26-x,3 if x==3 else 4,x-f)
    for x in range(3,10): band(L,x,x+7+(x==3),3 if x==3 else 4,x-f)
    for x in range(11,16): band(L,x,15,3,x-f)
    paint_light(g,L,lit)
    for x,y in ((4,6),(5,6),(5,7),(5,8),(4,7),(6,9),(6,10),(7,24),(8,24),(8,25),(8,26),(7,26),(7,25),(7,27),(8,27),(8,28),(7,28),(6,28),(6,27)):
        if g.get(x,y)=='.': g.put(x,y,'O')
    g.mirror(); neck(g,f/4,lit,**NECK); g.outline(); return g
# ------------------------------------------------ B: Espigas
def B(f,lit=True):
    g=G(); drum1(g,lit); body1(g); slot1(g,f,lit)
    blade={(x,y) for x in range(-1,11) for y in range(-2,20) if 9<=x+y<=21 and y<=19}
    hull(g,blade,lambda x,y,t,b:'4' if t<=2 else '3' if t<=3 or x==0 else '1' if b==1 else '2')
    L={}
    for x in range(2,10): band(L,x,15-x,3 if x==2 else 4,x-f)
    paint_light(g,L,lit)
    g.mirror(); neck(g,f/4,lit,**NECK); g.outline(); return g
# ------------------------------------------------ C: Gemela
def C(f,lit=True):
    g=G()
    top={**rng(5,12,lambda x:11),**rng(0,4,lambda x:16-x),**rng(13,15,lambda x:x-1),-1:17}
    bot={**rng(8,10,lambda x:21),**rng(0,7,lambda x:29-x),-1:28,**rng(11,15,lambda x:x+9),10:20}
    d={(x,y) for x in range(6,16) for y in range(20,32) if y-x<=23}
    hull(g,d,lambda x,y,t,b:'3' if x in(7,10) else '1' if b==1 or x==9 else '2')
    hull(g,cols(top,bot),sh(lambda x:x<5,0))
    for p in ((5,24),(5,25),(5,26),(5,27),(4,26),(4,27)):
        if g.get(*p)=='.': g.put(*p,'O')
    for x in (12,13,14,15): g.put(x,26,'O');g.put(x,27,'O');g.put(x,28,'O')
    for x,c in zip((13,14,15),'abb' if lit else 'vzz'): g.put(x,27,c)
    L={}
    for x in range(2,6): band(L,x,20-x,3 if x==2 else 4,x-f)
    for x in range(6,12): band(L,x,15,3,(x if x<=8 else 17-x)-f)
    for x in range(12,16): band(L,x,x+3,4,17-x-f)
    paint_light(g,L,lit)
    for y in (2,5,8):
        g.put(13,y-1,'OOO');g.put(13,y,'Oa4');g.put(13,y+1,'Oa3');g.put(13,y+2,'OOO')
    g.mirror()
    for y in range(24,30): g.put(24,y,'1')
    for dx,s in ((0,1),(14,-1)):
        t=Off(g,dx)
        t.put(5,-3,'O'*8)
        for y in range(-2,11): m.tube_row(t,y,(s*f/4)%1,y==-2,5,12,5,0.3)
        for y in (-1,3): t.put(4,y,'O43333321O');t.put(4,y+1,'O21111111O')
        t.put(4,8,'O43abba21O' if lit else 'O43vzzv21O');t.put(4,9,'O21111111O')
    g.outline(); return g
# placa de nivel 2: la del 1 con cuatro abrazaderas en las diagonales
def plate2():
    p=m.plate(); base=m.octagon(1,1,30,30,9); pit=m.octagon(4,4,27,27,8)
    ring=base-pit
    for (x,y) in ring:
        for fx,fy in ((0,0),(1,0),(0,1),(1,1)):
            X,Y=(31-x if fx else x),(31-y if fy else y)
            if X<14 and Y<14 and abs(X-Y)<=5:
                if abs(X-Y)==5 or abs(X-Y)==4 and False: p.put(x,y,'O')
                elif X+Y<=10: p.put(x,y,'O')
                else:
                    up=X+Y==11; s=(x+y-31)
                    p.put(x,y,('4' if s<-9 else '2' if s>9 else '3') if up else ('3' if s<-9 else '1' if s>9 else '2'))
    im=Image.new('RGBA',(W,H)); im.alpha_composite(p.image(),(M,M+1)); return im
def mounted(fn,f,lit,plate=None):
    im=(plate or plate1)().copy(); im.alpha_composite(fn(f,lit).img()); return im
if __name__=='__main__':
    K=8; fs=[A,B,C]; out=Image.new('RGBA',(len(fs)*W*K,(2*H+16)*K),(24,22,44,255))
    for i,fn in enumerate(fs):
        for j,l in enumerate((True,False)):
            t=mounted(fn,1,l,plate2); out.alpha_composite(t.resize((W*K,H*K),0),(i*W*K,j*H*K))
            out.alpha_composite(t.resize((W*2,H*2),0),(i*W*K+20+j*120,2*H*K+10))
    p=plate2();out2=Image.new('RGBA',(W*K*4,H*K),(24,22,44,255))
    for i,q in enumerate([plate1(),p]): out2.alpha_composite(q.resize((W*K,H*K),0),(i*W*K,0))
    out2.save(sys.argv[1].replace('.png','_p.png'))
    out.save(sys.argv[1])

    Z=14; o=Image.new('RGBA',(3*W*Z,H*Z),(24,22,44,255))
    for i,fn in enumerate(fs): o.alpha_composite(mounted(fn,2,True,plate2).resize((W*Z,H*Z),0),(i*W*Z,0))
    o.save(sys.argv[1].replace('.png','_z.png'))
