# T-0192 - La electricidad que une los puntos de la cadena también daña

- **Estado:** `resuelto`
- **Dueño:** `buffy`
- **Rama:** `feat/cadena-electrica-dana`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0161 (boss eléctrico), T-0184 (rayos), T-0187 (strike)

## Objetivo

Ruben: en el ataque de cadena del *Wizard of the Storm*, que no solo dañen los puntos
en el suelo, sino también la electricidad que los une. Antes los arcos entre puntos
eran solo visuales (T-0161).

## Cambios

- `scripts/enemies/chain_nodes.gd`: nuevo export `arc_half_width` (8 px). En la
  descarga (`_hit_player`), si ningún punto ha alcanzado al jugador y sus pies
  (`FEET_OFFSET` 27) caen a `arc_half_width` o menos de cualquier segmento entre
  puntos consecutivos (`_arc_point_under`), recibe un golpe de `damage` (9) con el
  mismo `take_damage_from` (guardia, parry e i-frames lo absorben). Sin doble golpe si
  pisa un punto. El origen del golpe sigue siendo el boss.
- `scripts/enemies/electric_wizard.gd`: comentarios y doc de `chain_damage` al día.
- `docs/enemies.md`: ficha de la cadena actualizada.

## Resultado

- Pisar un punto: 9 de daño (como antes). Estar sobre la línea entre dos puntos: 9 de
  daño (un solo golpe aunque cruce varios arcos). Fuera de aros y línea: 0.
- El aviso visual ya existía: los arcos se ven durante los 0.7 s de telegraph.
- Sin F5 (no se ejecutó Godot). Pendiente: en un castillo de bosque rojo, ver que la
  línea entre puntos quita vida y que salir de ella y de los aros evita el golpe.
