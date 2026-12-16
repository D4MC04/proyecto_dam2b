"""v3: luz centrada en el arco, tambor de una pieza y otra cosa a los lados del cuello."""
import sys
S=sys.argv[1]; sys.path.insert(0,S)
import v2
from PIL import Image
m=v2.m; G=m.Grid
def shape(bot):
    """bot=21: 2 filas de metal a cada lado de la luz; bot=23: 3 filas."""
    T={**{x:11 for x in range(10,16)},**{x:21-x for x in range(3,10)},2:19}
    d=34 if bot==21 else 35
    B={**{x:bot for x in range(d-bot,16)},**{x:d-x for x in range(8,d-bot)},**{x:26 for x in range(3,8)},2:25}
    st=14 if bot==21 else 15
    L={**{x:st for x in range(25-st,16)},**{x:25-x for x in range(6,25-st)}}
    return T,B,L
def drum(g,bot,style):
    top=bot+1
    for x in range(9,16):
        n=27-top+1            # filas de metal visibles
        col={6:'43221' '1',5:'43221',4:'4321'}[n]
        if x==9: col='O'*n
        for i,ch in enumerate(col): g.put(x,top+i,ch)
        if x>9: g.put(x,28,'O')
    if style=='a1': 
        for x in range(12,16): g.put(x,25,'a')
    if style=='a2':
        for x in range(12,16): g.put(x,24,'a'); g.put(x,25,'a')
        for y in (24,25): g.put(11,y,'O')
        for x in range(12,16): g.put(x,23,'O'); g.put(x,26,'O')
def belt(g):
    """Cinta de munición: balas tumbadas apiladas que suben del hombro al aro de en medio."""
    g.put(6,4,'OOOOO')
    for i,y in enumerate(range(5,14)):
        if i%2==0: g.put(6,y,'Oc432'[0:1]+'a32')
        else: g.put(6,y,'OOOO')
def belt2(g):
    """Cinta en diagonal, del hombro al cuello."""
    for i in range(4):
        x,y=8-i,5+i*2
        g.put(x-1,y-1,'OOOOO'); g.put(x-1,y,'O432'); g.put(x-1,y+1,'OOOO')
def gusset(g,slits=True):
    """Carenado: el metal del arco sube a 45 hasta el aro de en medio."""
    mask={(x,y) for x in range(4,12) for y in range(6,16) if x+y>=14 and x>=5}
    for (x,y) in mask:
        s=x+y
        g.put(x,y,'O' if s==14 or x==5 else '3' if s==15 else '2')
    if slits:
        for x,y in ((8,9),(7,11)): g.put(x,y,'O'*(11-x))
def feed(g):
    """Cargador corto inclinado a 45 pegado al cuello, con dos balas apagadas a la vista."""
    for x in range(3,11):
        for y in range(4,15):
            u,v=x+y,x-y      # u: a lo ancho del hombro; v: a lo largo
            if 12<=u<=17 and -7<=v<=3:
                e=u==12 or v in(-7,3)
                g.put(x,y,'O' if e else '4' if u==13 else 'O' if v in(-2,) else '2')
def fins(g,w=3):
    """Aletas de refrigeración: discos alrededor del haz, cada uno más ancho hacia la campana."""
    for y,x0 in ((4,9),(7,8),(10,7)) if w==3 else ((2,9),(5,8),(8,7)):
        g.put(x0-1,y,'O'*(11-x0+1)); g.put(x0-1,y+1,'O'+'4'+'3'*(10-x0)); g.put(x0-1,y+2,'O'*(11-x0+1))
SIDE={'nada':None,'cinta':belt,'diag':belt2,'caren':gusset,'caren0':lambda g:gusset(g,False),'aletas':fins}
def cannon(frame,on=True,bot=21,dr='a1',side='nada'):
    T,B,L=shape(bot); v2.TOP,v2.BOT,v2.STOP=T,B,L
    g=G(); drum(g,bot,dr)
    if SIDE[side]: SIDE[side](g)
    v2.body(g); v2.slot(g,frame,on); m.mirror(g); m.neck(g,frame/4); m.close_outline(g); return g
if __name__=='__main__':
    K=7;W=32*K
    rows=[(21,'a1','nada'),(21,'a2','nada'),(23,'a1','nada'),(21,'a2','cinta'),(21,'a2','diag'),(21,'a2','caren'),(21,'a2','caren0'),(21,'a2','aletas')]
    out=Image.new('RGBA',(W*4+20,W*4),(40,16,28,255)); b=v2.p18().image()
    out=Image.new('RGBA',(W*8,W*3),(40,16,28,255))
    for i,r in enumerate(rows):
        off=cannon(0,False,*r).image(); c=cannon(0,True,*r).image()
        out.alpha_composite(v2.turn(b,off,0,K),(i*W,0)); out.alpha_composite(v2.turn(b,c,-35,K),(i*W,W)); out.alpha_composite(v2.turn(b,c,150,K),(i*W,2*W))
    out.save(S+'/v3.png')
