# SFX and ambience — 2026-12-27

One-shot effects and background beds, fantasy/recorded style (no retro, no
procedural synthesis). Everything lives in `assets/audio/sfx/<category>/`
(OGG Vorbis; sources were WAV/OGG/MP3, trimmed and encoded at Vorbis q7, then
copied untouched only when the source was already OGG and needed no trim).

## Sources (all CC0)

- **Kenney** (https://kenney.nl): `rpg-audio`, `interface-sounds`,
  `impact-sounds`, `ui-audio`.
- **OpenGameArt** (https://opengameart.org): `80-cc0-rpg-sfx`, `100-cc0-sfx-2`,
  `80-cc0-creature-sfx`, `40-cc0-water-splash-slime-sfx`,
  `monster-sound-effects-2`, `ghost-monster-voice-moaning-growling`,
  `swishes-sound-pack`, `3-melee-sounds`,
  `different-steps-on-wood-stone-leaves-gravel-and-mud`,
  `150-combat-sound-effects`, `magic-spell-sfx`, `cure-magic`,
  `dark-ambiences`, `loopable-dungeon-ambience`, `swamp-environment-audio`,
  `rpg-sound-pack`, `wind1..5`, `rain-loopable`, `jumpland`,
  `level-up-power-up-coin-get-13-sounds` (coin chime: `Rise02`/`Rise03`),
  `thwack-sounds` and `impact` (qubodupImpact) for the wet melee hits,
  `8-wet-squish-slurp-impacts` and `squish-sounds-effects` (blood splats),
  `squeaky-rat` (passive rats), `fantozzis-footsteps-grasssand-stone`
  (sand/stone steps), `sound-effects-pack` (Owlish Media, field-recorded grass
  steps; snow still comes from Kenney `impact-sounds`).

No CC-BY/GPL packs were used, so no attribution is required.

## Autoloads

- **`Sfx`** (`scripts/audio/sfx.gd`, project.godot): 20-player pool on the `SFX`
  bus, `CUES` table of cue → files + per-variant static gain in dB (set at
  import so every pack lands at the same loudness), random variant without
  back-to-back repeats, 25 ms per-cue throttle, max 3 voices per cue, a bus
  limiter. `Sfx.play(cue, pitch := 1.0, volume_db := 0.0)`; unknown cues warn
  once. Missing files only warn, never crash.
- **`Ambience`** (`scripts/audio/ambience.gd`): two-player crossfade for one
  looping bed, also on the `SFX` bus (so the SFX slider covers it).
  `Ambience.play(bed)` is idempotent; `""` fades out. Beds: `rain`, `wind`,
  `night`, `castle` (Red Forest has no bed; the fireplace bed was removed
  after F5 feedback). `main_menu.gd::_ready` stops it on return to the menu.

UI feedback is automatic: `Sfx._ready` listens to `node_added` and hooks every
`BaseButton` (click on press, quiet hover) and `HSlider` (tick on change), so
new screens need no wiring.

## Where the cues fire

- `scripts/fx.gd`: hit flesh/shatter/crit, enemy death (normal/ghost/shatter),
  player hurt, coin, item pickup, big heal, crate hit/break, parry (player or
  enemy clash), block, poison burst, shock screen.
- `scripts/player.gd`: swing 1-3, jump (cloth + whoosh), land, guard raise,
  hurt via fx, death, teleport, freeze/crack/thaw, and distance-based footsteps
  (`step_grass`/`step_sand`/`step_snow`/`step_stone` chosen by biome under the
  feet; dungeon = stone).
- `scripts/enemies/`: per-enemy casts, projectiles, growls, teleports and grab
  QTE cues (`enemy_grab.gd`). `EnemyBase._hit_cue()` picks the hit sound:
  slime `hit_slime`, skeleton `hit_bone`, ghost `hit_ghost`, viking/orc/no
  honour warrior `hit_armor`, the rest `hit_flesh`/`hit_shatter`; bleeding hits
  and deaths layer `blood_splat`.
- `decor_prop.gd`: walking into a bush plays `bush_rustle` (2 variants).
- `forest_rat.gd` / `ForestForcePassive.gd`: `rat_spawn` and `rat_bite`.
  Bow, combo/codex projectile passives and storm-charge bolts play
  `arrow_shot` / `magic_cast` / `lightning_zap` on launch and impact.
- `scripts/game.gd::_update_music`: biome/night/dungeon ambience bed alongside
  the music theme. `dungeon_layer.gd`: portal/stairs/exit.
- `shop_screen.gd`, inventory, pause menu, settings: open/close, buy/deny.

## Known gaps

- Enemy death cues are generic by `fx.enemy_death` (normal/ghost/shatter), not
  per species; only slime layers its own squish on death.
- Toads have no vocal cue (the burble read as gargling in F5) and the player
  hurt/death cues are the deeper `hurt_05`/`scream_01` takes.
- Melee hits use 10 thwack/meat variants, 3 heavier crits (pitched down + low
  thump) and 4 glass shatters; `guard_raise` is a quiet air swish, not the old
  sword-unsheathe, so the metal `player_parry` stays the special sound.
- No victory/death/last-hit stingers, no low-health heartbeat, no running vs
  walking step pitch, no ducking of music under stingers.
- Ambience beds are short-ish loops (26-94 s); long play may reveal the wrap.
