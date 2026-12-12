# T-0140 · Objetos menos imantados y cheats de ítems de vuelta

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | inventory / fx |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0138, T-0005, T-0107, T-0002 |

## Problema / petición

Dos cosas de Ruben tras probar los efectos:

1. El imán de los **objetos** salta desde demasiado lejos: un consumible o una pasiva del
   suelo sale volando hacia el jugador a 44 px, más o menos donde aparece el tooltip.
2. Quiere de vuelta los **cheats de dar coleccionables y consumibles** del numpad.

## Causa / contexto

- El imán de T-0138 usa `item_pickup.gd:magnet_radius = 44`, el mismo orden que la moneda
  (40) aunque el objeto se tiene que estar casi pisando.
- Los cheats (`KP 1`, `KP 2`, `KP /`) siguen en `scenes/inventory/inventory.gd`, pero estaban
  detrás de `const DEBUG_TOOLS: bool = false` (T-0005, 2026-11-27), un interruptor aparte del
  que ya existe en **Ajustes → Debug tools** para el resto del numpad.

## Plan

1. Bajar `magnet_radius` del objeto y actualizar docs.
2. Quitar la constante y leer `GameSettings.debug_tools`, el mismo flag que `DebugTools`.
3. Avisar con `push_warning` si una ruta de la lista ya no existe, en vez de fallar en
   silencio.
4. Documentar en `docs/items.md`, `docs/player.md`, `docs/ui.md` y `README`.

## Criterios de aceptación

- [ ] En F5, un objeto del suelo no arranca hasta que el jugador está prácticamente encima.
- [ ] Con **Debug tools** activo, `KP 1` da un consumible, `KP 2` una pasiva y `KP /` vacía
  inventario y pasivas; con la casilla apagada no pasa nada.
- [x] Docs y README actualizados.
- [x] Entrada en `changelog.md` y `estado.md`.

## Resultado

- `item_pickup.gd`: `magnet_radius` 44 → **24 px** (radio de recogida por contacto: 16). La
  moneda se queda en 40.
- `scenes/inventory/inventory.gd`: fuera `DEBUG_TOOLS`; `_unhandled_input` mira
  `GameSettings.get_instance().debug_tools`, así que el mismo interruptor de Ajustes arma
  también los cheats de ítems. `_give_debug_item()` avisa y sale si el `.tres` no carga.
- Comprobado que las 53 rutas de las cuatro listas (`_DEBUG_CONSUMABLES`, `_DEBUG_PASSIVES`,
  `_T0054_PASSIVES`, `_T0054_CONSUMABLES`) existen todas. Sin Godot: la tecla en partida y el
  radio nuevo quedan para el F5.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
