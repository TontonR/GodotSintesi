# Items and inventory — catalog

_2026-10-14 · 2026-11-13 · 2026-11-17 · 2026-11-19 · 2026-12-04 · 2026-12-11 · 2026-12-18 · 12 consumables + 48 passives, no skills, no weapons_

## Quality (2026-12-18, T-0199)

- `Items.quality` accepts `Normal`, `Rare` and the new boss-exclusive **`Boss`**.
- `Boss` has its own cyan (`Items.quality_color()`); the inventory preview (`ItemName`)
  and the pickup tooltip paint the item name with it. Other qualities keep the theme colour.
- `resources/condensador_tormenta.tres` (Storm Capacitor) is the first `Boss` item;
  `resources/venom_bloom.tres` (Venom Bloom, T-0202) is the second.

## Names and descriptions in EN/ES (2026-12-11, T-0166)

- `item_name` and `description` stay in English in the `.tres` (the fallback). The Spanish
  text lives in `GameSettings.TRANSLATIONS` as `item.<id>.name` / `item.<id>.desc`, keyed by
  the resource's `id` — note the ids differ from some file names (`elixir_vida` is
  `pocion_cura_perfecta`, `pocion_mayor` is `pocion_stamina_mayor`, `esencia_vital` is
  `vigorizing_pie`).
- Screens must read `Items.localized_name()` / `localized_description()`, never the raw
  fields: the inventory preview, the pickup tooltip and the shop rows already do, and a
  missing key falls back to the `.tres` text.
- A new item needs its two keys in the dictionary or it will only show English.

## Hierarchy

`Items` → `Collectable` (`on_pickup(player) -> bool`) → `Consumable` / `PassiveItems` → concrete passives. Generic pickup: `item_pickup.gd/.tscn` with `@export var item: Items`. `Skills` is removed: there are no skill slots anymore. **There are no weapons either** and
none are planned: items are only consumables (slots 1/2/3) and collectables. A collectable
gives one passive ability, always-on or conditional (e.g. `tapoarrabos` is always-on stats),
and it never takes an inventory slot — see [`docs/passives.md`](passives.md).

## Slots (3) and keys

| Slots | Type | Keys (`use_slot_1..3`) |
| --- | --- | --- |
| 1-3 | Consumables (used up) | 1, 2, 3 |

- `Inventory.MAX_SLOTS = 3`; extra *obtainable* slots are design only (`vault/ideas.md`
  §4.1), today the hard max is 3. `add_item()` puts the item in the first free slot and
  returns `false` when all three are full (the pickup stays on the ground).
- `use_slot()` empties the slot **before** calling `item.use(target)`, then emits
  `slots_changed`. The HUD bar (`InventoryUI`, `scenes/inventory/inventory_ui.gd`)
  instantiates three 18×18 `InventorySlot` buttons; the inventory screen shows them at 40×40.
- Passives do not take a slot: they go to `PlayerPassives` when touched (`body_entered`).

## Item state

All items are **implemented in code** and have an assigned sprite. The state column says `assigned icon`; the art can still change, but it is no longer missing. An item without logic would be `not done`.

## Consumables (12)

They are used up when used with 1/2/3.

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Healing Potion | `pocion_cura` | +20 health | Heals when used | assigned icon |
| Greater Healing Potion | `pocion_cura_menor` | +50 health | Heals when used | assigned icon |
| Perfect Healing Potion | `elixir_vida` | +100 health | Heals when used | assigned icon |
| Stamina Potion | `pocion_stamina` | +20 stamina | Restores stamina | assigned icon |
| Greater Stamina Potion | `pocion_mayor` | +50 stamina | Restores stamina | assigned icon |
| Perfect Stamina Potion | `pocion_stamina_mayor` | +100 stamina | Restores stamina | assigned icon |
| Tonic Drink | `bebida_tonificante` | +20 health, +20 stamina | Heals and restores stamina | assigned icon |
| Vigorizing Pie | `esencia_vital` | +40 health, +40 stamina | Heals and restores stamina | assigned icon |
| Mucus Potion | `pocion_mocos` | jump ×1.3 (60 s) | +1 permanent mucus level | assigned icon |
| Cloak of Invisibility | `capa_inv` | 2 s | The next hit received is ignored | assigned icon |
| Teleport | `teleport` | 500 m, 0.6 s cast | Teleports forward to the ground | assigned icon |
| Life Sentence | `cadena_perpetua` | 20 s armed | Burns the next enemy that hits; immobilizes it if already burning | assigned icon |

### Consumable icons (2026-11-13 · extended 2026-11-17)

The `.tres` paths stay unchanged for save compatibility; only their internal
fields changed.

| `.tres` | Sprite |
| --- | --- |
| `pocion_cura` | `assets/potions/potion13.png` |
| `pocion_cura_menor` | `assets/potions/potion129.png` |
| `elixir_vida` | `assets/potions/potion158.png` |
| `pocion_stamina` | `assets/potions/potion108.png` |
| `pocion_mayor` | `assets/potions/potion137.png` |
| `pocion_stamina_mayor` | `assets/potions/potion166.png` |
| `bebida_tonificante` | `assets/potions/potion219.png` |
| `esencia_vital` | `assets/items/item410.png` |
| `pocion_mocos` | `assets/items/slime potion.png` |
| `capa_inv` | `assets/items/item241.png` |
| `teleport` | `assets/items/iconos/swirlW.png` |
| `cadena_perpetua` | `assets/items/item1197.png` |

## Passives dropped by enemies (28)

Each enemy has its own `item_drops` table; see “Drops”.

### Ogre (5)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Root Grabbers | `tapoarrabos` | +10 max stamina | Flat stamina bonus | assigned icon |
| Mace | `maza` | +2 attack | Flat attack bonus | assigned icon |
| Ogre Nail | `una_ogro` | +5 speed | Flat speed bonus | assigned icon |
| Iron Pendant | `colgante_hierro` | +25 max health (no heal) | Flat health bonus | assigned icon |
| Gold Stone | `piedra_oro` | +10 % coin on kill | Raises `coin_drop_chance` | assigned icon |

### Wolf (4)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Wolf Pelt | `piel_lobo` | +15 max health, +5 max stamina (no heal) | Flat bonus | assigned icon |
| Wolf Fang | `colmillo_lobo` | +3 attack | Flat attack bonus | assigned icon |
| Wolf Claws | `garras_lobo` | +20 % attack below 30 % health | Conditional attack | assigned icon |
| Werewolf DNA | `adn_hombre_lobo` | +15 % attack and +15 % speed at night | Night bonus | assigned icon |

### Frog (4)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Frog Saliva | `saliva_rana` | 25 % of base damage | Every 3rd attack fires a piercing projectile | assigned icon |
| Frog Tongue | `lengua_rana` | speed ×0.5 for 3 s | Slows the hit enemy | assigned icon |
| Frog Bubble | `burbuja_rana` | 15 % of base damage ×3 | 3 piercing projectiles in a fan | assigned icon |
| Skin Tubercles | `tuberculos_cutaneos` | 4 poison dps, 3 s (renewed) | Poison cloud when taking damage; it poisons instead of raw damage (T-0145) | assigned icon |

### Slime (4)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Mucus | `moco` | +1 mucus level | Emits mucus particles | assigned icon |
| Compact Mucus | `moco_compacto` | +3 mucus levels | Each level gives +0.5 defense | assigned icon |
| Mucus Essence | `corazon_mucosil` | doubles the mucus level | More particles and defense | assigned icon |
| Mucus Potion | `pocion_mocos` | jump ×1.3 (60 s) | +1 permanent mucus level | assigned icon |

### Archer (4)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Basic Bow | `arco_basico` | 5 damage, one arrow every 3 s | First melee hit locks a target; the bow fires at it automatically | assigned icon |
| Hunter's Cloak | `capa_caza` | +10 max health, +5 max stamina | Flat bonus | assigned icon |
| Ranged Mastery | `maestria_distancia` | Projectile hits while outside the enemy's `attack_range`: +15 % | Distance bonus | assigned icon |
| Forest's Might | `fuerza_bosque` | rat every 7 s, 8 s, 5 % attack + 3 per bite | Grounded rat: runs along the floor, climbs 1-tile steps like the player and bites once per enemy; white rat drops a coin 1 % of the time | assigned icon |

### Skeleton (3)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Flail | `mangual` | +2 attack | Flat attack bonus | assigned icon |
| Vengeance | `venganza` | 20 s, 20 % crit | Opens at 0 stamina, closes above 75 % | assigned icon |
| Skull | `craneo` | -20 max health, 5 % current health | Reflects damage on every hit taken | assigned icon |

### Ghost (2 passives + 2 consumables)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Trickster's Codex | `codice_bromista` | 3 jumps, 5 % attack per projectile, +5 % speed per hit | Projectiles on next attack; speed stacks last 3 s, max +15 % | assigned icon |
| Wandering Soul | `alma_pena` | +10 % damage | Against targets with any DOT | assigned icon |
| Cloak of Invisibility | `capa_inv` | 2 s | The next hit received is ignored | assigned icon |
| Teleport | `teleport` | 500 m, 0.6 s cast | Teleports forward to the ground | assigned icon |

### Demon (2 passives + 1 consumable)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Ashes of Suffering | `cenizas_sufrimiento` | 20 % attack/s (min 1 dps), 5 s, max 5 | Every hit applies a burn | assigned icon |
| Sorrow | `pena` | +25 % special burn | Triggers above 3 normal burns, outside the limit | assigned icon |
| Life Sentence | `cadena_perpetua` | 20 s armed | Burns next attacker; immobilizes if already burning | assigned icon |

### Wizard of the Storm (1 passive, Boss exclusive)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Storm Capacitor | `condensador_tormenta` | Quality `Boss`, drop 100 % | Hits stick a storm charge (6 s, one per enemy). Every 1 s each charge fires a fast bolt (50 % of attack, 30 m/s) at the nearest uncharged enemy within 12 m that no other bolt is flying to; bolts never target an enemy that already carries a charge, and the hit leaves another charge. Every 1 s, charges within 10 m of each other form chains: each charged enemy takes 20 % of attack, doubled (40 %) while charged. Ranges in metres (16 px = 1 m) | assigned icon (`iconos/lightningW.png`) |

### Wizard of the Rot (1 passive, Boss exclusive)

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Venom Bloom | `venom_bloom` | Quality `Boss`, drop 100 % | When the stab (third combo hit) starts, it releases a wide fan of poison forward: 9 m, ±65°, 11 particles, once per stab, hit or miss. Enemies inside get 4 poison/s for 4 s (no direct damage). Reach in metres (16 px = 1 m) | assigned icon (`iconos/poisonW.png`) |

## Other passives (19)

No drop assigned yet; they are in debug and can be added to any `item_drops`.

| Name | `.tres` | Stats | Passive / effect | State |
| --- | --- | --- | --- | --- |
| Attack Amulet | `amuleto_ataque` | +6 damage | Flat attack bonus | assigned icon |
| Fury Amulet | `amuleto_furia` | +12 damage | Flat attack bonus | assigned icon |
| Critical Amulet | `amuleto_critico` | 20 % ×1.8 | Critical chance | assigned icon |
| Sanguine Ruby | `pulso_vampirico` | +2 health per hit | Life steal | assigned icon |
| Light Armor | `armadura_ligera` | −25 % damage taken | Damage reduction | assigned icon |
| Heavy Armor | `armadura_pesada` | −40 % damage taken | Damage reduction | assigned icon |
| Regeneration Talisman | `talisman_regen` | +1 health/s | Regeneration | assigned icon |
| Vigor Ring | `anillo_vigor` | +2 stamina/s | Stamina regeneration | assigned icon |
| Iron Heart | `corazon_hierro` | +25 max health and heals 25 | Health increase | assigned icon |
| Second Wind | `segundo_aliento` | +2 health/s below 30 % health | Conditional regeneration | assigned icon |
| Thorns | `espinas` | 20 % of damage taken, max 15, cd 2 s | Returns damage to the attacker | assigned icon |
| Gauntlet | `guantelete` | ×2 damage | Every 5th attack | assigned icon |
| Guardian's Wrath | `ira_guardian` | +30 % damage for 10 s | On block | assigned icon |
| Hunter's Faith | `cazador` | +20 % damage | Against enemies below 30 % health | assigned icon |
| Greed | `codicia` | +1 coin per death | Extra coins | assigned icon |
| Light Feet | `pies_ligeros` | +10 % speed | Movement bonus | assigned icon |
| Vampirism | `vampirismo` | +2 health per death | Heals on kill | assigned icon |
| Third-Hit Projectile | `proyectil_tercer_golpe` | 25 % of damage | Projectile every 3rd attack | assigned icon |
| Burst | `rafaga` | 15 % of damage ×3 | 3 projectiles every 3rd attack | assigned icon |

## Passive icons (2026-11-13)

Sprites come from `assets/items/item###.png`; none is repeated. `Focus` is not
an item and was not created. Third-Hit keeps its previous icon.
`Sanguine Ruby` uses `sanguine_ruby.png`, a copy of `Icon29.png`; `Wolf Fang`
and `Wolf Claws` use `Icon34.png` and `Icon12.png`.

| Item | Icon | Item | Icon | Item | Icon |
| --- | --- | --- | --- | --- | --- |
| Werewolf DNA | `item735` | Attack Amulet | `item871` | Critical Amulet | `item855` |
| Fury Amulet | `item869` | Vigor Ring | `item892` | Light Armor | `item221` |
| Heavy Armor | `item226` | Frog Bubble | `item804` | Hunter's Faith | `item828` |
| Greed | `item169` | Iron Pendant | `item890` | Wolf Fang | `Icon34` |
| Iron Heart | `item199` | Mucus Essence | `item1122` | Thorns | `item1018` |
| Wolf Claws | `Icon12` | Gauntlet | `item749` | Guardian's Wrath | `item933` |
| Frog Tongue | `item1094` | Mace | `item918` | Mucus | `item310` |
| Compact Mucus | `item593` | Gold Stone | `item591` | Wolf Pelt | `item202` |
| Light Feet | `item276` | Sanguine Ruby | `sanguine_ruby` | Burst | `item925` |
| Frog Saliva | `item805` | Second Wind | `item780` | Regeneration Talisman | `item872` |
| Root Grabbers | `item1036` | Skin Tubercles | `item910` | Ogre Nail | `item778` |
| Vampirism | `item1173` | Third-Hit Projectile | `magicW` | — | — |

## Drops (2026-11-09)

- Each enemy defines its own `item_drops` table (`Array[LootEntry]`, editable in its scene). Each entry is an item (`.tres`) with `drop_chance`, `min_amount` and `max_amount`.
- **Single item roll**: probabilities are added together (30 % + 10 % = 40 % chance that something drops) and, if it does, **one** item is chosen weighted by its probability. Two different items from the same enemy cannot drop.
- **Coins always separate**: `coin_drop_chance` (45 %) + `coin_drop_amount` (1, more than one allowed) go in their own roll, independent of items.
- There are no shared pools or presets: a new variant copies or rebuilds its table. The 2 coins per chunk from the generator are independent pickups.
- The archer, the skeleton, the ghost and the demon now have their own entries.
- The drop is parented first and then receives `global_position`; assigning it before made the chunk offset add up twice.
- Physics (`item_pickup.gd`): gravity 900, bounce 0.45 until <35 px/s, sway 1.5 px, `z_index` 1. Pickup with a 32 px icon, `HALF_HEIGHT` 16 and radius 16. Tooltip at 40 px. Inside `magnet_radius` (24 px) the item flies into the player instead of waiting to be touched (`docs/fx.md`).

## New item icons (2026-11-17)

All are unique and none repeats an icon already used by another `.tres`.

| Item | Icon | Item | Icon |
| --- | --- | --- | --- |
| Basic Bow | `item1` | Hunter's Cloak | `item240` |
| Ranged Mastery | `item8` | Forest's Might | `item541` |
| Flail | `item195` | Vengeance | `item688` |
| Skull | `item1167` | Cloak of Invisibility | `item241` |
| Teleport | `iconos/swirlW` | Trickster's Codex | `item663` |
| Wandering Soul | `item1169` | Life Sentence | `item1197` |
| Ashes of Suffering | `iconos/fireW` | Sorrow | `item1179` |

## Debug (temporary, `scenes/inventory/inventory.gd` and `scenes/inventory/debug_item_picker.gd`)

- **Switched back on 2026-12-04** (T-0140): the cheats obey **Ajustes → Debug tools** (`GameSettings.debug_tools`), the same flag as the numpad node, so there is no separate constant to flip. With the box unticked no key reaches the game.
- Since 2026-12-18 (T-0206), **`KP .` opens the item picker** (`DebugItemPicker`): a paused overlay with every `Items` `.tres` in `resources/` (sorted by localized name, 8 columns, scrollable). Clicking an item gives it at once (`Inventory.debug_give_item()`) and keeps the picker open; Esc or `KP .` again closes it. The random `KP 1` / `KP 2` keys are gone.
- `KP /` still empties inventory and passives. A path that no longer exists is skipped with a `push_warning` instead of silently doing nothing.
- `DebugTools` adds the bottom-left button `Apply T-0054 items` (2026-11-19). It calls `Inventory.debug_apply_t0054_loadout()`: clears both lists and equips the 11 passives + 3 consumables from T-0054, so all 14 can be tested at once.
- They are added directly (consumables to the 3 slots, passives to `PlayerPassives`); if all 3 slots are full, the picker shows `No free slot`.
- To remove it: delete `_handle_debug_key`, `_clear_debug_items`, `debug_give_item`, the T-0054 arrays, `debug_apply_t0054_loadout` and `DebugItemPicker`.

## Base fields (`Items`)

`id`, `item_name`, `description` (multiline), `icon`, `quality` (`Normal` / `Rare` / `Boss`),
`max_stack` 99, `value`. Consumables add `heal_amount`, `stamina_amount` and `duration`.

## Pending

- Final art pass: the assigned `item###.png` sprites can still be replaced.
- Assign the 19 passives without a drop to the appropriate enemies.
- Fragmento remains undefined and was not created.
- Swapping with a full bar (today it stays on the ground).
- Legacy root `player.tscn` without `Inventory`/`PlayerPassives` (unused, T-0004).
- `max_stack` and `value` are stored but unused.
