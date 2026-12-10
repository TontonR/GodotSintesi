# Shop — merchant stalls

_2026-11-27 · branch `feat/estructuras-detras-castillo-grande` · T-0078 · 2026-12-04 · 2026-12-10_

## What it does and where it lives

- `scenes/shop/merchant.tscn` + `scripts/world/merchant.gd` (`Merchant`): type 1 world
  structure (`resources/world/structures/shop_test.tres`, `display_name` **Test Shop**),
  listed in `WorldGenerator.structures` and placed by the biomes' `structure_kinds`
  (Meadow and Red Forest, chance 0.2).
- It is a `scene` structure: `pixel_size` 96 / `size_tiles` 4 → drawn at 64 px (×0.667,
  reduced from 96 px in T-0120) with `assets/map/structures/merchant_stall.png`,
  `flatten_ground`, 4 px sunk and `z_index` −1
  (behind the ground and the player, like every sprite structure).
- `scripts/ui/shop_screen.gd` (`ShopScreen`, `CanvasLayer` 12): **built in code**, there is
  no `.tscn` for the editor to reserialize.

## The stall

- `Merchant._ready()` joins the `merchant` group and rolls `STOCK_SIZE` (3) different
  consumables from `CATALOG` (22 items since T-0158: 16 plain consumables and 6 timed
  buffs) with `hash("merchant:x:y")`: the same stall always sells the same items after a
  chunk reload, and the chunk RNG is never touched.
- Prompt `F: shop` (its own `CanvasLayer` 8 label) when the player is within
  `PROMPT_RADIUS_PX` (56 px); F builds the window and opens it.
- The window is added to the game scene, not to the merchant, so unloading the chunk with
  the shop open cannot free it while the tree is paused.
- Sold items live in `Merchant.sold` while the node lives. A chunk unload forgets them:
  **there is no per-stall save yet**.

## Prices and stock

- `Merchant.price_of()` derives the price from the stats: `max(5, round((heal + stamina) / 4))`
  → 20 points cost 5, 50 cost 13, 100 cost 25; special effects without numbers cost 20.
  Retuning a potion retunes its price, no table to keep in sync.
- **Timed buffs cost at least 20** (T-0158): a `BuffConsumable` is priced
  `max(20, points / 4)`, so one that also restores health or stamina (Adrenaline Brew,
  Warrior's Draught) cannot end up cheaper than a plain healing potion. Everything else
  follows the formula above.
- Buying checks, in this order: coins (`Player.current_coins`), a free slot
  (`Inventory.MAX_SLOTS`), charge (`Player.spend_coins()`), `Inventory.add_item()`.
  Failures say `Not enough coins` / `No free slot`; nothing is charged twice.
- **No re-buy**: a bought row stays disabled as `sold` (the planning's fallback scope).

## Window

- Pauses the tree (`get_tree().paused = true`) and runs `PROCESS_MODE_ALWAYS`; `_exit_tree`
  unpauses, so a freed scene never leaves the game frozen.
- Keys: W/S or up/down to pick, E/Enter or a click to buy, F or Esc to leave. `_input_lock`
  (0.2 s) stops the F that opened the window from buying anything.
- `docs/ui.md` conventions still apply, with a caveat: the panel is still 232×156 px with
  9/11 fonts, laid out for the old 384×216 viewport. The game runs at 768×432 and the
  inventory was doubled in T-0034, so the shop reads small next to it; the `0.72, 1, 0.28`
  green marks the selection. Its near-black panel with a gold border is its own style, not
  the HUD's slate palette (2026-12-04).

## Not done yet

- Stock is the same catalogue for every biome; no rarity tiers, no exclusive items (T-0083,
  T-0084) and no art from Jorge (T-0085). The 64 px stall is still a placeholder sprite.
  The `Rare` buffs added in T-0158 roll with the same probability as everything else:
  `quality` is stored but the stock does not weight it.
- The safe zone and the sold stock are **done** (2026-11-27, T-0104; see the section below).
  They were briefly tracked as T-0101, which is why older notes still mention it: ignore
  those and follow this file.

## Safe zone and sold stock (2026-11-27, T-0104)

- **Safe zone:** while an enemy is within `SHOP_SAFE_RADIUS` (96 px) of a node in the
  `merchant` group it stops chasing and attacking: `EnemyBase._in_shop_zone()` runs before the
  attack branch and just brakes, so the stall can be used without a fight on top of it.
- **No re-buy:** the stock is deterministic (`hash("merchant:x:y")`), so a chunk reload would
  hand the same three items again. `Merchant.mark_sold()` now reports the purchase to the
  generator (`mark_item_sold(spawn_id, resource_path)`), which keeps it in `_sold_spawns` and
  writes it in `save_persistent_state()["sold"]`. On spawn, `restore_sold()` re-marks what the
  run already bought.
- The world link is resolved through the chunk (`get_parent().get_parent()`), so the stall
  keeps no hard reference to `WorldGenerator`.
