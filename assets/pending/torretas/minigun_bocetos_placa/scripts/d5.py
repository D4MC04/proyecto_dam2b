import sys
S=sys.argv[1]; sys.path.insert(0,S)
import d1; from d1 import m,put
# tonos: 1 punta, 2 medio, 3 centro, 4 brillo
REST={'1':'z','2':'P','3':'a','4':'b'}; LIT={'1':'P','2':'a','3':'b','4':'c'}
def light(rows,always=False):
    def f_(g,f,lit):
        T=LIT if lit or always else REST
        for y,x,s in rows:
            for i,c in enumerate(s):
                if c!='.': put(g,x+i,y,'O' if c=='O' else {'m':'1','n':'2'}.get(c) or T[c])
    return f_
L={
 'linea':[(24,12,'OOOOOOOO'),(25,12,'12344321')],
 'linea2':[(25,11,'O12344321O'),(24,12,'OOOOOOOO'),(26,12,'OOOOOOOO')],
 'borde':[(26,10,'321mm1331mm1'),(26,18,'m123'),(25,10,'2'),(25,21,'2')],
 'borde2':[(26,10,'32m123321m23'),(25,10,'1'),(25,21,'1'),(27,10,'OOOOOOOOOOOO')],
 'lente':[(23,13,'OOOOOO'),(24,13,'O3332O'),(25,13,'O2221O'),(26,13,'OOOOOO'),(24,14,'4')],
 'lente2':[(23,12,'OOOOOOOO'),(24,12,'O233332O'),(25,12,'O122221O'),(26,12,'OOOOOOOO'),(24,15,'44')],
 'tres':[(24,11,'.'),(25,11,'121m1331m121')],
}
d1.IDEAS={'actual':d1.actual,**{k:light(v) for k,v in L.items()}}
if __name__=='__main__':
    d1.sheet(list(d1.IDEAS),S+'/d1.png')
