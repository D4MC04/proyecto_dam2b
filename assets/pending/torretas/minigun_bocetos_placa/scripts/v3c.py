import sys
S=sys.argv[1]; sys.path.insert(0,S)
import v3b,v3,v2
from PIL import Image
def vb(rows,x,ys):
    def f(g):
        h=len(rows)
        for y in ys:
            for k in range(-1,h+1): g.put(x-1,y+k,'O'*(11-x+1))
        for y in ys:
            for k,r in enumerate(rows): g.put(x,y+k,r)
    return f
v3.SIDE.update({'u1':vb(['a43'],7,(5,7,9,11)),'u2':vb(['432'],7,(5,7,9,11)),'u3':vb(['a43','a32'],7,(4,7,10)),
 'u4':vb(['a3'],8,(5,7,9,11)),'u5':vb(['43','32'],8,(4,7,10)),'u6':vb(['a43','a32'],7,(6,9,12))})
if __name__=='__main__':
    K=7;W=32*K
    rows=[(21,'b1',s) for s in ('u1','u2','u3','u4','u5','u6','t2','nada')]
    b=v2.p18().image(); out=Image.new('RGBA',(W*8,W*3+80),(40,16,28,255))
    for i,r in enumerate(rows):
        off=v3.cannon(0,False,*r).image(); c=v3.cannon(0,True,*r).image()
        for j,(q,a) in enumerate(((off,0),(c,-35),(c,150))):
            out.alpha_composite(v2.turn(b,q,a,K),(i*W,j*W)); out.alpha_composite(v2.turn(b,q,a,2),(i*W+j*72,3*W+8))
    out.save(S+'/v3.png')
    print('\n'.join(f'{y:2} '+''.join(r) for y,r in enumerate(v3.cannon(0,True,21,'b1','u1').rows)))
