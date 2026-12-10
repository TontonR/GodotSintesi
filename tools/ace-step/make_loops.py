"""Turn the chosen ACE-Step takes into bar-aligned, crossfaded OGG loops.

Usage:
    uv run python make_loops.py <track>=<take> [...]
Example:
    uv run python make_loops.py boss=1 boss=2 meadow_day=1

Take 1 is saved as `<track>.ogg` and take 2 as `<track>_2.ogg`, so the two
takes become the two variants the game rotates between.

The chain is aimed at the "old radio" complaint (2026-12-10):

  * `afftdn` (12 dB, floor -42) removes the hiss and room noise the model
    leaves in quiet passages; the measurement showed ~10 dB less energy above
    10 kHz without touching the body of the mix.
  * a 30 Hz highpass and a -1.2 dB cut at 320 Hz clear rumble and mud.
  * loudness is a **static gain**, measured with loudnorm and then applied with
    `volume`. The previous single-pass `loudnorm` was dynamic: it pushed the
    noise floor ~5 dB up during quiet passages, which is most of the "radio"
    feel. A fixed gain cannot breathe.
  * the encode is Vorbis q7 (q6 was smearing the top end of dense takes).
"""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

import imageio_ffmpeg
import numpy as np
import soundfile as sf

SRC = Path(__file__).parent / "ost_out"
OUT = Path(__file__).parent / "loops"
FADE = 3.0  # seconds blended at the seam
# Cleanup applied to every loop, before any gain.
DENOISE = (
    "afftdn=nr=12:nf=-42,"
    "highpass=f=30,"
    "equalizer=f=320:width_type=o:width=1.2:g=-1.2"
)
TARGET_LUFS = -16.0
TRUE_PEAK = -1.5
# The day themes sit 3 dB below the rest, so exploration never competes with them.
DAY_TRIM = -3.0

BPM = {
    "title": 78,
    "meadow_day": 88,
    "meadow_night": 72,
    "forest_day": 88,
    "forest_night": 66,
    "cemetery_day": 60,
    "cemetery_night": 60,
    "desert_day": 72,
    "desert_night": 72,
    "snow_day": 68,
    "snow_night": 66,
    "castle": 72,
    "boss": 112,
    "boss_poison": 108,
    "shop": 96,
}


def loop_audio(data: np.ndarray, bpm: int) -> np.ndarray:
    duration = len(data) / 48000.0
    bar = 4 * 60.0 / bpm
    fade = FADE if duration > 30 else 0.5
    usable = duration - fade
    bars = max(1, int(usable // bar))
    length = bars * bar
    start = int(length * 48000)
    fade_n = int(fade * 48000)
    out = data[:start].copy()
    # Equal-weight blend: the head continues the material after the loop end,
    # so wrapping from the last sample to the first is continuous.
    ramp = np.linspace(0.0, 1.0, fade_n, dtype=np.float32)[:, None]
    out[:fade_n] = out[:fade_n] * ramp + data[start : start + fade_n] * (1.0 - ramp)
    return out


def ffmpeg() -> str:
    return imageio_ffmpeg.get_ffmpeg_exe()


def measure_gain(path: Path) -> float:
    """Static gain to TARGET_LUFS, capped by the true peak. No dynamics."""
    proc = subprocess.run(
        [
            ffmpeg(), "-hide_banner", "-nostats", "-i", str(path),
            "-af", f"{DENOISE},loudnorm=I={TARGET_LUFS}:TP={TRUE_PEAK}:LRA=11:print_format=json",
            "-f", "null", "-",
        ],
        capture_output=True, text=True,
    )
    text = proc.stderr
    try:
        data = json.loads(text[text.rfind("{") : text.rfind("}") + 1])
        measured = float(data["input_i"])
        peak = float(data["input_tp"])
    except (ValueError, KeyError, json.JSONDecodeError):
        return 0.0
    if not np.isfinite(measured) or measured <= -70.0:
        return 0.0
    gain = TARGET_LUFS - measured
    if np.isfinite(peak):
        gain = min(gain, TRUE_PEAK - peak)
    return gain


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    OUT.mkdir(exist_ok=True)
    for pair in sys.argv[1:]:
        name, take = pair.split("=")
        bpm = BPM[name]
        data, sr = sf.read(SRC / f"{name}_t{take}.wav", dtype="float32")
        if sr != 48000:
            raise SystemExit(f"{name}: expected 48000 Hz, got {sr}")
        looped = loop_audio(data, bpm)
        suffix = "" if take == "1" else "_" + take
        target = OUT / f"{name}{suffix}.ogg"
        # libsndfile's Vorbis writer overflows on multi-minute buffers, so the
        # loop goes out as WAV and ffmpeg does the encoding.
        tmp = OUT / f"{name}{suffix}.wav"
        sf.write(tmp, looped, sr, subtype="PCM_24")
        gain = measure_gain(tmp) + (DAY_TRIM if name.endswith("_day") else 0.0)
        subprocess.run(
            [
                ffmpeg(), "-y", "-hide_banner", "-loglevel", "error",
                "-i", str(tmp), "-af", f"{DENOISE},volume={gain:.2f}dB",
                "-c:a", "libvorbis", "-q:a", "7", str(target),
            ],
            check=True,
        )
        tmp.unlink()
        peak = np.abs(looped).max()
        print(
            f"{name}: take {take} -> {target.name} "
            f"{len(looped) / sr:.2f}s, gain {gain:+.1f} dB, peak {peak:.2f}, "
            f"{target.stat().st_size / 1e6:.2f} MB"
        )


if __name__ == "__main__":
    main()
