# Decor — bushes, trees and rocks

_2026-11-12 · 2026-11-13 · branch `feat/decor`_

## What it does and where it lives

- `assets/map/decor/` holds every prop: `Bush/bush_1.png`, `Bush/bush_2.png`
  (48×32), `Tree/tree.png`, `Tree/tree_dead.png` (80×112), `Rock/rock_1.png`
  and `Rock/rock_2.png` (48×32).
- `WorldGenerator` (group **Decor**) rolls each chunk's decor while generating
  the chunk data; `_spawn_chunk_entities()` creates one `DecorProp` per entry
  (`scripts/world/decor_prop.gd`, a `Sprite2D`).
- Every sprite is added as the chunk's **first child** (`move_child(sprite, 0)`),
  so it is painted behind `Solid` and `GrassPaint`, and freed with the chunk.
  No collision, no shadow, no parallax.
- The chunk RNG is used after enemies and coins: the same seed reproduces the
  same layout and persisting kills/coins never moves the decor.

## Density and kinds are decided by the biome

`Biome` owns the decor: `decor_per_chunk`, `decor_kinds` (names from
`WorldGenerator.decor_names`: `bush_1`, `bush_2`, `tree`, `tree_dead`, `rock_1`,
`rock_2`) and `decor_weights` (same order; empty = all 1). The generator values
are only the fallback for biomes that do not configure it.

| Biome | Per chunk | Kinds (weights) | Result |
|---|---|---|---|
| Meadow | 20 | bush 3/3, tree 9, dead 1, rocks 1/1 | ~10 living trees, open |
| Red Forest | 26 | bush 3/3, tree 12, dead 3, rocks 1/1 | ~14 trees, dense canopy |
| Snow | 10 | bush 2/2, tree 5, rocks 2/2 | ~4 trees, 40% dead, sparse |

`Biome.decor_dead_tree_ratio` turns exactly that share of the chunk's living
trees into dead ones (Snow 0.4). The count is exact per chunk instead of a
random weight, so a sparse biome cannot come out too alive or too dead.

## Scale, depth and draw order

- `decor_scales` (bushes 1.9, trees 1.8, rocks 1.7): decoration is now large
  scenery; it is a fixed scale, never depth scaling.
- `decor_z_index` puts rocks at **−1**: they read as background, behind the
  grass row and the other props, so they never look like an obstacle.
- Draw order inside the chunk is rocks → trees → bushes. The generation list is
  sorted front to back and each sprite is pushed to index 0; since index 0 is
  painted first, the final order is rocks (back), trees, bushes (front). Rocks
  also draw behind because of their `z_index`.

## Placement

- Stratified slots: the usable span is split into `decor_per_chunk` equal
  slots and each prop rolls its X inside its own slot (±30% of the slot), so
  the chunk stays evenly covered instead of clumping in a few spots.
- `decor_min_gap_tiles` (3) is enforced between neighbors: if the jitter brings
  two props closer, the second snaps to its slot center or is skipped.
- `decor_margin_tiles` (2) keeps props away from the chunk edges, so props of
  two chunks never land on top of each other at a seam.
- `centered = false` with `offset = (−w/2, −h)` and the node at the bottom
  center of the column: scaling keeps the base on the surface row and the sway
  rotates around the ground. On slopes the terrain occludes the base.
- Because the sprite origin is the base, `DecorProp` can use `global_position`
  as the contact point with the player.

## Tints (weighted per biome)

- Bushes and the living tree are tinted **per pixel at runtime**
  (`WorldGenerator._decor_texture`): a copy of the original texture is cached
  per texture + tint, and only the green-dominant pixels (the leaves) become
  `tint * max(R,G,B)`. The trunk, outlines and browns keep their own colors, so
  `modulate` stays white and the trunk is never tinted.
- `decor_tinted` marks which textures take a tint (bushes and tree `true`, dead
  tree and rocks `false`). The old `*_gray.png` copies are no longer used.
- `Biome.decor_colors` plus `decor_color_weights`: the red forest mixes red (6),
  orange (3) and yellow (1), so trees and bushes are mostly red with a few
  orange/yellow ones. Meadow greens 4/4/3, snow near-whites 3/3/2. Empty weights
  = flat pick; empty colors = `Color.WHITE`.
- Snow is almost white (2026-11-13): `(0.98, 1, 1)`, `(0.88, 0.94, 0.99)` and
  `(0.78, 0.86, 0.94)` with 3/3/2, so its bushes and living trees read as pale
  frosted foliage with just a hint of ice blue instead of gray-green.
- The tint keeps each leaf pixel's own brightness (`tint * max(R,G,B)`), so the
  original shading of the crown survives instead of flattening.

## Bushes: bend and leaves

- `DecorProp.sways` (the two bushes) enables `_process`; trees and rocks keep it
  off, so a dense chunk costs nothing.
- Within `decor_sway_radius_px` (48) of the player the bush bends up to
  `sway_angle` (0.1 rad) with a per-bush phase and returns upright on its own.
- On entering that radius it shakes leaves (T-0103, retuned in T-0107):
  `leaves_per_burst` 4 on entry and `leaves_on_exit` 9 on exit, in the bush's own
  tint, through `SpriteFusionAmbient.burst_leaves()` (see `docs/fx.md`).
- The burst is split by `leaves_behind_share` (0.45): the front leaves come out of
  the crown in the `biome_particles` layer, the behind ones come out of the
  player's body (`behind_leaves_follow_player`) in `map/behind_leaves`, a
  burst-only ambient that draws after the terrain and before the chunks. That is
  what puts part of the leaves in front of the foliage and part behind it.
- `burst_force` (112) gives the burst a bit more travel; it is the same force in
  both layers.

## Trees and the ambient leaf rain

- Living trees (`tree`, not `tree_dead`) join the **`decor_tree`** group when the
  chunk spawns. `SpriteFusionAmbient` (leaves, T-0093 rounds 5–6, T-0096 rounds 7–9) reads those
  nodes to get the crown (`global_position`, texture height × scale) and `tint_color`.
  Every crown takes part: the round-robin cursor hands each assigned leaf to the next
  tree, so the rain is spread evenly instead of piling on one. Only about 35 % of
  normal recycling leaves are assigned to a crown; the initial fill and the re-scatter
  after a teleport skip crowns so the whole view fills evenly. Meadow crowns are green, so
  their leaves match the sparse green rain; the red forest keeps its autumn colours. The
  group dies with the chunk, so unloaded trees never rain anything.
- Leaves react to the player and enemies walking through them; running throws them a
  little further and sword/enemy hitboxes lift the ones inside. Ground litter keeps
  its own lifetime, gains time when touched and dissolves pixel by pixel instead of
  fading (T-0096).

## Adding or changing decor

1. Drop the sprite in `assets/map/decor/<Kind>/`.
2. If its leaves are green and should take the biome color, add the **original**
   texture and `decor_tinted = true` at the same index; the runtime tint only
   hits the green-dominant pixels, so the trunk can stay brown.
3. Tune `decor_scales`, `decor_z_index` and `decor_sways` for that index.
4. Reference the name from each biome's `decor_kinds`/`decor_weights`.

## Traps

- `decor_names`, `decor_textures`, `decor_tinted`, `decor_scales`,
  `decor_z_index` and `decor_sways` are parallel arrays. A missing entry falls
  back to a sane default; an unknown biome kind is skipped, never fatal.
- Do not sort the decor after spawning: the index-0 push is what keeps it behind
  the tiles. Sorting is done on the chunk data before spawning.
- `decor_tinted` needs textures with green-dominant leaves: the runtime tint
  only recolors green pixels, so a fully gray texture would come out flat.
- The sway must not move `position`: `offset` is what centers the texture, so
  rotating does not make the bush slide or sink.

## Spawn cushion bush (2026-12-03, T-0120)

- Chunk 0 always grows a fixed `bush_1` on the player spawn tile (`WorldGenerator.spawn_tile_x()`, `safe_start_tiles` − `spawn_back_tiles` = 42),
  at ×2.6 instead of the default ×1.9, tinted with `biome.decor_colors[0]` and
  `z_index` −1; it joins the `spawn_cushion` group.
- `WorldDecor.with_spawn_cushion()` runs **after** `outside_structures()`: it drops
  random decor within `SPAWN_CUSHION_CLEAR_TILES` (4) and appends the fixed entry.
  `WorldStructures.roll()` skips structures whose span reaches the spawn tile ±4.
  It consumes no RNG, so the rest of the chunk does not move.
- No collision: the fall goes through it and the player lands on the real ground. The
  bush still sways and drops its 3 leaves when the player enters the radius.
- `FallIntro` uses the group: it hides the real bush (`set_process(false)`) and adds a
  static `Sprite2D` copy in front (`z_index` 11, above the player's 10) with the same texture, offset, scale and
  tint. The copy covers the body during the fall, the landing and the walk out (there is no
  fade and no invisibility, T-0142): on the ground the player runs himself to the right until
  he passes the copy, then it is removed, the real bush is shown behind him and control
  returns. The copy is local to the intro, so a rebuilt chunk 0 never comes back with a bush
  in front.
- The per-entry `scale`/`z_index` overrides in `WorldDecor.spawn()` are generic; the
  cushion is the only user today.

## Arbustos: solo al entrar (2026-11-27, T-0112)

- `DecorProp` suelta hojas **solo al entrar** en el radio (`leaves_per_burst = 3`, antes 4 y además 9 al salir): salir ya no zarandea el arbusto.
- El reparto delante/detrás (`leaves_behind_share`) no cambia; con 3 hojas salen 1 detrás y 2 delante.
