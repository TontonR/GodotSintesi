# T-0191 - El césped animado también desaparece en calidad gráfica baja

- **Estado:** `resuelto`
- **Dueño:** `opencode`
- **Rama:** `feat/cesped-bioma-rata-suelo`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0183 (césped animado), T-0190 (efectos opcionales por calidad)

## Objetivo

Ruben: que el césped animado (`swaying_grass`) también desaparezca con los gráficos en
Bajo, como el resto de efectos opcionales (veneno, luciérnagas, eléctricos, jefes
elementales; T-0190).

## Cambios

- `scripts/world/swaying_grass.gd`: `_process()` consulta
  `GameSettings.get_instance().quality == Quality.LOW` y oculta el nodo
  (`visible = not unloaded and not low_quality`), limpiando los tallos doblados y sin
  redibujar. Al volver a Alta vuelve a mostrarse solo, sin reiniciar el nodo.
- `docs/fx.md`: nota de coste/calidad del césped.

## Resultado

- Calidad Alta: el césped se dibuja como antes. Calidad Baja: no se dibuja y no gasta
  el `_draw()` por frame. El cambio en caliente se aplica en el siguiente frame.
- Sin F5 (no se ejecutó Godot). Pendiente: alternar Alta/Baja en el mundo abierto y ver
  que el césped desaparece y vuelve.
