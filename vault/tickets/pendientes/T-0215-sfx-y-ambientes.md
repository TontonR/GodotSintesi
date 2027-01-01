# T-0215 — SFX y ambientes con sonidos CC0 grabados

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `opencode` |
| Sistema | ui / audio |
| Creado | 2026-12-27 |
| Actualizado | 2026-12-27 |
| Relacionado | T-0167 |

## Problema

El juego no tenía ningún efecto de sonido ni ambiente: el slider de SFX de
Ajustes no movía nada.

## Causa / contexto

Se eligió calidad sobre cantidad: packs CC0 grabados (Kenney + OpenGameArt)
en vez de síntesis procedural, estéreo simple sin atenuación posicional,
normalizados en estática y con un autoload central.

## Plan

1. Descargar y curar packs CC0 (WAV/OGG originales).
2. `tools` temporal de import: recorte, ganancia estática a RMS fijo, Vorbis q7.
3. `Sfx` y `Ambience` autoloads + tabla de cues en `scripts/audio/`.
4. Enganchar `fx.gd`, `player.gd`, enemigos, tienda/UI, inventario y dungeon.
5. Documentar en `docs/sfx.md`.

## Criterios de aceptación

- [ ] Golpes, muerte de enemigo, jugador herido/muerto, monedas, objetos, curación, cajas, parry/bloqueo, UI, tienda, puerta/portal y ambientes suenan en F5.
- [ ] El slider de SFX controla efectos y ambientes.
- [ ] `docs/sfx.md` y `docs/audio.md` actualizados.

## Resultado

Pendiente de F5 de Rubén. Rama `feat/audio-sfx`; detalle en `docs/sfx.md`.
