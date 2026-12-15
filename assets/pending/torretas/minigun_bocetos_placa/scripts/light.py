import sys,math
S=sys.argv[1]; sys.path.insert(0,S)
import plates as p
from PIL import Image,ImageDraw,ImageFont
F=lambda n:ImageFont.truetype('assets/fonts/Monogram.ttf',n)
m=p.m; can=[m.cannon(f).image() for f in range(4)]
pl=p.g_granate().image(); rest=Image.open('scenes/dev_preview/rest.png')
FPS=25;DUR=9.6;N=int(DUR*FPS)
modes=[('AHORA','se congela'),('A. RALENTÍ','gira despacio'),('B. RESPIRA','brilla y se apaga')]
ph=[0.,0.,0.];spin=0.;frames=[]
for t in range(-N,N):   # una vuelta previa para enlazar
    s=(t%N)/FPS; fire=3.0<=s<5.6
    for _ in range(1):
        spin=min(1,spin+1/FPS/.35) if fire else max(0,spin-1/FPS/.6)
    heat=1+2.0*max(0,min(1,(s-3.3)/2)) if fire else 1+2*max(0,1-(s-5.6)/.6)*(s>=5.6)
    for i in range(3):
        v=spin*heat
        if i==1: v=max(v,.4)
        ph[i]=(ph[i]+12*v/FPS)%4
    if t<0: continue
    im=Image.new('RGB',(780,330),(26,12,20));d=ImageDraw.Draw(im)
    for i,(a,b) in enumerate(modes):
        u=pl.copy();u.alpha_composite(can[int(ph[i])])
        if i==2:
            f=int(s*10)%24; r=rest.crop((f*32,0,f*32+32,32)); r.putalpha(r.getchannel('A').point(lambda v:round(v*(1-spin)))); u.alpha_composite(r)
        big=u.resize((192,192),0); im.paste(big,(i*260+34,80),big)
        sm=u.resize((64,64),0); im.paste(sm,(i*260+190,250),sm)
        d.text((i*260+12,4),a,font=F(32),fill=(255,170,190) if i else (170,176,190)); d.text((i*260+12,34),b,font=F(32),fill=(150,160,180))
    d.text((12,290),'DISPARANDO' if fire else 'EN REPOSO',font=F(32),fill=(255,60,90) if fire else (150,160,180))
    frames.append(im)
pal=frames[len(frames)//2].quantize(128)
q=[f.quantize(200,dither=0) for f in frames]
q[0].save(S+'/luz.gif',save_all=True,append_images=q[1:],duration=40,loop=0,disposal=1)
o=Image.new('RGB',(780*2,330*3))
for k,i in enumerate((0,12,80,100,143,200)): o.paste(frames[i],(k%2*780,k//2*330))
o.save(S+'/luz_check.png')
