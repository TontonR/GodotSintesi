# T-0112 · Suelo sólido para drops, hojas y corte de New Game

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-11-27 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0093, T-0102, T-0110, T-0111 |

## Problema

F5 de Ruben sobre el estado de T-0111:

- Las cajas del castillo son demasiado grandes.
- La altura/ruido del terreno sigue afectando a la sangre y al spawn de monedas/objetos: muchas veces vuelan y otras quedan bajo el suelo.
- Hojas y nieve: al correr en línea recta aún no han terminado de caer y se amontonan arriba.
- Hojas, monedas y objetos no deben quedarse **jamás** dentro de un bloque sólido; si pasa, se teletransportan arriba.
- Los primeros frames de New Game tienen algo raro; la transición menú → partida debe ser perfecta.
- Los arbustos pequeños solo deben soltar hojas al entrar, no al salir, y menos.
- Si hay muchas hojas, no deben borrarse sin más: deben agotar su tiempo de vida.

## Causa / contexto

- El loot de `EnemyBase._spawn_pickup()` se colocaba a ±15 px alrededor del origen del enemigo, que está **a sus pies**: medio lote nacía dentro del suelo. La caja soltaba a −8 px, dentro de su propio collider de 16 px y antes de su `queue_free()`, así que la moneda se asentaba encima de una caja que ya no existía.
- `ItemPickup._find_ground()` se rendía a la primera y se quedaba flotando; la moneda reintentaba 30 frames y luego también flotaba.
- La sangre casteaba desde la herida: una gota nacida bajo la superficie nunca cruzaba el plano y volaba hasta el final del canvas.
- Hojas y nieve se rearmaban **siempre** en el borde superior al salir de la vista; con la cámara rápida, casi todo el pool acababa en una banda arriba.
- El litter volvía a tirar la densidad en cada refresco de 0,1 s: las hojas se ocultaban en cuanto cambiaba el share, sin agotar su vida.
- `FallIntro` movía al jugador 260 px y la cámara lo seguía: el primer frame del mundo era cielo, no la vista del menú. Además el offset de la cámara del menú era `-70` y el del jugador `-102` (32 px de salto).
- `SpriteFusionAmbient._ready()` corre antes que el `_ready()` del mapa: sin mundo, rellenaba el share a 1 y podía nevar en el prado los primeros frames.

## Plan

1. `GroundProbe` compartido sobre la capa 1, con `rest_surface()` que saca el cuerpo de un sólido hacia arriba.
2. Usarlo en monedas, `ItemPickup`, sangre y clima; reintentar el suelo en vez de asentarse en el aire.
3. Spawn de loot por encima del origen; cajas del castillo a tamaño nativo.
4. Rearmar hojas/nieve a altura aleatoria al salir por un lado; densidad del litter decidida una vez.
5. Arbustos solo al entrar (3 hojas).
6. `FallIntro` con cámara fija en el aterrizaje, offset del menú corregido, clima diferido y `ground_y_at()` con la fila pintada.

## Criterios de aceptación

- [x] Una moneda/objeto nacido 10 px bajo el suelo acaba encima de la superficie.
- [ ] La sangre de una herida enterrada mancha el suelo, no vuela.
- [ ] Corriendo 3 s, las hojas no se amontonan en el cuarto superior.
- [ ] El primer frame de la partida coincide con el encuadre del menú y no hay nieve en el prado.
- [ ] Los arbustos solo sueltan 3 hojas al entrar.
- [ ] Las hojas del suelo viven hasta agotar su vida, no se ocultan al cambiar la densidad.
- [ ] `docs/<sistema>.md` actualizado, `changelog.md` y `estado.md` al cerrar.

## Resultado

Hecho y verificado headless; F5 pendiente.

- Nuevo `scripts/world/ground_probe.gd` (`GroundProbe.cast_down()` / `rest_surface()`), usado por `scripts/collectables/coin.gd`, `item_pickup.gd`, `scripts/fx/spritefusion_blood.gd` y `scripts/world/spritefusion_ambient.gd`.
- `scripts/enemies/enemy_base.gd`: el loot nace por encima de los pies (`-abs(offset_y) - 4`). `scripts/world/breakable_block.gd`: monedas y objetos a −24 px (fuera de la caja).
- `scripts/world/spritefusion_ambient.gd`: culling lateral rearmado a altura aleatoria; `GroundLeaf.eligible` se decide al nacer; muestreo de suelo por física; `_start()` diferido (sin nieve en el prado en el primer frame).
- `scripts/world/decor_prop.gd`: 3 hojas y solo al entrar.
- `scripts/structures/castle/dungeon_generator.gd`: caja sin ×2.
- `scripts/world/fall_intro.gd`: cámara clavada en el aterrizaje, arranque por encima del encuadre, `_cam_y` sembrado. `scripts/ui/main_menu.gd` + `scenes/main_menu.tscn`: offset `(60, -102)`. `scripts/world_generator.gd`: `ground_y_at()` lee la fila pintada y recoloca el spawn tras pintar los chunks.
- Comprobado con `--check-only` en los 11 scripts y tres probes desechables: moneda de 792,4 y objeto de 784,0 con el suelo en 800; sangre a 800; 16 hojas visibles tras 3 s corriendo, 2 en el cuarto superior; 0 nieve en el prado; capturas del menú y del primer frame con el cielo/montañas alineados (diferencia media 0–1,8/255).
- Docs: `docs/world.md`, `docs/fx.md`, `docs/decor.md`, `docs/dungeon.md`, `docs/ui.md`.

### Monedas bajo el castillo (2026-12-01)

La comprobación de "10 px bajo el suelo" solo pasaba en el mundo abierto porque sus tiles de
relleno no tienen colisión. En el castillo (losetas sólidas de 32 px apiladas) y en el relleno del
desierto `GroundProbe.rest_surface()` devolvía la **loseta de abajo** del punto enterrado: el rayo
empezaba dentro de la de arriba y saltaba a la siguiente, así que la moneda se asentaba hasta
115 px bajo la superficie. Ahora `rest_surface()` comprueba `intersect_point` primero y sube 1 px
a la vez hasta salir del sólido (lanzar el rayo desde 512 px por encima acertaba el techo de la
sala y dejaba las monedas encima del techo, sin caer); `Coin._settle()` vuelve a comprobarla al
asentarse. Probe: 6 monedas por planta en 4 seeds más 60 monedas por planta nacidas 10 px bajo el
suelo (plantas 0–2) → 0 bajo la superficie y 0 en el techo; monedas del mundo en todos los biomas
(40 px encima y 10 px debajo) → 0.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
