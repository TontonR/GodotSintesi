# T-0210 · Aumentar límites de cantidad de enemigos y escalado de dificultad

- **Estado:** `revision`
- **Dueño:** `buffy`
- **Tipo:** `feat`
- **Prioridad:** `media`
- **Sistema:** enemies / world
- **Rama:** `feat/dificultad-limites-mas-altos` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-18
- **Actualizado:** 2026-12-18
- **Relacionado:** T-0128 (dificultad global), T-0194, T-0196, T-0205

## Petición de Ruben (2026-12-18)

Aumentar los límites de la cantidad de enemigos y de su escalado de dificultad:
cantidad de enemigos hasta ×10; salud/daño sin tope y casi exponencial, pero que
tarde al menos 30.000 metros en notarse mucho.

## Decisiones

- **Cantidad de enemigos por trozo:** se mantiene la rampa lineal (+0,05 por trozo
  desde ×0,5), pero el tope sube de ×2,0 a **×10,0** (`enemy_ramp_max_multiplier`),
  alcanzado en el trozo 191 (~48 km).
- **Salud/daño de enemigos:** se quita el tope total. El factor de distancia pasa
  a crecimiento exponencial suave `exp(km / 30)` (cerca de ×1 hasta ~30 km y muy
  notable a partir de ahí); el factor de días sigue +6 % por día sin tope y la noche
  ×1,15. No hay tope total.
- Velocidad y botín no cambian; los enemigos ya vivos no se reescalan.

## Cambios

- `scripts/enemies/enemy_base.gd`: constantes `DIFFICULTY_DISTANCE_SCALE_KM` 30.0,
  `DIFFICULTY_PER_DAY` 0.06, `DIFFICULTY_NIGHT` 1.15; fuera topes de distancia,
  día y total; `difficulty_for()` usa `exp(km / 30)` sin tope.
- `scripts/world/world_generator.gd` y `scripts/world/world_spawner.gd`:
  `enemy_ramp_max_multiplier` 10.0.
- `tools/progression_probe.gd`: expectativas actualizadas.
- Docs (`enemies`, `world`) y vault al día.

## Criterios de aceptación

- [x] La cantidad de enemigos crece lineal y se para en ×10,0.
- [x] La salud/daño crece sin tope y es casi exponencial, perceptible a partir de
      ~30 km.
- [ ] F5: comprobar densidad de enemigos y `diff` del overlay a varias distancias.

## Resultado

Implementado el 2026-12-18 en la rama `feat/dificultad-limites-mas-altos` sin abrir Godot.
Queda el F5 de Ruben.
