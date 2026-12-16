import sys
S=sys.argv[1]; sys.path.insert(0,S)
import d1; from d1 import m,put
def cinta(g,f,lit):
    for x in range(11,21):
        for y in (23,24,25,26): put(g,x,y,'O')
    for x in range(12,20):
        k=(x-12-f)%4; a,b=(('a','a'),('4','3'),('3','2'),('O','O'))[k]
        put(g,x,24,a); put(g,x,25,b)
def cinta3(g,f,lit):
    for x in range(10,22):
        for y in (23,24,25,26): put(g,x,y,'O')
    for x in range(10,22):
        k=(x-11-f)%4; a,b=(('a','a'),('4','3'),('3','2'),('O','O'))[k]
        put(g,x,24,a); put(g,x,25,b)
def rotorr(row,two=False):
    def f_(g,f,lit):
        for y in (23,24,25,26): m.tube_row(g,y,f/4,False,9,22,6,0.25)
        for x in range(10,22):
            put(g,x,22,'3' if x<16 else '2'); put(g,x,27,'1')
            if row: 
                put(g,x,row,('b' if lit else 'a'))
                if two: put(g,x,row-1,'O'); put(g,x,row+1,'O')
    return f_
def rotorcap(g,f,lit):
    "cilindro entre dos tapas, con el contorno por dentro"
    for y in (24,25,26): m.tube_row(g,y,f/4,False,10,21,6,0.25)
    for x in range(10,22): put(g,x,23,'O')
    for y in (24,25,26): put(g,9,y,'O'); g.put(22,y,'O')
def faro(g,f,lit):
    rows={22:(13,18),23:(12,19),24:(11,20),25:(11,20),26:(12,19)}
    for y,(a,b) in rows.items():
        for x in range(a,b+1): put(g,x,y,'O')
    T=('c','b','a') if lit else ('a','P','z')
    for x in range(13,19): put(g,x,23,T[0])
    for x in range(12,20): put(g,x,24,T[1]); put(g,x,25,T[2])
    g.put(13,24,'ww' if lit else 'b'); g.put(12,25,T[1])
def faro2(g,f,lit):
    "lente entera que sigue el trapecio, con marco de metal"
    for x in range(12,20):
        for y in (23,24,25,26): put(g,x,y,'O')
    for y in (24,25): g.put(11,y,'O'); g.put(20,y,'O')
    T=('c','b','a') if lit else ('a','P','z')
    g.put(13,23,T[0]*6); g.put(12,24,T[0]+T[1]*6+T[2]); g.put(12,25,T[1]+T[2]*7)
    g.put(14,24,('ww' if lit else 'aa'))
d1.IDEAS={'cinta':cinta,'cinta3':cinta3,'r0':rotorr(0),'r1':rotorr(24),'r2':rotorr(25,True),'rc':rotorcap,'faro':faro,'faro2':faro2}
if __name__=='__main__': d1.sheet(list(d1.IDEAS),S+'/d1.png')
