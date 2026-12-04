# T-0137 · La arena del boss no recuerda que el mago esté muerto

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | mundo / guardado |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
| Relacionado | T-0080, T-0081, T-0134, T-0136 |

## Problema

La última planta del castillo es la arena del `BadFaithWizard` (`CastleLayout.build_arena()`,
T-0134 de la fusión). Su estado no viaja con la partida:

- `DungeonGenerator.save_state()` devuelve solo `{seed, floor}`.
- `_generate()` pone `_boss_spawned = false`, `_boss_defeated = false` y `_portal_pad = null`.

Guardar dentro de la arena y cargar **hace reaparecer al mago** y **vuelve a bloquear el
portal** de salida, aunque se hubiera matado antes de guardar. El F5 de la fusión lo va a
encontrar en cuanto alguien pruebe guardar en la última planta.

## Plan

1. Añadir `boss_defeated` (y el id de la planta, si hace falta) a `save_state()` /
   `load_state()` del generador, con valor por defecto `false` para partidas viejas.
2. En `_generate()`, sembrar `_boss_defeated` desde el estado guardado antes de
   `_spawn_floor_boss()`; no instanciar al mago y mostrar el portal desbloqueado.
3. Mantener el resto igual: `_spawn_floor_boss()` sigue siendo idempotente por planta y
   `_on_boss_died()` sigue desbloqueando el pad.
4. Probe: entrar → subir a la arena → matar al mago → guardar → salir al menú → cargar →
   sin mago, portal visible y utilizable.

## Criterios de aceptación

- [ ] Guardar en la arena con el mago muerto y cargar no lo resucita.
- [ ] El portal de salida sigue desbloqueado tras la carga.
- [ ] Una partida guardada antes del cambio carga igual (sin clave = mago vivo).
- [ ] `docs/dungeon.md` y `docs/loot.md` actualizados, entrada en `changelog.md`.

## Resultado

- Pendiente de implementar. Documentado como hueco abierto en `docs/dungeon.md`
  (§ Boss arena) el 2026-12-04 durante la auditoría de documentación de la fusión.
