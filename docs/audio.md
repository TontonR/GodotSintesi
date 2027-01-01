# Audio / music — 2026-12-10

Instrumental loops generated locally with **ACE-Step 1.5** (`acestep-v15-sft`;
64 steps for the current pass; RTX 4060, no LM). The two scripts are in
`tools/ace-step/`: `ost_gen.py` submits the captions and `make_loops.py` cuts the
loops. They run **inside an ACE-Step checkout**, which is not kept on the
machine: the 29 GB one used in December 2026 was deleted on 2026-12-11 to
recover disk (T-0167). To rebuild it, clone
`https://github.com/ACE-Step/ACE-Step-1.5`, copy `tools/ace-step/*.py` next to
`cli.py` and let the first run download the weights again (~14 GB). The captions
survive in `docs/ost-prompts.md`, so no track depends on the checkout.

## Direction

Open-world **day themes are background music**: sustained beds, drones and
textures, no lead melody and low dynamics, so exploration comes first (T-0160).
`make_loops.py` also trims them 3 dB below the rest. Night themes keep their
sparse, melodic character: that contrast is what makes the day/night switch
read. Boss themes are the one place with a drive, and each wizard variant gets
its own (T-0162). A fight lasts minutes, so the boss brief is groove over
wall: mid-tempo (108-112 BPM) syncopated taiko/tom patterns with rests, a
short string motif instead of a lead, and an arrangement that enters from a
single pulse, breaks down to a drone mid-track and returns heavier. That is
what keeps the pulse without flattening into one energy level.

**The whole OST was re-cut on 2026-12-10 for timbre, not only length.** No wind
instruments anywhere: the old leads became fiddle, cello, glass, bone, organ and
choir. The captions ask for high-fidelity production (wide stereo, crisp
transients, no lo-fi, no retro chiptune), because pixel art does not imply a
retro soundtrack. Each biome has a fantasy source instead of a generic pad:
cemetery **souls** humming a four-note motif, desert **bones** turned into dry
tuned percussion, snow **ice** and icicle chimes, castle organ and brass. The
exact captions live in `docs/ost-prompts.md`.

**The meadow is not pastoral any more (2026-12-10).** The old brief (warm
strings, harp arpeggios, a wind lead, G major) came out too cheerful and too
attention-seeking for an action roguelike. It is now a restrained **D minor** bed
at 88 BPM: low string pad, a soft muted pulse on the beat and sparse dark plucks
far back, no melody and no bright timbres; the night is a deeper A minor at 72
with felt-piano fragments and a slow heartbeat.

**Red Forest is the exception to the day rule.** Its old ambient bed was
scrapped: day and night now share one **ember-folk** identity — a five-note
motif on a muted **fiddle** over plucked mandolin/charango in 6/8, a limping
frame drum and a low bowed drone (88 BPM, D dorian by day; 66 BPM, D minor at
night with the motif low and slow). The biome has a melody to recognise instead of
another texture, and the two versions are the same tune heard two ways.

Every theme was regenerated on 2026-12-10 for **length**: takes are 240 s and
the loops land at ~3:55, so a biome visit or a shop stop does not hear the same
phrase twice. On the same day the whole set was re-cut through the cleaned
chain below (denoise plus static gain): the hiss and the pumping are gone. Each caption describes the arc of those four minutes (intro,
development, a thinner middle, return) instead of a single mood, which is what
stops a long loop from flattening.

## Files

`assets/audio/music/*.ogg` (48 kHz stereo Vorbis, import with `loop=true`).
The first take is `<group>.ogg`, the second `<group>_2.ogg`: the two takes
the generator always makes are the two variants the game rotates between.

| Group | When | BPM |
|---|---|---|
| `title` | main menu | 78 |
| `meadow_day` / `_night` | Meadow | 88 / 72 |
| `forest_day` / `_night` | Red Forest | 88 / 66 |
| `cemetery_day` / `_night` | Cemetery | 60 / 60 |
| `desert_day` / `_night` | Desert | 72 / 72 |
| `snow_day` / `_night` | Snow | 68 / 66 |
| `castle` | dungeon floors | 72 |
| `boss` | purple Bad Faith Wizard | 112 |
| `boss_poison` | Wizard of the Rot (meadow castle) | 108 |
| `shop` | merchant window | 96 |

Each biome gets day and night because the cycle is 5 min day / 3 min night;
one theme per biome changed too rarely to feel intentional. The two boss
groups keep their two takes as well, rotated across fights.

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
The `SFX` bus now also carries sound effects and ambience (see `docs/sfx.md`).

## Loops

`make_loops.py` cuts at a whole number of bars, blends the 3 s after the cut
into the head (equal weight) so the wrap is continuous, and encodes with ffmpeg
(`libvorbis q7`). The chain targets the "old radio" complaint of 2026-12-10:
`afftdn` denoise (12 dB, floor -42), 30 Hz highpass and a -1.2 dB cut at 320 Hz,
then a **static gain** to -16 LUFS (day themes 3 dB lower), capped by the true
peak at -1.5. The old single-pass `loudnorm` was dynamic and pushed the noise
floor ~5 dB up in every quiet passage, which is most of what sounded dirty; a
fixed gain cannot breathe. Measured on the meadow take: noise above 10 kHz in
the quiet frames drops ~10 dB, and the quiet-frame level stops rising.
`libsndfile`'s Vorbis writer crashes on multi-minute buffers on Windows, hence
ffmpeg.

Why SFT and not turbo: turbo (8 steps) was the one that sounded harsh and
tiring; SFT at 64 steps takes ~100 s per 240 s take on the 4060, and the loops
come out ~3:55 long, so a fight does not hear the same phrase twice.
Regenerate with `uv run acestep-api` (with `ACESTEP_CONFIG_PATH=acestep-v15-sft`),
then `uv run python ost_gen.py --takes 2` and `make_loops.py <group>=1 <group>=2`,
both run from `tools/ace-step/` (takes land in `ost_out/`, loops in `loops/`,
next to the scripts).

## Missing

SFX and ambience exist (T-0215, `docs/sfx.md`). No stingers, no ducking. No
storm-boss theme until T-0161 has a scene.
