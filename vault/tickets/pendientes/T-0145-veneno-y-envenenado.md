# T-0145 · Veneno y estar envenenado, con el VFX de Sprite Fusion (`poison`)

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | enemies + player (fx) |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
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

- [ ] Existe el estado "envenenado" con daño por tic visible y desaparece al terminar.
- [ ] El VFX recuerda a la referencia (burbujas/gotas verdes), a 1× y a 2×.
- [ ] El jugador envenenado tiene indicador en el HUD y los enemigos lo muestran en el
      cuerpo.
- [ ] Se puede desactivar con los ajustes de VFX/calidad como el resto de FX.
- [ ] `docs/fx.md`/`docs/enemies.md` actualizados; changelog y estado al cerrar.

## Resultado

Pendiente.
