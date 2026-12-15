# T-0127 · Contador de metros recorridos arriba en el centro

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | ui |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0124, T-0128 |

## Problema

Ruben: mostrar arriba en el centro un texto de metros recorridos.

## Causa / contexto

- No hay hoy ningún contador de distancia en pantalla; la posición vive en
  `player.global_position.x` y el mundo se genera a partir de `world_x / 16` tiles.
- El HUD está en `CanvasLayer` 10 (`docs/ui.md`); el menú pausa y el dungeon cambia
  de mundo (el contador debe decidir si cuenta dentro del castillo/dungeon).
- Se puede derivar de `x` sin guardar nada, o guardarlo para que sobreviva a cargar
  partida.

## Plan

1. Definir "metro": 16 px = 1 tile; valorar 1 tile = 1 m o tiles × 0.25 (decidir con
   Ruben) y mostrar entero con separador de miles.
2. Añadir el `Label` centrado arriba en el HUD (misma tipografía que el resto).
3. Decidir si cuenta la X máxima alcanzada, la distancia recorrida acumulada o la
   profundidad del dungeon; mínimo viable: X del jugador desde el spawn.
4. Persistir en el guardado si el contador es acumulado.

## Criterios de aceptación

- [ ] El texto se ve arriba en el centro y no tapa nada del HUD.
- [ ] Avanza al caminar y es coherente tras teleport/quick travel y al cargar partida.
- [ ] `docs/ui.md` actualizado; changelog y estado al cerrar.

## Resultado

Resuelto el 2026-12-03. El cálculo ya existía (`Game._process()` + `WorldGenerator.meters_at()`, T-0061), pero el nodo `UILayer/Meters` se había perdido de `game.tscn` y `_process` salía sin pintar. Restaurado el `Label` centrado arriba (120×20, 16 px, sombra, y 6), oculto con el HUD durante la caída inicial.

1 tile = 1 m; el mínimo X del jugador desde el spawn da el valor (negativo detrás), así que teleport, quick travel y cargar partida son coherentes sin guardar nada. Probe headless: +160 px muestra `10 m`.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
