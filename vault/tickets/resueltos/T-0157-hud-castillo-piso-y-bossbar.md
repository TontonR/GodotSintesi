# T-0157 — HUD del castillo: contador de metros muestra el piso y bossbar

**Estado:** cerrado
**Owner:** buffy
**Rama:** feat/pickup-vfx

## Objetivo

- Dentro del castillo, el contador de metros pasa a mostrar el piso actual.
- En el piso del boss (arena), se sustituye por una bossbar grande con la vida del boss.

## Cambios

- `scripts/structures/castle/dungeon_generator.gd`: accessors `current_floor()`, `is_boss_floor()`, `boss()`.
- `scripts/world/dungeon_layer.gd`: `_update_castle_hud()` actualiza el label o muestra la bossbar; `_update_boss_bar()` refresca la vida; `_close_dungeon()` la oculta.
- `scripts/game.gd`: `_process` no sobrescribe el label dentro del castillo.

## Resultado

Implementado. Sin F5.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
