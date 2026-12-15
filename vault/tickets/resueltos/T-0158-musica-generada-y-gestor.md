# T-0158 — Musica generada y gestor de musica

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | ui |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-12 |
| Relacionado | — |

## Problema

El juego no tenia ni un solo audio: ni `.ogg`, ni `AudioStreamPlayer`, ni bus
`Music`. La banda sonora suena a silencio en menu, mundo, castillo y boss.

## Plan

1. Generar siete temas instrumentales con ACE-Step 1.5 en local (fuera del repo)
   y cortarlos en bucles alineados al compas.
2. Autoload `Music` con dos reproductores y crossfade; bus `Music` a -6 dB.
3. Conectar menu, mundo (dia/noche/cementerio), castillo, boss y tienda.

## Criterios de aceptacion

- [ ] El menu suena y el tema no se corta al empezar partida (crossfade).
- [ ] Dia, noche, cementerio, castillo, boss y tienda cambian de tema solos.
- [ ] Los bucles no hacen clic al repetir.
- [ ] `docs/audio.md` actualizado.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

`assets/audio/music/*.ogg`: **15 temas, 29 bucles** (dos tomas por tema salvo
`title`), uno por bioma de dia y de noche mas castillo, dos bosses, tienda y menu.
Generados con ACE-Step 1.5 **SFT a 32 pasos** (el turbo de 8 sonaba aspero) y
cortados con `make_loops.py`. `scripts/audio/music.gd` (autoload `Music`, dos
reproductores, crossfade, rotacion de variantes) conectado en
`scripts/ui/main_menu.gd`, `scripts/ui/shop_screen.gd` y
`scripts/game.gd::_update_music` (boss/castillo dentro, `<bioma>_<dia|noche>`
fuera). Volumen de musica y SFX en Ajustes, en los buses `Music`/`SFX` que crea
`GameSettings` y guarda en `[audio]`. Probado headless (27/27 cargan con loop);
falta el F5. Fuera: SFX, stingers y ducking.

**Pase del 2026-12-10: los 15 temas, de 4 minutos.** Se regeneró la OST entera
en SFT a 64 pasos con tomas de 240 s y bucles de **3:54–3:57** (antes ~1:25–2:56),
29 archivos con los mismos nombres. Cada caption describe el arco de los cuatro
minutos en vez de un solo ánimo. `forest_day`/`forest_night` se rehicieron desde
cero como *ember folk* (ver T-0160). Medido con `ost_metrics.py`: dinámica
p10–p90 entre 7 y 21 dB y 1,2–2,4 ataques/s, ninguna toma vacía. Falta oírlos en
F5.

**Pase de limpieza del 2026-12-10 ("radio vieja").** El ruido venía de dos
sitios: el modelo dejaba hiss/aire en las pausas (el prompt pedía "warm analog")
y el `loudnorm` de una pasada era **dinámico**, así que subía el floor ~5 dB en
cada pasaje tranquilo. Ahora `make_loops.py` aplica `afftdn` (12 dB, floor -42),
highpass 30 Hz, -1,2 dB en 320 Hz y una **ganancia estática** medida a -16 LUFS
(día -3 dB) con techo true-peak -1,5; encode Vorbis q7. Los 29 bucles se
re-cortaron desde los WAV sin regenerar la música: el ruido de fondo en las
pausas cae ~15 dB en la pradera y ~5 dB en el resto (medido, no escuchado). El
prompt de producción ya no pide "analog warm" sino mezcla limpia y seca.

**Tercera pasada del 2026-12-10 (sin flautas, hi-fi).** Ruben pidió rehacer todos
los temas: gustó `meadow_day_2` como referencia, no quiere ni una flauta y quiere
instrumentación más fantástica sin sonar retro. Los 15 temas se regeneraron (2
tomas cada uno, 240 s, SFT 64 pasos) con producción hi-fi explicita y sin
vientos en ninguna caption; el cementerio son **almas** (coro sin palabras con
motivo de cuatro notas), el desierto **huesos** (marimba de costillas, mazas
huecas), la nieve **hielo/carámbanos** y el castillo órgano y metal. Captions
exactas en `docs/ost-prompts.md`. Cortados con la cadena limpia: 29 bucles de
~3:55, -16 LUFS (día -3 dB).

**Aprobada por Ruben el 2026-12-10**: tras la tercera pasada da la música por buena.
El F5 de este ticket queda cerrado; sólo falta el merge de `feat/audio-ost`.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
