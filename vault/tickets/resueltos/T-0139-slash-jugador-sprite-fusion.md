# T-0139 · Slash de Sprite Fusion encuadrado en los ataques del jugador

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | fx / player |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0138, T-0093, T-0094 |

## Problema / petición

Ruben pasa el efecto `slash` de Sprite Fusion
(https://www.spritefusion.com/pixel-art-vfx/slash) y pide usarlo en los ataques: el arco
tiene que quedar **perfectamente encuadrado con los ataques del jugador** y ser **solo
para el jugador** (los enemigos conservan sus propios avisos).

## Causa / contexto

El jugador tiene tres hitboxes de combo en `player.tscn`, cada una con un centro y un
tamaño distintos:

| Ataque | Animación | Hitbox (centro local / tamaño) | Duración base |
|---|---|---|---|
| 1 | `attack_1` | (20, −1.5) · 36×37 | 5 frames a 10 fps = 0.5 s |
| 2 | `attack_2` | (20, −1) · 36×37 | 4 frames a 14 fps = 0.286 s |
| 3 | `attack_3` | (19.5, 0) · 37×26 | 4 frames a 14 fps = 0.286 s |

`Player` ya recalcula cada frame la posición de cada hitbox a partir de `_hitbox_offsets`
(centro real = offset con espejo en X), así que el efecto puede leer exactamente esa
geometría en vez de llevar números a mano.

## Plan

1. Copiar la receta a `assets/vfx/spritefusion/slash.ts` y apuntarla en el README.
2. `scripts/fx/player_slash.gd` (`PlayerSlash`): creciente inscrito en la hitbox, barrido
   con `outExpo`, creciente interior de eco, estela, destello y chispas/virutas al aterrizar.
3. `player.gd`: `_spawn_slash()` en `_try_attack()`, con la duración real de la animación
   (`frames / fps / speed_scale`) y el centro/espejo de la hitbox activa.
4. Documentar en `docs/fx.md` y `docs/player.md`.

## Criterios de aceptación

- [ ] En F5, los tres ataques dibujan el arco exactamente sobre su hitbox (centro, alto,
  ancho y orientación), también mirando a la izquierda.
- [ ] La velocidad de ataque acelera el arco a la vez que la animación.
- [ ] Los enemigos no ganan ningún efecto nuevo.
- [x] `docs/fx.md` y `docs/player.md` actualizados.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

Implementado en `feat/pickup-vfx`:

- `scripts/fx/player_slash.gd` (nuevo, `PlayerSlash`): dibujo píxel a píxel con `_draw()`;
  creciente principal + eco interno, estela dithered, destello en la punta, 10 chispas
  calientes y 16 virutas de acero con gravedad 520, y `fx.shake(0.6, 0.05)`.
- Geometría: centro `_hitbox_offsets[i]` con espejo, radio = mitad del ancho, `squash` =
  mitad del alto / radio, así que el arco queda **inscrito** en la hitbox de cada ataque.
- Tiempo: `frames / fps / speed_scale` de la animación (0.5 s en el ataque 1 y 0.286 s en
  los otros dos, encogiendo con la velocidad de ataque); proporciones sweep/hold/trail de
  la receta.
- `player.gd`: `_spawn_slash()` + `_attack_seconds()`, y el nodo cuelga del jugador para
  acompañarlo mientras se mueve atacando. `z_index` 4.
- Comprobación: **estática** (lectura y diff). Sin Godot: ni el encuadre exacto ni las
  sensaciones están vistos en F5.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
