extends Resource
class_name ExplosionStyle
## Aspecto de una explosión circular que el juego genera al tamaño del área (ver ExplosionCache).
## El tamaño no va aquí: sale de BulletData.splash_radius (y del Amplificador), así que se puede
## balancear el área sin tocar sprites.

# Lóbulos de la bola de fuego (5 = estrella, más = más redonda)
@export var lobes: int = 5
# Chispas que salen despedidas
@export var sparks: int = 10
# Frames de la animación; dura siempre DURATION s
@export var frames: int = 9
# Segunda onda blanca por dentro de la principal
@export var inner_wave: bool = false
