# T-0174 — Boss de veneno: orbe en parábola y explosión pequeña

- **Estado:** `revision`
- **Dueño:** `opencode-jorge`
- **Rama:** `fix/boss-veneno-parabola`
- **Fecha:** 2026-12-16

## Objetivo

Ajustar el F5 del *Wizard of the Rot*:

1. El orbe de veneno vuela con gravedad en parábola hasta la posición que tenía
   el jugador al lanzarlo.
2. Al romperse (impacto, caducidad, golpe o parry) no aplica daño directo y
   deja una explosión de veneno pequeña con los FX actuales.
3. La explosión no hace daño: al contacto sólo aplica 1 segundo de veneno.
4. El charco de veneno ya no aparece flotando sobre el suelo.

## Cambios

- `scripts/enemies/poison_orb.gd`: velocidad inicial balística hacia el punto
  objetivo, daño directo 0, explosión pequeña al morir (siempre, también al
  bloquear/parrear) con `fx.poison_tick` y un `PoisonCloud` corto que sólo
  envenena 1 s.
- `scripts/collectables/poison_cloud.gd`: flag `deals_damage` para nubes que
  sólo aplican el estado de veneno.
- `scripts/enemies/poison_wizard.gd`: el charco nace en `_ground_y_at(x)` sin
  el desplazamiento de -2 px.

## Resultado

- `PoisonOrb` guarda la posición del jugador en `setup()` como objetivo, calcula la
  velocidad inicial de una parábola con gravedad (420 px/s², tiempo de vuelo según la
  distancia horizontal y el speed de 140 px/s) y estalla al llegar, al tocar al jugador o
  al ser destruido por golpe/guardia/parry. El daño directo pasa a 0.
- La explosión es un `PoisonCloud` pequeño (14 px, 0.45 s, tick 0.1 s) con
  `deals_damage = false`: no resta vida, sólo aplica 1 s de veneno al contacto (4 dps), más
  el estallido de partículas `fx.poison_tick()` ya existente.
- `poison_wizard.gd`: el charco nace en `_ground_y_at(x)` sin el `- 2.0` que lo levantaba.
- `docs/enemies.md` y `docs/fx.md` actualizados.

## Pendiente

F5 de Ruben en un castillo de pradera. Sin `--check-only` ni probe en esta tarea
(regla de no lanzar Godot sin petición).
