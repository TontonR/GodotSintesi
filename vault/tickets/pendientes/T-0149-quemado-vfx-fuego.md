# T-0149 · Estar quemado se ve como el VFX `fire` de Sprite Fusion

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | fx |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
| Relacionado | T-0136, T-0144, T-0145 |

## Problema

Ruben: mientras estás quemado deberías verte como
<https://www.spritefusion.com/pixel-art-vfx/fire>. Hoy la quemadura solo muestra un
número naranja y unas brasas por tick (T-0136); el cuerpo no arde ni hay llama encima.

## Causa / contexto

- `EnemyBase` lleva `_burns` (`apply_burn()`, `_apply_dot_damage()`, ticks cada 1 s) y
  `EnemyBase.has_special_burn()`; cada tick llama a `fx.burn_tick()` (número naranja +
  chispas), pero no hay una capa de fuego pegada al actor mientras dura el estado.
- El jugador también puede estar quemado (pasivas/ataques): comprobar dónde se guarda su
  estado y unificar la señal visual.
- La referencia: llama de varios frames sobre el cuerpo, brasas que suben, base brillante y
  humo tenue; se puede hacer por píxeles/partículas con el patrón de
  `spritefusion_blood.gd`/`spritefusion_ambient.gd`, sin texturas externas obligatorias.
- Debe leerse sobre cualquier bioma y a 768×432, y apagarse con los ajustes de VFX sin
  quitar el daño.

## Plan

1. Definir un `BurnFx`/nodo world-space que se enganche al actor mientras `_burns` no esté
   vacío: llama en bucle encima del cuerpo + brasas + humo, sin re-instanciar cada tick.
2. Enganchar el inicio y el fin del estado en `EnemyBase` (y en el jugador si aplica) y no
   por tick: el VFX dura lo que dure la quemadura, se apaga con el último stack.
3. Mantener el número naranja y las chispas de `fx.burn_tick()` como feedback del tick.
4. Compartir el mismo VFX entre enemigos y jugador; teñirlo con el bioma solo si hace falta
   (no debe confundirse con el fuego del desierto).
5. Comprobar rendimiento con varios enemigos quemados y que se puede desactivar por calidad.

## Criterios de aceptación

- [ ] Un actor quemado muestra fuego continuo encima de su cuerpo mientras dure el estado.
- [ ] Al terminar la quemadura el VFX desaparece; no queda ninguna llama suelta.
- [ ] El tick sigue mostrando número/brasas como ahora.
- [ ] Funciona en jugador y enemigos, en todos los biomas, a 1× y a 2×.
- [ ] Desactivable por ajustes de VFX/calidad; `docs/fx.md` actualizado; changelog y
      estado al cerrar.

## Resultado

Pendiente.
