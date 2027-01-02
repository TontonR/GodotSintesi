# T-0222 · Barra del ciclo día/noche en el HUD

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | ui / world |
| Creado | 2027-01-02 |
| Actualizado | 2027-01-02 |
| Relacionado | T-0193, T-0221 |

## Problema

La ayuda del menú dice que el HUD muestra «el día actual y una barra de ciclo», pero
solo existe `UILayer/DayLabel` (T-0193). No hay ninguna barra que indique cuánto queda
de día o de noche.

## Plan

1. `DayNightCycle`: `cycle_duration()`, `cycle_progress()` (0..1) e `in_night_half()`.
2. `Game`: `UILayer/CycleBar` bajo `DayLabel` (100×7 px, anclada arriba al centro),
   `HudCycleBar` / `HudCycleNightBar` en `game_theme.tres`, actualizada cada frame.
3. `docs/ui.md`, `docs/world.md` y `tools/ui_probe.gd`.

## Criterios de aceptación

- [x] La barra se llena de 0 a 1 durante los 480 s del ciclo y vuelve a 0 al amanecer.
- [x] El relleno es dorado de día y azul de noche.
- [x] Cabe en 768×432 sin tapar el contador de metros ni las barras de vida.
- [x] `docs/ui.md`, `docs/world.md` y el probe actualizados.

## Resultado

`DayNightCycle` expone `cycle_progress()` e `in_night_half()`. `Game._ensure_cycle_bar()`
crea `UILayer/CycleBar` (100×7, x −154…−54, y 26…33) y `_update_cycle_bar()` copia el
progreso y cambia entre las variaciones `HudCycleBar` (oro) y `HudCycleNightBar` (azul)
del tema. Comprobado con Godot 4.7.2: spawn en `DÍA 1`, barra a 0.25 en el segundo 120 y
a 0.69 con la variación nocturna en el 330; capturas `_hud_day.png` y `_hud_night.png`
revisadas. `ui_probe` pasa.
