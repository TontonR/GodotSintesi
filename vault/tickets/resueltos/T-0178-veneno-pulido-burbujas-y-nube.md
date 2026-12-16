# T-0178 — Veneno: pulir densidad de burbujas y nube grande

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `fix/veneno-pulido-burbujas-nube`
- **Fecha:** 2026-12-16

## Objetivo

1. Telegraph del charco y burbujas de explosión: bajar la cantidad un 50 %.
2. Nube grande: 20 % más pequeña, más círculos/nubes solapados, opacidad más baja y
   variada entre puffs.

## Cambios

- `scripts/enemies/poison_puddle.gd`: `particles.amount` 50 → 25.
- `scripts/fx/poison_burst.gd`: `particles.amount` 20/32 → 10/16.
- `scripts/enemies/poison_orb.gd`: `big_cloud_radius` 72 → 58,
  `big_cloud_visual_size` 1.4 → 1.12.
- `scripts/fx/spritefusion_poison.gd`: splash inicial de gas 16 → 26 puffs, emisión
  continua 0.10 → 0.20 por frame, `spread` 70 → 62, cuatro discos por puff con alfa
  base más bajo (0.16/0.22/0.13/0.10) y factor `vary` por `seed`.
- Docs (`enemies`, `fx`) y vault al día.

## Resultado

- Burbujas del telegraph y `PoisonBurst` a la mitad; nube grande 20 % menor y más
  llena, con opacidades variadas.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
