# T-0188 - Césped con color de bioma y rata de Forest's Might pegada al suelo

- **Estado:** `resuelto`
- **Dueño:** `opencode`
- **Rama:** `feat/cesped-bioma-rata-suelo`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0183 (césped en todo el mundo), T-0185 (primer intento de tinte por bioma), T-0138 (rata sobre el suelo)

## Objetivo

Ruben: el césped animado sigue sin cambiar de color según el bioma y la rata que
invoca Forest's Might vuela en vez de ir por el suelo con el salto automático del
jugador.

## Cambios

- `scripts/world_generator.gd`: `biome_color_at_world_x(world_x, channel = "grass")`
  consulta pública de la mezcla de `Biome.grass_color` (la misma que pinta el suelo).
  El tinte de T-0185 no estaba en esta rama; se trae solo esta pieza.
- `scripts/world/swaying_grass.gd`: por tile, los cuatro tonos de la receta salen de
  `tint.darkened(1 - GRASS_SHADES[tone])` con `[0.16, 0.24, 0.34, 0.46]`; sin mundo
  (probes) quedan los verdes `GRASS`. Así el césped se ve verde en pradera, rojo en
  bosque rojo, blanco en nieve, arena en desierto y morado en cementerio.
- `scripts/collectables/forest_rat.gd`: de `Area2D` a `CharacterBody2D` con gravedad,
  colisión solo contra el mundo (capa 1) y un `Area2D` hijo para morder (máscara 12,
  enemigos 4 y fantasmas 8, igual que antes).
  Corre en horizontal hacia la X del enemigo más cercano y sube escalones de 1 tile
  con `_try_step_up()`, el mismo salto automático del jugador. Ya no persigue la Y del
  objetivo: no vuela. El sprite baja a `FEET_OFFSET = 16` (media hoja de 32 px) para
  que las patas queden en el origen del nodo, que es el suelo.
- `scripts/collectables/ForestForcePassive.gd`: la instancia se castea a `Node2D`
  (antes `Area2D`), porque la rata ya es un cuerpo físico.
- Docs: `docs/fx.md`, `docs/items.md`, `docs/passives.md` y `vault/items/fuerza_bosque.md`.

## Resultado

- El césped animado toma el color del bioma en el que está cada tile, con la misma
  mezcla de transición que el suelo.
- La rata camina sobre el suelo, cae con gravedad y sube escalones de 16 px; no vuela
  hacia enemigos que estén por encima de un muro de más de un tile.
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
- Pendiente de F5: ver el césped en pradera/bosque rojo/nieve/desierto/cementerio y
  confirmar que la rata sube escalones y muerde a ras de suelo.
