# Stat de calentamiento para la Minigun

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Ahora la Minigun llega a su cadencia mínima siempre a mitad de los disparos hasta sobrecalentarse (constante `FULL_SPEED_HEAT` 0,5). Por eso, si se suben los disparos, tarda más en llegar a tope y no es un bufo. Con un stat propio para el calentamiento, los dos se equilibran por separado.

## Qué hay que hacer
- Nuevo campo en `TurretData`: `warmup_shots` (int), las balas que hay que disparar para llegar a `overheat_min_cooldown`. Sustituye a `FULL_SPEED_HEAT`: en `Turret._heat_cooldown()`, `t = min(balas disparadas desde el último enfriado / warmup_shots, 1)`, o el equivalente con `_heat` (`warmup_shots / overheat_shots`). La curva al cuadrado se mantiene. Con calor parcial tras enfriarse un poco, tiene que seguir siendo coherente.
- `overheat_shots` pasa a contar solo hasta el sobrecalentamiento: subirlo alarga el tramo a tope y no retrasa la llegada.
- Regla: `warmup_shots` no puede ser mayor que `overheat_shots`. Si lo es, se usa `overheat_shots`.
- Amplificador (`AmpEffect.Kind.HEAT`): ahora divide `FULL_SPEED_HEAT`. Pasa a reducir `warmup_shots` en la misma proporción y se actualiza su texto si lo nombra.
- En los tres `minigun*.tres`, poner `warmup_shots` a la mitad de su `overheat_shots`, para que se comporten igual que ahora.
- Panel de balanceo: columna nueva "Calentamiento" en el grupo Sobrecalentamiento (`tools/balance/turrets.js`, junto a "Disparos"), editable como las demás.
- Ficha del juego: stat nuevo junto a "AGUANTE" en `TurretData.get_stats()`, con su clave en `translations/textos.csv` (ES "CALENT.", EN "WARM-UP") y el `.translation` reimportado.

## Qué leer
- docs/design/torretas.md › "Sobrecalentamiento" y "Amplificador"
- scripts/entities/Turret.gd › `_heat_cooldown()`, `_add_heat()`, `_update_overheat()`, `FULL_SPEED_HEAT`
- scripts/resources/TurretData.gd › campos `overheat_*` y `get_stats()`
- scripts/resources/AmpEffect.gd › `Kind.HEAT`
- tools/balance/turrets.js › columnas del grupo "Sobrecalentamiento"

## Archivos que toca
- scripts/entities/Turret.gd
- scripts/resources/TurretData.gd
- scripts/resources/AmpEffect.gd
- resources/turret_data/minigun.tres, minigun_fusion.tres, minigun_level3.tres
- tools/balance/turrets.js
- translations/textos.csv (y su .translation)
- docs/design/torretas.md

## Cómo se prueba a mano
1. `/test` en un nivel con Minigun.
2. Colocar una Minigun y dejarla disparando: tiene que acelerar igual que antes y llegar a tope a mitad de los disparos.
3. En el panel de balanceo, la columna "Calentamiento" sale con 1/2 de los Disparos. Al bajarla, la Minigun llega antes a tope. Al subir los Disparos, llega a tope en el mismo tiempo y aguanta más antes de pararse.
4. En la ficha de la torreta sale el stat "CALENT.".
