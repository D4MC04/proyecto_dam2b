# Ejecutable portable para compartir el juego

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium

## Por qué
Para pasarles el juego a los amigos sin que tengan que instalar nada ni abrir Godot: un solo `.exe` que se abre con doble clic.

## Qué hay que hacer
- Crear `export_presets.cfg` con un preset de Windows Desktop que meta los datos dentro del ejecutable (`embed_pck`), para que sea un único `.exe` portable sin instalador.
- Un script (por ejemplo `tools/export/exportar.ps1`) que exporte en versión release a `AstroArtillery.exe` en la raíz del proyecto, con la ruta de Godot de la variable `GODOT`. Si faltan las plantillas de exportación de Godot, que lo diga y explique cómo instalarlas.
- El `.exe` no se sube a git (añadirlo a `.gitignore`): pesa mucho y se regenera con el script.
- Comprobar que en release no funcionan los argumentos de prueba de `DevLaunch.gd` y que el juego guarda las partidas donde siempre (`user://`).
- Explicar en `docs/CLAUDE-CODE.md`, en pocas líneas, cómo sacar el `.exe` y pasárselo a alguien.

## Qué leer
- project.godot › `[application]`
- scripts/screens/DevLaunch.gd (que solo funcione en depuración)

## Archivos que toca
- export_presets.cfg (nuevo)
- tools/export/exportar.ps1 (nuevo)
- .gitignore
- docs/CLAUDE-CODE.md

## Cómo se prueba a mano
1. Lanzar el script de exportación.
2. Copiar `AstroArtillery.exe` a otra carpeta (por ejemplo el escritorio) y abrirlo con doble clic.
3. Debería arrancar el juego en la pantalla de inicio, sin Godot ni instalación, y guardar la partida.
