# T-0213 - Parry: FX un poco por delante del personaje

- **Estado:** `revision`
- **Dueño:** `opencode`
- **Tipo:** `fix`
- **Prioridad:** `media`
- **Sistema:** player / fx
- **Rama:** `fix/parry-posicion` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-24
- **Actualizado:** 2026-12-24
- **Relacionado:** T-0201, T-0199, T-0153

## Problema

Ruben: el efecto de parry aparecía demasiado a la derecha; debía quedar un poco por
delante del personaje. Capturas propias de `tools/parry_shot.gd` (1×/2×, guardia y
bloqueo, derecha e izquierda) mostraban el estallido centrado en el torso/brazo derecho
en vez de adelantado.

## Causa

`PARRY_FX_OFFSET` era `(0, 2)` y no se espejaba con la dirección a la que mira el
personaje; el impacto/arco se dibuja hacia `aim`, así que en facing derecho todo el
peso visual caía al lado derecho del sprite.

## Cambios

- `scripts/player.gd`: `PARRY_FX_OFFSET` pasa a `(-5, 2)` y se añade
  `_parry_fx_position()`, que espeja la X con `_facing_right`; parry, bloqueo y aviso de
  ventana de guardia lo usan.
- `tools/parry_shot.gd`: usa el ancla real y guarda las capturas en el directorio de
  caché del sistema (`godotsintesi_parry/`), válido en Windows y Linux.
- `docs/fx.md` actualizado.

## Criterios de aceptación

- [x] El estallido y el arco de parry quedan ligeramente por delante del personaje en
      ambos sentidos (capturas comparadas con `tools/parry_shot.gd`).
- [x] El aviso de ventana lista y el bloqueo normal comparten ancla.
- [x] `tools/parry_shot.gd` ejecuta sin errores y la comprobación de guardia pasa
      (parry 100 → 100, bloqueo 100 → 100 y estamina 100 → 60).
- [x] `docs/fx.md`, `changelog.md` y `estado.md` actualizados.

## Resultado

Implementado el 2026-12-24 en la rama `fix/parry-posicion`. Capturas revisadas a 1× y
2× en ambos sentidos; sin F5 manual.
