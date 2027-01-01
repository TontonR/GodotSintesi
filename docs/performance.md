# Performance — FX budgets, redraw throttles and the all-items stress test
_2027-01-01 · branch `fix/perf-fx` (T-0218)_

## What it does and where it lives
- `scripts/fx.gd` keeps live-node budgets scaled by `GameSettings.particle_scale()` (low quality halves them): `MAX_BLOOD_SPRAYS` 14, `MAX_POISON_FX` 8, `MAX_NUMBER_LABELS` 48, `MAX_BURST_NODES` 120. Over budget, new hit/death sprays, poison pools/clouds, damage labels or `CPUParticles2D` bursts are skipped; damage, hitboxes, drops, statuses and sounds still run.
- `SpriteFusionBlood`: 30 fps canvas rebuild while drops/strands/mist move, 10 fps once only drying stains remain (simulation still advances every frame).
- `PoisonFan`, `PoisonAura`, `SpriteFusionPoison`, `SpriteFusionEmbers`, `PickupSparkles` and `StormCharge`: canvas/redraw cadence limited to 30 fps (crackle lightning to 15 fps, matching its arc regeneration).
- Poison auras capped at 24 high / 12 low (`EnemyBase._start_poison_fx`; the player aura is never capped); storm crackles capped at 24 nodes (`lightning_fx`), chain impact stars capped at 6 per chain and 24 live lightning nodes.
- `SpriteFusionRain`: rain density cached per 16 px column and cleared with the ground cache every 0.1 s, removing hundreds of biome-blend queries per frame per drop/mist column.

## Stress test (reproducible)
1. Start **New Game** with seed `12345`.
2. Enable **Settings → Debug tools**; toggle immortality (`KP5`).
3. Open the item picker (`KP .`) and give every consumable and passive (all items).
4. Use the **Teleport** item twice (500 m each) or repeated `KP6` quick travel to reach a mature zone (~160 enemies/chunk at the ×10 ramp cap); note the debug overlay `pos`, `chunk` and `diff`.
5. Repeatedly attack (left click) through the crowd and watch the `DebugHint` FPS counter / Godot profiler for at least 30 s; repeat in High and Low graphics quality.

## Expected result and limits
- The stress test targets the per-hit/per-poison/per-lightning script and canvas work; normal fights keep their effect counts, while huge swarms stay bounded by the budgets above.
- **Measurement pending:** no Godot binary was available in the agent environment, so before/after FPS or ms/frame could not be recorded; numbers and visual acceptance are pending F5 in Godot 4.7 (High and Low quality).
