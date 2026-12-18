extends RefCounted
class_name DamageRecord
## Daño y bajas que se le apuntan a una torreta o a un lanzamiento de un poder en el registro de partidas.
## Va aparte del nodo: una bala lo lleva consigo y sigue apuntando aunque su torreta se venda o se mejore.

var damage: float = 0.0
var kills: int = 0

func add(amount: float, killed: bool) -> void:
	damage += amount
	if killed:
		kills += 1

func reset() -> void:
	damage = 0.0
	kills = 0
