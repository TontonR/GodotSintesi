# UI — HUD, passive grid and inventory screen

_2026-10-15 · 2026-10-22 · branch `feat/skills-and-complex-passives` · 2026-11-06 · 2026-11-10 · 2026-11-13 · 2026-11-17 · 2026-11-19 · 2026-12-03 · 2026-12-04 · 2026-12-11 · 2026-12-18_

## One theme for every screen (2026-12-04, T-0143)

- `resources/ui/game_theme.tres` is the **only** source of panels, slots, buttons and type
  sizes: HUD, consumable bar, passive grid, inventory, shop, pause, settings, death screen,
  main menu, pickup tooltip, toast, world prompts and debug notice all read it. No screen
  keeps an inline `StyleBoxFlat` anymore and `resources/inventory/slot_*.tres` were deleted.
- Screens use typed variations: `Hud*` (panel, bars, meter, gold, small, page, toast, stats,
  debug), `ScreenWindow`, `SectionPanel`, `SectionTitle`, `PageLabel`, `Item*`, `SlotButton`,
  `SlotButtonSelected`, `ArrowButton`, `MenuAction`, `RowButton`, `MidButton`, `SmallButton`,
  `MenuTitle`, `Dialog*`, `Death*`, `SettingsHint`, `Shop*`, `Tooltip*`, `WorldPrompt`.
  Code only sets `theme` + `theme_type_variation`.
- Palette: plum `#13101C` panels, brass `#9B7642` borders on dialogs, slate `#4A445E`
  borders inside screens, ice `#8B9BB4` for selection and gold for values.
- Empty states: inventory preview shows `Empty` + "Pick up items in the world…", shop
  explains `No free slot` / `Not enough coins` and disables sold rows.
- Item quality colour (2026-12-18, T-0199): the `Boss` quality paints the inventory
  preview `ItemName` and the pickup tooltip `NameLabel` in electric cyan
  (`Items.quality_color()`); `Normal` and `Rare` keep the theme colour.
- Screens at 768×432: inventory 744×380, settings 700×392, pause 340×220, death 380×236.
  `tools/ui_probe.gd` (headless) checks every variation resolves and they fit; captures
  below come from `tools/ui_shot.gd` at the real size: main menu, HUD, inventory, pause,
  settings, shop and death (`docs/ui-*.png`).

![Main menu](ui-main-menu.png) ![HUD](ui-hud.png)

![Inventory](ui-inventory.png) ![Pause](ui-pause.png)

![Settings](ui-settings.png) ![Shop](ui-shop.png)

![Death](ui-death.png)

## HUD panels and bars (2026-12-03, T-0133)

- `HudPanel` (theme: dark 82 %, 2 px slate border, radius 2) backs the counter and the coins: `MetersPanel` (92×22, `PRESET_CENTER_TOP`, y 2) and `CoinsPanel` (4, 24)–(76, 44), both `mouse_filter = 2` so clicks still attack.
- `HealthBar` (−114, 6)–(−6, 24) and `StaminaBar` (−114, 26)–(−6, 38) use `HudHealthBar` / `HudStaminaBar` (near-black background, 2 px border and a 2 px light top edge on the fill), so they read over grass, snow and sand. HP keeps the `100 / 100` label inside (10 px + shadow); stamina has none.
- Coins: icon at (8, 27) 16×16 and `coins` from (28, 26) to (72, 43), gold (1, 0.93, 0.68), 12 px, shadow; the node name is still `UILayer/coins` for `player.gd`.
- `PassiveBar` starts at y 44 (right under the bars) and `PassivePageLabel` uses the `HudPage` variation, so the page counter is readable over the passive icons.

## HUD notices (`UILayer/Toast`, 2026-12-03, T-0124)

- One reusable `Label` centered under the meter counter (120×20 at y 30, 11 px, warm gold with shadow, `mouse_filter = IGNORE`), created by `Player._ensure_toast_ui()`.
- **Poison status (2026-12-04, T-0145)**: `UILayer/Poison` is a `HudSmall` `Label` at the bottom centre (180×16, `-44…-28`, acid green) built by `Player._ensure_poison_ui()`; it reads `POISONED 3s` while the status lasts and hides itself afterwards.
- `Player.show_toast(text)` writes it, ignores a repeat of the same visible text, and fades it after 1.1 s over 0.35 s. It is used by `item_pickup.gd` when `on_pickup()` / `Inventory.add_item()` returns false: `Inventory full` for consumables, `Cannot pick it up` for passives; both keys exist in EN/ES. The pickup stays on the ground and can be retried.


## Passive grid (`PassiveUI` · `UILayer/PassiveBar`)

- **6-column** `GridContainer` anchored top-right (under health/stamina), `grow_horizontal = 0` (adding rows widens it to the left) and `columns = 6`.
- **Order**: the newest is **top left** (`active_passives` is iterated in reverse within the visible page); rows grow downward.
- **Paging (2026-10-20)**: only **10 rows per page** (60 icons); **← / →** (`ui_left`/`ui_right`) change page with wraparound. The `Page X/Y` counter (`UILayer/PassivePageLabel`) is **above the grid** and only shows if there is more than one page. The arrows no longer move the player (only A/D + Space/W).
- 12×12 icons with alpha 0.55, `h/v_separation` 2. Refresh via `PlayerPassives.passives_changed` → `_refresh` (existing bind pattern).

## Stats panel (2026-11-05 · back on 2026-12-04, T-0151)

- `UILayer/StatsPanel`: **2-column** `GridContainer` anchored top-left at `position (5, 82)`, below the coin line so it doesn't cover it. `player.gd::_ensure_stats_ui()` creates it if missing, just like the health/stamina bars.
- **On by default again (T-0151)**: `Player.show_stats_panel` gates it and ships `true`; T-0133 had turned it off because it covered the world, but it is back on the left as part of the HUD. 9 px font with shadow and `modulate` alpha **0.6**; turn the export off when balancing. Six rows: `Damage`, `Atk. speed`, `Crit. damage`, `Crit. chance`, `Speed`, `Luck`; values in light gold, right-aligned.
- It only refreshes when something changes (`_stats_dirty`): it doesn't rewrite labels every frame. The values come from the player's `attack_speed`, `crit_damage`, `crit_chance`, `move_speed` and `luck`. Speed includes `_temporary_speed_bonus`; Crit. chance combines the base roll with passives exposing `display_crit_chance()` (Critical Amulet, active Vengeance).
- **Crit. chance turns red** (`_update_crit_color()`, `player.gd`) while the shown value sits above the base `crit_chance`, so a bonus from an item/passive reads as "not the base stat" instead of looking permanent.

## Coins (`UILayer/coins` + `UILayer/coin_icon`, 2026-11-12, T-0055)

- **Top-left with an icon**, not full-screen anchors: the label used `anchors_preset = 15` with centered text, so at 768×432 it sat at (10, 63) but on a bigger viewport (adaptive fullscreen) it slid down over the stats panel.
- `coin_icon` is a 16×16 `TextureRect` at (8, 27) with the first frame of `assets/coins/MonedaD.png` (an `AtlasTexture`, no animation).
- `coins` is a fixed-rect `Label` at (28, 26)–(72, 43), left-aligned, 12 px, gold with shadow (T-0133: it used to reach 120 px wide and collide with the old stats panel). It keeps the name and path `UILayer/coins` because `player.gd::_ensure_coins_ui()` looks it up by that path; the code-created fallback uses the same rect.
- Both are plain offsets from the corner, so the counter stays put at any viewport size and never covers the consumable bar (y 4..22) or the stats panel (y 82…). `add_coin()` rewrites the text and pops the label (1.28× scale, 0.18 s).

## Meter counter (`UILayer/Meters`, 2026-11-13, T-0061)

- Top-center `Label` (centered anchors on X, y 6…26, 16 px, white with shadow) with the blocks traveled: `0 m` at the spawn.
- `Game._process()` reads the player's X and asks `WorldGenerator.meters_at(x)`: the spawn is `spawn_tile_x()` (50 − `spawn_back_tiles` 8 = 42) × 16 + 8 = 680, so the walk starts at 0 and negative values mean the player went behind the spawn (the left barrier). The 8 tiles of flat start left behind the spawn are what the auto-walk out of the bush uses (T-0223).
- The text is only rewritten when the block changes, and it lives in `UILayer`, so it is hidden with the HUD during the initial fall. **2026-12-03 (T-0127):** the code and `meters_at()` existed but the `UILayer/Meters` node was missing from `game.tscn` (the editor can drop hand-added nodes), so nothing was drawn; the `Label` is back at top-center (120×20, 16 px, shadow, y 6). Headless probe: +160 px shows `10 m`.

## Day counter (`UILayer/DayLabel`, 2026-12-18, T-0193)

- `Game._ensure_day_label()` creates a `HudMeter` `Label` left of the meter panel
  (anchored center-top, x −154…−54, y 4…23, right-aligned, `mouse_filter = IGNORE`). It reads
  `DAY 1` / `DÍA 1` and advances with each completed day/night cycle (480 s = 5 min day +
  3 min night). Text comes from `hud.day` in `GameSettings.TRANSLATIONS` and refreshes on
  `DayNightCycle.day_changed` and `language_changed`.

## Cycle bar (`UILayer/CycleBar`, 2027-01-02, T-0222)

- `Game._ensure_cycle_bar()` creates a 100×7 `ProgressBar` right under `DayLabel`
  (anchored center-top, x −154…−54, y 26…33, `mouse_filter = IGNORE`). It fills from 0
  to 1 over the 480 s cycle (`DayNightCycle.cycle_progress()`) and wraps at dawn.
- The fill is `HudCycleBar` (sun gold) during the day and switches to `HudCycleNightBar`
  (night blue) when `DayNightCycle.in_night_half()` is true. Both variations live in
  `game_theme.tres`; `Game._update_cycle_bar()` only swaps the variation at the boundary.
- It stays on screen inside a castle too (the day clock keeps running), unlike the
  meters label, which is hidden by the dungeon.

## Inventory screen (`scenes/inventory/inventory_screen.tscn` · `scenes/inventory/inventory_screen.gd`)

- **Opening**: `inventory` action = **Tab** or **I** (new in `project.godot`); **Esc** or **I** closes. With the screen open, **Tab toggles between column 1 and 2** (it doesn't close). **Pauses the game** (`get_tree().paused = true`; the screen lives with `process_mode = ALWAYS` and `_exit_tree` makes sure not to leave the tree paused).
- **3-column layout (2026-10-20, adjusted 2026-11-10)**: left = player portrait (copy of `SpritePivot/AnimatedSprite2D`, `idle` animation) + **Consumables** (3 slots, keys 1-3); center = **Collectables**; right = detail/preview. Each column is a `PanelContainer` with a **fixed width** (168/272/232 px) and its own outline, so it doesn't resize with content. Centered 744×380 window + dimmed background.
- **Doubled (2026-11-06)**: the viewport became 768×432 (T-0010) and the inventory kept the measurements from the 384×216 one. Everything was doubled in `inventory_screen.tscn`: window, margins (16/8), radii (12/8), borders (2), separations (20 and 8), portrait (144×104) and page sliders (32×32). **Fonts are small on purpose (2026-11-17, T-0072)**: headers 13, page counter 11, item name 15, description 12, preview icon 96; `ItemDescription.clip_text = true` so a long text is clipped to the panel instead of growing the window (without it the window's minimum height went from 248 to 404 px). In `inventory_screen.gd`: `SLOT_SIZE` 40×40 and `COLLECTIBLE_SLOT_SIZE` 32×32.
- **Collectables = the active passives** (`PlayerPassives.active_passives`, simple or complex, the same as in the HUD). **Paged**: 6-column `GridContainer` × **6 rows per page** (36/page, 16×16 buttons); the header shows **"Collectables"**, the **X/Y** counter and the **← / →** arrows right next to it.
- **Right** (right panel): 96 px icon, **name** and **description** of the selected item. The yellow stats line (`ItemStats` label, its `ItemStats` theme variation and the `inv.stat_*` translation keys) was **removed on 2026-12-16 (T-0180)**: with `"prop" in item` it printed placeholder/zero values like `Velocidad: +%g px/s`, and the descriptions already state the effect.
- **GUI**: the structure (panels, labels and grids) lives in the `.tscn`; the code only instantiates/fills the dynamic slots (`InventorySlot`) and binds the `Inventory`/`PlayerPassives` data.
- **Slots (2026-11-17, T-0072)**: `InventorySlot` (`scenes/inventory/inventory_slot.tscn`) is a reusable `Button` with the `SlotButton` / `SlotButtonSelected` variations of the shared theme and **`expand_icon = true` in the scene**: the slot keeps its size and the icon scales to fit. Some icons are 32×32 (`Icon12`, `Icon19`, `Icon34`, `sanguine_ruby`) and used to stretch the slot and the HUD bar; the HUD is a fixed 18×18 and the inventory 40×40 (32×32 for collectables). `InventoryScreen` instantiates it via `@export var slot_scene` and `_refresh()` only fills the icon/selection; **HUD**: `InventoryUI` instantiates the same slot with `preload` for the 3 consumables, without creating buttons by hand in `game.tscn`.
- **Selection (2026-10-20, adjusted 2026-11-10)**: mouse (click on the slot), **A/D** previous/next within the active column and **W/S** up/down within the active column (left: a single row of consumables; center: grid rows). **Tab** toggles between column 1 and 2; column 3 (preview) can never be selected. Highlight = 1 px blue border, same width as the normal one (the slot doesn't change size) and **keeps the blue on mouse hover**. **Pages**: **← / →** and **Q** (previous/left) / **E** (next/right) change page and select the first collectable; the **← / →** buttons are in the header, next to "Collectables". Empty slots = disabled buttons with the same background; `focus_mode = NONE` (Tab is handled by hand to toggle columns).
- **No** use/equip buttons (not requested). Keys 1-3 do not respond while it's open (the pause blocks them). It remounts with `slots_changed`/`passives_changed` only if it is visible.

## Main menu (2026-11-03)

- `scenes/main_menu.tscn` + `scripts/ui/main_menu.gd`, now `run/main_scene` in `project.godot`. The game is called **OffBeaten Path** (`config/name`).
- Background: the same parallax as the game (clouds, mountains and two layers of pines, `z_index` -100) over the sky, which is the project's `default_clear_color`.
- **Camera at the spawn point (2026-11-10, T-0047; spawn moved back 2027-01-02, T-0223)**: `Camera2D` has `position (680, 773)` **and** `offset (60,-70)`, which is the in-game framing before 2026-11-18 (the player's camera now sits 32 px higher, `(60,-102)`, T-0074; the menu keeps its own). `Parallax2D` moves each layer by camera position × `scroll_scale`, so a camera at (0,0) left the two pine layers 116 px apart relative to each other and sky showed between them while the in-game spawn looked right. The values are the in-game camera at rest on the spawn: x = `spawn_tile_x()` 42 × 16 + 8 = 680; y = ground row (`base_height` 50) × 16 − half the player collider (17 × 3.2 / 2 = 27.2) = 772.8 → 773. If those exports or the collider change, the menu background drifts again and the menu looks like a different screen.
- UI in `CanvasLayer` 10: centered `VBoxContainer` with the title (44 px Label, shadow) and **New Game / Continue / Load / Settings / Help / Quit**. `NewGame` is focused on start, so Enter/Space work; arrows move between buttons. The VBox separation is 10 px so six visible buttons (when Continue exists) still fit 768×432.
- **Help (2027-01-01, T-0219; redesigned in T-0220; expanded in T-0221)**: `scenes/ui/help_panel.tscn` + `scripts/ui/help_panel.gd` (`class_name HelpPanel`), instanced as `Menu/HelpPanel`. The **Help / Ayuda** button hides the layout and opens the 744×408 modal with a scrollable guide in EN/ES (`help.*` keys: subtitle, goal, controls, world/progression, days/nights, structures, combat, bosses, items and saving); static labels use `metadata/locale_key` and refresh on language change. `Back` or **Esc** closes it, emits `closed` and returns focus to Help.
  - **T-0220 visual hierarchy**: each section lives in a `HelpCard` (`SectionPanel`-style card) with a 176×96 animated preview on the left and text on the right. `HelpPanelTitle` is 28 px, `HelpSectionTitle` is **20 px in gold** (no longer the 13 px `SectionTitle`, which made section headings smaller than the 16 px body), and `HelpBody` is 14 px light cream. Everything still comes from `game_theme.tres`; `tools/ui_probe.gd` checks the four new variations and the 744×408 size.
  - **Animated previews**: `scripts/ui/help_preview.gd` (`class_name HelpPreview`) plays a horizontal spritesheet as an `AtlasTexture` region at 12 fps (24 or 30 frames) with nearest filtering, only while visible. Godot has no native GIF playback, so `tools/help_gifs.py` generates both the in-game sheets (`assets/ui/help/help_*_sheet.png`) and the equivalent looping GIFs (`docs/ui-help-*.gif`) from the project's own sprites: goal/distance, controls, world, days/nights (5 min day, 3 min night), structures (castle, dungeon stairs, merchant stall, crate), combat/parry, bosses (telegraph, parry, drop), items (consumables, passive chip, loot) and saving.
  - **T-0221 smoothness**: previews loop with edge fades and eased/periodic motion instead of hard cuts: world scrolls by whole periods, night blends continuously, enemies fade/squash with particles, item icons materialize inside slots (never crossing the HUD), and saves fade through dark between pause, slots and menu. Boss and enemy health bars drain smoothly. `help_items` no longer covers the shop (moved to Structures) and the item card is now **Items / Objetos**. Only some bosses have an exclusive passive (confirmed Venom Bloom and Storm Capacitor), so the copy says those always drop with their boss rather than claiming every boss drops one.

![Help previews](ui-help-goal.gif) ![Help controls](ui-help-controls.gif)

![Help world](ui-help-world.gif) ![Help days](ui-help-days.gif)

![Help structures](ui-help-structures.gif) ![Help combat](ui-help-combat.gif)

![Help bosses](ui-help-bosses.gif) ![Help items](ui-help-items.gif)

![Help saving](ui-help-saves.gif)
- **Seed dialog (2026-11-10, T-0048)**: New Game hides the buttons and shows `Menu/SeedDialog` (a `PanelContainer` styled like the settings panel): title, a `LineEdit` with `Empty = random`, and **Back** / **Start**. Enter starts too, **Esc** goes back. An empty field or text that is not an integer means random. The number is stored in `SaveGame.pending_seed` (static, like `pending_load`) because the scene change happens after; `WorldGenerator._ready()` consumes it and clears it. The debug overlay shows the live seed, so typing it back reproduces the world. When the three slots are taken, **Start** opens `Menu/LoadDialog` in overwrite mode instead of starting.
- **Run slots (2026-11-13, T-0060)**: three overwritable runs in `user://run_slot_1.cfg` … `run_slot_3.cfg` (`SaveGame.SLOT_COUNT`). **Continue** loads `SaveGame.latest_slot()` (the file written most recently, i.e. the last run closed) and only appears when there is at least one save. **Load** opens `Menu/LoadDialog`: three rows with `Slot N — M m · C coins` (empty ones disabled), `Erase` to free a slot and `Back`/Esc to close. **New Game** asks for the seed and writes into the first free slot; if the three are taken, **Start** opens the same dialog in overwrite mode (`No free slots — overwrite which run?`) with every slot enabled and `Erase` hidden, and the chosen run is erased the moment the new one starts (a crash or death before the first save cannot bring it back). The new Game root (`scripts/game.gd`) applies the loaded data; starting a run cancels any pending load.
- **Settings (2026-11-10, VFX 2026-11-26)**: `scenes/ui/settings_panel.tscn` + `scripts/ui/settings_panel.gd` (`class_name SettingsPanel`), instanced both here and in the pause menu. Hidden until Settings is pressed, closes with `Back` or **Esc** and emits `closed`. It started with four rows (window mode, resolution, leaf particles, enhanced VFX physics) and since T-0101 it is the **two-column** panel described in § Settings, language and controls: video adds VSync, FPS cap, graphics quality and the debug switch, gameplay adds language and key remapping. Everything applies immediately; display goes to `[display]`, the VFX toggles to `[vfx]` through the `VfxSettings` autoload, and the rest to `[video]`/`[language]`/`[input]`/`[debug]` through `GameSettings`.
- **Window handling (2026-11-10, T-0046)**: `window/stretch/mode="canvas_items"` and `content_scale_stretch = 1` (`integer`) never change. The panel changes the OS window (`window_set_mode()` / `window_set_size()`) **and the size of the game viewport** (`_apply_layout()`). Fullscreen reads `screen_get_size()`, windowed uses the chosen size; the viewport becomes `size / factor`, with `factor` the largest whole pixel size that still leaves 768×432 for the UI (`_best_factor()`). Every art pixel is exactly `factor` screen pixels, so the texel size is constant (no shimmer) and the leftover space is **more visible world, never black bars**. At most `factor - 1` px is left when the size is not divisible (1 px at 2×, e.g. the 1079-tall borderless window). Since 2026-12-06 the saved mode is applied when the main menu's panel loads, so the game boots fullscreen, and `Fullscreen` falls back to plain `WINDOW_MODE_FULLSCREEN` when the driver refuses exclusive (D3D12/DXGI). Window mode changes are **ignored while the editor runs the game in its embedded Game tab** (Godot 4.4+ default: `Embedded window only supports Windowed mode`); set Game → embed mode → **Disabled** to test fullscreen from F5.
- **Why not fractional (T-0045)**: forcing `fractional` to fill the screen was what made the mountains judder — at 2.5× the nearest-filtered texels change size every frame. Integer + adaptive viewport gets a full screen and crisp pixels at the same time.
- Resolution list (2026-11-10, T-0046): 18 window sizes (`1024×576` … `3840×2160`, including `1366×768`, `1680×1050`, `1920×1200`, `2560×1600` and `3440×1440`), filtered to those that fit in the usable screen area and disabled outside windowed mode. A size saved by an older build is validated against the list and falls back to 2×.
- Side effects of a viewport bigger than 768×432: HUD anchors stay at the corners, the inventory (744×380) still fits, and the code that reads `get_visible_rect()` (`day_night`, `biome_particles`, ghost teleport, item pickups) adapts on its own.
- No fades: New Game/Continue call `change_scene_to_file("res://scenes/game.tscn")` directly (the transition black was removed on 2026-11-03).
- `MountainBase`: `ColorRect` child of `mountains` (local and 62 → 400, 2064 px wide), so no sky shows below the range. Since 2026-11-03 it is also in `game.tscn`: the flat band is always visible, in the menu and in-game. In the menu it keeps `#283D43`; in-game it follows the biome (2026-11-10): `WorldGenerator.base_tint_paths` points to it and `_update_biome_tint()` sets its `color` to the biome's `forest_color` darkened 0.35, so the meadow reproduces `#283D43` and the red forest/snow shift with the rest of the background. The day/night cycle still darkens it along with the whole `mountains` node.
- The game starts with the fall from the sky (`FallIntro`, see `docs/world.md`).

## Debug overlay (2026-11-10, T-0048)

- `scripts/debug_tools.gd` (`debug_tools` node in `game.tscn`) creates `UILayer/DebugHint`, an 11 px label anchored to the **bottom left** (alpha 0.75 + shadow) with two lines:
  - `speed x1 · immortal no · numpad or Ctrl+0-9 · Ctrl+1 respawn dummy · Ctrl+2 boss arena` (the keys), and
  - `pos 808, 773 · tile 50, 48 · chunk 2,0 · seed 12345 · diff 1.00x`: the player position in pixels (rounded), the same in tiles (`floori(px / 16)`), the chunk, the seed of the run (`WorldGenerator.current_seed()`, random when the menu field was left empty) and the current enemy spawn difficulty (T-0128).
- The second line is rebuilt in `_process` and only written to the label when it changes, so standing still costs nothing and the seed is readable without stopping.
- **T-0054 button (2026-11-19)**: `DebugTools` also creates `UILayer/DebugLoadoutButton` above the hint, bottom-left. `Apply T-0054 items` calls `Inventory.debug_apply_t0054_loadout()`: it clears inventory/passives and equips the 11 passives + 3 consumables of T-0054. The button text changes to `T-0054 applied` for 1.2 s.
- `DebugTools` spawns `TrainingDummy` 96 px right of the spawn (see `docs/enemies.md`).

## Pause menu (2026-11-10)

- `scenes/ui/pause_menu.tscn` + `scripts/ui/pause_menu.gd` (`class_name PauseMenu`), instanced in `game.tscn` as `PauseMenu` (CanvasLayer 20, `process_mode = ALWAYS`). Hidden until **Esc** (`ui_cancel`). Buttons: **Resume**, **Settings** (same `SettingsPanel`) and **Save and quit**.
- It pauses the tree (`get_tree().paused = true`) and `_exit_tree` un-pauses it as a safety net. While the inventory screen is open the tree is already paused and Esc belongs to it: the pause menu returns without handling it, so the inventory closes first.
- While the player is dead it ignores Esc (the death screen owns the finished run) and `Save and quit` skips the save (see T-0059).
- `Save and quit` saves the run into its slot (see below) and loads `scenes/main_menu.tscn`.

## Death screen (2026-11-13, T-0059)

- `scenes/ui/death_screen.tscn` + `scripts/ui/death_screen.gd` (`class_name DeathScreen`), instanced in `game.tscn` as `DeathScreen` (CanvasLayer 30, `process_mode = ALWAYS`), hidden until the run ends.
- The player's `died` signal (emitted at the end of `_die()`) reaches `Game._on_player_died()`: it erases the run slot right away, waits `DEATH_DELAY` (1.4 s) for the death animation and freezes the tree with the screen. There is no revive, retry or continue.
- `Game._ensure_death_screen()` instances `scenes/ui/death_screen.tscn` when the scene does not carry the node: the open editor resaves `game.tscn` and dropped the hand-added node once, so death ended in silence (found 2026-11-13).
- Shows `You died`, `The run is over.`, the seed and coins of the run, and **Exit to title** (returns to the main menu; there is no quit-to-desktop button). `_exit_tree` un-pauses as a safety net.

## Run slots (2026-11-10, slotted 2026-11-13)

- `scripts/save_game.gd` (`class_name SaveGame`, static) writes the current slot (`user://run_slot_N.cfg`) in `[run]` (seed, position, health, stamina, coins), `[inventory]`, `[passives]` (resource paths) and `[world]` (killed-enemy and collected-coin spawn ids).
- On Continue, `pending_load` + `data` are static so they survive `change_scene_to_file()`: `WorldGenerator._ready()` uses the saved seed and restores the spawn ids before instancing chunks; `FallIntro` skips itself; `Game._ready()` (root `scripts/game.gd`) re-equips passives, restores inventory with `Inventory.restore_from_save()`, puts the player at the saved position (camera `reset_smoothing`) and sets health/stamina/coins with `Player.restore_run_state()`.
- The slot is chosen in the menu and kept in `SaveGame.current_slot` (0-based). Continue/load set it, New Game sets it to the first free slot (or to the run chosen in the overwrite prompt), and `Save and quit` writes there; if it is unset (scene run from the editor) `save_run()` falls back to the first empty slot. A player with 0 health is never written.
- `latest_slot()` compares the files' modification times (no extra bookkeeping) and drives Continue; `has_free_slot()`/`first_free_slot()` decide whether New Game starts directly or asks which run to overwrite.
- `[run] meters` stores the blocks traveled (`WorldGenerator.meters_at()`); `slot_summary()` falls back to the saved position for slots written before that key existed.
- A dead run is erased by the death screen, so it cannot appear as Continue or be revived by reloading an older save; the pause menu also skips saving when `player.is_dead()`.
- Not saved: passive internal state (levels/timers), live enemies that had not been killed, and the day/night clock. Saving only happens from the pause menu.

## Language convention (2026-10-15)

- **In English**: identifiers (functions/vars/constants/enums), `@export`, `@export_group` titles and `##` doc (what the inspector shows).
- **In English**: regular `#` comments, UI text (labels, `.tres`) and `docs/`.
- Refactor scope: objects/inventory/UI/passives/loot systems — `item_pickup.gd`, `scenes/inventory/inventory.gd`, `scenes/inventory/inventory_ui.gd`, `passive_ui.gd`, `scenes/inventory/inventory_screen.gd`, `player_passive.gd`, `collectables/*`, `loot_drop_item.gd`. **Untouched**: `player.gd`, `enemy_base.gd`, `world_generator.gd`, `ghost*.gd`.

## Settings, language and controls (2026-11-27, T-0101)

- `SettingsPanel` now has two columns: **Video** (window mode, resolution, VSync, FPS cap,
  graphics quality, leaf particles, enhanced VFX physics, debug tools) and **Gameplay**
  (language, the remappable keys and `Reset keys`). It is the same scene in the main menu
  and in the pause menu, 680×380 px, and the controls list scrolls inside the panel.
- `scripts/game_settings.gd` (`class_name GameSettings`) owns `[video]`, `[language]`,
  `[input]` and `[debug]` of `user://settings.cfg`. It is **not** an autoload: it is a lazy
  singleton (`GameSettings.get_instance()` adds the node to the tree on first use), so an
  open editor does not need `project.godot` reloaded. Every writer loads the file before
  saving, so `[display]` (the panel) and `[vfx]` (`VfxSettings`) survive.
- **Video**: VSync (`Off`/`On`/`Adaptive` → `DisplayServer.window_set_vsync_mode()`), FPS cap
  (`30`/`60`/`120`/`144`/`Unlimited` → `Engine.max_fps`) and graphics quality. Both apply at
  startup and on change; low quality halves the particle budget through
  `SpriteFusionAmbient.spawn_chance` (ambient leaves/snow and the layer behind the terrain)
  and `Fx._burst()`. Low also hides the optional combat FX entirely (poison, night
  fireflies, electric and elemental boss effects; T-0190): they follow this setting with
  no switches of their own, so the panel keeps only `Leaf particles`,
  `Enhanced VFX physics` and `Debug tools`.
- **Language** (`English`/`Español`): `GameSettings.TRANSLATIONS` is the dictionary (English
  first, Spanish second). Static labels and buttons carry a `metadata/locale_key` in their
  scenes and `localize_tree()` re-applies them on any switch; texts built in code (slot
  rows, shop, prompts, stats panel, page counters) either set the same metadata or rebuild
  on `language_changed`. Nothing restarts.
- **Coverage (2026-12-11, T-0166)**: a switch now also covers the **58 items**
  (`item.<id>.name` / `.desc`, resolved by `Items.localized_name()` /
  `localized_description()` with `tr_key_or()` falling back to the English text),
  `POISONED`, the castle's `Floor` / `Boss` bar and
  the debug overlay and its T-0054 button. `InventoryScreen`, `ItemPickup`,
  `DungeonLayer` and `DebugTools` listen to `language_changed`, so an open preview, a
  tooltip lying on the ground or the boss bar relabel without reopening anything. A new
  item with no entries keeps showing its `.tres` text instead of a raw key.
- **Controls**: the remappable actions are `movement` (right, then left), `attack`
  (left click), `guard` (right click, then E), `interact`, `inventory` (Tab, then I) and
  `use_slot_1..3`. The defaults are captured from `project.godot` before any override is
  applied; a remap replaces one key or mouse button event (mouse events are encoded as
  negative button indexes) and removes the same code from the other slot of that action
  (movement can never put both directions on one key). They are stored as
  `[input] bindings`, applied to `InputMap` live and restored by `Reset keys`. While
  capturing, the next pressed key or mouse button is taken (`Esc` cancels); capture runs
  in `_input` so mouse buttons are seen before the UI swallows the click.
- **Debug tools**: the numpad node is no longer "deleted or inspector-only". The checkbox
  saves `[debug] tools` and   `DebugTools` reacts live (`_set_active`): on builds the notice
  and listens, off frees the notice and resets `Engine.time_scale`. It ships off, so the
  notice still cannot appear by accident. The same flag arms the inventory item cheats
  (`KP .` opens the item picker, `KP /` clear, T-0140/T-0206), which used to be a separate
  `DEBUG_TOOLS` constant stuck at `false`. The picker reuses the inventory slot button and
  `ScreenWindow`/`SectionTitle` variations of `game_theme.tres`.

## New Game: corte exacto con el menú (2026-11-27, T-0112)

- La cámara del menú usa el `offset` real del jugador, `(60, -102)`. Con `-70` el primer frame del mundo salía 32 px más alto y el cambio de escena se notaba.
- `FallIntro` ya no sigue al jugador con la cámara: la deja clavada en el punto de aterrizaje (la vista del menú) y el jugador cae desde fuera del encuadre. `_cam_y` se siembra con esa altura para devolver el control sin arrastre.
- El clima (`SpriteFusionAmbient`) construye su pool un frame diferido, cuando el mapa y los biomas ya existen: antes los primeros frames podían nevar en el prado.
- Capturas de comprobación: cielo y montañas alineados entre menú y primer frame (diferencia media 0–1,8/255); el suelo y la decoración solo aparecen en la partida, por diseño.
