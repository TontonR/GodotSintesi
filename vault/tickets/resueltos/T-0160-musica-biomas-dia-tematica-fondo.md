# T-0160 · Rehacer la OST de día de los biomas (más temática, de fondo)

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `cambio` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | audio |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0158 |

## Problema

Las pistas de **día** de los biomas (meadow, forest, cemetery, desert, snow) suenan
demasiado alegres, incluso playeras: tienen un papel principal y compiten con el
juego en lugar de acompañarlo. El usuario pide una OST más temática y, sobre todo,
**de fondo**, que no ocupe el primer plano, al menos en el mundo abierto. Las
pistas de **noche** no se tocan: ya funcionan.

## Causa / contexto

Las 14 pistas (27 bucles) se generaron con ACE-Step 1.5 SFT (32 pasos) en
`~/Documents/programacion/personal/ACE-Step-1.5` y viven en `assets/audio/music/`.
`Music` (`scripts/audio/music.gd`) rota dos variantes por bioma/fase con
crossfade; `game.gd::_update_music` elige el tema cada segundo. No hay stingers ni
ducking. El problema es de composición/producción, no del gestor: hay que
regenerar las pistas de día con prompts que pidan fondo (ambient, underscore, sin
melodía protagonista, tempo moderado, dinámica baja).

## Plan

1. Definir prompts por bioma para las pistas de día: carácter temático del bioma
   (pradera, bosque rojo, cementerio, desierto, nieve) pero con registro de
   fondo (ambient, drones, texturas, sin melodía principal, volumen moderado).
2. Regenerar con ACE-Step 1.5 SFT los 5 (o 10, dos variantes) temas de día y
   reemplazar los archivos correspondientes en `assets/audio/music/` sin cambiar
   nombres para no tocar `Music`.
3. Mantener las pistas de noche tal cual.
4. Ajustar, si hace falta, los volúmenes/ganancias en `Music` o en los `.tres` de
   `GameSettings` para que la nueva OST quede por debajo de los SFX.
5. Verificar en F5: que el crossfade no corte y que la música no tape el juego.

## Criterios de aceptación

- [ ] Pistas de día regeneradas y reemplazadas; nombres de archivo intactos.
- [ ] Pistas de noche sin cambios.
- [ ] Música de día suena de fondo, temática y no compite con el juego.
- [ ] `docs/audio.md` actualizado con la nueva dirección musical.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Las cinco pistas de día (`meadow_day`, `forest_day`, `cemetery_day`,
`desert_day`, `snow_day`) se regeneraron en ACE-Step SFT a 32 pasos como
**underscore de fondo**: colchones sostenidos, drones y texturas, sin melodía
protagonista, tempo más lento y dinámica baja. Los nombres de archivo no
cambiaron y las tomas de noche no se tocaron. `docs/audio.md` recoge la nueva
dirección. Falta el F5 paseando por cada bioma de día.

**Aprobada por Ruben el 2026-12-10**: la OST entera (15 temas, sin vientos y con
instrumentación fantástica) se da por buena, así que el F5 de este ticket queda
cerrado; sólo falta el merge de `feat/audio-ost`.

**Pase del 2026-12-10 (Ruben):** el colchón del **bosque rojo** no gustó y deja
de ser underscore. `forest_day` es ahora *ember folk* en 6/8 con un motivo de
cinco notas de flauta sobre mandolina, arpa de marco coja y drone de cello a 88
BPM en D dórico; `forest_night` es el mismo motivo lento (66 BPM, D menor) con
flauta grave, cuerdas pulsadas dispersas y lobo lejano. Cuatro pistas de día
siguen como fondo; ver `docs/audio.md`.

**Segundo ajuste del 2026-12-10 (pradera):** el colchón de la pradera seguía
siendo demasiado alegre y protagonista. Se rehízo en **D menor a 88 BPM** (noche
A menor a 72): pad de cuerdas grave, pulso grave apagado, notas pulsadas oscuras
al fondo, sin melodía, sin flauta ni arpa ni campanas. Sigue siendo día de fondo,
pero contenido y algo tenso, a juego con un roguelike de acción.

**Tercera pasada del 2026-12-10:** las camas de día mantienen la regla (sin
melodía protagonista, dinámica baja) pero ahora cada bioma tiene una fuente
fantástica concreta — huesos en el desierto, almas en el cementerio, hielo en la
nieve — en vez de un pad genérico. Nada de vientos: el bosque rojo lleva el
motivo en un fiddle apagado. Captions en `docs/ost-prompts.md`.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
