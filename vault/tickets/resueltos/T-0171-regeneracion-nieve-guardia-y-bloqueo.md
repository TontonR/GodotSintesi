# T-0171 — Regeneración de nieve, drenaje de guardia y coste de bloquear

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `opencode-jorge` |
| Sistema | fx / player |
| Creado | 2026-12-15 |
| Actualizado | 2026-12-15 |
| Relacionado | T-0096, T-0118, T-0030, T-0031, T-0066 |

## Petición

- Los FX de nieve se regeneran a la misma velocidad que los FX de arena (siguen siendo independientes).
- Aumentar la regeneración de la nieve un 60 %.
- Mientras estás en guardia la estamina se gasta un 20 % más rápido.
- Al negar daño sin un perfect parry, quitar un 40 % de la estamina.

## Plan

1. `SpriteFusionAmbient`: llevar la nieve al mismo esquema de vida por columna que la arena,
   con diccionario y constante propios (`_snow_column_life`, `SNOW_PRINT_LIFE`), y fijar la
   regeneración de nieve en 24 / 1.6 = 15 s frente a los 24 s de arena.
2. `Player`: `guard_drain_per_second` 12 → 14.4 (+20 %); nuevo export
   `guard_block_stamina_fraction` (0.4) que gasta `max_stamina * 0.4` en bloqueos fuera del
   perfect parry y rompe la guardia si la barra llega a 0.

## Criterios de aceptación

- [x] La nieve deja de usar marcas de 3.5 s y recupera de forma gradual en 15 s, independiente de arena (24 s).
- [x] La guardia drena 14.4/s.
- [x] Un bloqueo frontal sin parry perfecto cuesta el 40 % de la estamina máxima.
- [x] `docs/fx.md` y `docs/player.md` actualizados.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

Hecho el 2026-12-15 por `opencode-jorge`. `SpriteFusionAmbient` unifica el cálculo de presión
por columnas para nieve y arena pero mantiene diccionarios y constantes separados; se elimina
`SnowPrint` y el antiguo bucle de 192 marcas. `Player` sube el drenaje de guardia a 14.4/s y
añade `guard_block_stamina_fraction` (0.4), aplicado en `_apply_damage()` sólo al bloqueo
frontal que no entra en `parry_window`. Comprobado con `--headless --check-only`; falta F5.
