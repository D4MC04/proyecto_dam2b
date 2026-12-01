# Subir y bajar la velocidad con dos flechas

Estado: aceptada
Prioridad: media
Modelo recomendado: sonnet
Esfuerzo recomendado: medium
Bocetos: ninguno, implementa directo

## Por qué
El botón de velocidad solo avanza (×1 → ×2 → ×4 → ×1): para volver de ×2 a ×1 hay que pasar por ×4.

## Qué hay que hacer
- Cambiar `SpeedButton` por una fila `◀ ×2 ▶` en el mismo hueco (108x24): flecha izquierda baja, flecha derecha sube y en medio la velocidad actual, que no se pulsa. La fila no cambia de tamaño con el texto.
- Ya no da la vuelta: en ×1 la flecha izquierda está apagada y en ×4, la derecha.
- Flechas con el mismo aspecto que las de oleada (`PrevWaveArrow`, `NextWaveArrow`). El centro conserva los colores de ahora: gris azulado en ×1, ámbar en ×2 y ×4.
- Teclado: F sube y Mayús+F baja, también sin dar la vuelta. F sola no puede saltar al pulsar Mayús+F.
- Las dos direcciones y los dos atajos respetan el bloqueo del tutorial (`TOGGLE_SPEED`).
- `LevelUI` sigue guardando la velocidad y aplicándola en un solo sitio; la barra solo la pide y la refleja. La pausa y la pantalla de fin siguen igual.

## Qué leer
- docs/design/ui.md › "Sidebar" y "Pestaña Oleadas" (botones de control y flechas), y la línea "Velocidad ×1 / ×2 / ×4"
- scripts/level_ui/Sidebar.gd › `press_speed()`, `show_speed()`, `_style_speed_button()`, `_style_wave_controls()`
- scripts/level_ui/LevelUI.gd › `SPEEDS`, `_on_speed_change_requested`, el atajo `toggle_speed`
- scenes/level_ui/Sidebar.tscn › `SpeedButton`

## Archivos que toca
- scripts/level_ui/Sidebar.gd
- scripts/level_ui/LevelUI.gd
- scenes/level_ui/Sidebar.tscn
- project.godot (acción de Mayús+F)
- docs/design/ui.md

## Cómo se prueba a mano
1. En cualquier nivel, en ×1: la flecha izquierda está apagada. Subir a ×2 y bajar: vuelve a ×1 sin pasar por ×4.
2. Subir a ×4: la flecha derecha se apaga y otro clic no vuelve a ×1.
3. Repetirlo con F y Mayús+F, con una oleada en marcha: las naves cambian de velocidad.
4. Pausar en ×2 y continuar: sigue en ×2.
