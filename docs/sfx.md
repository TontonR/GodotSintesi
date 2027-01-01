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
  `thwack-sounds` and `impact` (qubodupImpact) for the wet melee hits.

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
- `scripts/player.gd`: swing 1-3, jump, land, guard raise, hurt via fx, death,
  teleport, freeze/crack/thaw.
- `scripts/enemies/`: per-enemy casts, projectiles, growls, teleports and grab
  QTE cues (`enemy_grab.gd`); hits and deaths stay in `fx.gd`.
- `scripts/game.gd::_update_music`: biome/night/dungeon ambience bed alongside
  the music theme. `dungeon_layer.gd`: portal/stairs/exit.
- `shop_screen.gd`, inventory, pause menu, settings: open/close, buy/deny.

## Known gaps

- Enemy death cues are generic by `fx.enemy_death` (normal/ghost/shatter), not
  per species; slime/skeleton variants exist in the table but only slime's
  squish is wired on moves.
- Toads have no vocal cue (the burble read as gargling in F5) and the player
  hurt/death cues are the deeper `hurt_05`/`scream_01` takes.
- Melee hits use 10 thwack/meat variants, 3 heavier crits (pitched down + low
  thump) and 4 glass shatters; `guard_raise` is a quiet air swish, not the old
  sword-unsheathe, so the metal `player_parry` stays the special sound.
- No victory/death/last-hit stingers, no low-health heartbeat, no footstep
  loop, no ducking of music under stingers.
- Ambience beds are short-ish loops (26-94 s); long play may reveal the wrap.
