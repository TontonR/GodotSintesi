# T-0173 · Rehacer el kit del mago de fuego (sin agujero negro)

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `opencode-jorge` |
| Sistema | enemies |
| Creado | 2026-12-15 |
| Actualizado | 2026-12-15 |
| Relacionado | T-0163, T-0172 |

## Problema

El *Wizard of the Embers* (boss del desierto) hereda de `basic_wizard` el
agujero negro, que para este boss no aporta nada, y su kit (abanico de orbes +
columna de fuego con el orbe de energía en `fire_mode`) tiene efectos pobres.
Se piden efectos como los de https://www.spritefusion.com/pixel-art-vfx/fire
(llamas, brasas, humo, brillo), **similares o iguales pero no los anteriores**.

## Causa / contexto

El kit salió de T-0163 (opción B, daño directo sin estado de quemadura) y
T-0172 solo portó la paleta a las recetas. Decisión de diseño acordada con
Jorge: **opción A "Barrido de llamas"** — ① muro de llamas que barre la arena,
② lluvia de brasas con marcas que estallan en llama, ③ repel naranja intacto;
el propio mago arde mientras vive y el shuttle deja estela. Fuera agujero negro
y fuera el abanico de orbes de la rotación.

La mecánica de **quemadura al player (daño + curación reducida) queda aplazada**
a un ticket posterior: importa más tener los ataques primero.

## Plan

1. `scripts/enemies/fire_wizard.gd`: `_pick_cast()`/`_perform_attack()` propios
   (patrón de `ice_wizard.gd`), sin `Cast.BLACKHOLE` ni `Cast.BURST`; casts
   nuevos `CAST_WALL` (9) y `CAST_RAIN` (10) con `preload` de los scripts.
2. `scripts/enemies/fire_wall.gd` (nuevo, `FireWall extends Area2D`): 0.7 s de
   telegrafía en el suelo, frente de 30 px que barre el pasillo desde el borde
   más lejano al player a 150 px/s (190 en fase 2), un solo golpe de 12,
   salto (~41 px de apex) por encima; receta `fire.ts` siguiendo el frente.
3. `scripts/enemies/ember_rain.gd` (nuevo, `EmberRain extends Node2D`): 4
   marcas (6 en fase 2) alrededor del player, escalonadas 0.18 s, runa +
   brasas cayendo dibujadas en código, impacto de 7 + parche de 1.6 s con
   ticks de 1/0.45 s; sensor `Area2D` por marca (máscara 2).
4. `fire_wizard.gd` además: `_build_body_fire()` (llamas sobre su silueta con
   `follow`), `_shuttle()` deja un `EmberPuddle` donde estaba, y
   `_spawn_ember_burst(at, radius)` simplificado.
5. Docs: `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md`.

## Criterios de aceptación

- [ ] El mago de fuego nunca lanza agujero negro ni abanico de orbes.
- [ ] Los tres ataques nuevos se ven con la receta `fire.ts` y siguen
      legibles con **Elemental boss effects** apagado (dibujo de reserva).
- [ ] Daño y tiempos intactos con el toggle apagado; parry/guardia siguen.
- [ ] `docs/enemies.md` y `docs/fx.md` actualizados.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

- Nuevo kit en `scripts/enemies/fire_wizard.gd`: `_pick_cast()` sin
  `BLACKHOLE` (50/50 `CAST_WALL`/`CAST_RAIN` más el repel naranja) y
  `_perform_attack()` propio; fuera la columna de fuego y el abanico de orbes
  de la rotación (los scripts base siguen intactos para el resto de bosses).
- `scripts/enemies/fire_wall.gd` (`FireWall`): telegrafía dibujada en el
  suelo, frente que barre el pasillo con `SpriteFusionFire` siguiéndolo, un
  golpe por barrido, y frente dibujado de reserva si la receta está apagada.
- `scripts/enemies/ember_rain.gd` (`EmberRain`): marcas con runa pulsante y
  brasas cayendo, parche con receta `fire.ts` y ticks, sensor `Area2D` por
  marca para que el acierto no dependa de la posición del origen del player.
- Mientras un muro está vivo, el siguiente cast es lluvia: nunca dos frentes
  a la vez. El shuttle deja un `EmberPuddle` (0.6 s de aviso) donde estaba.
- El mago lleva `SpriteFusionFire` sobre su silueta (`follow`) además del
  aura de brasas; ambos se apagan en `_on_death`.
- Sin cambiar: `basic_wizard.gd`, `dark_fire_column.gd`, `ember_puddle.gd`,
  la escena `fire_wizard.tscn` ni el toggle elemental.

## Comprobación

Revisión estática a mano de los tres scripts (API de `SpriteFusionFire.play`,
`SpriteFusionEmbers.play`, `take_damage_from`, `_clamp_hall_x`, patrón de
`ice_wizard`/`ice_spikes`); **sin comandos Godot** por la regla de
`AGENTS.md`. Falta F5 en un castillo de desierto.
