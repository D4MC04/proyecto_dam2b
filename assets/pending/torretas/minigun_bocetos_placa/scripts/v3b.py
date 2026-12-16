import sys
S=sys.argv[1]; sys.path.insert(0,S)
import v3,v2
from PIL import Image
m=v3.m
def drum(g,bot,style):
    cols={'b1':'32aa21','b2':'3OaaO1','b3':'2OaaO1','b4':'322a21'}
    for x in range(9,16):
        for i in range(6):
            c='432211'[i]; c='3' if i==0 else '2' if i<5 else '1'
            if x==9: c='O'
            elif x>=13-(style in('b2','b3')) : c=cols[style][i] if not(x==12 and i in(2,3)) else 'O'
            g.put(x,22+i,c)
        if x>9: g.put(x,28,'O')
v3.drum=drum
def belt(tip,n=4,wide=3,step=1,x0=8,y0=5,dy=2):
    def f(g):
        pts=[(x0-round(i*step),y0+i*dy) for i in range(n)]
        for x,y in pts: g.put(x-1,y-1,'O'*(12-x)); g.put(x-1,y,'O'*(12-x)); g.put(x-1,y+1,'O'*(12-x))
        for x,y in pts: g.put(x,y,(tip+'4322')[:wide])
    return f
v3.SIDE.update({'t1':belt('a'),'t2':belt('',wide=3),'t3':belt('a',wide=4,x0=7,n=4),'t4':belt('a',n=3,dy=3,y0=4,step=1.5),
 't5':belt('',wide=4,x0=7,step=.5,n=5)})
def big(g):
    "cartuchos gordos de 2 filas"
    for x,y in ((7,4),(6,7),(5,10)):
        for k in range(-1,3): g.put(x-1,y+k,'O'*(12-x))
        g.put(x,y,'a43'); g.put(x,y+1,'a32')
v3.SIDE['t6']=big
if __name__=='__main__':
    K=7;W=32*K
    rows=[(21,'b1','nada'),(21,'b2','t1'),(21,'b3','t2'),(21,'b4','t3'),(21,'b1','t4'),(21,'b1','t5'),(21,'b2','t6'),(21,'b2','nada')]
    b=v2.p18().image(); out=Image.new('RGBA',(W*8,W*3+80),(40,16,28,255))
    for i,r in enumerate(rows):
        off=v3.cannon(0,False,*r).image(); c=v3.cannon(0,True,*r).image()
        for j,(q,a) in enumerate(((off,0),(c,-35),(c,150))):
            out.alpha_composite(v2.turn(b,q,a,K),(i*W,j*W)); out.alpha_composite(v2.turn(b,q,a,2),(i*W+j*72,3*W+8))
    out.save(S+'/v3.png')
