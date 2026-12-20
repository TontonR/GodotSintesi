# T-0205 · Dificultad lineal con topes (enemigos y stats)

- **Estado:** `revision`
- **Dueño:** `buffy`
- **Tipo:** `feat`
- **Prioridad:** `media`
- **Sistema:** world / enemies
- **Rama:** `feat/dificultad-lineal-topes` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-18
- **Actualizado:** 2026-12-18
- **Relacionado:** T-0128 (dificultad global), T-0194 (ramp de enemigos), T-0196 (sin topes), T-0044

## Problema

Ruben pide quitar el crecimiento exponencial de la dificultad:
1. La cantidad de enemigos por trozo no debe ser exponencial, sino **lineal y con límite**.
2. La dificultad de salud/daño de los enemigos no debe ser tan exponencial; propuso
   opciones con tope para elegir.

## Decisiones acordadas (2026-12-18)

- **Cantidad de enemigos (opción "Suave")**: desde ×0.5 (`enemy_ramp_first_multiplier`)
  en los trozos 0–1, **+0.05 por trozo** (`enemy_ramp_per_chunk`), tope **×2.0**
  (`enemy_ramp_max_multiplier`), que se alcanza en el trozo 31 (~8 km). Se elimina la
  multiplicación por la dificultad de distancia `1.06^(km)`.
- **Salud y daño de enemigos (opción A "Lineal con tope ×2.5")**:
  distancia `min(1 + 0.02 × km, 2.0)`, días `min(1 + 0.06 × días, 1.40)`, noche ×1.15 y
  **tope total ×2.5**. Velocidad y botín no cambian; los enemigos ya vivos no se reescalan.

## Cambios

- `scripts/enemies/enemy_base.gd`: nuevas constantes `DIFFICULTY_PER_KM` 0.02,
  `DIFFICULTY_DISTANCE_CAP` 2.0, `DIFFICULTY_PER_DAY` 0.06, `DIFFICULTY_DAY_CAP` 1.4,
  `DIFFICULTY_NIGHT` 1.15, `DIFFICULTY_MAX` 2.5; `difficulty_for()` pasa a lineal con topes.
- `scripts/world/world_spawns.gd`: `enemy_count_multiplier()` solo usa la rampa lineal
  desde ×0.5 con tope; ya no llama a `EnemyBase.difficulty_for()`.
- `scripts/world_generator.gd`: exports `enemy_ramp_per_chunk` 0.05 y
  `enemy_ramp_max_multiplier` 2.0. `scripts/world/world_spawner.gd`: mismos valores y
  fórmula en su copia heredada.
- `tools/progression_probe.gd`: expectativas del probe actualizadas a la nueva fórmula y tope.
- Docs (`enemies`, `world`) y vault al día.

## Criterios de aceptación

- [x] La cantidad de enemigos crece lineal (+0.05/trozo) desde ×0.5 y se para en ×2.0.
- [x] La salud/daño crece lineal por km y por día, con noche ×1.15 y tope total ×2.5.
- [x] Ejemplos: 5 km/2d/noche ×1.42; 10 km/4d ×1.49; 20 km/8d ×1.96; máximo ×2.5.
- [x] Docs y vault al día.
- [ ] F5: comprobar a varias distancias/días que `diff` del overlay y la cantidad de
  enemigos por trozo se comportan como los números acordados.

## Resultado

Implementado el 2026-12-18 en la rama `feat/dificultad-lineal-topes` sin abrir Godot.
Queda el F5 de Ruben (overlay `diff` y densidad de enemigos a distintas distancias).
