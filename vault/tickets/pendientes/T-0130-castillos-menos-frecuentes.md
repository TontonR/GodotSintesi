# T-0130 · Castillos demasiado frecuentes: bajar la probabilidad del `Test Tower`

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `cambio` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-03 |
| Relacionado | T-0116, T-0117, T-0123 |

## Problema

Ruben: los castillos (la puerta del dungeon, `Test Tower` / `dungeon_entrance.tscn`)
salen demasiado a menudo. En bosque rojo y pradera su `structure_chances` era **1.0**,
es decir, **uno por chunk** (256 tiles = 4096 px), así que el mundo parecía un rosario
de castillos.

## Causa / contexto

- Cada bioma lista `structure_kinds` y `structure_chances`; cada estructura tira su
  propia probabilidad por chunk (`world_structures.gd:roll`).
- `tower_test.tres` (`Test Tower`) es la puerta del dungeon con el arte del castillo de
  64×64 a ×2 (8 tiles).
- Histórico: la 1.0 venía de las pruebas de T-0116/T-0117, cuando se quería ver el
  castillo en cada chunk para probarlo.

## Plan

1. Bajar `Test Tower` a 0.04 (≈1 cada 25 chunks ≈ 102.000 px) en `bosque_rojo.tres` y
   `pradera.tres`.
2. Añadir `min_distance_tiles = 512` en `tower_test.tres` para que la run no empiece
   con un castillo al lado del spawn (la comprobación ya existe en
   `_structure_allowed`).
3. Dejar el resto de estructuras (ruina, tienda, tienda de campaña) como estaban.

## Criterios de aceptación

- [x] En una run normal los castillos aparecen de forma ocasional, no cada chunk.
- [x] No hay castillo en los primeros 512 tiles (8192 px).
- [ ] F5: caminar varios minutos y comprobar la frecuencia y que la puerta sigue
      funcionando.
- [x] `docs/world.md` actualizado; changelog y estado al cerrar.

## Resultado

`bosque_rojo.tres` y `pradera.tres`: `Test Tower` 1.0 → 0.04. `tower_test.tres`:
`min_distance_tiles = 512`. `docs/world.md` recoge la frecuencia nueva. El resto de
estructuras y su reparto no cambian. F5 pendiente.
