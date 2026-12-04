# T-0143 · Pase grande de interfaz: todo al nivel del menú de pausa

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | ui |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
| Relacionado | T-0124, T-0133, T-0134 |

## Problema

Ruben: el menú de pausa ha mejorado, pero el resto de la interfaz no está a ese nivel y
en conjunto no es bonita. Quiere que **toda** la interfaz suba: ajustes, inventario,
slots, menú principal, HUD, tienda, muerte, avisos y prompts.

## Causa / contexto

- Hoy conviven dos sistemas: `resources/ui/game_theme.tres` para pausa, ajustes y muerte,
  y `StyleBoxFlat` inline en `scenes/game.tscn`, `scenes/inventory/inventory_screen.tscn`
  y `resources/inventory/slot_{normal,hover,selected}.tres` (ver `docs/ui.md`). El HUD no
  lee el tema, así que cada pantalla deriva por su cuenta.
- El viewport pasó a **768×432** (ventana 1536×864, escala entera); muchos tamaños y
  márgenes siguen pensados para 384×216.
- Precedente de estilo a copiar: el panel de `scenes/ui/pause_menu.tscn` (fondo ciruela
  0.96, borde latón de 2 px, radio 3, sombra) y los botones del tema.
- Skill instalada para esta tarea: `~/.config/opencode/skills/godot-ui-polish/SKILL.md`
  (tema único, panel 9-slice, ritmo 4/8/12/16, estados visibles, contraste, capturas).

## Plan

1. Inventariar pantallas y estados: HUD en combate, barra de consumibles, rejilla de
   pasivas, inventario (pestañas, slots, tooltip), ajustes, menú principal, tienda,
   muerte, toast y prompts (`F: enter`, `F: exit`).
2. Llevar todo al tema: mover los estilos inline a `game_theme.tres` + estilos compartidos
   (panel, slot normal/hover/selected/focus, botón, etiqueta de sección). El HUD también
   debe leer el tema.
3. Rehacer con la skill: jerarquía de tamaños (3 como máximo por pantalla), márgenes
   consistentes, iconos en la rejilla de píxeles (16/24/32), feedback en cada acción,
   estados vacío/deshabilitado explicados ("No space", "Not enough coins").
4. Revisar el escalado a 768×432 y la ventana ×2: nada fraccionario, nada cortado.
5. Pasadas pequeñas por pantalla, con captura antes/después al tamaño real.

## Criterios de aceptación

- [ ] Todas las pantallas comparten panel, botones y tipografías del tema (sin copias
      inline nuevas).
- [ ] Conjunto coherente: misma paleta, márgenes, tamaños y estados hover/focus/disabled.
- [ ] Nada tapa el HUD en combate ni se sale del viewport a 768×432 ni a ×2.
- [ ] Cada acción tiene feedback visible y los estados vacíos se explican.
- [ ] Capturas de cada pantalla en `docs/ui.md`; changelog y estado al cerrar.

## Resultado

Pendiente.
