# T-0162 · OST única por boss (y por variante)

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `cambio` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | audio |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0158, T-0160, T-0152, T-0161 |

## Problema

Todos los bosses pedían el mismo grupo `boss`. El juego ya tiene dos variantes
del Bad Faith Wizard (el morado y *Wizard of the Rot*, T-0152) y llegará el
*Wizard of the Storm* (T-0161). Cada boss debe tener su propio tema para que la
pelea se reconozca de oído.

## Plan

1. `bad_faith_wizard` declara `music_theme = "boss"`; `poison_wizard._init` lo
   cambia a `"boss_poison"`.
2. `game.gd::_update_music` pide el tema al nodo del boss, con `"boss"` de
   reserva.
3. Generar `boss_poison` con ACE-Step SFT y añadir su grupo a `Music.GROUPS`.
4. Dirigir los dos temas como **groove, no como muro**: 108-112 BPM,
   percusión sincopada con silencios, motivo corto en vez de melodía y un
   arreglo con entrada, breakdown y vuelta. Dos tomas por boss, rotadas entre
   peleas, para que ninguna se repita en la siguiente.

## Criterios de aceptación

- [x] El mago morado sigue con `boss`; el de podredumbre suena distinto.
- [x] Un boss sin `music_theme` cae en `boss` sin error.
- [x] `docs/audio.md` explica cómo añadir el tema de una variante nueva.
- [x] El tema tiene pulso claro sin un único nivel de energía: entrada,
      breakdown y vuelta (≥ 12 dB entre p10 y p90).
- [x] Dos tomas por boss en `Music.GROUPS`, rotadas entre peleas.

## Resultado

`boss` (112 BPM, D menor) y `boss_poison` (108 BPM, G menor) regenerados a 64
pasos con una dirección de **groove**: taiko/tom sincopado con silencios, motivo
corto de cuerdas en vez de melodía y arreglo con entrada, breakdown y vuelta.
Antes iban a 138/132 BPM con taiko continuo y la energía quedaba plana en todo
el bucle (8.2 dB entre p10 y p90). Ahora los cuatro bucles duran ~2:56 y dos
tomas por boss rotan en `Music`; `bad_faith_wizard.music_theme` + override en
`poison_wizard._init`, y `game.gd` lee el tema del nodo. El de tormenta (T-0161)
queda pendiente de que exista su escena. Falta el F5 en un castillo.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
