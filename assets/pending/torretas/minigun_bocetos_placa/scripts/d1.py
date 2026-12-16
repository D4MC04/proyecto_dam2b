import sys
S=sys.argv[1]; sys.path.insert(0,'scripts/tools'); sys.path.insert(0,S)
import make_minigun as m
from PIL import Image
base_drum=m.drum
def metal(g):
    for x in range(9,16):
        for i,ch in enumerate('322221'): g.put(x,22+i,'O' if x==9 else ch)
        if x>9: g.put(x,28,'O')
# cada idea: función(g completo ya reflejado, frame, lit)
def keep(g,mask):  # solo pinta donde se ve el tambor
    return {(x,y) for (x,y) in mask if m.BODY_BOTTOM.get(min(x,31-x),0)<y}
def put(g,x,y,ch):
    if m.BODY_BOTTOM.get(min(x,31-x),0)<y: g.put(x,y,ch)
def actual(g,f,lit):
    for y in (24,25): g.put(13,y,'aaaaaa')
def cinta(g,f,lit):
    "ventana con los cartuchos tumbados pasando"
    for x in range(10,22):
        for y in (23,24,25,26): put(g,x,y,'O')
    for x in range(11,21):
        k=(x-11-f)%4
        a,b=('43','32','aa','OO')[k] if False else (('a','a'),('4','3'),('3','2'),('O','O'))[k]
        put(g,x,24,a); put(g,x,25,b)
def balas(g,f,lit):
    "ventana con balas de pie: punta roja y vaina"
    for x in range(10,22):
        for y in (22,23,24,25,26): put(g,x,y,'O')
    for x in range(11,21):
        k=(x-11-f)%4
        c={0:('b' if lit else 'a','4','3'),1:('a' if lit else 'P','3','2')}.get(k,('O','O','O'))
        for i,ch in enumerate(c): put(g,x,23+i,ch)
def rotor(g,f,lit):
    "el tambor gira: costillas que pasan con los tubos"
    for y in (23,24,25,26): m.tube_row(g,y,f/4,False,9,22,8,0.3)
    for x in range(10,22): put(g,x,22,'3' if x<16 else '2'); put(g,x,27,'1')
def rotor2(g,f,lit):
    for y in (22,23,24,25,26,27): m.tube_row(g,y,f/4,False,9,22,8,0.3)
    for x in range(10,22): put(g,x,24,'a' if not lit else 'b'); put(g,x,25,'P' if not lit else 'a')
def faro(g,f,lit):
    "lente en trapecio con bisel"
    rows={22:(13,18),23:(12,19),24:(11,20),25:(11,20),26:(11,20)}
    for y,(a,b) in rows.items():
        for x in range(a,b+1): put(g,x,y,'O')
    L=('c','b','a') if lit else ('b','a','P')
    for x in range(13,19): g.put(x,23,L[0] if x<16 else L[1])
    for x in range(12,20): g.put(x,24,L[1])
    for x in range(12,20): g.put(x,25,L[2])
def rejilla(g,f,lit):
    "tres muescas finas"
    for x in (12,14,17,19):
        for y in (24,25): g.put(x,y,'a')
        g.put(x,23,'O')
IDEAS={'actual':actual,'cinta':cinta,'balas':balas,'rotor':rotor,'rotor2':rotor2,'faro':faro}
def cannon(f,lit,idea):
    g=m.Grid(); metal(g); m.mirror(g); IDEAS[idea](g,f,lit)
    top=m.Grid(); m.cartridges(top); m.fill_body(top); m.light_slot(top,f,lit); m.mirror(top); m.neck(top,f/4,lit)
    for y in range(32):
        for x in range(32):
            if top.rows[y][x]!='.': g.rows[y][x]=top.rows[y][x]
    m.close_outline(g); return g.image()
def sheet(names,out,K=7):
    import v2
    W=32*K;b=m.plate().image();o=Image.new('RGBA',(W*len(names),W*3+80),(40,16,28,255))
    for i,n in enumerate(names):
        for j,(q,a) in enumerate(((cannon(0,False,n),0),(cannon(1,True,n),-35),(cannon(2,True,n),150))):
            o.alpha_composite(v2.turn(b,q,a,K),(i*W,j*W)); o.alpha_composite(v2.turn(b,q,a,2),(i*W+j*72,3*W+8))
    o.save(out)
if __name__=='__main__':
    a=cannon(1,True,'actual'); print(a.tobytes()==m.cannon(1).image().tobytes())
    sheet(list(IDEAS),S+'/d1.png')
