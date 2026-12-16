import sys
S=sys.argv[1]; sys.path.insert(0,S)
import d1,d2
from d1 import m
from PIL import Image
def entero(g,f,lit):
    for y in range(22,28): m.tube_row(g,y,f/4,False,9,22,6,0.25)
d1.IDEAS.update(actual=d1.actual,entero=entero)
for i,n in enumerate(('actual','entero')):
    m.strip([d1.cannon(f,True,n) for f in range(4)]).save(f'scenes/dev_preview/on_{i}.png')
    m.strip([d1.cannon(f,False,n) for f in range(4)]).save(f'scenes/dev_preview/off_{i}.png')
# comprobar: respecto al boceto anterior solo cambian las filas 22 y 27
a,b=[d1.cannon(f,True,'entero') for f in range(4)],[d1.cannon(f,True,'r0') for f in range(4)]
print({y for p,q in zip(a,b) for y in range(32) for x in range(32) if p.getpixel((x,y))!=q.getpixel((x,y))})
# filas del tambor que no cambian nunca entre frames
print([y for y in range(22,28) if len({p.crop((10,y,22,y+1)).tobytes() for p in a})==1])
pl=m.plate().image(); o=Image.new('RGBA',(4*230,230),(40,16,28,255)); gif=[]
for f in range(4):
    t=pl.copy(); t.alpha_composite(a[f]); o.alpha_composite(t.resize((224,224),0),(f*230,3))
o.save(S+'/frames.png')
off=[d1.cannon(f,False,'entero') for f in range(4)]
for i in range(64):
    s=min(max((i-12)/6,0),1) if i<46 else max(1-(i-46)/8,0); f=i%4 if s>0 else 0
    im=Image.new('RGBA',(40,40),(40,16,28,255)); im.alpha_composite(pl,(4,4)); im.alpha_composite(Image.blend(off[f],a[f],s),(4,4))
    gif.append(im.convert('RGB').resize((400,400),0))
gif[0].save(S+'/tambor_entero.gif',save_all=True,append_images=gif[1:],duration=80,loop=0)
