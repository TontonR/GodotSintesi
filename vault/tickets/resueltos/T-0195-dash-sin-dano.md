# T-0195 - El dash del mago eléctrico no hace daño (tampoco el de contacto)

- **Estado:** `resuelto`
- **Dueño:** `buffy`
- **Rama:** `feat/dash-sin-dano`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0186 (dash del mago de tormenta), T-0194 (nube), T-0192 (cadena)

## Objetivo

Ruben: el dash del boss eléctrico es solo un reposicionamiento del jefe; no debe
hacer daño, ni por golpe directo ni por el daño de contacto genérico del cuerpo del
jefe al cruzarlo.

## Cambios

- `scripts/enemies/electric_wizard.gd`: fuera `dash_damage`, `_dash_hit`,
  `_dash_touches_player()` y `_hit_player_with_dash()`; `_advance_dash()` solo mueve
  el cuerpo. Nuevo `is_harmless_contact()` que devuelve `_dash_active`.
- `scripts/enemies/enemy_base.gd`: `is_harmless_contact()` por defecto `false`.
- `scripts/player.gd`: `_update_body_contact()` salta el golpe de contacto si
  `enemy.is_harmless_contact()`.
- Docs (`enemies`, `fx`, `player`) y vault al día.

## Resultado

- Durante el dash (0.12 s de espera + 0.2 s de deslizamiento) el jefe no quita vida
  por choque ni por contacto; al terminar, el contacto vuelve a doler como antes.
- Sin F5 (no se ejecutó Godot). Pendiente: en un castillo de bosque rojo, dejar que el
  dash cruce al jugador y ver que no baja la vida; tocarlo después del dash sí quita
  los 5 de contacto.
