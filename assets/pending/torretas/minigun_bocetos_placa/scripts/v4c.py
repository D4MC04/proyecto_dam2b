import sys
S=sys.argv[1]; sys.path.insert(0,S)
import v4b,v4,v3
FR,ON=v4.FR,v4.ON
def conduit(x0=4,s0=12,wide=2,fillgap=True,edge='4'):
    def f(g):
        for y in range(3,18):
            k=(-y-FR[0])%4
            p='zzz' if not ON[0] else ({0:'cwc',3:'bcb'}.get(k,'aba') if wide==3 else {0:'ww',3:'cb'}.get(k,'ba') if False else {0:'cc',3:'bb'}.get(k,'aa'))
            if x0+y>=s0: col='O'+edge+p[:wide]+'O'; x=x0
            else: col='O'+edge+p[:1]+p[:wide]+'O'; x=s0-y
            if fillgap: col+='OOOOO'
            for i,c in enumerate(col):
                if x+i<=10: g.put(x+i,y,c)
        for x in range(s0-3,11): g.put(x,3,'O')
    return f
def rad(s0=11,lo=6,hi=-5,cols=('a','b')):
    def f(g):
        for x in range(1,12):
            for y in range(1,18):
                s=x+y-s0; d=y-x
                if s<0 or s>9 or not hi<=d<=lo: continue
                c='O43pp43qqO'[s]
                if c in 'pq': c='z' if not ON[0] else cols['pq'.index(c)]
                g.put(x,y,'O' if d in(hi,lo) else c)
    return f
v3.SIDE.update({'d1':conduit(),'d2':conduit(3,11),'d3':conduit(3,11,3),'d4':conduit(3,11,2,False),'q1':rad(),'q2':rad(cols=('b','b')),'q3':rad(lo=7,hi=-5),'q4':rad(10,7,-4)})
if __name__=='__main__': v4.sheet(['d1','d2','d3','d4','q1','q2','q3','q4'],S+'/v4.png')
