---
name: design
description: Directrices de diseño y forma de trabajar para todo lo visual de Astro Artillery - sprites, animaciones, efectos, iconos, UI y menús, la estación, la oficina, fondos y tiles, y visuales que se construyen en código (_draw, StyleBox propios, shaders, tweens, partículas). Usar siempre antes de crear o cambiar cualquier asset o visual del juego, también dentro de /work, /fix, /add, /ideas y /mejora. Decide si toca bocetos o cambio directo, cómo enseñarlos (imagen, GIF o mini-escena en Godot) y qué reglas de estilo cumplir.
argument-hint: "[qué se quiere diseñar o cambiar]"
---

Trabajo visual: $ARGUMENTS

Esta skill fija **cómo** se trabaja lo visual (siempre igual) y **qué reglas** cumple. Las reglas están en `.claude/skills/design/reglas.md`: léelo entero antes de diseñar o cambiar nada. Los tamaños, paletas y convenciones de los assets que ya existen están en `docs/design/art.md` (no lo leas entero: saca los títulos con Grep `^#|^- \*\*` y lee lo que toque).

## 1. Qué tipo de cambio es
Decídelo tú al empezar y dilo en una línea al usuario ("Esto es un ajuste: lo cambio directo" / "Esto es un diseño: primero bocetos").

- **Ajuste**: mover algo, alinear, márgenes, separaciones, ensanchar o encoger, cambiar un color concreto, arreglar píxeles sueltos, cambiar una velocidad o duración de animación. → Se implementa directo, sin preguntas ni bocetos. Las reglas se cumplen igual.
- **Diseño**: algo que no existe (sprite, icono, efecto, pantalla, panel, animación nueva) o cambiar cómo se ve algo (rediseño, otra silueta, otro estilo, otra composición). → Fase de bocetos (apartados 2 a 4) antes de tocar el juego.
- Si dudas, es diseño, pero en la pregunta del apartado 2 ofrece "Ninguno, implementa directo".
- Las torretas de nivel 2 y 3 siguen `/mejora`, que manda sobre los apartados 2 a 4; las reglas de `reglas.md` se cumplen igual.

## 2. Preguntar al principio (solo en diseños)
Si el ticket trae la línea `Bocetos:` o el usuario ya lo ha dicho en el chat, no preguntes: usa eso. Si no, **un solo** AskUserQuestion, antes de leer o proponer nada más, con la opción recomendada primero:

- **Cuántos bocetos**: 3 (recomendado), 2, 4, o "Ninguno, implementa directo".
- **Cómo verlos**, recomendando según lo que sea:
  - *Imagen* (PNG): algo estático (sprite sin animar, icono, tile, composición de UI).
  - *GIF animado*: cualquier cosa que se mueva (animaciones, efectos, disparos, transiciones, cómo entra un panel).
  - *Mini-escena en el juego*: algo interactivo o que depende del contexto en movimiento (la estación reaccionando, botones con ratón encima y pulsados, un panel que se abre, algo que cambia con el estado de la partida).
  - *Imagen o GIF + mini-escena*: elegir rápido en imagen y confirmar la elegida en el juego.
- **Cuánto se aleja del estilo actual**: fiel al estilo del juego (recomendado), uno fiel y los demás más atrevidos, o exploratorio.

Lo demás no se pregunta: se asume lo de este archivo.

## 3. Referencias (siempre, también en ajustes)
- Antes de dibujar, junta 2 a 4 referencias **del propio juego**: lo más parecido que ya existe (misma categoría y tamaño) y lo que va a estar al lado en pantalla. Mira sus PNG (con Read) y, si vas a usar sus colores, cuéntalos con Python y Pillow en vez de adivinarlos.
- Mira si en `assets/pending/` (diseños guardados que aún no se usan, ordenados por carpetas de categoría: `ui/`, `naves/`, `torretas/`, `oficina/`, `fondos/`...) hay algo que encaje: se puede ofrecer como uno de los bocetos.
- Si existe un generador (`scripts/tools/make_*.gd` o `.py`) para algo parecido, parte de él: misma forma de construir (plantillas de texto, figuras calculadas, perfiles), mismas rampas, misma luz.
- En la UI, parte de los estilos que ya hay (`ClippedBoxStyle`, `OverlayFrame`, `TabletFrameStyle`, `StatRow`, `menu_theme.tres`) y de las medidas de `docs/design/ui.md`, no de un estilo nuevo.

## 4. Bocetos
- **Exactamente** el número pedido. Cada uno es una dirección distinta (silueta, composición o idea diferente), no el mismo con otro color. Ninguno rompe las reglas.
- Se hacen en la carpeta temporal de la sesión (scratchpad), nunca en el repo. Con Python y Pillow, o con el generador del proyecto si admite `--preview=<carpeta>` (como `make_saboteadora.gd`). Si el asset final va a salir de un generador nuevo, escríbelo ya con `--preview=` y que el boceto sea su salida: así lo elegido es exactamente lo que se implementa.
- Cada lámina enseña el boceto **a tamaño real sobre el fondo del juego, junto a sus referencias**, y al lado ampliado (×4 a ×8, vecino más próximo, sin suavizar), con su número y un nombre corto. Además, una lámina comparativa con todos juntos.
- **Imagen**: PNG. **GIF**: a los fps reales de la animación, en bucle, con todos sus estados (reposo, acción, vuelta al reposo); si hay disparo, contra una fila de naves.
- **Mini-escena**: en `scenes/dev_preview/` y `scripts/dev_preview/` (ignoradas por git, se borran antes de `/merge`). Una escena con el contexto real (la estación, la barra, el nivel) donde las teclas 1 a N cambian de boceto y en pantalla pone cuál es. Se abre con el script de `/test` y `-Scene res://scenes/dev_preview/<x>.tscn`; di que está abierta solo si imprime `JUEGO OK`.
- **Antes de enseñarlos**, mira cada imagen y fotogramas sueltos de cada GIF con Read y repasa la lista de `reglas.md`. Si algo falla, corrígelo antes.
- Enséñalos dentro del chat, enviando las imágenes y los GIF (SendUserFile con `display: "render"`, uno por boceto y la comparativa). No le pases rutas al usuario ni se los abras en el editor: los quiere ver en el chat. En texto, una línea por boceto: nombre, qué lo distingue y, si cambia algo del juego, los números.
- El usuario elige. Los bocetos no elegidos se guardan en `assets/pending/` (apartado 5). No hagas rondas nuevas ni mezclas por tu cuenta: cambia solo lo que pida. Si pide retoques, se rehace solo ese boceto con la misma vista.

## 5. Implementar
- Dentro de `/work` o `/fix`: implementa el elegido. Si no hay ticket y no es un ajuste, pásalo a ticket con `/add`, poniendo en él la ruta absoluta de la lámina o el GIF elegido, los números exactos y los pasos de la animación.
- Los sprites nuevos o rediseñados salen de un generador en `scripts/tools/` (ver `reglas.md`), no se pintan a mano ni se escriben píxel a píxel en el PNG final.
- Al acabar, compara lo implementado con el boceto elegido (mira el PNG o un fotograma generado con Read). Si se ve distinto, arréglalo antes de `/test`.
- **Guardar lo descartado, siempre y sin preguntar**: al acabar la tarea de diseño (también en las mejoras de torretas de `/mejora`), todas las opciones no elegidas y los assets que dejan de usarse (el sprite sustituido, si ya no lo usa nada) van a `assets/pending/<categoría>/<diseño>/`, con sus PNG o GIF y su generador si lo hay. Categorías: `ui/`, `naves/`, `torretas/`, `oficina/`, `fondos/`; si ninguna encaja, crea otra con nombre claro en plural. Una carpeta por diseño, con nombre corto en snake_case (en torretas, `<torreta>_<idea>`). Se guardan en la misma rama del trabajo, sin esperar la orden del usuario, y se apuntan en "Assets pendientes" de `docs/design/art.md`.
- Documenta el asset en `docs/design/art.md` (y en el `docs/design/` de su sistema si cambia cómo funciona), como ya hacen las entradas de allí: tamaños, colores, frames y qué script lo genera.

## 6. Afinar las reglas (siempre)
Cada trabajo visual puede mejorar `reglas.md`. Hazlo en la misma rama que el trabajo, sin preguntar, y dilo al final en una línea ("Regla nueva en design: ...").

- Cuando el usuario **corrige** algo visual ("está descentrado", "demasiado recargado", "no pega con el resto", "el texto queda pegado") y la corrección sirve para más casos que este, añádela a **Reglas** o afina la que ya hay. Si choca con una regla existente, cámbiala (la nueva manda) en vez de dejar las dos.
- Cuando el usuario **elige** un boceto o rechaza otros y eso dice algo de su gusto (el más sobrio, el de silueta más clara, el que menos brilla), anótalo en **Preferencias vistas** con el ejemplo. Si la misma preferencia sale dos veces, pásala a **Reglas**.
- Una regla es una línea: qué se hace, por qué si no es obvio y un ejemplo real del juego. Lo que solo vale para un asset concreto va a `docs/design/art.md`, no aquí.
- No dupliques lo que ya está en `docs/design/art.md` o `ui.md`: remite a ellos.
