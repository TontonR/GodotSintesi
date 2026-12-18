# T-0181 — Cajas: o monedas o consumible aleatorio (lanzar una moneda)

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `feat/cajas-monedas-o-consumibles`
- **Fecha:** 2026-12-16

## Objetivo

Al romper una caja, que lance una moneda al aire: o suelta monedas o suelta un
consumible aleatorio, nunca ambos.

## Cambios

- `scripts/world/breakable_block.gd`: `_drop_loot()` hace `randf() < 0.5`:
  - 50 % `_drop_coins()` (1–3 monedas de siempre).
  - 50 % `_drop_item()` (un consumible aleatorio del pool, garantizado).
  - Eliminado `item_drop_chance` (0.3) y su tirada independiente.
  - La tirada de `collectible_drops` sigue siendo independiente.
- `docs/loot.md`, `docs/world.md` y vault al día.

## Resultado

- Cada caja suelta monedas o un consumible aleatorio (50/50), nunca los dos.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
