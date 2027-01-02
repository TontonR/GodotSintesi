# Boss FX visual audit — void & fire (2027-01-02, T-0216 / T-0217)

Reference: ice / electric / poison bosses were used as the quality bar. Frames
were captured in-engine with `tools/boss_shot.gd` (Godot 4.7.2, windowed,
1920×1080, frozen player/boss, direct attack calls), then downscaled to
960×540 for these docs. Benchmark frames are included for comparison.

| File | What it shows |
|---|---|
| `benchmark_snow_nova.png` | Ice nova: ring, shards, charge — bar for telegraphed AoE |
| `benchmark_electric_strike.png` | Storm strike: ceiling, bolt, impact — bar for smites |
| `benchmark_meadow_puddle.png` | Poison puddle: seal + cloud/ground read |
| `desert_before_*.png` | Fire before: tiny wave without telegraph, invisible pillar runes, floating puddle |
| `desert_after_*.png` | Fire after: recipe-fire lane + thin rune, moving recipe fire wall, pillar seals + tall columns anchored to the floor, floor puddle, burning player (`desert_after_burn.png`, T-0225) |
| `cemetery_before_holy_*.png` | Void before: barely visible telegraph, flat translucent rectangles |
| `cemetery_after_holy_*.png` | Void after: full seal + guide column, dithered pixel beam with ring/sparks |

Full findings and changes are in `docs/boss-fx-audit.md`.
