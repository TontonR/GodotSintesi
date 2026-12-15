# T-0131 · Nieve/arena: los enemigos no borran el FX del suelo (solo en esquinas)

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `bug` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0118, T-0093 |

## Problema

Ruben: en la nieve y la arena (FX), los enemigos deberían hundir/borrar el manto del
suelo donde están, pero solo lo hacen en las esquinas. Sospecha inicial: la velocidad.

## Causa / contexto

No es la velocidad: `_footprint_of()` no lee `velocity` en ningún punto.

`scripts/world/spritefusion_ambient.gd:_footprint_of()` decidía si un actor pisaba el
manto con:

```gdscript
if absf(rect.end.y - _ground_at(center.x)) > 14.0:
	return Vector2.INF
```

`rect` sale de `_actor_rect()`, que usa `hurt_rect()`. En el jugador es la caja del
cuerpo, pero `EnemyBase.hurt_rect()` fusiona una caja por defecto (`position ± 28` en
Y) con las `CollisionShape2D`, así que en la mayoría de enemigos el rectángulo
**cuelga 28 px por debajo de los pies** (medido con sonda: `rect.end.y - ground =
28` en un slime apoyado). Con la tolerancia de 14 px eso da `INF`: el enemigo no
comprime nunca. Solo cuadra cuando la muestra de suelo de esa columna cae justo 1
tile más abajo (bordes de bloque/escalón), que es el "solo en las esquinas".

## Plan

1. Exigir que el actor esté apoyado con `is_on_floor()` (exacto) en vez de comparar
   el fondo del rect con el suelo.
2. Aceptar el actor si el suelo cae dentro de su rectángulo vertical (el origen de
   cada enemigo está a distinta altura), no si está a ±14 px del fondo.
3. Probar en nieve con un enemigo sobre el manto: `_footprint_of` devuelve un punto
   válido y se crean marcas; los lejanos y los que vuelan (demonio, `is_on_floor`
   falso) no comprimen.

## Criterios de aceptación

- [x] Un enemigo apoyado comprime el manto en nieve y arena, no solo en esquinas.
- [x] Los enemigos en el aire no lo comprimen.
- [x] F5 en nieve y desierto con Enhanced VFX physics.
- [x] `docs/fx.md` actualizado; changelog y estado al cerrar.

## Resultado

`_footprint_of()` usa `is_on_floor()` y acepta el suelo si cae dentro del rect del
actor. Sonda headless (seed 12345, nieve en x≈107.496, slime y enemigo del spawn):
antes `fp=(inf, inf)` con `rect.end.y - ground = 28`; después `fp=(x, 14)` y 14
marcas creadas. F5 pendiente.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
