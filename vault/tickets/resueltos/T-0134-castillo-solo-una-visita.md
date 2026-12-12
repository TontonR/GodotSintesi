# T-0134 · Un castillo solo deja entrar una vez

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `cambio` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0100, T-0109, T-0116 |

## Problema

Ruben: una vez te pasas los castillos, no te debería dejar volver a entrar a ese
mismo. Hoy, al salir del dungeon, la puerta sigue ofreciendo `F: enter` y se puede
repetir el mismo castillo sin límite.

## Causa / contexto

- `DungeonLayer._nearest_door()` devuelve la puerta más cercana del grupo
  `dungeon_entrance` y `enter()` la abre siempre. La puerta
  (`scenes/structures/dungeon_entrance.tscn`, `dungeon_entrance.gd`) solo lleva su
  `dungeon_seed`, derivado de su posición; las puertas se recrean con el chunk, así que
  un estado guardado en la puerta se perdería.
- `DungeonLayer` no se destruye al entrar/salir (solo se liberan los chunks), así que es
  el sitio estable para recordar qué castillos se usaron.

## Plan

1. `DungeonLayer._used_doors: Dictionary` (seed → true).
2. Marcar en `_open_dungeon()` cuando arranca bien (también cubre la restauración de una
   partida guardada dentro del castillo).
3. `_nearest_door()` ignora los seeds usados (el prompt desaparece) y `enter()` los
   rechaza aunque se llame a mano.
4. Probar: entrar, salir con `_leave()`, comprobar que la puerta ya no da prompt ni abre.

## Criterios de aceptación

- [x] Tras salir de un castillo, esa puerta no vuelve a ofrecer `F: enter`.
- [x] `enter()` no abre una puerta ya usada ni programáticamente.
- [x] Otros castillos siguen funcionando (el registro es por seed).
- [x] F5: entrar, salir y comprobar que no se puede volver; entrar a otro castillo.
- [x] `docs/dungeon.md` actualizado; changelog y estado al cerrar.

## Resultado

`DungeonLayer` guarda `_used_doors` y marca el seed en `_open_dungeon()`;
`_nearest_door()` y `enter()` lo respetan. Sonda headless: puerta creada junto al
jugador → entrar (`dungeon=true`, seed marcado) → `_leave()` → `nearest=null`,
prompt oculto y segundo `enter()` bloqueado. F5 pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
