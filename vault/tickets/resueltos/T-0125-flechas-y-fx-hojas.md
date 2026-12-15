# T-0125 · Las flechas alteran los FX de hojas (sospecha: attack_range)

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `bug` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | world |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0093, T-0096, T-0110 |

## Problema

Ruben: las flechas del teclado afectan de manera muy rara a los FX de hojas. Se
sospecha que choca con el `attack_range`.

## Causa / contexto

- Las flechas no mueven al jugador (`docs/player.md`): solo cambian de página en
  pasivas e inventario (`ui_left`/`ui_right`). `player.gd` lee A/D, Space/W, Shift,
  E y el ratón; no `KEY_LEFT/RIGHT/UP/DOWN`.
- `SpriteFusionAmbient._react_to_actors()` (`scripts/world/spritefusion_ambient.gd:963`)
  sacude hojas si el jugador (o un enemigo) está atacando:
  `is_attacking_now()` + `attack_rects()` (`player.gd:576` y `:589`).
- Los `attack_rects` salen de los `AttackHitbox1..3` y sus `CollisionShape2D`, que se
  recolocan por frame según `_facing_right`/`_hitbox_offsets`. Si algo (UI, foco,
  autoplay) hace que el jugador "ataque" o mueve esos hitboxes al pulsar flechas, el
  FX de hojas reacciona en zonas raras.
- T-0110 ya tocó el sangrado/colisión de los hitboxes de ataque; revisar antes de
  cambiar nada.

## Plan

1. Reproducir: en el bosque, pulsar ↑/↓/←/→ junto a hojas y grabar qué se mueve
   (`attack_rects`, `is_attacking_now`, páginas de UI, foco de botones).
2. Instrumentar temporalmente `_react_to_actors` para volcar qué actor y qué rect
   dispara la sacudida al pulsar flechas.
3. Corregir la causa: no reaccionar a rects fuera de pantalla o no válidos; no marcar
   ataque desde la UI; o filtrar el rect si el ataque no está activo ese frame.
4. Añadir un test headless de que pulsar flechas no cambia `attack_rects`.

## Criterios de aceptación

- [x] Pulsar flechas junto a hojas no las sacude ni cambia los `attack_rects`.
- [x] Los ataques reales siguen sacudiendo las hojas como ahora.
- [x] `docs/fx.md` actualizado; changelog y estado al cerrar.

## Resultado

**No se reproduce.** El jugador no lee `ui_left/right/up/down`: solo `movement` (A/D), Space/W, Shift, E y el ratón. Las flechas únicamente cambian de página en `PassiveUI`/inventario. El FX de hojas se alimenta de `is_attacking_now()` y `attack_rects()`, que siguen vacíos al pulsarlas.

Probe `tools/input_probe.gd`: las cuatro flechas dejan x = 808, sin ataque y sin rectángulos; un `_try_attack()` real sí llena los rectángulos. No hizo falta cambiar código. Si el usuario remapea `movement` a las flechas, entonces sí moverán al jugador (y las hojas reaccionarán al roce), pero es el comportamiento esperado del remapeo.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
