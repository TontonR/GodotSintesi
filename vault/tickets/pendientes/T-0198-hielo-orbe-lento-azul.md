# T-0198 — Hielo: orbe lento azul con estela y trayectoria

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `opencode` |
| Sistema | enemies |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0195, T-0196, T-0175 |

## Problema

El *Wizard of the Frost* perdió su proyectil lento que congela (`frost_wave`) en T-0195.
Se pide cambiarlo para que deje trayectoria y sea prácticamente un recolor del proyectil
brillante del mago de veneno (`poison_orb.gd`), pero azul y lento.

## Plan

1. Nuevo `scripts/enemies/frost_orb.gd` y `scenes/enemies/frost_orb.tscn` (`FrostOrb`,
   `Area2D`): orbe de píxeles con halo azul calcado del orbe brillante de veneno, con
   estela `CPUParticles2D` azul y línea `Line2D` de trayectoria. Vuelo recto lento a
   140 px/s, 4 de daño y `apply_freeze()` al impactar; guardia, parry y golpes lo rompen.
2. `ice_wizard.gd/.tscn`: volver a poner `projectile = frost_orb.tscn`, un solo orbe por
   disparo (`burst_count = 1`, `burst_spread_deg = 0`), y añadir `Cast.BURST` a la
   rotación (~20 %). Cristales ~35 %, nova ~25 %, pinchos el resto.
3. Docs (`enemies`, `fx`, `boss-fx-audit`) y vault al día. `frost_wave` sigue borrado.

## Criterios de aceptación

- [ ] El orbe de hielo es un recolor azul del orbe de píxeles con halo de veneno.
- [ ] Deja estela de partículas y línea de trayectoria.
- [ ] Es lento y congela al impactar; guardia, parry y golpes lo destruyen.
- [ ] Vuelve a salir en la rotación del mago de hielo sin quitar cristales, nova ni pinchos.
- [ ] Docs y vault al día.

## Resultado

Implementado en `fix/boss-hielo-ajustes`. Sin F5 ni comandos de Godot.
