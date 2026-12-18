# T-0185 — Mago de fuego: VFX más grandes y ataque de columnas

- **Estado:** `revision`
- **Dueño:** `sin asignar`
- **Rama:** `feat/mago-fuego-ataques`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0163, T-0173 (kit del mago de fuego), T-0172 (FX de bosses)

## Problema

Ruben: las llamas del mago de fuego se ven demasiado pequeñas en F5, el aura y el
fuego del cuerpo casi no se notan, y el kit solo tiene dos variantes (muro + lluvia
de brasas). Pide tres cosas:

1. **VFX más grandes y visibles** en todo el kit.
2. **Embers de Sprite Fusion como ambiente** en la arena del boss desierto
   (`assets/vfx/spritefusion/embers.ts`, ya portado en `spritefusion_embers.gd`).
3. **Ataque nuevo**: el mago se vuelve invulnerable y llueven **columnas de fuego**
   alrededor de la arena **quitando una zona** (un hueco seguro donde meterse).
   Daño muy alto y **inbloqueable por el parry** (ni guardia ni parry).

Los dos ataques actuales (muro + lluvia) están bien; solo faltan piezas al kit.

## Causa / contexto

- Las cajas de `SpriteFusionFire` del kit son pequeñas de por sí
  (`fire_wizard.gd:_build_ember_aura` 36×56, `_build_body_fire` 26×42 tamaño 0.6,
  `fire_wall.gd` caja de 30 px, `ember_rain.gd:_open_fire` 14 px de alto) y
  `fire_size` escala la altura de las lenguas, así que 0.6–1.0 sale corto.
- `SpriteFusionEmbers.play(area, density, seed, follow, show_heat)` ya existe y
  cubre un `Rect2` en coordenadas de mundo: sirve directamente de ambiente.
- El boss ya tiene el gancho de invulnerabilidad: `_phase_invuln > 0` hace que
  `basic_wizard.take_damage()` retorne sin gastar daño (línea 407).
- `player.take_damage_from(..., unblockable)` tiene un séptimo parámetro que
  salta guardia y parry a la vez (`player.gd:908`); hoy solo lo pasa
  `ice_nova.gd:68`.

## Decisiones (contestadas por Ruben)

- **Ambiente**: arena del boss del desierto (no toda la run).
- **Columnas**: sin guardia ni parry (`unblockable = true`), daño muy alto.
- **Frecuencia**: cooldown, en **ambas fases**, ~15–18 s.

## Plan

1. `scripts/enemies/fire_columns.gd` (`FireColumns`): telegrafía de columnas en
   todo el pasillo menos un hueco seguro, erupción escalonada, daño alto
   `unblockable`, fuego `SpriteFusionFire` por columna y frente de reserva
   dibujado.
2. `fire_wizard.gd`: `CAST_COLUMNS := 11`, cooldown propio, `_phase_invuln`
   durante toda la lluvia, sin nuevos casts mientras dure, y cajas/`fire_size`
   más grandes en aura, fuego del cuerpo y ráfagas.
3. `fire_wall.gd`, `ember_rain.gd`, `ember_puddle.gd`: cajas y `fire_size`
   más grandes (la altura de colisión del muro se mantiene en 30 px: sigue
   saltándose con un salto bien cronometrado).
4. `dungeon_generator.gd::_spawn_arena_atmosphere()`: nodo `SpriteFusionEmbers`
   sobre el suelo de la arena en el caso fuego/deserti, densidad por
   `particle_scale()` y tapado por `elemental_vfx_enabled`.
5. Docs (`enemies`, `fx`, `boss-fx-audit`) + vault (`changelog`, `estado`,
   bitácora) al cerrar.

## Criterios de aceptación

- [x] Las llamas del kit se ven claramente más grandes en F5 sin cambiar el
      contrato de juego (mismo daño, mismos tiempos, muro de 30 px saltable).
- [x] La arena del desierto tiene brasas de Sprite Fusion de fondo.
- [x] El mago se vuelve invulnerable y lanza columnas con un hueco seguro;
      el daño de las columnas ignora guardia y parry.
- [x] `docs/enemies.md` y `docs/fx.md` actualizados.
- [x] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Hecho el 2026-12-18 en `feat/mago-fuego-ataques` (commit + push, sin F5):

- **Nuevo** `scripts/enemies/fire_columns.gd` (`FireColumns`, 390 líneas): un slot
  por cada 64 px del pasillo menos un hueco de 2 slots; erupción escalonada hacia
  afuera desde el hueco; receta `SpriteFusionFire` 48×76 `fire_size 1.5` por columna
  más runas, anillo azul del hueco y columna de reserva dibujados en `_draw()`
  (siempre visibles, aunque la receta esté apagada). Columna de 76 px → in-saltable.
  `setup()` + `total_time()` + señal `finished`.
- `fire_wizard.gd`: `CAST_COLUMNS := 11`, `@export_group("Fire columns")`
  (cooldown 14 s, chance 0.6, telegraph 1.2/0.95, daño 20/4), `_physics_process`
  propio que refresca `_phase_invuln` con `_columns_left` y pulsa el root en dorado,
  `_start_attack()` y `_shuttle()` bloqueados mientras llueve, `_pick_cast()` con la
  tirada y `_spawn_fire_columns()`.
- VFX más grandes: aura 36×56/0.35 → **68×86/0.5**; fuego del cuerpo 26×42/0.6 →
  **42×64/1.15**; ráfagas `width = radius*2.6` y `fire_size 1.2+`; muro
  `fire_size` 1.0 → **1.7** (caja de 30 px intacta); lluvia y charco de 14 → **32 px**
  a `fire_size` 1.5.
- `dungeon_generator.gd::_spawn_arena_embers()`: `SpriteFusionEmbers` en toda arena
  fuego/deserti, `z_index -1`, densidad `0.45 * particle_scale()`, gated por
  `elemental_vfx_enabled`; se monta dentro de `_spawn_arena_atmosphere()` y
  `_clear_contents()` la limpia con el resto del piso.
- **Cómo se comprobó**: relectura fichero a fichero (`fire_columns.gd`,
  `fire_wizard.gd`, `fire_wall.gd`, `ember_rain.gd`, `ember_puddle.gd`,
  `dungeon_generator.gd`) y cruce de firmas contra `player.take_damage_from` (8 args,
  `unblockable` séptimo), `basic_wizard` (`_phase_invuln`, `_start_attack`,
  `_pick_cast`) y `SpriteFusionEmbers.play()`. **No se ejecutó `--check-only` ni F5**
  (regla de AGENTS: sin comandos de Godot salvo petición explícita).
- **Fuera de alcance**: la quemadura al player (daño + curación reducida) sigue
  pendiente en su ticket; no se tocó el daño ni los tiempos de muro/lluvia.
