# OST prompts (ACE-Step) — 2026-12-10

Exact captions behind `assets/audio/music/*.ogg`, archived so any theme can be
rebuilt. The generator lives outside the repo (ACE-Step checkout) and posts to
the local API on `:8001`.

- Model `acestep-v15-sft`, 64 steps, shift 3.0, guidance 7.0, 240 s takes,
  lyrics `[Instrumental]`.
- Both takes of a theme use the **same caption**: `_2` is a second sample, not
  a different brief. `meadow_day_2` is the second draw of the `meadow_day`
  caption below (the one Ruben liked as reference).
- No wind instruments anywhere: the old leads became fiddle, cello, glass,
  bone, organ and choir.
- Blacklist for future edits: flute, woodwind, clarinet, oboe, recorder, pipe,
  whistle.

## Production tail (appended to every caption)

> high fidelity studio production, wide stereo image, deep controlled low end, crisp transients, natural room reverb, no lo-fi, no retro chiptune, no tape hiss, no crackle, instrumental

## Captions

| Theme | BPM | Key | Caption |
|---|---|---|---|
| `title` | 78 | D minor | cinematic dark fantasy main theme, solo sustained cello opens alone, deep stone-hall organ pad and distant wordless choir join, a single glass bell motif, slow low timpani roll, a muted fiddle answers the cello in the second phrase, the full ensemble swells at the halfway point and falls back to the lone cello, mournful, grand, wide spaces |
| `meadow_day` | 88 | D minor | restrained action roguelike underscore, low sustained string pad in D minor, soft muted low pulse on the beat, sparse dark plucked notes far back, no melody, no bright instruments, no bells, low dynamics, steady and a little tense, clean dry mix, sits under the game without asking for attention, no wind instruments |
| `meadow_night` | 72 | A minor | sparse nocturnal fantasy underscore in A minor, deep viola and contrabass drone, felt piano fragments far back, low harp harmonics, distant owl-like cello harmonics, soft slow heartbeat pulse, cold and restrained, no melody, very low dynamics |
| `forest_day` | 88 | D dorian | ember folk in 6/8, plucked mandolin and charango ostinato chasing each other, a muted fiddle bows a short five-note motif that comes back transposed, low bowed cello drone underneath, limping frame drum with a soft offbeat, ember crackle and distant crow texture, red canopy and long shadows, the motif opens alone on the fiddle, develops with the full group, thins to plucked strings and embers, returns full and warm |
| `forest_night` | 66 | D minor | ember folk at a funeral pace, the same five-note motif low and slow on a muted fiddle with heavy vibrato, sparse muted plucked strings, bowed cello drone, a single deep frame drum on the bar line, distant wolf harmonics and crackling embers, dark and patient, the motif drifts in and out of the drone, never rushed |
| `cemetery_day` | 60 | D minor | gentle gothic fantasy underscore, wordless souls humming a soft four-note motif in warm harmony, low choir pad, deep cello drone, distant ghostly bell, slow harp harmonics, foggy still air, mournful but pleasant and singable, low dynamics, the souls open alone and the choir answers them |
| `cemetery_night` | 60 | D minor | haunted cemetery at night, distant souls singing a slow wordless motif in harmony, breath-like choir pads, low cello and contrabass drone, one far ghost bell, whispering air, eerie but warm and singable, very low dynamics, the motif drifts in and out of the fog |
| `desert_day` | 72 | D minor | sun-bleached fantasy desert bed, hollow bone mallets and a rib marimba in the dry sand, sand shakers, bowed glass harmonica shimmer, dry modal plucked lute, sparse frame drum, deep warm drone, empty dunes and heat haze, no lead melody, low dynamics, the bones open alone and the glass answers |
| `desert_night` | 72 | D minor | night desert fantasy, slow hollow bone mallets on bleached limbs, sparse clay drums, bowed glass harmonica and bowed psaltery, deep warm drone, distant dune wind, lonely and calm, a single slow psaltery phrase returns twice, no melody elsewhere |
| `snow_day` | 68 | F major | frozen fantasy landscape bed, glass bells and icicle chimes, bowed glass harmonica, sparse felt piano notes falling like snow, brittle celesta, deep ice-crack thumps far below, airy wordless choir pad, cold shimmering air, no lead melody, low dynamics, the ice cracks open at the middle and freezes again |
| `snow_night` | 66 | A minor | inside an ice cave at night, deep groaning ice drone, far glass bells and icicle chimes, sparse celesta, creaking frost, low wordless choir, calm and lonely, a thin glass shimmer that comes and goes |
| `castle` | 72 | A minor | stone castle hall, low cathedral organ pedal and low brass swells, distant chained gate and slow timpani, long stone reverb, wordless choir, solemn and patient, the organ opens up midway and the timpani answers under it, no melody |
| `boss` | 112 | D minor | dark fantasy boss battle, driving low string ostinato, ritual war drums and low toms with syncopated accents and clear rests, brass stabs, dissonant wordless choir, distorted low synth pulse underneath, short three-note string hook, starts from a lone drum, builds to a full groove, drops to a low drone and returns heavier, dynamic contrast, heavy but patient, no long lead melody |
| `boss_poison` | 108 | G minor | rotten ritual battle, slow half-time hand drums and wet low toms on the main beats with short pickups, whole bars of empty rest between phrases, sour detuned glass bells and muted brass clusters, bubbling low synth drone, low cello ostinato, thins to drone and bubbles mid-track then lurches back heavier, dynamic contrast, patient and sinister, no long lead melody |
| `shop` | 96 | F major | enchanter's shop loop, music box melody with a small glass bell answer, plucked lute and mandolin comping, soft upright bass, light brass chime, hand percussion, warm but restrained, the music box hands the melody to a muted fiddle for one turn and takes it back |
