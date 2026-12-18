# T-0177 — Veneno: burbujas de Sprite Fusion y orbe que toca el suelo

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `fix/veneno-burbujas-sf-y-suelo`
- **Fecha:** 2026-12-16

## Objetivo

1. Las burbujas del telegraph y de la explosión deben ser las del recipe `poison` de
   Sprite Fusion (paleta y forma), no una textura inventada ni cuadros de `poison_tick`.
2. El orbe debe estallar al tocar el suelo, no a la altura del torso del jugador.

## Cambios

- `scripts/fx/poison_bubble_tex.gd`: burbuja 8×8 con los tonos `TONES[1..3]`, interior
  tenue y brillo blanco del recipe `poison.ts`.
- `scripts/enemies/poison_puddle.gd`: fuera los `poison_tick` cuadrados del telegraph;
  sólo burbujas con textura del recipe y `color_ramp` blanco (sólo alfa).
- `scripts/fx/poison_burst.gd`: burbujas y anillos con los tonos del recipe; rampa sólo
  alfa para no teñir la textura.
- `scripts/enemies/poison_orb.gd`: `_target.y` pasa a ser el suelo bajo el spawn del
  jugador (`ground_clearance = 0`), `_burst_ground()` sondea desde 24 px arriba y se
  quita el `poison_tick` del impacto.
- `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` al día.

## Resultado

- Burbujas del telegraph y de `PoisonBurst` con la paleta y el pixel-art del recipe.
- Orbe apunta al suelo (no al origen del jugador, ~27 px sobre los pies).
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
