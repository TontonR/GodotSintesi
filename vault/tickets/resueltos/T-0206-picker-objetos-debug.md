# T-0206 · KP . abre un selector de objetos debug

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | inventory / ui |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0140 |

## Problema

Con Debug tools activo, los objetos de prueba salían aleatorios (`KP 1` un consumible,
`KP 2` una pasiva) y `KP .` solo saltaba al castillo. Ruben quiere elegir a mano qué
consumible o pasiva coger.

## Plan

1. `DebugItemPicker` (`scenes/inventory/debug_item_picker.gd`): rejilla con todos los
   `Items` `.tres` de `resources/`, ordenada por nombre, en pausa; clic para dar el objeto
   y mantener el selector abierto; Esc o `KP .` cierra.
2. `KP .` en `DebugTools` abre/cierra el selector; `Ctrl+.` conserva el salto al castillo.
3. `Inventory.debug_give_item()` público en lugar de `_give_debug_item()`; fuera las
   listas y claves aleatorias `KP 1` / `KP 2`; `KP /` sigue vaciando todo.
4. Textos EN/ES en `GameSettings`, docs (`items`, `player`, `ui`, `passives`, `README`).

## Criterios de aceptación

- [x] Con Debug tools activo, `KP .` abre el selector pausado y permite coger consumibles
      y pasivas concretos; Esc o `KP .` cierra y reanuda.
- [x] `docs/*.md` actualizados; ticket, changelog y estado al día.

## Resultado

Hecho en `feat/debug-item-picker`: `DebugItemPicker` con la rejilla de los 60 `.tres` de
objetos, `DebugTools._toggle_item_picker()` en `KP .`, `Ctrl+.` sigue en el castillo,
`Inventory.debug_give_item()` devuelve si había hueco, `KP 1`/`KP 2` aleatorios eliminados,
traducciones EN/ES y docs/vault. Sin F5.
