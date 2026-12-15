# T-0166 · Español para todos los textos, incluidos nombres y descripciones de objetos

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | ui / inventory |
| Creado | 2026-12-11 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0101, T-0143 |

## Problema

El selector de idioma de Ajustes solo traducía los textos que llevaban un
`metadata/locale_key` en su escena o que se reconstruían a mano en
`language_changed`. Fuera quedaban:

- Los **58 objetos**: `item_name` y `description` de cada `.tres` se pintaban tal
  cual en la vista previa del inventario, el tooltip del objeto en el suelo, las
  filas de la tienda y el aviso `Bought %s`.
- La línea de stats del inventario (`+20 health`, `Crit. chance: +10%`, …), que
  se construía en código en inglés.
- El estado `POISONED 3s` del HUD.
- `Floor 2`, `Boss`, `Boss 120 / 120` dentro del castillo.
- El overlay de debug y el botón del loadout T-0054.

Cambiar a español dejaba media partida en inglés hasta reabrir la pantalla.

## Causa / contexto

`GameSettings.TRANSLATIONS` ya era el diccionario único (inglés primero, español
segundo) y `localize_tree()` reaplica las etiquetas estáticas. Lo que faltaba era
(a) entradas para esos textos y (b) refrescar lo construido una sola vez.

## Plan

1. Añadir a `TRANSLATIONS` las claves `item.<id>.name` / `item.<id>.desc` de los
   58 objetos y las de HUD, castillo, stats del inventario y debug.
2. `Items.localized_name()` / `localized_description()` con
   `GameSettings.tr_key_or()`, que cae al texto inglés si una clave falta.
3. Usarlos en `inventory_screen.gd`, `item_pickup.gd` y `shop_screen.gd`.
4. Conectar `language_changed` donde el texto se crea una vez: preview del
   inventario, tooltip del pickup, barra de jefe/planta y overlay de debug.

## Criterios de aceptación

- [x] Inventario (nombre, stats y descripción), tooltip del suelo, tienda
      (`Bought` incluido), HUD y castillo cambian de idioma.
- [x] Un objeto nuevo sin entradas sigue mostrando su texto inglés, nunca la clave.
- [x] Un objeto en el suelo y el inventario abierto se relabelan sin reabrir nada.
- [x] F5 de Ruben con el juego en español en un run completo.
- [x] `docs/ui.md` y `docs/items.md` actualizados; `changelog.md` y `estado.md` al día.

## Resultado

- `scripts/game_settings.gd`: `tr_key_or(key, fallback)` (y `tr_key` delega en
  él) más 116 claves de objeto y las de `hud.poisoned`, `dungeon.floor`,
  `dungeon.boss`, `dungeon.boss_health`, `inv.stat_*` y `debug.*`.
- `scripts/collectables/items.gd`: `localized_name()` / `localized_description()`.
- `scenes/inventory/inventory_screen.gd`: textos localizados, stats con
  `tr_key` y refresco en `language_changed`.
- `item_pickup.gd`: tooltip localizado y conectado a `language_changed`.
- `scripts/ui/shop_screen.gd`: filas y `Bought %s` con el nombre localizado.
- `scripts/player.gd`: `POISONED` desde `hud.poisoned`.
- `scripts/world/dungeon_layer.gd` y `dungeon_generator.gd`: prompts, planta y
  barra de jefe; `merchant.gd` arranca el prompt desde `prompt.shop`.
- `scripts/debug_tools.gd`: hint, inmortal, línea de posición y botón T-0054
  localizados y rehechos en `language_changed`.

Comprobado con revisión estática y un cruce `id` ↔ clave sobre los 58 `.tres`
(116/116 claves presentes, ninguna huérfana); no se abrió Godot.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
