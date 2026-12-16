import sys
S=sys.argv[1]; sys.path.insert(0,S)
import v3c,v3,v2
from PIL import Image
G=v2.G; N4=v2.N4
FR=[0]; ON=[True]
def fill(g,mask,ch):
    for (x,y) in mask: g.put(x,y,'O' if any((x+a,y+b) not in mask for a,b in N4) else ch(x,y))
def lit(k):
    if not ON[0]: return 'z'
    k=(k-FR[0])%4
    return 'c' if k==0 else 'b' if k==3 else 'a'
def chute(w=1,x0=4,ytop=3,light=True):
    """Conducto blindado: sale del hombro, sube recto y dobla a 45 hacia el aro de en medio."""
    def f(g):
        # eje: vertical x=cx de y=15 a yb, luego 45 hasta el cuello
        cx=x0+2; yb=9
        path=[(cx,y) for y in range(16,yb,-1)]+[(cx+i,yb-i) for i in range(0,5)]
        mask=set()
        for (x,y) in path:
            for a in range(-2,3):
                for b in range(-2,3):
                    if abs(a)+abs(b)<=2+(w>1): mask.add((x+a,y+b))
        mask={p for p in mask if p[0]<=11}
        P=set(path)
        def ch(x,y):
            if (x,y) in P: return 'a'
            return '4' if (x+1,y) in P or (x,y+1) in P else '2'
        fill(g,mask,ch)
        for i,(x,y) in enumerate(path): g.put(x,y,lit(len(path)-i if False else i))
    return f
def scales(g):
    """Planchas escalonadas a 45, paralelas al hombro de la media luna."""
    for s0,x1,y1 in ((11,10,4),(14,10,5),(17,10,6)):
        for x in range(3,11):
            for y in range(3,16):
                s=x+y
                if s0<=s<=s0+3 and x-y<=4 and y-x<=7: g.put(x,y,'O' if s==s0 or x-y==4 or y-x==7 else '4' if s==s0+1 else '2')
def scales2(g):
    for s0,lo in ((12,5),(15,7)):
        for x in range(2,11):
            for y in range(3,17):
                s=x+y
                if s0<=s<=s0+4 and y-x<=lo and y>=4: g.put(x,y,'O' if s==s0 or y-x==lo or y==4 else '4' if s==s0+1 else '2')
def vents(g):
    """Bloque a 45 con rejilla roja."""
    for x in range(2,12):
        for y in range(3,17):
            s=x+y;d=y-x
            if 11<=s<=19 and -5<=d<=7 and y>=4:
                e=s==11 or d in(-5,7) or y==4
                g.put(x,y,'O' if e else '4' if s==12 else '3' if s==13 else 'a' if s in(15,16) and -2<=d<=5 and d%4 in(1,2,0)and d%4!=3 else '2')
def drum2(r=3.5,cx=6.5,cy=8.5):
    """Tambor redondo tipo revólver con las recámaras que giran."""
    import math
    def f(g):
        mask={(x,y) for x in range(1,12) for y in range(2,15) if (x-cx)**2+(y-cy)**2<=(r+.2)**2+.3}
        def ch(x,y):
            return '4' if x+y<cx+cy-3.5 else '3' if x+y<cx+cy else '2'
        fill(g,mask,ch)
        g.put(int(cx),int(cy),'aa' if cx%1 else 'a')
        if cx%1: g.put(int(cx),int(cy)+1,'aa')
    return f
def pods(g):
    """Cargadores de caja inclinados a 45 apoyados en el hombro, con ventana roja."""
    for x in range(2,13):
        for y in range(2,17):
            s=x+y;d=y-x
            if 12<=s<=19 and -3<=d<=6:
                e=s==12 or d in(-3,6)
                g.put(x,y,'O' if e else 'O' if s==15 and d in(0,) and False else '4' if s==13 else 'a' if s in(15,16) and 0<=d<=3 else '3' if d==-2 else '2')
v3.SIDE.update({'chute':chute(),'chute5':chute(x0=3),'scales':scales,'scales2':scales2,'vents':vents,'drum2':drum2(),'pods':pods})
def cannon(f,on,side): FR[0]=f; ON[0]=on; return v3.cannon(f,on,21,'b1',side)
def sheet(names,out_,K=7):
    W=32*K; b=v2.p18().image(); out=Image.new('RGBA',(W*len(names),W*3+80),(40,16,28,255))
    for i,n in enumerate(names):
        off=cannon(0,False,n).image(); c=cannon(0,True,n).image()
        for j,(q,a) in enumerate(((off,0),(c,-35),(c,150))):
            out.alpha_composite(v2.turn(b,q,a,K),(i*W,j*W)); out.alpha_composite(v2.turn(b,q,a,2),(i*W+j*72,3*W+8))
    out.save(out_)
if __name__=='__main__': sheet(['u3','chute','chute5','scales','scales2','vents','drum2','pods'],S+'/v4.png')
