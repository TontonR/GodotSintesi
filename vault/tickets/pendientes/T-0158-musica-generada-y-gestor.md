# T-0158 — Musica generada y gestor de musica

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | ui |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-10 |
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
