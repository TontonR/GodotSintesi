# T-0175 — Veneno: orbe grande, nube de Sprite Fusion y spawn del charco

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `fix/veneno-orbe-grande-nube`
- **Fecha:** 2026-12-16

## Objetivo

1. Ajustar la hitbox del orbe y hacer que explote antes de tocar el suelo.
2. 20 % de probabilidad de orbe grande y más brillante, con doble de daño.
3. El orbe grande deja al explotar una nube de veneno con el efecto `cloud`
   de Sprite Fusion (`poison.ts`, no el `puddle`), de 2 s de vida y que quite
   vida mientras estés dentro.
4. Añadir una trayectoria verde sencilla al orbe siguiendo su parábola.
5. Sustituir el contorno brillante del telegraph del charco por partículas y
   burbujas de veneno en la zona de spawn.

## Cambios

- `scripts/fx/spritefusion_poison.gd`: modo `cloud` (`play_cloud`) del recipe
  `poison`: gas, gotas, burbujas y mancha en el suelo, sin forma de charco.
- `scripts/fx.gd`: `poison_cloud(pos, lifetime, size)`.
- `scripts/collectables/poison_cloud.gd`: `draw_gas` para ocultar el dibujo
  propio cuando la nube usa el visual de Sprite Fusion.
- `scripts/enemies/poison_orb.gd`: hitbox escalada, chequeo de suelo con
  margen, roll de 20 % grande, daño doble en su nube, línea de trayectoria.
- `scripts/enemies/poison_puddle.gd`: telegraph sólo con partículas/burbujas.

## Resultado

- `poison_orb.gd`: hitbox 4 px (×1.65 en grandes), chequeo de suelo con
  `GroundProbe.cast_down` para estallar 8 px antes del suelo, 20 % de orbes
  grandes y brillantes, nube dañina de 2 s con doble dps (8) en los grandes,
  línea `Line2D` verde siguiendo la parábola y la estela existente.
- `spritefusion_poison.gd` + `fx.gd`: `play_cloud()` / `fx.poison_cloud()`
  portan el kind `cloud` de `poison.ts` (gas, gotas, burbujas, motas y mancha)
  para la explosión del orbe grande; `poison_cloud.gd` añade `draw_gas` para
  no duplicar el dibujo.
- `poison_puddle.gd`: fuera el anillo del telegraph; ahora burbujas
  `CPUParticles2D` y `fx.poison_tick` repartidos por la zona de spawn.
- `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` al día.

## Pendiente

F5 de Ruben en un castillo de pradera. Sin `--check-only` ni probe en esta
tarea (regla de no lanzar Godot sin petición).
