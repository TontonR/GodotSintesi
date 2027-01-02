# T-0223 · Spawn y arbusto detrás de la zona llana

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | world / player |
| Creado | 2027-01-02 |
| Actualizado | 2027-01-02 |
| Relacionado | T-0120, T-0142, T-0193 |

## Problema

El jugador y el arbusto del spawn están en la columna 50 (`x = 808`), el primer tile de
la transición de 24 tiles. La salida automática del arbusto tras caer corre unos 5 tiles
a la derecha y muchas veces pisa un escalón del terreno, así que la animación de correr
se corta contra el suelo.

## Plan

1. `WorldGenerator.spawn_back_tiles` (8) + `spawn_tile_x()` / `spawn_world_x()`: el
   jugador, el arbusto y el 0 m pasan a la columna 42 (`x = 680`).
2. `WorldDecor.with_spawn_cushion()` usa la misma columna; la generación del terreno no
   cambia (`safe_start_tiles` sigue en 50).
3. Cámara del menú principal a la nueva posición, docs y probe.

## Criterios de aceptación

- [x] El jugador aparece en `x = 680` y el 0 m sigue en el spawn.
- [x] La salida automática del arbusto termina en suelo llano, sin chocar con un escalón.
- [x] El terreno es el mismo que antes (solo cambia dónde se coloca el spawn).
- [x] Menú principal, docs y `tools/ui_probe.gd` al día.

## Resultado

`spawn_back_tiles` 8 y `spawn_tile_x()`/`spawn_world_x()` mueven jugador, arbusto y
referencia de metros a la columna 42 sin tocar `safe_start_tiles` ni el ruido. La cámara
del menú pasa a `(680, 773)`. Comprobado con Godot 4.7.2: `spawn_x=680`, `meters_at=0`,
salida del arbusto hasta `x≈767` en suelo (`y=772.7`) y `ground_y_at` igual en las
columnas 42 y 47; capturas revisadas.
