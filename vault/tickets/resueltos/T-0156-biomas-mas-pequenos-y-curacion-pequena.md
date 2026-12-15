# T-0156 — Biomas un poco más pequeños y curación pequeña para no-consumibles

**Estado:** cerrado
**Owner:** buffy
**Rama:** feat/pickup-vfx

## Objetivo

- Reducir un poco la longitud de los runs de bioma (`min_biome_tiles`/`max_biome_tiles`).
- Los objetos/pasivas que curan dejan de usar el VFX grande (`SpriteFusionHeal`); sólo un pequeño burst de partículas verdes del jugador. El FX grande queda reservado a los consumibles.

## Cambios

- `scripts/world_generator.gd`: `min_biome_tiles` 512→384, `max_biome_tiles` 2048→1536.
- `scripts/fx.gd`: `heal(..., big = false)`; si no `big`, burst pequeño en vez del nodo.
- `scripts/player.gd`: `heal(amount, big_fx = false)` propaga el flag.
- `scripts/collectables/consumable.gd`: `target.heal(heal_amount, true)` (FX grande).
- Pasivas (`Regen`, `Lifesteal`, `Vampirism`, `SecondWind`) siguen llamando con el default → partículas pequeñas.
- Docs `biomes.md`, `world.md`, `fx.md` actualizadas.

## Resultado

Aplicado. Sin F5 (cambio de sensación pendiente).

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
