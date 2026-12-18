# Loot — coins, item drops and pickups

_2026-11-09 · 2026-11-12 · 2026-11-13 · 2026-12-03 · 2026-12-04 · 2026-12-18_

## Where it lives

- `EnemyBase._drop_loot()` (`scripts/enemies/enemy_base.gd`) runs on death and makes
  **two independent rolls**: coins and items.
- `EnemyBase._spawn_pickup()` instantiates `scenes/collectables/coin.tscn` for coins or
  the legacy root `item_pickup.tscn` for items (still alive, see `AGENTS.md`).
- `scripts/resources/loot_entry.gd` (`class_name LootEntry`, `Resource`): one item per
  table row with `item`, `drop_chance` (default 0.1), `min_amount` and `max_amount`
  (both 1).
- Data is **per enemy scene**, in its `item_drops: Array[LootEntry]` export. There are no
  shared pools or presets.

## Coin roll

- `coin_drop_chance` (default **0.45**) + luck + coin passives; the result is clamped to 1.
- If it succeeds, `coin_drop_amount` coins (default 1) are spawned. Each coin is worth
  `coin_value` 1.
- Luck: `EnemyBase._luck_drop_bonus()` returns `player.luck × 0.01`, so 5 luck = +5
  percentage points.
- Coin passives: every active passive with `get_coin_drop_bonus()` adds its percentage
  (`piedra_oro` = +10 %).
- The world generator also spawns **2 coins per chunk** (`coins_per_chunk`) directly, 40 px
  above the ground; those are independent from the enemy roll.

## Item roll

- One single roll for the whole table: the total chance is the **sum** of every entry's
  `drop_chance` (orc: 10+10+10+10+2 = **42 %**). If the roll fails, nothing drops.
- If it succeeds, exactly **one** item type is chosen weighted by its `drop_chance`; two
  different items from the same enemy cannot drop together. Then
  `randi_range(min_amount, max_amount)` copies are spawned (all of the same item).
- `_available_drops()` filters out: null entries, entries without an item, entries with
  `drop_chance <= 0` and **passives the player already owns** (collectables do not repeat;
  consumables are not filtered).
- Luck is added **again** to the item roll (`minf(total + luck, 1)`), even though the
  probabilities are already summed.

## Crates

- `scripts/world/breakable_block.gd` (`BreakableBlock`, the ruins' crates) **flips a coin** on break (2026-12-16, T-0181): 50 % drops `coin_min`–`coin_max` coins (1–3), 50 % drops **one random consumable**; never both. The old independent `item_drop_chance` (0.3) is gone.
- The consumable comes from `item_pool` when the scene sets it; otherwise the built-in `CONSUMABLE_PATHS` list loads the 9 potions/tonics (uniform pick). The pickup is the legacy root `item_pickup.tscn`, with `item` assigned **before** `add_child` so `_ready()` paints the icon.
- **Collectables** (2026-12-04): a third, independent roll over the crate's own
  `collectible_drops` (`Array[LootEntry]`, the same shape as the enemies' `item_drops`): the
  chances are summed and exactly one row is picked, weighted by its own chance. The table
  lives in `scenes/world/breakable_block.tscn`: Attack Amulet, Vigor Ring and Light Feet at
  3 % each, Iron Heart and Regeneration Talisman at 2 % (total 13 %). A passive the player
  already owns can roll; the pickup then refuses it like any duplicate (T-0124).
- Both item drops are born around the crate with `drop_spread` and never more than one copy
  per break each; the coin-flip loot (coins or consumable) and the collectable roll stay
  independent from each other.

## World consumables

- The generator also places **at most one consumable per chunk** (chunks 1+), rolled with
  `consumable_chance_per_chunk` (**0.4**) and its own RNG (seed + chunk + `i:` salt), so
  adding them did not move any decor or structure. The spawn chunk never has one.
- It is a legacy `ItemPickup` on the ground (24 px above the row, it falls and settles)
  with `expires = false`: it waits there until picked up instead of blinking at 25 s and
  vanishing at 60 s. The item comes from `consumable_pool`; empty uses
  `BreakableBlock.CONSUMABLE_PATHS` (the same 9 potions/tonics the crates drop).
- `ItemPickup` emits `picked_up`; the generator stores the id (`i:chunk_x:chunk_y`) through
  `WorldPersistence.mark_collected`, so walking away and back does not respawn it and it
  travels in the save with the coin ids.

## Current tables (scene `item_drops`)

| Enemy | Entries (chance) | Total |
|---|---|---|
| Orc | Root Grabbers 10 %, Mace 10 %, Ogre Nail 10 %, Iron Pendant 10 %, Gold Stone 2 % | 42 % |
| Werewolf | Wolf Pelt 10 %, Wolf Fang 10 %, Wolf Claws 10 %, Werewolf DNA 2 % | 32 % |
| Mutant toad | Frog Saliva 10 %, Frog Tongue 10 %, Frog Bubble 10 %, Skin Tubercles 2 % | 32 % |
| Slime | Mucus 10 %, Mucus Potion 10 %, Compact Mucus 10 %, Mucus Essence 2 % | 32 % |
| Archer | Basic Bow 10 %, Hunter's Cloak 10 %, Ranged Mastery 10 %, Forest's Might 10 % | 40 % |
| Skeleton | Flail 10 %, Vengeance 10 %, Skull 10 % | 30 % |
| Ghost | Trickster's Codex 10 %, Wandering Soul 10 %, Cloak of Invisibility 10 %, Teleport 10 % | 40 % |
| Demon | Ashes of Suffering 10 %, Sorrow 10 %, Life Sentence 10 % | 30 % |
| Wizard of the Storm (electric boss) | Storm Capacitor 100 % | 100 % |
| Wizard of the Rot (poison boss) | Venom Bloom 100 % | 100 % |

The items themselves (stats, effects, quality) are catalogued in
[`docs/passives.md`](passives.md) and [`docs/items.md`](items.md).

## Spawn position

- The pickup is parented to the enemy's parent **first** and then receives
  `global_position`: assigning it before parenting added the chunk offset twice.
- Offset of ±15 px in X and Y (`loot_drop_spread` / `loot_drop_y`) around the corpse.
- Items get the item assigned before entering the tree (`pickup.set("item", item)`), so
  `_ready()` can already paint the icon.

## Pickup physics

- **Items** (`item_pickup.gd`): gravity 900, initial hop 150 px/s, bounce 0.45 while the
  impact exceeds 35 px/s, idle bob 1.5 px at 2.5 rad/s, `z_index` 1. Ground is searched
  **once** by raycast on the first physics tick (1024 px down). Auto pickup on
  `body_entered` with the player; the item's `on_pickup()` decides slot/passive and returns
  false if the inventory is full (the pickup stays). Within `magnet_radius` (24 px) the item
  also leaves the ground and flies into the player's chest first, and the payout happens on
  arrival (`docs/fx.md`).
  false if the inventory is full (the pickup stays).
- **Same size for every drop (2026-12-11, T-0139)**: the sprite draws the icon at
  `WORLD_ICON_SIZE` (32 px) through `_fit_icon_to_world_size()` (`scale = 32 / max(texture)`).
  The scene's fixed ×2 is right for the 16×16 icons, but `Icon12`, `Icon34`, `slime potion`
  and `sanguine_ruby` are 32×32 and used to land on the ground at 64 px, twice as big as the
  rest (the same four `docs/ui.md` lists for the slots). The pickup height, tooltip and
  collision are unchanged: the rendered box stays 32 px tall.
- Lifetime: 60 s since spawn, but the 30 s "seen" clock only runs while the pickup is
  inside the camera; it blinks for the last 5 s (`BLINK_START` 25, `SEEN_LIFETIME` 30).
  A tooltip with name and description appears when the player is near.
- **Coins** (`scripts/collectables/coin.gd`): gravity 900, bounce 0.4 while > 40 px/s,
  settle + 1 px bob; ground searched by raycast with up to 30 retries while the freshly
  painted chunk registers its collision. Since 2026-11-13 the ray starts 64 px above the
  coin: a drop born a few pixels inside the floor (`loot_drop_y` ±15 around the corpse)
  now detects the surface and pops out instead of settling underground. Touching — or
  getting within `magnet_radius` (64 px, coins are picked up from afar) and flying into the
  player — gives `add_coin(coin_value)` and fires `fx.coin_pickup()` (`docs/fx.md`).
- Both live on the chunk node and are freed with it (after `KEEP_CHUNKS_SIDE` = 2 chunks).

## Drops that never sink (2026-12-01)

- **Root cause**: `GroundProbe.rest_surface()` returned the first solid *below* the point even
  when the point was already inside a solid. A ray that starts inside a tile skips it and hits
  the next one down, so in the castle (32 px solid tiles stacked) a coin born inside the floor
  settled on the tile below: up to 115 px under the surface. The desert fill has the same stack.
- `rest_surface()` now checks `intersect_point` on layer 1 first; a buried point walks 1 px up
  until it leaves the solid and takes the surface right above it. Coins, items, blood and leaves
  share the helper. A cast from 512 px above (the first version) hit the castle hall's ceiling
  instead of its floor and parked the coins on the roof.
- `Coin._settle()` re-checks the surface and clamps the rest position above it: a ray cast while
  a fresh chunk is still registering its collision can cache a lower tile.
- Probes: castle coins (6/floor, seeds 1/7/42/12345) plus 60 coins per floor born 10 px under
  each floor's tiles → 0 below, 0 on the ceiling. World coins in every biome, 40 px above
  and 10 px under the surface → 0 below.

## Persistence

- Enemy deaths and coin pickups emit `died` / `collected`; the generator stores the stable
  spawn ids (`e:x:y:index`, `c:x:y:index`) and does not instantiate them again.
- `save_persistent_state()` returns those ids and `SaveGame` writes them under `[world]`;
  `_ready()` restores them before instancing chunks on Continue.
- Item pickups have no id: a dropped item that was not picked up is not saved and will not
  come back (the enemy that dropped it is already dead).

## Traps

- Ground is at y≈800: anything spawned at y=0 needs gravity to reach it (and the legacy
  `coin` node in `game.tscn` is still wrong).
- A drop that flickers at ~7 Hz means the ground ray is being cast every frame instead of
  once: keep the cached `_ground_y` comparison.
- Don't use `loot_table`: the field is `item_drops`, and an empty array is valid.
- **Empty tables are real** (2026-12-04): `viking`, `no_honour_warrior`, `bad_faith_wizard`
  and `training_dummy` ship with no `item_drops`, so they only roll the base coin chance (the
  dummy rolls nothing). **Exception (2026-12-18, T-0199):** the Red Forest variant
  `electric_wizard.tscn` (Wizard of the Storm) drops `Storm Capacitor` at 100 %; the base
  purple wizard and the other boss variants still wait for their exclusive loot
  (T-0081/T-0084).
