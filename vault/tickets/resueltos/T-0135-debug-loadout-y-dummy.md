# T-0135 · Debug: aplicar el loadout T-0054 y un muñeco inmortal

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `baja` |
| Dueño | `opencode-jorge` |
| Sistema | ui / enemies / inventory |
| Creado | 2026-11-19 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0054 · renumerado 2026-12-04 (nació como T-0074, id ya usado por «Estructuras por chunk») |

## Problema

Probar los 14 objetos de T-0054 obliga a esperar los drops o a añadirlos de uno en uno
con los atajos del teclado. Tampoco hay un objetivo seguro para probar daño, DOT, robos
de vida, reflejos y demás efectos sin matar a un enemigo normal.

## Plan

1. Botón de debug en `DebugTools` que limpia inventario/pasivas y aplica el loadout
   completo de T-0054 (11 pasivas + 3 consumibles).
2. `TrainingDummy`: enemigo inmortal, quieto, sin ataque, sin daño de contacto y sin
   loot, instanciado cerca del spawn por `DebugTools`.
3. Documentar el botón y el muñeco en `docs/ui.md`, `docs/items.md` y `docs/enemies.md`.

## Criterios de aceptación

- [ ] El botón aparece en la esquina inferior izquierda y aplica los 14 objetos (F5).
- [ ] El muñeco aparece en la zona segura del spawn, no se mueve, no ataca y no muere (F5).
- [ ] El muñeco no daña al jugador al atravesarlo ni suelta monedas/objetos (F5).
- [x] `docs/ui.md`, `docs/items.md` y `docs/enemies.md` actualizados.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

- `scripts/debug_tools.gd`: botón `Apply T-0054 items` + spawn del muñeco.
- `scenes/inventory/inventory.gd`: `debug_apply_t0054_loadout()` limpia y aplica las
  11 pasivas + 3 consumibles.
- `scripts/enemies/training_dummy.gd` + `scenes/enemies/training_dummy.tscn`: inmortal,
  quieto, sin ataque, sin daño de contacto y sin loot.
- Sigue pendiente el F5 para comprobar el botón, el spawn y la inmunidad real.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
