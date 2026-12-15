# T-0170 — Contador de FPS con las debug tools activas

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `baja` |
| Dueño | `opencode-jorge` |
| Sistema | mundo / debug |
| Creado | 2026-12-15 |
| Actualizado | 2026-12-15 |
| Relacionado | T-0107, T-0140, T-0169 |

## Petición

> Con las debug tools activas, que haya un contador de FPS ingame.

## Plan

1. Añadir `fps` a la segunda línea del aviso `DebugHint` (`DebugTools._info_text()`), leído de
   `Engine.get_frames_per_second()`.
2. Actualizar las claves `debug.info` / `debug.info_unknown` (EN/ES).

## Criterios de aceptación

- [x] Con **Settings → Debug tools** activo, el aviso inferior izquierdo muestra `N fps`.
- [x] Con las tools apagadas no se dibuja ningún contador.
- [x] `docs/player.md` y `README.md` actualizados.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

Hecho el 2026-12-15 por `opencode-jorge`. `_info_text()` añade `%d fps` con
`roundi(Engine.get_frames_per_second())` y las traducciones `debug.info` / `debug.info_unknown`
lo incluyen; como `_refresh_info()` se ejecuta cada frame, el contador se actualiza solo.
Comprobado con `--headless --check-only`; falta F5 de Ruben.
