# T-0138 · Efecto de recogida de Sprite Fusion para monedas y objetos

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | fx / inventory |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0093, T-0094, T-0092 |

## Problema / petición

Ruben pide implementar el efecto `pickup` de Sprite Fusion
(https://www.spritefusion.com/pixel-art-vfx/pickup) para recoger monedas y objetos: el
objeto flota con brillos y su sombra respira, y al acercarse el personaje sale volando
hacia él en arco con chispas que se curvan dentro.

## Causa / contexto

Hoy la recogida es por contacto (`Area2D.body_entered`) con un burst de `CPUParticles2D`:
una moneda se cobra al pisarla y un objeto también, sin ningún imán ni animación de
llegada. La receta de Sprite Fusion es MIT y el proyecto ya porta `blood`,
`falling-leaves` y `snow` de la misma biblioteca (`assets/vfx/spritefusion/`).

## Plan

1. Copiar la fuente de la receta a `assets/vfx/spritefusion/pickup.ts` (convención del
   repo) y apuntarla en el README de esa carpeta.
2. `scripts/collectables/pickup_magnet.gd` (`PickupMagnet`): salto de 8 px en 0.1 s,
   Bézier cuadrática de 0.34 s con ease 2.2, helpers de jugador (`player_node`,
   `chest_point`).
3. `scripts/fx/pickup_sparkles.gd` (`PickupSparkles`): motas en órbita, destello,
   sombra en el suelo, estela y pop (flash, anillo, chispas absorbidas y motas).
4. Enganchar en `coin.gd` y `item_pickup.gd` con `magnet_radius` editable, sin cobrar
   dos veces y devolviendo el objeto a su sitio si no se puede guardar.
5. Documentar en `docs/fx.md`, `docs/loot.md` y `docs/items.md`.

## Criterios de aceptación

- [ ] En F5, acercarse a una moneda la levanta y la lleva en arco al pecho, sumando 1.
- [ ] Un objeto volando nunca desaparece sin pagar ni paga dos veces al solaparse.
- [ ] Con el inventario lleno el objeto vuelve a su sitio y el aviso sale una sola vez.
- [x] `docs/fx.md`, `docs/loot.md` y `docs/items.md` actualizados.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

Implementado en `feat/pickup-vfx`:

- `scripts/collectables/pickup_magnet.gd` (nuevo): `LIFT_TIME` 0.1 s, `FLY_TIME` 0.34 s,
  `LIFT_HEIGHT` 8 px, `ARC_EASE` 2.2, control `max(40, distancia × 0.35)` px por encima.
- `scripts/fx/pickup_sparkles.gd` (nuevo): dibujo píxel a píxel con `_draw()`; órbita
  9×2.6 a 2.6 rad/s, destello cada 1.3 s, sombra en el suelo, estela de 7 puntos, pop de
  14 chispas que se absorben en el jugador con anillo y motas.
- `coin.gd`: `magnet_radius` **64** desde el 2026-12-04 (40 al principio: las monedas se
  recogen desde lejos), giro `|cos(5.2 t)|` en vuelo, `body_entered` ignorado
  durante el vuelo, pago en la llegada y vuelta al suelo si el jugador desaparece.
- `item_pickup.gd`: `magnet_radius` **24** desde T-0140 (44 al principio: saltaba desde
  demasiado lejos), `_try_collect()` separado del contacto y
  `_refuse_flight()` que devuelve el objeto a su sitio y desarma el imán hasta que el
  jugador se aleja (sin spam de aviso con el inventario lleno).
- Comprobación: **estática** (lectura y diff). No se ha abierto Godot ni se ha jugado, así
  que el F5 de las sensaciones (radio, velocidad del arco, pop) queda pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
