# Audio / music — 2026-12-10

Seven instrumental loops generated locally with **ACE-Step 1.5** (RTX 4060, DiT
2B turbo, no LM). The generator lives **outside the repo**:
`C:\Users\Usuario\Documents\programacion\personal\ACE-Step-1.5`
(`ost_gen.py` submits the prompts, `make_loops.py` cuts the loops).

## Files

`assets/audio/music/*.ogg` (48 kHz stereo Vorbis, import with `loop=true`):

| Track | Use | BPM |
|---|---|---|
| `title` | main menu | 78 |
| `world_day` | world, day (meadow, forest, desert, snow) | 84 |
| `world_night` | world at night | 70 |
| `cemetery` | Cemetery biome | 60 |
| `castle` | dungeon floors | 72 |
| `boss` | arena floor while the boss lives | 138 |
| `shop` | merchant window | 96 |

Biomes without their own theme (Red Forest, Snow, Desert) reuse `world_day` /
`world_night`: filters, tints and ambient already separate them.

## Music manager

`scripts/audio/music.gd`, autoload **`Music`** (`project.godot`). Two
`AudioStreamPlayer`s crossfade on the `Music` bus (-6 dB, created on boot).
`Music.play("x")` is idempotent, so callers may ask every frame.

- `scripts/ui/main_menu.gd::_ready` → `title`
- `scripts/ui/shop_screen.gd::open` → `shop` (0.8 s fade)
- `scripts/game.gd::_update_music`, every `MUSIC_CHECK_SECONDS` (1 s) →
  boss / castle inside the dungeon, cemetery by biome, night or day outside.
  The shop closing needs no call: the next tick restores the world theme.

## Loops

`make_loops.py` cuts at a whole number of bars, blends the 2 s after the cut
into the head (equal weight) so the wrap is continuous, then peaks at -1 dBFS
and encodes with ffmpeg (`libvorbis q5`). `libsndfile`'s Vorbis writer crashes
on multi-minute buffers on Windows, hence ffmpeg.

Regenerate: start `uv run acestep-api` then
`uv run python ost_gen.py --only title --takes 2` and
`uv run python make_loops.py title=1`. Copy the OGGs over `assets/audio/music/`
and let Godot reimport.

## Missing

No SFX, no volume sliders (pause/settings) and no stingers. Hurt/death/pickup
sounds and splitting Music/SFX volume remain open (T-0158).
