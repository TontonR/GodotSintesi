# Audio / music — 2026-12-10

Instrumental loops generated locally with **ACE-Step 1.5** (`acestep-v15-sft`,
32 steps, RTX 4060, no LM). The generator lives **outside the repo**:
`C:\Users\Usuario\Documents\programacion\personal\ACE-Step-1.5`
(`ost_gen.py` submits the prompts, `make_loops.py` cuts the loops).

## Files

`assets/audio/music/*.ogg` (48 kHz stereo Vorbis, import with `loop=true`).
The first take is `<group>.ogg`, the second `<group>_2.ogg`: the two takes
the generator always makes are the two variants the game rotates between.

| Group | When | BPM |
|---|---|---|
| `title` | main menu | 78 |
| `meadow_day` / `_night` | Meadow | 84 / 70 |
| `forest_day` / `_night` | Red Forest | 88 / 74 |
| `cemetery_day` / `_night` | Cemetery | 64 / 60 |
| `desert_day` / `_night` | Desert | 88 / 72 |
| `snow_day` / `_night` | Snow | 80 / 66 |
| `castle` | dungeon floors | 72 |
| `boss` | arena floor while the boss lives | 138 |
| `shop` | merchant window | 96 |

Each biome gets day and night because the cycle is 5 min day / 3 min night;
one theme per biome changed too rarely to feel intentional.

## Music manager

`scripts/audio/music.gd`, autoload **`Music`** (`project.godot`). Two
`AudioStreamPlayer`s crossfade on the `Music` bus; `Music.play("group")` is
idempotent, so callers may ask every frame. A group with two variants never
repeats the same one back to back.

Callers: `main_menu.gd::_ready` → `title`; `shop_screen.gd::open` → `shop`
(0.8 s); `game.gd::_update_music`, every second, → `boss` / `castle` inside the
dungeon and `<biome>_<day|night>` outside. The shop closing needs no call: the
next tick restores the world theme.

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

No SFX, no stingers, no ducking, no per-biome variants beyond the two takes.
