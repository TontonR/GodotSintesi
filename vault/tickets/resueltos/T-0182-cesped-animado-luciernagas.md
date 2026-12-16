# T-0182 — Césped animado de la receta de luciérnagas

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `feat/cesped-animado-luciernagas`
- **Fecha:** 2026-12-16

## Objetivo

Ruben: la receta `fireflies` de Sprite Fusion ya estaba implementada, pero de fondo
tiene un césped animado; sacarlo también al juego.

## Original o reconstrucción

Sí es original: el repo ya tiene la fuente MIT `assets/vfx/spritefusion/fireflies.ts`
y su función `grass` (paleta, alturas, mechones, viento y capa frontal) es código
explícito, no una imitación a ojo del vídeo. Se portó tal cual adaptando el suelo plano
de la demo a `WorldGenerator.ground_y_at()`.

## Cambios

- `scripts/world/fireflies.gd`:
  - Constantes `GRASS` (4 tonos), `GRASS_SPACING` 1.6 px y `GRASS_MARGIN`.
  - `GrassLayer` (hijo de `Fireflies`) con `z_as_relative = false` y `z_index = 0`:
    dibuja detrás del jugador y las entidades, mientras las luciérnagas siguen en z 5.
  - `_draw_grass()`: mechones indexados por x del mundo (no bailan al caminar), altura
    2–7 px + 4 px en el 15 %, color 0–2 con punta más clara, mecido
    `noise(t * 0.7 + x * 0.04, 9) * 1.6 * u²`; suelo cacheado por tile de 16 px.
  - `_hash()` y `_noise()` iguales a la receta; se dibuja todo (incluido el 25 %
    "frontal" de la receta) en la capa de fondo.
  - Hereda noche, biomas de bosque, fade y toggle `fireflies_enabled` de `Fireflies`;
    se redibuja sólo cuando el nodo está visible.
- `docs/fx.md`, `docs/world.md` y vault al día.

## Resultado

- Césped procedural de la receta meciéndose de noche en los bosques, detrás de los actores.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
