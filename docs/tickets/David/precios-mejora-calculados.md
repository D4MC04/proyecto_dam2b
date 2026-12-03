# Precios de mejora y venta calculados

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: medium

## Por qué
Cada nivel de una torreta guarda su propio precio, así que al cambiar el de la torreta hay que cambiar también a mano los de sus mejoras.

## Qué hay que hacer
- El precio solo se guarda en la torreta de nivel 1. El de los demás niveles se calcula: el nivel 2 cuesta el doble y el 3 el cuádruple. Ejemplo: Lanzacohetes 250, Lanzamisiles 500, Lanzamisiles II 1000.
- Vender devuelve siempre la mitad del precio del nivel que tiene la torreta: 125, 250 y 500 en el ejemplo. Hoy el nivel 2 devuelve la mitad de todo lo invertido (375).
- En el panel de balanceo, el coste se edita solo en el nivel 1; en el 2 y el 3 sale calculado.

## Qué leer
Solo esto; `/work` no lee nada más de docs/design.
- docs/design/torretas.md › "Mejorar (fusión)", "Vender" y "Datos"
- scripts/resources/TurretData.gd › `cost` y `fusion`
- scripts/entities/Turret.gd › `invested` y `get_sell_value()`
- scripts/level/BuildManager.gd › `upgrade_selected()`
- tools/balance/turrets.js › `totalCost()` y `turretColumn("cost", ...)`

## Archivos que toca
- scripts/resources/TurretData.gd
- scripts/entities/Turret.gd
- scripts/level/BuildManager.gd
- resources/turret_data/ (los `_fusion` y `_level3`)
- tools/balance/turrets.js
- docs/design/torretas.md

## Cómo se prueba a mano
1. Colocar un Lanzacohetes: cuesta 250 y venderlo da 125.
2. Mejorarlo a nivel 2: cuesta 500 y venderlo da 250. A nivel 3: cuesta 1000 y venderlo da 500.
3. En el panel de balanceo, cambiar el coste del Lanzacohetes: los de sus mejoras cambian solos.
