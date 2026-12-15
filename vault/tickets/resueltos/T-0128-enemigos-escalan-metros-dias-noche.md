# T-0128 · Enemigos escalan con metros, días y noche

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | enemies |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0127, T-0124 |

## Problema

Ruben: que conforme a los metros recorridos los enemigos se fortalezcan, y que
además cuente los días recorridos y si es de noche. Hoy los enemigos son fijos
(`EnemyBase`, `enemy_base.gd`) y la dificultad no crece con el avance ni con el ciclo
día/noche.

## Causa / contexto

- `EnemyBase` (`scripts/enemies/enemy_base.gd`) exporta `health_multiplier` y stats
  por escena; la vida/daño/velocidad se fijan en `_ready` y no hay ningún modificador
  global de dificultad.
- `DayNightCycle` (`scripts/world/day_night.gd`) lleva `_elapsed` y sabe si es de
  noche (`is_night()`), pero no cuenta días completos ni expone un multiplicador.
- No hay sistema de "metros" todavía (T-0127).
- Debe decidirse dónde se aplica (al spawn del enemigo, no en cada `_ready` de
  escena) y si afecta a loot/experiencia.

## Plan

1. Crear un modificador único (autoload o dentro de `EnemyBase`) que combine:
   `1 + k1 * metros/1000 + k2 * dias + k3 * (noche ? 1 : 0)`, con topes.
2. Aplicarlo al aparecer: vida máxima, daño de contacto/ataques y, si acaso, velocidad
   (empezar por vida y daño; velocidad es la más delicada).
3. Exponer `DayNightCycle.days_elapsed()` y escuchar el cambio día/noche para que los
   enemigos ya vivos no muten a mitad de combate (o que muten solo los nuevos).
4. Mostrar la dificultad en el HUD/debug para poder probarla.
5. Guardar los contadores en `SaveGame` si deben durar entre sesiones.

## Criterios de aceptación

- [ ] Enemigos nuevos son más duros con más metros, más días y de noche, con topes
      claros y sin volverse inmatables.
- [ ] Un enemigo ya spawneado no cambia de stats a mitad de pelea.
- [ ] Valores centralizados y fáciles de ajustar (constantes o `.tres`).
- [ ] `docs/enemies.md` actualizado; changelog y estado al cerrar.

## Resultado

Resuelto el 2026-12-03. `EnemyBase.difficulty_for(meters, days, night)` centraliza la fórmula: `1 + 0.02 × metros/1000 + 0.15 × días + 0.15 × noche`, tope **2.5×**. `_ready()` la congela en `difficulty_multiplier` y multiplica vida y daño; velocidad y loot no cambian, y un enemigo vivo no se recalcula. `DayNightCycle.days_elapsed()` cuenta ciclos completos. El overlay de debug muestra `diff X.XXx`.

Probe `tools/progression_probe.gd`: base 1.0, 10.000 m + 3 días + noche 1.8, tope 2.5. El reloj de días no se guarda (igual que el ciclo); al cargar, los enemigos nuevos usan el estado actual.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
