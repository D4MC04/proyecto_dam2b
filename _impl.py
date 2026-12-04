def edit(p,pairs):
    s=open(p,encoding='utf-8',newline='').read(); c='\r\n' in s; s=s.replace('\r\n','\n')
    for old,new in pairs:
        assert old in s,(p,old[:60]); s=s.replace(old,new,1)
    if c: s=s.replace('\n','\r\n')
    open(p,'w',encoding='utf-8',newline='').write(s)
P='scripts/screens/NavedexShowcase.gd'
s=open(P,encoding='utf-8').read()
a=s.index('	# La secundaria de la Mender vuelve a dañarse'); b=s.index('	if not _known or not _data is EnemyData',a)
old=s[a:b]
edit(P,[
('preload("res://resources/enemy_data/dart_rojo.tres")','preload("res://resources/enemy_data/cruiser.tres")'),
("const COMPANION_GAP: float = 34.0","const COMPANION_GAP: float = 48.0"),
("const COMPANION_ALPHA: float = 0.45\n",""),
("		_companion.modulate.a = COMPANION_ALPHA\n",""),
(old,"""	# La secundaria de la Mender vuelve a dañarse cuando la ha curado del todo, y la Mender se rellena
	# antes de vaciarse del todo (en la vitrina no muere).
	if is_instance_valid(_companion):
		if _companion.hp >= _companion.max_hp:
			_hurt_companion()
		if is_instance_valid(_ship) and _ship.hp < _ship.max_hp * MENDER_REFILL_BELOW:
			_ship.set_health(_ship.max_hp)
			_ship.spawn_in()
"""),
])
edit(P,[(s[s.index('# Nave secundaria de la Mender: distancia'):s.index('\n',s.index('# Nave secundaria de la Mender: distancia'))],"# Nave secundaria de la Mender: distancia por delante en el camino y vida que le falta.")])
s=open(P,encoding='utf-8').read()
s=s.replace("cura con su rayo a una nave secundaria, tenue y dañada,","cura con su rayo a un Cruiser dañado que va delante,")
open(P,'w',encoding='utf-8',newline='').write(s) if '\r\n' not in open(P,'rb').read().decode() else None
M='docs/design/menu.md'
t=open(M,encoding='utf-8').read()
import re
for m in re.finditer(r'[^.]*(secundaria|tenue y dañada)[^.]*\.',t): print('-',m.group(0)[:600])
