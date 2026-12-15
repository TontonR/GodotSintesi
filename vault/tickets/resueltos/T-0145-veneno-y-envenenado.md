# T-0145 · Veneno y estar envenenado, con el VFX de Sprite Fusion (`poison`)

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | enemies + player (fx) |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0144, T-0093 |

## Problema

Ruben: el veneno y estar envenenado debe parecerse a
<https://www.spritefusion.com/pixel-art-vfx/poison>.

Hoy solo existe la nube de la pasiva *Skin Tubercles*
(`scripts/collectables/PoisonCloudPassive.gd` → `poison_cloud.gd`), que hace daño en área
a enemigos. No hay estado "envenenado", ni tic de daño por tiempo, ni indicador en el
HUD, ni un VFX de veneno con entidad propia.

## Causa / contexto

- El `FX` (`scripts/fx.gd`) tiene bursts de color y números de daño; el daño por tiempo
  que ya existe es el de quemadura (`Burn`, T-0136), buen modelo para el tic.
- La referencia de Sprite Fusion: burbujas y gotas verde-ácido que suben y estallan,
  humo/charco en el suelo, tonos lima/oliva sobre el cuerpo; legible en pixel art y sin
  depender de texturas externas.
- Decisiones abiertas a cerrar en este ticket: a quién afecta el estado (¿enemigos, el
  jugador, ambos?), cuánto dura, cuánto daño por tic, si se acumula/renew y si se cura
  con algo. Mínimo viable: veneno aplicable a enemigos (desde la nube y/o armas) y al
  jugador (desde enemigos venenosos), con tic y VFX.

## Plan

1. Definir el estado `poisoned`: duración, daño por tic, intervalo, renovación y cómo se
   muestra (tinte verde del sprite + icono/estado en HUD para el jugador).
2. Reutilizar el patrón de quemadura para el tic de daño, sin duplicar lógica.
3. Portar el VFX de la referencia como nodo world-space (como `spritefusion_blood.gd`):
   burbujas que suben, gotas y charco, con la paleta verde-ácido; engancharlo al aplicar,
   al tic y al morir por veneno.
4. Aplicarlo desde la nube de la pasiva y desde al menos un enemigo/arma venenosa.
5. Comprobar que no rompe el balance ni el guardado (el estado no debe sobrevivir mal a
   cargar partida).

## Criterios de aceptación

- [x] Existe el estado "envenenado" con daño por tic visible y desaparece al terminar.
- [x] El VFX recuerda a la referencia (burbujas/gotas verdes), a 1× y a 2×.
- [x] El jugador envenenado tiene indicador en el HUD y los enemigos lo muestran en el
      cuerpo.
- [x] Se puede desactivar con los ajustes de VFX/calidad como el resto de FX.
- [x] `docs/fx.md`/`docs/enemies.md` actualizados; changelog y estado al cerrar.

## Resultado

Entregado en `revision` (2026-12-04, `buffy`).

- **Estado `poisoned`** en `EnemyBase` y en `Player`: `apply_poison(dps, seconds)`
  **renueva y no acumula** (gana la dosis más alta y el tiempo más largo). Tic de 1 s que
  escribe `health` directamente —guardia, parry, defensa e i-frames no lo paran—, con
  `has_poison()` / `poison_dps_now()`, y `has_dot()` cuenta el veneno además de las
  quemaduras.
- **VFX** (receta `poison` de Sprite Fusion, MIT, fuente en
  `assets/vfx/spritefusion/poison.ts`): `SpriteFusionPoison` es el charco (burbujas que
  crecen y estallan en gotas, gas que sube, motas y mancha dithered) y `PoisonAura` es el
  aura sobre el cuerpo (goteo sobre la silueta, gas y **banda verde ascendente** muestreada
  del frame del sprite, así que sólo tiñe al cuerpo y no la caja).
- **Fuentes**: la nube de *Skin Tubercles* pasa a aplicar 4 dps / 3 s renovados (antes 2 de
  daño cada 0.5 s, mismo dps pero con cola al salir); los exports `poison_dps` /
  `poison_seconds` de `EnemyBase` permiten hacer venenoso a cualquier enemigo melee.
- **Ajuste (2026-12-04, tras revisión)**: los **slimes no tienen nada de veneno**. Se les
  quitaron los 1.5 dps / 3 s que dejaban al morder (`scripts/enemies/slime.gd`); ningún
  enemigo aplica veneno hoy, sólo la nube de la pasiva.
- **HUD y cuerpo**: `UILayer/Poison` muestra `POISONED Ns` en verde ácido abajo al centro;
  el enemigo queda tintado y su flash de golpe vuelve al tinte, no a blanco.
- **Ajustes**: `VfxSettings.poison_enabled` (`[vfx] poison` en `user://settings.cfg`) y
  casilla **Poison effects** en Ajustes → vídeo, EN/ES. Con ella apagada el estado sigue
  hiriendo y sólo se calla el dibujo.
- **Verificado** con `tools/poison_shot.gd` (jugador y slime envenenados en un suelo plano,
  capturas en `/tmp/poison_shots`): el jugador pierde 4 puntos en el primer tic y el slime
  baja de 27 a 3 con dos tics, la nube y el aura desaparecen al acabarse el tiempo.
  Revisado a zoom alto; **falta el F5 de Ruben**.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
