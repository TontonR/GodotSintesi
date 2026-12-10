# T-0162 · OST única por boss (y por variante)

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `cambio` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | audio |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-10 |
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

## Criterios de aceptación

- [x] El mago morado sigue con `boss`; el de podredumbre suena distinto.
- [x] Un boss sin `music_theme` cae en `boss` sin error.
- [x] `docs/audio.md` explica cómo añadir el tema de una variante nueva.

## Resultado

`boss_poison` (132 BPM, G menor, sucio y húmedo) generado y cortado a bucle.
`bad_faith_wizard.music_theme` + override en `poison_wizard._init`; `game.gd`
lee el tema del boss. El de tormenta (T-0161) queda pendiente de que exista su
escena. Falta el F5 en un castillo de pradera.
