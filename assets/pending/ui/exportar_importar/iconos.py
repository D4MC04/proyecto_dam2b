# Iconos de los tres bocetos: plantillas de texto, un carácter por píxel.
import sys
from PIL import Image
OUT=sys.argv[1]
P={'k':'#0c0e16','L':'#96a2b6','M':'#606a7c','D':'#343a4a','s':'#081626','c':'#40e0f0','C':'#befaff','d':'#1c7496','e':'#0e3a4c','W':'#ffffff'}
def rgb(h): return tuple(int(h[i:i+2],16) for i in (1,3,5))+(255,)
def img(rows,outline):
    w=max(map(len,rows)); h=len(rows); o=1 if outline else 0
    im=Image.new('RGBA',(w+2*o,h+2*o))
    for y,r in enumerate(rows):
        for x,c in enumerate(r):
            if c!='.': im.putpixel((x+o,y+o),rgb(P[c]))
    if outline:
        src=im.copy()
        for y in range(im.height):
            for x in range(im.width):
                if src.getpixel((x,y))[3]==0 and any(0<=x+a<im.width and 0<=y+b<im.height and src.getpixel((x+a,y+b))[3] for a,b in((1,0),(-1,0),(0,1),(0,-1))):
                    im.putpixel((x,y),rgb(P['k']))
    return im
up=["......WW......",".....WWWW.....","....WWWWWW....","...WWWWWWWW..."]+["......WW......"]*3
down=["......WW......"]*3+["...WWWWWWWW...","....WWWWWW....",".....WWWW.....","......WW......"]
def tray(a):
    rows=a+["WW..........WW"]*4+["W"*14]*2
    # La bandeja sube 2 filas a los lados de la flecha.
    for y in (5,6): rows[y]="WW"+rows[y][2:12]+"WW"
    return rows
# A: bandeja con flecha, plana (se tiñe del color del botón)
A={'export':tray(up),'import':tray(down)}
# B: cartucho de memoria con la flecha en su pantalla
au=["ssssCCssss","sssCCCCsss","ssCCCCCCss","sCCCCCCCCs","ssssccssss","ssssccssss","ssssccssss"]
ad=au[:0]+["ssssccssss","ssssccssss","ssssccssss","sCCCCCCCCs","ssCCCCCCss","sssCCCCsss","ssssCCssss"]
def cart(a):
    r=["LLLLLLLLLLLL....","LLLLLLLLLLLLM...","LLMMMMMMMMMMMM..","LLMMMMMMMMMMMMM.","LLMssssssssssMMD"]
    r+=["LLM"+x+"MMD" for x in a]
    r+=["LLMssssssssssMMD","LLMMMMMMMMMMMMMD","LLMMkMMkMMkMMMMD","LLMMkMMkMMkMMMMD","LDDDDDDDDDDDDDDD"]
    return r
B={'export':cart(au),'import':cart(ad)}
# C: carpeta con la flecha que sale o entra
def folder(kind):
    W,H=20,18; g=[['.']*W for _ in range(H)]
    def rect(x0,y0,x1,y1,c):
        for y in range(y0,y1+1):
            for x in range(x0,x1+1): g[y][x]=c
    rect(0,4,7,5,'d'); rect(0,6,19,16,'d'); rect(0,4,7,4,'c')
    rect(1,7,18,9,'e')
    heads={'export':[(9,10,0),(8,11,1),(7,12,2),(6,13,3)],'import':[(6,13,5),(7,12,6),(8,11,7),(9,10,8)]}[kind]
    ring=[]
    shaft=(9,10,4,10) if kind=='export' else (9,10,0,4)
    px=set()
    for x0,x1,y in heads:
        for x in range(x0,x1+1): px.add((x,y))
    for y in range(shaft[2],shaft[3]+1):
        for x in (shaft[0],shaft[1]): px.add((x,y))
    for x,y in px:
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            q=(x+a,y+b)
            if q not in px and 0<=q[0]<W and 0<=q[1]<H: g[q[1]][q[0]]='k'
    for x,y in px: g[y][x]='C'
    rect(0,10,19,17,'c'); rect(0,10,19,10,'C'); rect(0,11,0,17,'C'); rect(1,17,19,17,'d'); rect(19,11,19,17,'d')
    for x in range(W):
        if g[9][x] in 'ed': g[9][x]='k'
    return [''.join(r) for r in g]
C={'export':folder('export'),'import':folder('import')}
for n,s,o in (('a',A,False),('b',B,True),('c',C,True)):
    for k,rows in s.items(): img(rows,o).save(f'{OUT}/{n}_{k}.png')
sheet=Image.new('RGBA',(620,210),(8,22,38,255)); x=6
for n in 'abc':
    for k in('export','import'):
        im=Image.open(f'{OUT}/{n}_{k}.png'); sheet.alpha_composite(im.resize((im.width*4,im.height*4),0),(x,6)); sheet.alpha_composite(im,(x,120)); x+=102
sheet.save(f'{OUT}/icons.png')
