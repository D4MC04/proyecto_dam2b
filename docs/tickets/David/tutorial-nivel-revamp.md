# Revamp del tutorial del nivel de emergencia

Estado: aceptada
Prioridad: media
Modelo recomendado: opus
Esfuerzo recomendado: high

## Por qué
El tutorial del nivel de emergencia necesita muchos arreglos (entre otros, con el balance actual sus oleadas arrasan y no se puede jugar). En vez de parchearlo por partes, se rehace entero.

## Qué hay que hacer
1. **Primero, hablarlo con el usuario.** Antes de tocar nada, repasar con él cómo funciona hoy el tutorial (pasos de NOVA, qué pide colocar y mejorar, oleadas, dinero, `TUTORIAL_UPGRADE_GIFT`, la llamada de socorro de antes) y decidir juntos cómo montarlo: qué enseña, en qué orden, qué oleadas trae y cómo se juega. No implementar nada hasta que el usuario dé el plan por bueno.
2. Con el plan aprobado, implementarlo: pasos y textos de NOVA, oleadas del nivel (en sus `.tres` o con el panel, siguiendo la skill `waves`) y lo que haga falta del nivel, sin tocar stats de torretas ni naves salvo que el usuario lo pida.
3. Lo visual que cambie sigue la skill `design`.
- El tutorial de la oficina **no** entra aquí: va en su propio ticket (`tutorial-oficina-revamp`), después de este.

## Qué leer
- docs/design/ui.md › "Tutorial del nivel de emergencia" y "Mini tutorial de los poderes" (para no romperlo)
- docs/design/niveles.md › "Nivel de emergencia"
- docs/design/menu.md › "Llamada de socorro"
- .claude/skills/waves/SKILL.md y su reglas.md
- scripts/level_ui/TutorialHints.gd, scripts/main_menu/IntroDialog.gd
- resources/level_data/emergency.tres, resources/wave_data/emergency_*.tres

## Archivos que toca
- scripts/level_ui/TutorialHints.gd (y lo que llame del nivel y de la UI)
- resources/level_data/emergency.tres, resources/wave_data/emergency_*.tres
- translations/textos.csv (y sus .translation)
- docs/design/ui.md, docs/design/niveles.md

## Cómo se prueba a mano
1. `/test` en `--level=emergency`.
2. Jugar el tutorial entero siguiendo a NOVA: se cumple el plan acordado con el usuario, las oleadas se pueden pasar y al acabar se vuelve a la oficina.
