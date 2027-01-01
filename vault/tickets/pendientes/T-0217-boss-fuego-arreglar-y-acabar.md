# T-0217 · Boss de fuego: arreglar y acabar el Wizard of the Embers

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `sin asignar` |
| Sistema | enemies / fx |
| Creado | 2027-01-01 |
| Actualizado | 2027-01-01 |
| Relacionado | T-0163, T-0173, T-0185, T-0149, T-0172 |

## Problema

El boss de fuego del castillo de desierto (*Wizard of the Embers*) tiene dos tickets en `revision` sin F5 (`T-0173` kit de muro/lluvia sin agujero negro, `T-0185` columnas de fuego y llamas más grandes), pero **no está cerrado** y hay que probarlo de verdad, corregir lo que falle y dejarlo terminado.

Ruben pide: **arreglar el boss de fuego y acabarlo**.

## Causa / contexto

- El código de T-0173 y T-0185 ya está en `fusion/test-ruben` (`scripts/enemies/fire_wizard.gd`, `fire_wall.gd`, `ember_rain.gd`, `fire_columns.gd`, `ember_puddle.gd`, `dungeon_generator.gd::_spawn_arena_embers`), pero los tickets siguen en `revision` pendientes de F5 y de corregir lo que se vea en juego.
- El kit actual: repel naranja, muro de llamas que barre el pasillo, lluvia de brasas con parches y columnas de fuego inbloqueables con hueco seguro; el mago se vuelve invulnerable durante las columnas, el shuttle deja un charco de brasas y no usa agujero negro ni abanico de orbes.
- Riesgos a revisar en F5: `fire_wizard.tscn` todavía referencia `ember_orb.tscn` y `dark_fire_column.tscn` aunque la rotación no los use; `_physics_process` tiene returns tempranos durante columnas/agarre/vanished; `_spawn_fire_wall` tiene caso sin arena; `fire_columns.gd` debe dejar un hueco seguro claro y no atrapar al jugador contra los muros; `ember_rain.gd` y `ember_puddle.gd` deben dañar solo cuando toca y liberarse bien; `_shuttle` y la fase 2 deben mantener tiempos legibles; revisar también que los SFX del boss (`fire_cast`, `fire_burst`, `magic_cast_big`, etc.) no rompan nada tras T-0215.
- La **quemadura al jugador** (daño + curación reducida) quedó fuera de T-0173 y vive en T-0149. No entra en este ticket salvo que Ruben lo pida expresamente; anotar la decisión en la bitácora.

## Plan

1. Probar el boss en un castillo de desierto con las debug tools (KP5 inmortal si hace falta) y recorrer toda la pelea: entrada, fases 1 y 2, todos los casts, columnas, muro, lluvia, shuttle, parry/guardia, muerte y portal.
2. Anotar bugs reales observados en consola/visualmente y corregirlos en los scripts/escenas del kit (`fire_wizard.gd`, `fire_wall.gd`, `ember_rain.gd`, `fire_columns.gd`, `ember_puddle.gd`, `dungeon_generator.gd`, `fire_wizard.tscn`).
3. Verificar que nunca sale agujero negro ni abanico de orbes, que el muro se salta con un salto bien cronometrado, que las columnas ignoran guardia y parry pero el hueco seguro es alcanzable, y que la invulnerabilidad de las columnas empieza y termina exactamente con el ataque.
4. Actualizar `docs/enemies.md`, `docs/fx.md` y `docs/boss-fx-audit.md`; cerrar/actualizar T-0173 y T-0185 cuando corresponda.
5. Dejar el ticket en `revision` o `cerrado` según el F5 de Ruben; entrada en `changelog.md` y `estado.md`.

## Criterios de aceptación

- [ ] La pelea completa funciona en un castillo de desierto sin errores de script ni nodos huérfanos.
- [ ] Los ataques del kit (muro, lluvia, columnas, repel) se ven, se telegrafían y se pueden esquivar; daño, tiempos y bloqueo/parry son los esperados.
- [ ] Las columnas hacen daño inbloqueable, dejan un hueco seguro utilizable y el mago no recibe daño mientras duran.
- [ ] No aparecen agujero negro, abanico de orbes ni invocaciones.
- [ ] `docs/enemies.md`, `docs/fx.md` y `docs/boss-fx-audit.md` actualizados; T-0173 y T-0185 cerrados o justificados.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Se rellena al cerrar: bugs encontrados, arreglos por fichero, cómo se comprobó (F5 y probes) y qué quedó fuera (quemadura T-0149 si aplica).
