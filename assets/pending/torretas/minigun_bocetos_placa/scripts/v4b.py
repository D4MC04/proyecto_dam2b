import sys
S=sys.argv[1]; sys.path.insert(0,S)
import v4,v3
FR,ON=v4.FR,v4.ON
def conduit(x0=4,s0=12,inner='2'):
    """Conducto de luz: sale del hombro de la media luna, sube recto y dobla a 45 hasta el cuello."""
    def f(g):
        for y in range(2,18):
            L='z' if not ON[0] else {0:'c',3:'b'}.get((-y-FR[0])%4,'a')
            if x0+y>=s0: col=['O','4',L,inner,'O']; x=x0
            else: col=['O','4',L,L,inner,'O']; x=s0-y
            for i,c in enumerate(col):
                if x+i<=10: g.put(x+i,y,c)
        for x in range(s0-3,11): g.put(x,2,'O')
    return f
def rad(s0=11,n=2,hot='b',lo=6,hi=-5,step=1,ol=False):
    """Radiador: planchas a 45 paralelas al hombro; entre ellas, la rejilla que se pone al rojo."""
    def f(g):
        L=hot if ON[0] else 'z'
        seq={0:'O',1:'4',2:'2'}
        for x in range(1,12):
            for y in range(1,18):
                s=x+y-s0; d=y-x
                if s<0 or s>9 or not hi<=d<=lo: continue
                end=d in(hi,lo)
                k=s-1
                c='O' if s==0 else ('43LL' if not ol else '42OL')[k%4] if k<8 else 'O'
                if c=='L': c=L
                g.put(x,y,'O' if end else c)
    return f
def rad3(hot='b'):
    """Tres aletas tumbadas, cada una más ancha hacia el hombro, con el fondo al rojo."""
    def f(g):
        L=hot if ON[0] else 'z'
        for y,x0 in ((4,8),(7,6),(10,4)):
            g.put(x0-1,y-1,'O'*(12-x0)); g.put(x0-1,y,'O'+'4'+'3'*(10-x0)); g.put(x0-1,y+1,'O'+'O'+L*(10-x0)) 
        for y,x0 in ((6,7),(9,5),(12,3)): pass
    return f
v3.SIDE.update({'c1':conduit(),'c2':conduit(inner='1'),'c3':conduit(3,11),'r1':rad(),'r2':rad(ol=True),'r3':rad(lo=8,hi=-4),'r4':rad3(),'r5':rad(hot='a')})
if __name__=='__main__': v4.sheet(['c1','c2','c3','r1','r2','r3','r4','r5'],S+'/v4.png')
