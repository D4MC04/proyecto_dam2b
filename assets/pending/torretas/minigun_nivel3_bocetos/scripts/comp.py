import sys; sys.argv=[sys.argv[0],sys.argv[1]]
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gifs import *
D=[('Nivel 1',game('minigun'),.4,.05),('Nivel 2',game('minigun_fusion'),.3,.04)]+[(TXT[n][0],sketch(fn,p),.25,.035) for n,p,fn,m in SK]
B=5;cw=220;fr=[];ph=[0.]*5
bg=BACK.crop((60,40,610,96)).copy()
for i in range(5): bg.alpha_composite(PAD,(55+110*i-16,30-16))
bg=bg.resize((1100,112),0)
for f in range(220):
    t=f*.02; sp=max(0,min(1,(t-.8)/.3)) if t<3.2 else max(0,1-(t-3.2)/.6)
    im=Image.new('RGBA',(1100,30+260+112),BG); im.paste(bg,(0,290)); d=ImageDraw.Draw(im)
    for i,(nm,dt,c0,c1) in enumerate(D):
        k=1+2.2*min(1,max(0,t-1.1)/1.2); ph[i]+=12*sp*k*.02
        if sp==0: ph[i]=0.
        p=int(ph[i])%4; c=Image.blend(dt[1][p],dt[0][p],sp); a=dt[2].copy(); a.alpha_composite(c)
        im.alpha_composite(a.resize((220,260),0),(i*cw,30)); im.alpha_composite(a.resize((88,104),0),(i*cw+110-44,290+60-54))
        d.text((i*cw+110-d.textlength(nm,font=F(16))/2,8),nm,font=F(16),fill=(255,226,170,255) if i>1 else (160,172,192,255))
    fr.append(im.convert('RGB'))
pl=Image.new('RGB',(1100,402*3)); [pl.paste(fr[k],(0,402*j)) for j,k in enumerate((0,48,120))]
q=pl.quantize(255,Image.Quantize.MEDIANCUT,dither=0); g=[x.quantize(palette=q,dither=0) for x in fr]
g[0].save(OUT+'/comparativa.gif',save_all=True,append_images=g[1:],duration=20,loop=0)
c=Image.new('RGB',(1100,804)); c.paste(g[0].convert('RGB'),(0,0)); c.paste(g[120].convert('RGB'),(0,402)); c.save(OUT+'/check_c.png')
