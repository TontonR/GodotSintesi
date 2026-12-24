# Passives — `PlayerPassives` and catalog

_2026-10-20 · 2026-11-03 · 2026-11-09 · 2026-11-12 · 2026-11-19 · 2026-12-04 · 2026-12-18_

## What it does and where it lives

- `scripts/collectables/passive_items.gd` (`class_name PassiveItems`, extends `Collectable`)
  is the base of every passive; `scripts/collectables/player_passive.gd`
  (`class_name PlayerPassives`, `Node` child of the player) stores the equipped ones.
- A passive is a `Resource` in `resources/*.tres` with `passive_id`, `item_name`,
  `description`, `icon`, `quality` (`Normal` / `Rare` / `Boss`) and its own effect fields.
  `Boss` is the exclusive tier (T-0199): `Items.quality_color()` paints the item name in
  electric cyan in the inventory preview and the pickup tooltip.
- Collectables **do not take inventory slots**: touching the pickup calls
  `on_pickup()` → `PlayerPassives.add_passive()`. Duplicates are refused by instance,
  `resource_path` or `passive_id`, so an enemy never drops one the player already has
  (`EnemyBase._available_drops()` also filters them out of the roll).
- No skills and no skill slots exist anymore, and **no weapons exist or are planned**.
  The design name for these items is **coleccionable** (code keeps `PassiveItems`): each
  one grants exactly one passive ability, either always-on or conditional — e.g.
  `tapoarrabos` always adds stats, `garras_lobo` only below 30 % health.
- Catalog totals (2026-12-18): **60 items = 48 passives + 12 consumables**. The
  consumables are listed in [`docs/items.md`](items.md); this file covers the 48 passives.

## Hooks

`PlayerPassives` iterates `active_passives` in order and calls:

| Hook | When |
|---|---|
| `on_equip(player)` / `on_unequip(player)` | Added / removed |
| `on_player_attack(target, damage) -> float` | Damage pipeline; each passive returns the modified value |
| `on_player_melee_hit(target, step, direction)` | A melee hit has dealt damage (`take_damage` already ran); **never** for projectiles. `step` is the combo step (1–3) |
| `on_projectile_attack(target, damage) -> float` | Player projectile hit, **after** `on_player_attack`; ranged-only passives override it |
| `on_player_take_damage(amount, attacker) -> float` | Incoming damage pipeline |
| `on_player_attack_started(player, step, direction)` | Start of each attack (`step` 1–3 of the combo) |
| `on_player_blocked(player)` | A frontal hit is blocked by the guard |
| `on_enemy_killed(player, enemy)` | Any enemy death |
| `on_update(player, delta)` | Every frame, for timers/regeneration |

`trigger_*` wrappers exist for each event (`trigger_attack_passives()`,
`trigger_projectile_passives()`, `trigger_kill_passives()`…); `signals
passives_changed` refreshes `UILayer/PassiveBar` and the inventory screen. Maxima changes
(`bonus_max_health`, `bonus_max_stamina`) happen at equip, so health is not healed unless the
passive says so.

## Behaviour added in the fusion (2026-11-19 · 2026-12-04)

- **Basic Bow**: melee is always the left click. The first enemy hit is passed to
  `BowPassive.lock_target()` and the bow then fires at it every `fire_interval` (3 s)
  until it dies; hitting another enemy retargets. The passive spawns `player_arrow.tscn`.
- **Ashes of Suffering / Sorrow**: burn is `20 %` of the hit per second with a `1 dps`
  floor, 5 s and 5 normal stacks; `Sorrow` adds a separate `+25 %` special burn once more
  than three normal burns are active. Each tick shows `fx.burn_tick()` (orange number +
  embers); `EnemyBase._apply_dot_damage()` runs every **1 s**.
- **Trickster's Codex**: its projectiles emit `hit_enemy` and each impact adds
  `player.set_temporary_speed_bonus()` (+5 %, 3 s, max 3 = +15 %). The knockback was
  removed: the reward is speed.
- **Ranged Mastery** uses the new `on_projectile_attack()` hook and only pays while the
  player is **outside** the enemy's `attack_range` (`Area2D.overlaps_body`); `min_distance`
  (24 px) is the fallback when the enemy has no such area. Melee never triggers it.
- **Crit display**: passives exposing `display_crit_chance()` (Critical Amulet, active
  Vengeance) are read by the stats panel, which paints Crit. chance **red** while it sits
  above the base `crit_chance`. Speed shows the temporary bonus too.

## Catalog (48 passives)

Each enemy's table lives in its scene (`item_drops`); chances and the roll rules are in
[`docs/loot.md`](loot.md). All icons are assigned (the old "missing texture" note is gone).

### Orc / ogre (5)

| Passive | Effect | Quality |
|---|---|---|
| Root Grabbers | +10 max stamina | Normal |
| Mace | +2 attack | Normal |
| Ogre Nail | +5 speed | Normal |
| Iron Pendant | +25 max health, does not heal | Normal |
| Gold Stone | +10 % coin drop chance | Rare |

### Werewolf (4)

| Passive | Effect | Quality |
|---|---|---|
| Wolf Pelt | +15 max health, +5 max stamina, does not heal | Normal |
| Wolf Fang | +3 attack | Normal |
| Wolf Claws | +20 % attack while below 30 % health | Normal |
| Werewolf DNA | +15 % attack and +15 % speed at night (`is_night()`) | Rare |

### Mutant toad (4)

| Passive | Effect | Quality |
|---|---|---|
| Frog Saliva | Every 3rd attack fires one piercing projectile, 25 % of damage, 320 px/s | Normal |
| Frog Tongue | Hits slow the enemy to ×0.5 for 3 s | Normal |
| Frog Bubble | Every 3rd attack fires 3 piercing projectiles in a 40° fan, 15 % each | Normal |
| Skin Tubercles | Taking damage drops a 44 px poison cloud: 2 dmg every 0.5 s, 4 s, 4 s cooldown | Rare |

### Slime (3 + 1 consumable)

| Item | Effect | Quality |
|---|---|---|
| Mucus | +1 mucus level permanently (5 particles and +0.5 defense per level) | Normal |
| Compact Mucus | +3 mucus levels | Normal |
| Mucus Essence | Doubles the current mucus level | Rare |
| Mucus Potion | **Consumable** (slots 1–3): jump ×1.3 for 60 s and +1 permanent mucus level | Normal |

The emitter is `MocoEmitter` (`scripts/collectables/moco_emitter.gd`), a `CPUParticles2D`
box over the player's hitbox with a code-generated drop texture; defense per level is
subtracted in `player._apply_damage()`.

### Archer (4)

| Passive | Effect | Quality |
|---|---|---|
| Basic Bow | 5 damage, one arrow every 3 s at the locked target | Normal |
| Hunter's Cloak | +10 max health, +5 max stamina | Normal |
| Ranged Mastery | +15 % projectile damage while outside the enemy's `attack_range` | Normal |
| Forest's Might | A grounded rat every 7 s for 8 s: runs along the floor and climbs 1-tile steps like the player, bites once for 5 % of attack + 3 and goes for the next; white rat has 1 % chance to drop a coin | Normal |

### Skeleton (3)

| Passive | Effect | Quality |
|---|---|---|
| Flail | +2 attack | Normal |
| Vengeance | 20 s window of +20 % crit; opens at 0 stamina and closes above 75 % | Normal |
| Skull | −20 max health, reflects 5 % of current health on every hit taken | Normal |

### Ghost (2)

| Passive | Effect | Quality |
|---|---|---|
| Trickster's Codex | 3 jumps, 5 % attack per projectile, +5 % speed per hit (3 s, max +15 %) | Normal |
| Wandering Soul | +10 % damage against targets with any DOT | Normal |

### Demon (2)

| Passive | Effect | Quality |
|---|---|---|
| Ashes of Suffering | Every hit applies a burn: 20 % of damage/s (min 1 dps), 5 s, max 5 | Normal |
| Sorrow | +25 % special burn, triggered above three normal burns (outside the limit) | Rare |

### Wizard of the Storm (1, Boss exclusive)

| Passive | Effect | Quality |
|---|---|---|
| Storm Capacitor | Hits stick a storm charge (6 s, one per enemy). Every 1 s each charge fires a bolt (50 % of attack, 30 m/s) at the nearest uncharged enemy within 12 m that no other bolt is flying to; bolts never target an enemy that already carries a charge, and the hit leaves another charge. Every 1 s, charges within 10 m of each other form chains: every charged enemy takes 20 % of attack as chain damage, doubled while it carries a charge | Boss |

`StormChargePassive` (`scripts/collectables/StormChargePassive.gd`) drives the kit:
`StormCharge` (`storm_charge.gd`) is the top-level child that follows each enemy and
plays the crackle, `StormChargeBolt` (`storm_charge_bolt.gd`) is the swept fast bolt.
All ranges and speeds are exported in **metres** (`PIXELS_PER_METER = 16`, the HUD scale)
and converted to world pixels. One charge per enemy, renewed by a new hit. Bolts fire
every second and skip enemies with a charge or already targeted by a flying bolt; a bolt
that lands on an enemy charged mid-flight deals damage but does not refresh the charge.
Chains pulse every second while linked charges exist (T-0207). Requires no player slot and drops only from the electric
boss (100 %, filtered out if already owned). In Low **Graphics quality** the damage and
timings stay; the crackle/chain/impact drawing is skipped (High only, T-0190).
Freed charges left in `_charges` when an enemy vanishes without `died` are skipped
safely on the next tick (untyped dictionary reads before `is_instance_valid`, T-0212).

### Wizard of the Rot (1, Boss exclusive)

| Passive | Effect | Quality |
|---|---|---|
| Venom Bloom | When the stab (third combo hit) starts, it releases a wide poison fan: 9 m forward, ±65°, 11 particles; every enemy inside gets 4 poison/s for 4 s (no direct damage). Once per stab, hit or miss | Boss |

`VenomBloomPassive` (`scripts/collectables/VenomBloomPassive.gd`) uses the
`on_player_attack_started()` hook: the fan fires on every stab (third combo hit) as soon
as the attack starts, whether it hits or misses (T-0207). Enemies inside the cone are
filtered by distance and angle and get the existing poison state (`EnemyBase.apply_poison`,
no direct hit). The visual is `PoisonFan` (`scripts/fx/poison_fan.gd`, reworked T-0209):
a Sprite Fusion `poison`-style wave of rolling gas puffs, pixel bubbles with pops, acid
drops and glowing specks, with no wedge/arc marker; skipped in Low Graphics quality while
poison still applies. Reach is exported in **metres** (`PIXELS_PER_METER = 16`: 9 m = 144 px,
20 % less than the old 11.25 m). Drops only
from the poison boss (100 %, filtered out if already owned).

### Neutral (19, no drop assigned yet)

They are in the debug item picker (`KP .`) and can be added to any `item_drops`.

| Passive | Effect |
|---|---|
| Attack Amulet | +6 damage |
| Fury Amulet | +12 damage |
| Critical Amulet | 20 % chance of ×1.8 damage |
| Sanguine Ruby | +2 health per hit |
| Light Armor | −25 % damage taken |
| Heavy Armor | −40 % damage taken |
| Regeneration Talisman | +1 health/s |
| Vigor Ring | +2 stamina/s |
| Iron Heart | +25 max health and heals 25 |
| Second Wind | +2 health/s below 30 % health |
| Thorns | Returns 20 % of damage taken, max 15, 2 s cooldown |
| Gauntlet | Every 5th attack deals ×2 |
| Guardian's Wrath | Blocking grants +30 % damage for 10 s |
| Hunter's Faith | +20 % damage to enemies below 30 % health |
| Greed | +1 coin per kill |
| Light Feet | +10 % move speed |
| Vampirism | +2 health per kill |
| Third-Hit Projectile | Every 3rd attack fires 1 projectile, 25 % of damage |
| Burst | Every 3rd attack fires 3 projectiles in a 24° fan, 15 % each |

## Adding a passive

1. New script if the effect is new (extend `PassiveItems`, override the hook).
2. New `.tres` with `passive_id`, text, icon and quality (`Normal`, `Rare` or `Boss`).
3. Add it to an enemy's `item_drops` (`LootEntry` with its `drop_chance`). The debug item
   picker (`KP .`) lists every `.tres` in `resources/` by itself.
4. If it has art state or timers, reset them in `on_equip` and clean them in `on_unequip`.

## Traps

- Save/Continue stores `resource_path` and re-runs `on_equip`; a passive without a saved
  `.tres` path can't come back. Internal state (levels, timers, stacks, the bow's lock and
  cadence) is **not** saved.
- `_process` iterates every equipped passive each frame; keep `on_update` cheap.
- The inventory screen preview reads dynamic fields with `"prop" in item` + `item.get()`;
  a new field with a different name won't show in the preview.
- Ranged-only passives must override `on_projectile_attack()`, not
  `on_player_attack()`: otherwise the melee combo would apply them too.
