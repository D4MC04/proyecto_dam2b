from PIL import Image, ImageDraw, ImageFont
import sys
O=sys.argv[1]
F=lambda n: ImageFont.truetype('assets/fonts/Monogram.ttf',n)
BG=(10,15,26); T=(204,230,255); D=(120,160,190)
N={'a':('1','Columna: exportar sobre borrar - aviso en una tira bajo el panel',(630,0)),
   'b':('2','En fila: cartucho de datos - aviso dentro de la propia tarjeta',(632,0)),
   'c':('3','Pestaña de la tarjeta, con rótulo - aviso en caja centrada',(606,0))}
sh=lambda c,s: Image.open(f'{O}/{c}_shot_{s}.png').convert('RGB')
def text(d,xy,t,n=32,c=T): d.fontmode='1'; d.text(xy,t,font=F(n),fill=c)
for c,(n,name,(x,_)) in N.items():
    W=Image.new('RGB',(1936,1316),BG); d=ImageDraw.Draw(W)
    text(d,(16,4),f'{n}. {name}',48)
    text(d,(16,60),'TAMAÑO REAL',32,D); W.paste(sh(c,'normal'),(0,100))
    for j,(s,l) in enumerate((('normal','AMPLIADO x4'),('hover','CON EL RATÓN ENCIMA'))):
        X=992+j*472; text(d,(X,60),l,32,D)
        for i,y in enumerate((168,336)):
            W.paste(sh(c,s).crop((x,y,x+112,y+76)).resize((448,304),0),(X,100+i*316))
    text(d,(16,726),'SALE BIEN',32,D); W.paste(sh(c,'ok'),(0,766))
    text(d,(992,726),'SALE MAL',32,D); W.paste(sh(c,'error'),(976,766))
    W.save(f'{O}/boceto_{n}.png')
W=Image.new('RGB',(1936,1190),BG); d=ImageDraw.Draw(W)
for i,(c,(n,name,_)) in enumerate(N.items()):
    X=16+i*640; text(d,(X,4),f'{n}. '+name.split(':')[0].split(',')[0],48)
    for k,s in enumerate(('normal','ok')): W.paste(sh(c,s).crop((168,92,792,530)),(X,64+k*450))
    for k,kind in enumerate(('export','import')):
        im=Image.open(f'{O}/{c}_{kind}.png')
        if c=='a':
            q=Image.new('RGBA',im.size,(64,224,240,255)); q.putalpha(im.getchannel('A')); im=q
        im=im.resize((im.width*8,im.height*8),0); W.paste(im,(X+60+k*250,980),im)
W.save(f'{O}/comparativa.png')
