# T-0196 — Hielo: cristales que se siembran como el charco de veneno

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `opencode` |
| Sistema | enemies |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0164, T-0195 |

## Problema

El *Wizard of the Frost* no siembra peligros persistentes en el mapa como hace el mago de
veneno con sus charcos (`poison_puddle.gd`). Se pide que vaya soltando **crystal clusters**
por el mapa con el mismo funcionamiento que el charco de veneno pero con congelación:
la congelación se aplica **al salir** el cristal; después, si el jugador se choca con él,
solo recibe daño.

## Plan

1. Nuevo `scripts/enemies/ice_crystal.gd` (`IceCrystal`, `Area2D`) calcado del charco de
   veneno: runa de aviso 1.1 s en el suelo del jugador, clúster `SpriteFusionIce`
   (`setup_crystals`, final `shatter`) que dura 3 s, máximo 3 activos y el más viejo se
   rompe al saltar el cuarto; parry perfecto lo rompe antes; el mago los cierra al morir.
2. Al abrirse: `apply_freeze()` solo si el jugador está dentro en ese instante. Después,
   cada 0.5 s de contacto: 2 de daño por `take_damage_from`, sin volver a congelar.
3. `ice_wizard.gd`: `CAST_CRYSTAL` entra en la rotación (~40 %, nova ~30 %, pinchos el
   resto) y `_spawn_crystal()` lo suelta en la misma x del jugador, apoyado en
   `_ground_y_at()`.
4. Docs (`enemies`, `fx`, `boss-fx-audit`) y vault al día.

## Criterios de aceptación

- [ ] El mago de hielo suelta clústeres de cristal en el suelo bajo el jugador, como los
  charcos de veneno, con aviso y máximo de 3 vivos.
- [ ] Al salir el cristal congela solo si el jugador está encima en ese momento.
- [ ] Después solo hace daño de contacto (2 cada 0.5 s), sin congelar.
- [ ] La nova sigue congelando al jugador alcanzado por su radio.
- [ ] Los pinchos siguen dañando sin congelar.
- [ ] `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` y vault al día.

## Resultado

Implementado en `fix/boss-hielo-ajustes`. Sin F5 ni comandos de Godot.
