# Monta las láminas de los bocetos con las capturas de TurretLevelsPreview. Uso: python sheets.py <carpeta>
import sys
from PIL import Image, ImageDraw, ImageFont
d=sys.argv[1]
f=lambda n: ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",n)
N={"A":"1 · Botones a los lados","B":"2 · Pestañas NV","C":"3 · Carrusel"}
S=["Nivel 1, desde la tienda","Nivel 2, colocada y seleccionada","Nivel 3, sin ver todavía"]
BG=(20,24,34)
def crop(k,i,z,h=345):
    im=Image.open(f"{d}/{k}{i}.png").convert("RGB").crop((0,0,128,h))
    return im.resize((128*z,h*z),Image.NEAREST)
for k in N:
    W=3*384+4*24; H=70+540+50+345*3+24
    s=Image.new("RGB",(W,H),BG); p=ImageDraw.Draw(s)
    p.text((24,16),N[k],font=f(30),fill="white")
    s.paste(Image.open(f"{d}/{k}2.png").convert("RGB"),((W-960)//2,70))
    for i in range(3):
        x=24+i*408
        p.text((x,70+540+14),S[i],font=f(20),fill=(190,220,235))
        s.paste(crop(k,i+1,3),(x,70+540+50))
    s.save(f"{d}/boceto_{k}.png")
W=3*(3*256+16)+4*30; H=60+345*2+24
s=Image.new("RGB",(W,H),BG); p=ImageDraw.Draw(s)
for a,k in enumerate(N):
    x0=30+a*(3*256+16+30); p.text((x0,12),N[k],font=f(28),fill="white")
    for i in range(3): s.paste(crop(k,i+1,2),(x0+i*264,60))
s.save(f"{d}/comparativa.png")
