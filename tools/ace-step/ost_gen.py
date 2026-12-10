"""Generate the OffBeaten Path OST with the local ACE-Step 1.5 API.

Usage:
    uv run python ost_gen.py                     # every track, 1 take
    uv run python ost_gen.py --only boss --takes 2

Files land in ost_out/ as wav. The API must be running on :8001 with the SFT
model (ACESTEP_CONFIG_PATH=acestep-v15-sft). Turbo needs 8 steps; SFT is a
normal diffusion model: 32+ steps is where it stops sounding cheap. This pass
regenerates the whole OST at 64 steps and 4 minute takes: the game asks for
loops of at least three minutes, and every caption now describes the arc of
those four minutes (intro, development, thin middle, return) instead of a
single mood, so a long loop does not flatten into a wall of sound.

The red forest is the exception to the day-theme rule: its old ambient bed was
scrapped for a melodic ember-folk identity, day and night sharing one motif.
"""

from __future__ import annotations

import argparse
import json
import time
from pathlib import Path

import requests

BASE = "http://127.0.0.1:8001"
OUT = Path(__file__).parent / "ost_out"
MODEL = "acestep-v15-sft"
STEPS = 64
SHIFT = 3.0

# The "warm analog" tail of the first passes was inviting tape hiss, vinyl
# crackle and room noise into the takes: that is the "old radio" complaint.
# The tail is now clean, wide and high fidelity, and the chain in make_loops
# denoises as well. The pixel art does not mean a retro soundtrack.
PRODUCTION = (
    "high fidelity studio production, wide stereo image, deep controlled low "
    "end, crisp transients, natural room reverb, no lo-fi, no retro chiptune, "
    "no tape hiss, no crackle, instrumental"
)

# Every take is four minutes; make_loops trims it to a whole number of bars,
# so the shortest track still loops over 3:30. Function names stay as they
# are: the game asks for these groups by name.
LENGTH = 240

TRACKS = {
    # name: (caption, bpm, key, duration)
    "title": (
        "cinematic dark fantasy main theme, solo sustained cello opens alone, "
        "deep stone-hall organ pad and distant wordless choir join, a single "
        "glass bell motif, slow low timpani roll, a muted fiddle answers the "
        "cello in the second phrase, the full ensemble swells at the halfway "
        "point and falls back to the lone cello, mournful, grand, wide spaces",
        78, "D minor", LENGTH,
    ),
    # Day themes are background music: sustained beds, no lead melody and low
    # dynamics, so they sit under the game instead of competing with it (T-0160).
    # The forest is the one exception (see below).
    # The meadow used to be bright pastoral music with harp and flute; it was
    # too cheerful and too "listen to me" for an action roguelike. It is now a
    # restrained minor bed with a quiet pulse, no melody and no bright timbres.
    "meadow_day": (
        "restrained action roguelike underscore, low sustained string pad in "
        "D minor, soft muted low pulse on the beat, sparse dark plucked notes "
        "far back, no melody, no bright instruments, no bells, low "
        "dynamics, steady and a little tense, clean dry mix, sits under the "
        "game without asking for attention, no wind instruments",
        88, "D minor", LENGTH,
    ),
    "meadow_night": (
        "sparse nocturnal fantasy underscore in A minor, deep viola and "
        "contrabass drone, felt piano fragments far back, low harp harmonics, "
        "distant owl-like cello harmonics, soft slow heartbeat pulse, cold and "
        "restrained, no melody, very low dynamics",
        72, "A minor", LENGTH,
    ),
    # Red Forest, rebuilt from scratch: not a drone bed any more. Ember folk,
    # a real motif on a muted fiddle over plucked strings in 6/8, a limping
    # frame drum and a low bowed drone. Day and night share the motif, so the
    # biome has one identity heard two ways. No flutes anywhere in this OST;
    # the lead is a bowed fiddle, never a wind instrument.
    "forest_day": (
        "ember folk in 6/8, plucked mandolin and charango ostinato chasing each "
        "other, a muted fiddle bows a short five-note motif that comes back "
        "transposed, low bowed cello drone underneath, limping frame drum with "
        "a soft offbeat, ember crackle and distant crow texture, red canopy and "
        "long shadows, the motif opens alone on the fiddle, develops with the "
        "full group, thins to plucked strings and embers, returns full and warm",
        88, "D dorian", LENGTH,
    ),
    "forest_night": (
        "ember folk at a funeral pace, the same five-note motif low and slow on "
        "a muted fiddle with heavy vibrato, sparse muted plucked strings, bowed "
        "cello drone, a single deep frame drum on the bar line, distant wolf "
        "harmonics and crackling embers, dark and patient, the motif drifts in "
        "and out of the drone, never rushed",
        66, "D minor", LENGTH,
    ),
    # The cemetery is not made of bones: it is made of souls. Wordless voices
    # hum a short motif, warm and singable, never wailing or harsh.
    "cemetery_day": (
        "gentle gothic fantasy underscore, wordless souls humming a soft "
        "four-note motif in warm harmony, low choir pad, deep cello drone, "
        "distant ghostly bell, slow harp harmonics, foggy still air, mournful "
        "but pleasant and singable, low dynamics, the souls open alone and the "
        "choir answers them",
        60, "D minor", LENGTH,
    ),
    "cemetery_night": (
        "haunted cemetery at night, distant souls singing a slow wordless motif "
        "in harmony, breath-like choir pads, low cello and contrabass drone, "
        "one far ghost bell, whispering air, eerie but warm and singable, very "
        "low dynamics, the motif drifts in and out of the fog",
        60, "D minor", LENGTH,
    ),
    # Bone in the dunes: sun-bleached remains turned into dry tuned percussion,
    # over glass harmonica shimmer and sand.
    "desert_day": (
        "sun-bleached fantasy desert bed, hollow bone mallets and a rib marimba "
        "in the dry sand, sand shakers, bowed glass harmonica shimmer, dry "
        "modal plucked lute, sparse frame drum, deep warm drone, empty dunes "
        "and heat haze, no lead melody, low dynamics, the bones open alone and "
        "the glass answers",
        72, "D minor", LENGTH,
    ),
    "desert_night": (
        "night desert fantasy, slow hollow bone mallets on bleached limbs, "
        "sparse clay drums, bowed glass harmonica and bowed psaltery, deep warm "
        "drone, distant dune wind, lonely and calm, a single slow psaltery "
        "phrase returns twice, no melody elsewhere",
        72, "D minor", LENGTH,
    ),
    # Ice instead of wind: glass bells, icicle chimes and groaning ice are the
    # timbres of the snowfield.
    "snow_day": (
        "frozen fantasy landscape bed, glass bells and icicle chimes, bowed "
        "glass harmonica, sparse felt piano notes falling like snow, brittle "
        "celesta, deep ice-crack thumps far below, airy wordless choir pad, "
        "cold shimmering air, no lead melody, low dynamics, the ice cracks "
        "open at the middle and freezes again",
        68, "F major", LENGTH,
    ),
    "snow_night": (
        "inside an ice cave at night, deep groaning ice drone, far glass bells "
        "and icicle chimes, sparse celesta, creaking frost, low wordless "
        "choir, calm and lonely, a thin glass shimmer that comes and goes",
        66, "A minor", LENGTH,
    ),
    "castle": (
        "stone castle hall, low cathedral organ pedal and low brass swells, distant "
        "chained gate and slow timpani, long stone reverb, wordless choir, "
        "solemn and patient, the organ opens up midway and the timpani answers "
        "under it, no melody",
        72, "A minor", LENGTH,
    ),
    # Boss themes are the one place with a drive, but a fight lasts minutes:
    # mid-tempo grooves with rests and a mid-track breakdown read better than a
    # wall of taiko, which at 138 BPM flattened into a single energy level
    # (T-0162). Rhythm carries the tension, the arrangement does the dynamics.
    "boss": (
        "dark fantasy boss battle, driving low string ostinato, ritual war "
        "drums and low toms with syncopated accents and clear rests, brass "
        "stabs, dissonant wordless choir, distorted low synth pulse underneath, "
        "short three-note string hook, starts from a lone drum, builds to a "
        "full groove, drops to a low drone and returns heavier, dynamic "
        "contrast, heavy but patient, no long lead melody",
        112, "D minor", LENGTH,
    ),
    # Wizard of the Rot: same fight, rotten body. Sour and wet instead of
    # heroic, and a touch slower (heavier), so the two wizard themes never get
    # confused in a castle.
    "boss_poison": (
        "rotten ritual battle, slow half-time hand drums and wet low toms on "
        "the main beats with short pickups, whole bars of empty rest between "
        "phrases, sour detuned glass bells and muted brass clusters, bubbling "
        "low synth drone, low cello ostinato, thins to drone and bubbles "
        "mid-track then lurches back heavier, dynamic contrast, patient and "
        "sinister, no long lead melody",
        108, "G minor", LENGTH,
    ),
    "shop": (
        "enchanter's shop loop, music box melody with a small glass bell "
        "answer, plucked lute and mandolin comping, soft upright bass, light "
        "brass chime, hand percussion, warm but restrained, the music box "
        "hands the melody to a muted fiddle for one turn and takes it back",
        96, "F major", LENGTH,
    ),
}


def submit(caption: str, bpm: int, key: str, duration: int) -> str:
    payload = {
        "prompt": caption,
        "lyrics": "[Instrumental]",
        "thinking": False,
        "model": MODEL,
        "bpm": bpm,
        "key_scale": key,
        "time_signature": "4/4",
        "audio_duration": duration,
        "audio_format": "wav",
        "inference_steps": STEPS,
        "guidance_scale": 7.0,
        "shift": SHIFT,
        "batch_size": 1,
        "use_random_seed": True,
    }
    r = requests.post(f"{BASE}/release_task", json=payload, timeout=60)
    r.raise_for_status()
    body = r.json()
    task_id = body["data"]["task_id"]
    print(f"  task {task_id} queued (position {body['data'].get('queue_position')})")
    return task_id


def wait(task_id: str, poll: float = 5.0) -> dict:
    while True:
        r = requests.post(
            f"{BASE}/query_result",
            json={"task_id_list": [task_id]},
            timeout=60,
        )
        r.raise_for_status()
        item = r.json()["data"][0]
        status = item.get("status", 0)
        if status == 1:
            rows = json.loads(item.get("result") or "[]")
            return rows[0] if rows else {}
        if status == 2:
            raise RuntimeError(f"task {task_id} failed: {item}")
        time.sleep(poll)


def download(url: str, target: Path) -> None:
    full = url if url.startswith("http") else BASE + url
    with requests.get(full, stream=True, timeout=300) as r:
        r.raise_for_status()
        target.parent.mkdir(parents=True, exist_ok=True)
        with target.open("wb") as fh:
            for chunk in r.iter_content(1 << 20):
                fh.write(chunk)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="", help="comma separated track names")
    ap.add_argument("--takes", type=int, default=1)
    args = ap.parse_args()

    names = [n.strip() for n in args.only.split(",") if n.strip()] or list(TRACKS)
    OUT.mkdir(exist_ok=True)
    for name in names:
        if name not in TRACKS:
            raise SystemExit(f"unknown track {name!r}")
        caption, bpm, key, duration = TRACKS[name]
        print(f"{name} ({bpm} bpm, {key}, {duration}s)")
        for take in range(1, args.takes + 1):
            started = time.time()
            task_id = submit(caption + ", " + PRODUCTION, bpm, key, duration)
            meta = wait(task_id)
            file_url = meta.get("file")
            if not file_url:
                raise RuntimeError(f"{name} take {take}: no file in {meta}")
            target = OUT / f"{name}_t{take}.wav"
            download(file_url, target)
            real = meta.get("metas", {})
            print(
                f"  saved {target.name}  ({target.stat().st_size / 1e6:.1f} MB)"
                f"  bpm={real.get('bpm')} key={real.get('keyscale')}"
                f"  dur={real.get('duration')}  {time.time() - started:.0f}s"
            )


if __name__ == "__main__":
    main()
