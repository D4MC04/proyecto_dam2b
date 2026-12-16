"""GIF de los bocetos: escena a tamaño de juego (×2) con nivel 1 y nivel 2 disparando a Darts que cruzan,
y las dos ampliadas (×6), en reposo y disparando. Uso: gif.py <salida>"""
import sys, math, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import mg2, n2, n3
from mg2 import m
from PIL import Image, ImageDraw, ImageFont
OUT=sys.argv[1]; T='assets/sprites/turrets/'; DT=.02
L=lambda p:Image.open(p).convert('RGBA')
strip=lambda im,n:[im.crop((i*im.width//n,0,(i+1)*im.width//n,im.height)) for i in range(n)]
W,H=n2.W,n2.H; CX,CY=n2.CX,n2.CY; CAN=n2.H
def l1(f,lit):
    im=Image.new('RGBA',(W,H)); im.alpha_composite(m.cannon(f,lit).image(),(CX-16,CY-17)); return im
def plate1():
    im=Image.new('RGBA',(W,H)); im.alpha_composite(m.plate().image(),(CX-16,CY-16)); return im
PALN=n2.PALS['rojo']
def setpal(p):
    global PALN
    PALN={'a':p['g'],'b':p['h'],'c':p['i'],'w':p['j'],'e':p['g']}
R=m.rgba
def bullet2():
    """bala de nivel 2: la misma bala de luz que corre por la torreta (núcleo blanco y halo), con estela"""
    out=[]
    for k in range(2):
        im=Image.new('RGBA',(6,12)); p=im.load()
        rows=['.bccb.','bcwwcb','bcwwcb','bcwwcb','.bccb.','.bccb.','.abba.','.abba.','..aa..','..ee..'] if k==0 else ['.bccb.','bcwwcb','bwwwwb','bcwwcb','bccccb','.bccb.','.abba.','..bb..','..aa..','..ee..']
        for y,r in enumerate(rows):
            for x,c in enumerate(r):
                if c!='.': p[x,y+1]=R(PALN['a'],120) if c=='e' else R(PALN[c])
        out.append(im)
    return out
def flash2():
    rowsets=[['.....bb.....','.....cc.....','..b..cc..b..','...bcwwcb...','...bwwwwb...','..bcwwwwcb..','..bcwwwwcb..','...cwwwwc...'],
             ['.....bb.....','....bccb....','...bcwwcb...','...cwwwwc...'],
             ['...b....b...','.....bb.....','....bccb....']]
    out=[]
    for rs in rowsets:
        im=Image.new('RGBA',(16,16)); p=im.load()
        for i,r in enumerate(rs):
            for x,c in enumerate(r):
                if c!='.': p[x+2,11-len(rs)+i]=R(PALN[c])
        out.append(im)
    return out
FX={1:(strip(L(T+'minigun/minigun_flash_sheet.png'),3),strip(L(T+'minigun/minigun_bullet_sheet.png'),2)),2:None}
IMP1=strip(L(T+'minigun/minigun_impact_sheet.png'),4)
def impact2():
    mp={'961432':'a','ff3c5a':'b','ffaabe':'c','fff0f4':'w'}; out=[]
    for im in IMP1:
        im=im.copy(); p=im.load()
        for y in range(16):
            for x in range(16):
                q=p[x,y]
                if q[3]: p[x,y]=R(PALN[mp['%02x%02x%02x'%q[:3]]],q[3])
        out.append(im)
    return out
IMP={1:IMP1}
DART=[L(f'assets/sprites/enemies/dart/dart_{i}.png') for i in range(3)]
PAD=L('assets/tilesets/espacio/espacio_casillas_torreta.png').crop((0,0,32,32))
BACK=L('assets/sprites/backgrounds/espacio/fondo_nebulosa.png')
F=lambda s,b=True:ImageFont.truetype('C:/Windows/Fonts/segoeui%s.ttf'%('b' if b else ''),s)
def rot(im,deg,S):
    """Como straight_rotation: 16 puntos por píxel y escaleras de 45° recortadas a línea recta."""
    a=np.array(im).astype(float)/255; a[...,:3]*=a[...,3:]; h,w=a.shape[:2]
    a=np.pad(a,((14,14),(14,14),(0,0))); cx,cy=CX+14,CY+14; n=66*S
    if deg%90==0 and deg==0:
        o=im.resize((w*S,h*S),0); c=Image.new('RGBA',(n,n)); c.alpha_composite(o,(n//2-CX*S,n//2-CY*S)); return c
    th=math.radians(deg); co,si=math.cos(th),math.sin(th); tot=np.zeros((n,n,4))
    yy,xx=np.mgrid[0:n,0:n]
    def tx(x,y): return a[np.clip(y,0,a.shape[0]-1),np.clip(x,0,a.shape[1]-1)]
    eq=lambda p,q:(np.abs(p-q)<1e-6).all(-1)
    for i in range(16):
        X=(xx+(i%4+.5)/4-n/2)/S; Y=(yy+(i//4+.5)/4-n/2)/S
        u=co*X+si*Y+cx; v=-si*X+co*Y+cy; tu=np.floor(u).astype(int); tv=np.floor(v).astype(int)
        fu=u-tu-.5; fv=v-tv-.5; sx=np.where(fu<0,-1,1); sy=np.where(fv<0,-1,1)
        c0=tx(tu,tv);c1=tx(tu+sx,tv);c2=tx(tu,tv+sy);c3=tx(tu+sx,tv-sy);c4=tx(tu-sx,tv+sy);c5=tx(tu-sx,tv);c6=tx(tu,tv-sy)
        k=(np.abs(fu)+np.abs(fv)>.5)&eq(c1,c2)&~eq(c1,c0)&(eq(c3,c0)|eq(c4,c0))&~eq(c5,c1)&~eq(c6,c1)
        tot+=np.where(k[...,None],c1,c0)
    tot/=16; al=tot[...,3:]; rgb=np.where(al>0,tot[...,:3]/np.maximum(al,1e-6),0)
    return Image.fromarray((np.concatenate([rgb,al],-1)*255+.5).astype('uint8'),'RGBA')
class Tur:
    def __init__(s,fn,lvl,x,y,plate,muz):
        s.on=[fn(f,True) for f in range(4)]; s.off=[fn(f,False) for f in range(4)]
        s.on=[i.img() if hasattr(i,'img') else i for i in s.on]; s.off=[i.img() if hasattr(i,'img') else i for i in s.off]
        s.lvl=lvl;s.x=x;s.y=y;s.plate=plate;s.muz=muz;s.cache={}
        s.ang=0.;s.spin=0.;s.phase=0.;s.heat=0;s.next=0.;s.shots=0;s.fl=99.;s.side=0
        s.cd=(.4,.05,.35) if lvl==1 else (.3,.04,.3)
    def img(s,st,S,rotate=True):
        k=(st['p'],round(st['s']*6),round(st['a']/2)*2 if rotate else 0,S)
        if k not in s.cache: s.cache[k]=rot(Image.blend(s.off[k[0]],s.on[k[0]],k[1]/6),k[2],S)
        return s.cache[k]
SW,SH=176,158
def sim(turs,loops=2):
    rec=[]
    for lp in range(loops):
        rec=[];t=0.;ships=[];bul=[];imp=[]
        for i,hp in enumerate((16,26,40)): ships.append({'d':-20-50*i,'hp':hp})
        for s in turs: s.heat=0;s.next=0
        N=420
        for fr in range(N):
            def pos(sh): return (sh['d'],44+14*math.sin(sh['d']/34))
            if t>.5:
                for sh in ships: sh['d']+=48*DT
            vis=[sh for sh in ships if sh['hp']>0 and 6<sh['d']<SW-4]
            stt=[]
            for s in turs:
                tg=max(vis,key=lambda q:q['d']) if vis else None
                want=s.ang
                if tg:
                    px,py=pos(tg); px+=3; want=math.degrees(math.atan2(px-s.x,s.y-py))
                elif fr>N-70: want=0
                s.ang+=max(-5,min(5,want-s.ang))
                s.spin=min(1,s.spin+DT/s.cd[2]) if tg else max(0,s.spin-DT/.6)
                cd=s.cd[0]+(s.cd[1]-s.cd[0])*min(s.heat/14,1)**2
                s.phase+=12*min(5,s.spin*s.cd[0]/cd)*DT
                if not tg and s.spin==0: s.phase=float(math.floor(s.phase)) if fr<N-40 else 0.
                s.fl+=DT; st_m=None
                if tg and s.spin>=1 and t>=s.next and abs(want-s.ang)<4:
                    mx,my=s.muz; mx*=(-1 if s.shots%2 else 1); th=math.radians(s.ang)
                    bx=s.x+mx*math.cos(th)-my*math.sin(th); by=s.y+mx*math.sin(th)+my*math.cos(th)
                    bul.append({'x':bx,'y':by,'t':tg,'l':s.lvl,'a':s.ang}); s.shots+=1;s.heat+=1;s.next=t+cd;s.fl=0.;s.side=mx
                stt.append({'p':int(s.phase)%4,'s':s.spin,'a':s.ang,'f':s.fl,'m':s.side})
            for b in bul[:]:
                px,py=pos(b['t']); dx,dy=px-b['x'],py-b['y']; D=math.hypot(dx,dy); st=400*DT
                if D<=st+5:
                    bul.remove(b)
                    if b['t']['hp']>0:
                        b['t']['hp']-=1 if b['l']==1 else 1.4; imp.append([b['x']+dx*(D-4)/D,b['y']+dy*(D-4)/D,t,1,b['l']])
                        if b['t']['hp']<=0: imp.append([px,py,t,2,b['l']])
                else: b['x']+=dx/D*st;b['y']+=dy/D*st;b['a']=math.degrees(math.atan2(dx,-dy))
            imp=[i for i in imp if t-i[2]<.2]
            rec.append({'t':t,'tur':stt,'b':[dict(b) for b in bul],'i':[list(i) for i in imp],'sh':[pos(q) for q in ships if q['hp']>0 and q['d']>-20]})
            t+=DT
    return rec
def spr(dst,im,x,y,S,deg=0):
    if deg%90: im=im.resize((im.width*S,im.height*S),0).rotate(-deg,Image.NEAREST,expand=True)
    else: im=im.rotate(-deg,expand=True) if deg else im; im=im.resize((im.width*S,im.height*S),0)
    X,Y=round(x*S-im.width/2),round(y*S-im.height/2); 
    c=(max(0,-X),max(0,-Y)); 
    if c[0]<im.width and c[1]<im.height and X<dst.width and Y<dst.height: dst.alpha_composite(im.crop((c[0],c[1],im.width,im.height)),(max(0,X),max(0,Y)))
def flash(dst,s,st,S,ox,oy,ang):
    if st['f']<.1:
        im=FX[s.lvl][0][min(2,int(st['f']/.034))]; th=math.radians(ang); mx,my=st['m'],s.muz[1]+.5-(2 if s.lvl==2 else 0)
        # el fogonazo sale de la boca: la base de su dibujo (fila 10) en la fila de las bocas
        spr(dst,im,ox+mx*math.cos(th)-my*math.sin(th),oy+mx*math.sin(th)+my*math.cos(th),S,ang)
BG=(14,14,30,255)
def frame(turs,r,bg,name,sub):
    S=2; sc=bg.copy()
    for (x,y) in r['sh']: spr(sc,DART[int(r['t']*10)%3],x,y,S,90+math.degrees(math.atan(14/34*math.cos(x/34))))
    for s,st in zip(turs,r['tur']):
        c=s.img(st,S); sc.alpha_composite(c,(s.x*S-c.width//2,s.y*S-c.height//2)); flash(sc,s,st,S,s.x,s.y,st['a'])
    for b in r['b']: spr(sc,FX[b['l']][1][int(r['t']*12)%2],b['x'],b['y'],S,b['a'])
    for (x,y,t0,k,lv) in r['i']:
        im=IMP[lv][min(3,int((r['t']-t0)/.05))]; im=im.resize((32,32),0) if k==2 else im; spr(sc,im,x,y,S)
    B=6; im=Image.new('RGBA',(SW*2+16+2*46*B+8,SH*2+44),BG); d=ImageDraw.Draw(im)
    d.text((8,6),name,font=F(17),fill=(255,170,190,255)); d.text((8+d.textlength(name,font=F(17))+12,9),sub,font=F(13,False),fill=(150,162,182,255))
    im.alpha_composite(sc,(8,36)); x0=SW*2+16
    for i,(s,st) in enumerate(zip(turs,r['tur'])):
        big=Image.new('RGBA',(46*B,SH*2),(24,22,44,255)); ox,oy=23,30
        p=s.plate.resize((W*B,H*B),0); big.alpha_composite(p,(ox*B-CX*B,oy*B-CY*B))
        c=s.img(st,B,False); X,Y=ox*B-c.width//2,oy*B-c.height//2; big.alpha_composite(c.crop((max(0,-X),max(0,-Y),c.width,c.height)),(max(0,X),max(0,Y)))
        flash(big,s,st,B,ox,oy,0)
        im.alpha_composite(big,(x0+i*46*B,36)); ImageDraw.Draw(im).text((x0+i*46*B+8,40),'Nivel %d'%s.lvl,font=F(13),fill=(150,162,182,255))
    return im.convert('RGB')
SK=[('1','1. Depósitos',"cinco depósitos alimentan la media luna y la luz sube al cuello",n3.depositos,lambda:n3.plateL2(1),n3.P1,(0,-23)),
    ('2','2. Anillo',"una cinta de balas da vueltas alrededor del cañón",n3.anillo,lambda:n3.plateL2(1),n3.P1,(0,-23)),
    ('3','3. Cargadores',"los cartuchos pasan a cargadores que bajan balas a la media luna",n3.cargadores,lambda:n3.plateL2(1),n3.P1,(0,-23))]
def mk(fn,pl,pal,muz,x=122,y=124):
    P=pal; setpal(P); FX[2]=(flash2(),bullet2()); IMP[2]=impact2()
    return Tur(lambda f,l:fn(f,l).img(P),2,x,y,pl().img(P),muz)
def main():
    for num,name,sub,fn,pl,pal,muz in SK:
        turs=[Tur(l1,1,54,124,plate1(),(0,-17)),mk(fn,pl,pal,muz)]
        rec=sim(turs)
        bg=BACK.crop((300,60,300+SW,60+SH)).copy()
        for s in turs: bg.alpha_composite(PAD,(s.x-16,s.y-16)); bg.alpha_composite(s.plate,(s.x-CX,s.y-CY))
        bg=bg.resize((SW*2,SH*2),0)
        fr=[frame(turs,r,bg,name,sub) for r in rec]
        pal=Image.new('RGB',(fr[0].width,fr[0].height*4))
        for j,i in enumerate((0,80,150,230)): pal.paste(fr[i],(0,j*fr[0].height))
        q=pal.quantize(255,Image.Quantize.MEDIANCUT,dither=0); g=[f.quantize(palette=q,dither=0) for f in fr]
        g[0].save(f'{OUT}/boceto_{num}.gif',save_all=True,append_images=g[1:],duration=20,loop=0)
        c=Image.new('RGB',(fr[0].width,fr[0].height*3))
        for j,i in enumerate((2,90,215)): c.paste(g[i].convert('RGB'),(0,j*fr[0].height))
        c.save(f'{OUT}/check_{num}.png'); print(num,len(g),os.path.getsize(f'{OUT}/boceto_{num}.gif')//1024,'KB',[ (s.shots) for s in turs],max(i for i,q in enumerate(rec) if q['sh'] and max(a for a,_ in q['sh'])<172))
if __name__=='__main__': main()
