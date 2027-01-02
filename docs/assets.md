# Assets — layout and clean-up (2027-01-02)

Runtime art and audio live under `assets/`. Only files referenced by scenes,
resources, scripts, tools or the audio cue tables are kept.

## Current layout

- `assets/audio/`: music (`music/*.ogg`) and SFX/ambience (`sfx/<category>/*.ogg`).
  Filenames are listed in `scripts/audio/music.gd`, `sfx.gd` and `ambience.gd`.
- `assets/coins/`: coin strips and frames used by loot.
- `assets/enemies/`: enemy spritesheets referenced by `resources/enemies/*_frames.tres`.
- `assets/items/`: item icons (`itemN.png`, `iconos/*.png`) used by `resources/*.tres`
  and the rat sprites in `items/iconos/force of nature/`.
- `assets/potions/`: the 7 potion icons used by consumable `.tres` files.
- `assets/map/`: background, decor, structures and tile atlases used by the world
  and `scenes/game.tscn`. `map/structures/dessert_tiles.png` stays for open T-0111.
- `assets/player/`: player animation sheets used by `scenes/player.tscn`.
- `assets/ui/help/`: help spritesheets loaded by `scenes/ui/help_panel.tscn`.
- `assets/vfx/spritefusion/`: recipe sources and `LICENSE` kept as reference for the
  procedural FX (only `leaf_dissolve.gdshader` is loaded at runtime).

## Clean-up (T-0224)

Removed the unused raw packs `assets/19+ icons/`, `assets/mystic_woods_free_2.2/`,
`assets/Tiny RPG Character Asset Pack 01 v2.0 -Free Soldier&Orc/` and
`assets/old_map/`; the unused bulk of `assets/items/` (itemN/iconos not used by any
`.tres`) and `assets/potions/` (only the 7 referenced remain); unused enemy/player
frames, unused map tiles and `.DS_Store` files. No runtime `res://assets/` path
broke. `assets/downloads/` is gitignored and was not touched.

## Local-only files

`.local/` is ignored by git for local screenshots and reviews (for example the
boss result gallery in `.local/boss-audit/`). Never commit anything from `.local/`.
