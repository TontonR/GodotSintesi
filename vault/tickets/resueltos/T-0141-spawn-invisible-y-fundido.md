# T-0141 · El spawn cae invisible y aparece con un fundido

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world / player |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
| Relacionado | T-0120, T-0129, T-0133 |

## Problema / petición

Ruben: al empezar la partida el jugador debería ser **invisible mientras cae** e **ir
apareciendo con el tiempo**. Ahora se ve caer entero desde el primer frame.

## Causa / contexto

T-0120 puso un tween `modulate:a` 0 → 1 tras aterrizar. T-0129 (enemigos congelados)
sustituyó la aparición por el ciclo de carrera y quitó el fundido: `_start_reveal()` ya no
tocaba el alpha, y `FallIntro` nunca ponía el cuerpo a 0. Resultado: el jugador cae opaco y
aparece de golpe al aterrizar.

## Plan

1. `FallIntro._ready()`: `_player.modulate.a = 0.0` (caída invisible).
2. `FallIntro._start_reveal()`: mantener el 0, esperar `reveal_delay_seconds` y fundir a 1
   durante `reveal_seconds`; el control vuelve al acabar el tween (`tween_callback(_finish)`).
3. `_finish()` sigue forzando alpha 1 como red.
4. Actualizar `docs/player.md`, `docs/world.md` y `docs/decor.md` (seguían diciendo que el
   fundido había desaparecido y con valores 1 s / 2.5 s).

## Criterios de aceptación

- [ ] En F5, el jugador no se ve durante la caída.
- [ ] Tras aterrizar queda invisible `reveal_delay_seconds` (0.4 s) y aparece fundiéndose en
  `reveal_seconds` (1.4 s), corriendo en el sitio.
- [ ] El control y el HUD vuelven como antes (HUD al empezar la revelación).
- [x] Docs actualizados y `changelog.md` / `estado.md` al cerrar.

## Resultado

> **Descartado el mismo día por T-0142, antes de fusionar**: Ruben pidió quitar toda la
> invisibilidad y que el arbusto tape siempre al jugador, que sale andando solo hacia la
> derecha. El fundido y el `modulate.a = 0` se retiran con T-0142.

- `scripts/world/fall_intro.gd`: el cuerpo arranca en `modulate.a = 0` y `_start_reveal()`
  encadena `tween_interval(reveal_delay_seconds)` + `tween_property(modulate:a, 1.0,
  reveal_seconds)` + `tween_callback(_finish)`. Sin tope de cushion (escenas de prueba) se
  mantiene la salida rápida de antes.
- `docs/player.md`, `docs/world.md` y `docs/decor.md` corregidos: decían que el fundido se
  había quitado y arrastraban 1 s / 2.5 s de T-0120.
- Comprobación **estática**; el fundido no se ha visto en Godot.
