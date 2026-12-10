# Audio / music — 2026-12-10

Instrumental loops generated locally with **ACE-Step 1.5** (`acestep-v15-sft`,
32 steps, RTX 4060, no LM). The generator lives **outside the repo**:
`C:\Users\Usuario\Documents\programacion\personal\ACE-Step-1.5`
(`ost_gen.py` submits the prompts, `make_loops.py` cuts the loops).

## Direction

Open-world **day themes are background music**: sustained beds, drones and
textures, no lead melody and low dynamics, so exploration comes first (T-0160).
`make_loops.py` also trims them 3 dB below the rest. Night themes keep their
sparse, melodic character: that contrast is what makes the day/night switch
read. Boss themes are the one place with a drive, and each wizard variant gets
its own (T-0162).

## Files

`assets/audio/music/*.ogg` (48 kHz stereo Vorbis, import with `loop=true`).
The first take is `<group>.ogg`, the second `<group>_2.ogg`: the two takes
the generator always makes are the two variants the game rotates between.

| Group | When | BPM |
|---|---|---|
| `title` | main menu | 78 |
| `meadow_day` / `_night` | Meadow | 76 / 70 |
| `forest_day` / `_night` | Red Forest | 76 / 74 |
| `cemetery_day` / `_night` | Cemetery | 60 / 60 |
| `desert_day` / `_night` | Desert | 72 / 72 |
| `snow_day` / `_night` | Snow | 68 / 66 |
| `castle` | dungeon floors | 72 |
| `boss` | purple Bad Faith Wizard | 138 |
| `boss_poison` | Wizard of the Rot (meadow castle) | 132 |
| `shop` | merchant window | 96 |

Each biome gets day and night because the cycle is 5 min day / 3 min night;
one theme per biome changed too rarely to feel intentional.

## Music manager

`scripts/audio/music.gd`, autoload **`Music`** (`project.godot`). Two
`AudioStreamPlayer`s crossfade on the `Music` bus; `Music.play("group")` is
idempotent, so callers may ask every frame. A group with two variants never
repeats the same one back to back.

Callers: `main_menu.gd::_ready` → `title`; `shop_screen.gd::open` → `shop`
(0.8 s); `game.gd::_update_music`, every second, → the live boss's
`music_theme` (or `castle` when no boss stands) inside the dungeon and
`<biome>_<day|night>` outside. The shop closing needs no call: the next tick
restores the world theme.

Boss variants declare their own theme: `bad_faith_wizard.music_theme` is
`"boss"` and `poison_wizard._init` sets `"boss_poison"`. `game.gd` reads it from
the boss node, so a new variant only needs its scene, its group in
`Music.GROUPS` and one line in its `_init`. The storm wizard (T-0161) still has
no scene; its theme is not generated yet.

## Volumes

`GameSettings` owns the `Music` and `SFX` buses and their saved volumes
(`[audio] music / sfx` in `user://settings.cfg`, 0..1, default 0.7 / 0.8). The
Settings panel (Gameplay column) has a slider per bus; changes apply live.
There are still no SFX, so the `SFX` slider is a placeholder.

## Loops

`make_loops.py` cuts at a whole number of bars, blends the 2 s after the cut
into the head (equal weight) so the wrap is continuous, peaks at -1 dBFS and
encodes with ffmpeg (`libvorbis q5`). `libsndfile`'s Vorbis writer crashes on
multi-minute buffers on Windows, hence ffmpeg. Chain: `highpass=f=30,
treble=g=-1.5:f=6000, lowpass=f=13000` — gentle on purpose.

Why SFT and not turbo: turbo (8 steps) was the one that sounded harsh and
tiring; SFT at 32 steps is 20 s per 90 s track on the 4060. Regenerate with
`uv run acestep-api` (with `ACESTEP_CONFIG_PATH=acestep-v15-sft`), then
`uv run python ost_gen.py --takes 2` and `make_loops.py <group>=1 <group>=2`.

## Missing

No SFX, no stingers, no ducking. No storm-boss theme until T-0161 has a scene.
