"""Minigun nivel 2, ronda 3: el esqueleto del nivel 1 (cuello con aros, campana, media luna, cartuchos, tambor)
con un mecanismo nuevo en cada boceto. u,v desde el centro de la placa; A = -u."""
import sys,math
import n2
from n2 import *
from PIL import Image
A=lambda u:-u
# media luna del nivel 1, mismas medidas
def moon(u,v,wing=9):
    a=-u
    top=-6 if a<=6 else a-12 if a<=13 else 2
    bot=4 if a<=3 else a+1 if a<=8 else wing if a<=13 else wing-1
    return 1<=a<=14 and top<=v<=bot
def slot(fr,ext=10,n=3):
    """ranura de la media luna, como en el nivel 1; ext alarga la punta"""
    c={}
    for a in range(1,6):
        for i in range(3): c[(-a,-2+i)]=(-a-fr,0 if i==1 else 1)
    for a in range(6,ext+1):
        for i in range(4): c[(-a,a-7+i)]=(-a-fr,0 if i in(1,2) else 1)
    return c
def rings(g,ys,fr,t='1234',hw=6,top=-22,lit=True,red=True,bottom=-6):
    """cuello del nivel 1 crecido: tubos más gordos que asoman por delante del primer aro"""
    tubes(g,top,bottom,hw-1,4,fr/4,.26); g.put(-hw+1,top-1,'O'*(2*hw-2))
    for y,w,h in ys:
        keep={(u,v):g.get(u,v) for v in (y-1,y+h) for u in range(-w,w)}
        ringband(g,y,w,t,h)
        for p,c in keep.items(): g.set(*p,c if c!='.' else 'O')      # sin línea negra: se ven los tubos
def carts(g,ys,lit,w=4,x=-10):
    for y in ys:
        g.put(x-1,y-1,'O'*(w+2)); g.put(x-1,y+2,'O'*(w+2))
        g.put(x-1,y,'O'+('h' if lit else 'f')+'43332'[:w-1]+'O'); g.put(x-1,y+1,'O'+('g' if lit else 'e')+'32221'[:w-1]+'O')
def lightbar(g,v,hw,lit):
    s='g'+'h'*(hw-2)+'i' if lit else 'e'+'f'*(hw-1)
    g.put(-hw-1,v-1,'O'*(hw+1)); g.put(-hw-1,v+1,'O'*(hw+1)); g.put(-hw-1,v,'O'+s[:hw])
def depot(g,u0,v0,w,h,lit,k):
    """depósito de cristal: cilindro con brillo a la izquierda, aro de metal a media altura y culote. Late al soltar su bala"""
    hot=k%4
    for a in range(-1,w+1):
        for b in range(-1,h+1):
            if a in(-1,w) and b in(-1,h): continue
            U,V=u0+a,v0+b
            if not(0<=a<w and 0<=b<h) or (a in(0,w-1) and b in(0,h-1)): c='O'
            elif b>=h-2: c=('4' if a<=1 else '3' if a<w-2 else '2') if b==h-2 else ('2' if a<w-2 else '1')
            elif b==h-3: c='O'
            else:
                q=(a+.5)/w
                if b==0: c=('i' if q<.5 else 'h') if lit else 'f'
                elif b==h-4: c='g' if lit else 'e'
                elif not lit: c='e' if a in(0,w-1) else 'f'
                else:
                    c='h' if a==0 else 'j' if a==1 else 'g' if a==w-1 else ('i' if a==2 or hot==0 else 'h')
                    if hot==0 and b in(1,2) and 1<=a<w-1: c='j'
            g.set(U,V,c)
# =================================================== 1 DEPÓSITOS
def depositos(fr,lit=True):
    g=G()
    carts(g,(-15,-12,-9),lit,3,-9)
    body=region(lambda u,v: moon(u,v,7))
    relief(g,body,'pqrs',top=1,left=0,bot=1)
    c=slot(fr,11)
    for a in (1,):                                    # subida al cuello y toma del depósito central
        for v in (-5,-4,-3): c[(-a,v)]=(-v-2-fr,0)
    for v in range(5,8):                              # toma de los depósitos intermedios
        for i in (0,1): c[(-8+i,v)]=(-8-(v-3)-fr,0 if i else 1)
    lane(g,c,lit)
    depot(g,-17,4,6,9,lit,-12-fr); depot(g,-10,6,5,8,lit,-11-fr); depot(g,-3,6,6,10,lit,-7-fr)
    g.mirror()
    rings(g,((-19,7,2),(-14,7,2),(-9,8,3)),fr,'pqrs')
    for i,ch in enumerate('ghiiihg' if lit else 'effffe'): pass
    g.outline(); return g
# =================================================== 2 ANILLO DE MUNICIÓN
def hexring(fr,n=12):
    """camino cerrado de la cinta: tramos planos delante y detrás y 45° a los lados"""
    P=[(-9,-5.5),(9,-5.5),(13.5,-10),(9,-14.5),(-9,-14.5),(-13.5,-10)]
    seg=[(P[i],P[(i+1)%6]) for i in range(6)]; L=[math.dist(a,b) for a,b in seg]; T=sum(L); out=[]
    for i in range(n):
        s=((i+fr/4)/n*T)%T
        for (a,b),l in zip(seg,L):
            if s<=l: f=s/l; out.append((a[0]+(b[0]-a[0])*f,a[1]+(b[1]-a[1])*f)); break
            s-=l
    return seg,out
def anillo(fr,lit=True):
    g=G()
    # tambor
    d=region(lambda u,v:A(u)<=7 and 5<=v<=13 and not(A(u)==7 and v==13)); relief(g,d,'1234',top=0,left=0,bot=1)
    lightbar(g,9,4,lit)
    body=region(lambda u,v: moon(u,v)); relief(g,body,'pqrs',top=1,left=0,bot=1)
    c=slot(fr)
    for v in (-5,-4,-3): c[(-1,v)]=(-v-2-fr,0)
    lane(g,c,lit)
    g.mirror()
    seg,bul=hexring(fr)
    def dist(u,v,s):
        (x0,y0),(x1,y1)=s; px,py=u+.5,v+.5; dx,dy=x1-x0,y1-y0; t=max(0,min(1,((px-x0)*dx+(py-y0)*dy)/(dx*dx+dy*dy)))
        return math.hypot(px-x0-t*dx,py-y0-t*dy)
    def track(back):
        ss=[seg[i] for i in ((2,3,4) if back else (0,1,5))]
        for (u,v) in full(lambda u,v:-20<v<0):
            if (v+.5<-10)!=back: continue
            dd=min(dist(u,v,s) for s in ss)
            if dd<3.3: g.set(u,v,'O')
        for (u,v) in full(lambda u,v:-20<v<0):
            if (v+.5<-10)!=back: continue
            dd=min(dist(u,v,s) for s in ss)
            if dd<2.5: g.set(u,v,('2' if back else '3') if v+.5<(-14.5 if back else -5.5)-0 or (dd>1.6 and u<-9) else '1' if back or dd<=1.6 else '2')
            if dd<1.6: g.set(u,v,'k')
        for (x,y) in bul:
            if (y<-10)!=back: continue
            U,V=round(x-1.5),round(y-1.5)
            for b,row in enumerate(('gig','ijh','ghg') if lit else ('eGe'.replace('G','f'),'fff','eff')):
                g.put(U,V+b,row if not back else {'gig':'ghg','ijh':'hih','ghg':'ghg'}.get(row,row))
    track(True)
    rings(g,((-19,7,2),(-11,7,2)),fr,'pqrs',bottom=-5)
    track(False)
    g.outline(); return g
# =================================================== 3 CARGADORES
def cargadores(fr,lit=True):
    g=G()
    d=region(lambda u,v:A(u)<=8 and 5<=v<=14 and A(u)+v<=20); relief(g,d,'1234',top=0,left=0,bot=1)
    lightbar(g,10,5,lit)
    mag=region(lambda u,v:7<=A(u)<=17 and -17<=v<=3 and A(u)-v<=30)
    relief(g,mag,'1234',top=1,left=0,bot=1,half=False)
    win={(u,v) for (u,v) in mag if 9<=A(u)<=14 and -14<=v<=0 and A(u)-v<=26}
    for p in win:
        for a,b in N4: g.set(p[0]+a,p[1]+b,'O')
    for (u,v) in win:
        k=(v-fr)%4; a=A(u)
        i=14-a
        pal=({0:'kihhg2',1:'jjiih3',2:'khggg1'} if lit else {0:'kff332',1:'fff443',2:'kee221'}).get(k)
        ch=pal[i] if pal else 'k'
        g.set(u,v,ch)
    body=region(lambda u,v: moon(u,v)); relief(g,body,'pqrs',top=1,left=0,bot=1)
    lane(g,slot(fr),lit)
    g.mirror()
    rings(g,((-19,7,3),(-13,6,2),(-8,7,2)),fr,'pqrs')
    g.outline(); return g
# placas: la del nivel 1, con la corona en el color nuevo
def plateL2(kind):
    g=G()
    for (u,v) in full(oct(14.5,20.5)): g.set(u,v,'O' if not oct(13.5,19.5)(u,v) else ringtone(u,v))
    for p in full(oct(11.5,15.5)): g.set(*p,'O')
    for (u,v) in full(oct(10.5,14.5)):
        a,b=abs(u+.5),abs(v+.5); on=min(a,b)<3.6 or abs(a-b)<3.2
        g.set(u,v,('r' if on else 'p'))
    for p in full(oct(8.5,12.5)): g.set(*p,'O')
    for p in full(oct(7.5,11.5)): g.set(*p,'2')
    return g
WARM=dict(e='22101a',f='48222e',g='d08a48',h='ffdc8c',i='fff3cc',j='ffffff')
P1={**WARM,**CRIM}
DES=[('depositos',depositos,P1),('anillo',anillo,P1),('cargadores',cargadores,P1)]
if __name__=='__main__':
    import make_minigun as m
    K=8; o=Image.new('RGBA',(4*W*K,2*H*K+110),(24,22,44,255))
    for j,lit in enumerate((True,False)):
        l1=Image.new('RGBA',(W,H)); l1.alpha_composite(m.plate().image(),(CX-16,CY-16)); l1.alpha_composite(m.cannon(1,lit).image(),(CX-16,CY-17))
        for i,(n,f,p) in enumerate([('l1',None,None)]+DES):
            t=l1 if f is None else mount(plateL2(n).img(p),f(1,lit).img(p))
            o.alpha_composite(t.resize((W*K,H*K),0),(i*W*K,j*H*K)); o.alpha_composite(t.resize((W*2,H*2),0),(i*W*K+30+j*120,2*H*K))
    o.save(sys.argv[1])
