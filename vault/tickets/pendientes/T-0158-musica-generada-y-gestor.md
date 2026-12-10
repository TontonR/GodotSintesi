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

`assets/audio/music/*.ogg` (siete pistas, import con `loop=true`) generadas con
ACE-Step 1.5 y cortadas con `make_loops.py`. `scripts/audio/music.gd` (autoload
`Music`, dos reproductores, crossfade, bus `Music`) conectado en
`scripts/ui/main_menu.gd`, `scripts/ui/shop_screen.gd` y
`scripts/game.gd::_update_music` (boss/castillo dentro, cementerio por bioma,
noche/dia fuera). Probado headless sin errores; falta el F5. Fuera: SFX,
stingers y sliders de volumen.
