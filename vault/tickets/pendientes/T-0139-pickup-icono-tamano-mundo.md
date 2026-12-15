# T-0139 · Tamaño uniforme de los iconos de pickup en el mundo

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `opencode-jorge` |
| Sistema | inventory / mundo |
| Creado | 2026-12-11 |
| Actualizado | 2026-12-11 |
| Relacionado | T-0138 |

## Problema

El usuario ve el **collar de huesos** (pickup de *Wolf Fang*, `resources/colmillo_lobo.tres`
→ `assets/items/iconos/Icon34.png`) **demasiado grande en el mundo**: sale el doble que el
resto de objetos soltados.

`item_pickup.tscn:36` tiene `Sprite2D.scale = Vector2(2, 2)` para que los iconos de 16×16
se dibujen a 32 px. Cuatro iconos ya son 32×32 (`Icon12` Wolf Claws, `Icon34` Wolf Fang,
`slime potion.png` Mucus Potion, `sanguine_ruby` Sanguine Ruby — la misma lista de
`docs/ui.md`) y con esa escala fija salen a **64 px**.

## Causa / contexto

En el HUD y el inventario esto ya se resolvió con `expand_icon` (T-0072, `docs/ui.md`).
El pickup del mundo pinta `item.icon` a tamaño nativo y solo hereda la escala fija de la
escena, así que cualquier textura mayor que 16×16 se ve el doble de grande que las demás.

## Plan

1. `item_pickup.gd`: const `WORLD_ICON_SIZE` (32 px) y `_fit_icon_to_world_size()`, que
   fija `sprite.scale = WORLD_ICON_SIZE / max(textura)`; se llama en `_ready()` junto al
   pintado del icono. Los iconos de 16×16 siguen a ×2 (sin cambio visual).
2. `docs/loot.md`: bullet en *Pickup physics* con el 2026-12-11.
3. Vault: ticket, `bitacora.md`, `roadmap.md`, `changelog.md` y `estado.md`.

## Criterios de aceptación

- [ ] Todo pickup mide 32 px en el mundo, sea cual sea el tamaño de su textura.
- [ ] Los iconos de 16×16 no cambian de tamaño.
- [ ] `docs/loot.md` documenta el ajuste.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Hecho el 2026-12-11 en la rama `enemy-changes` (commit de T-0139):

- **`item_pickup.gd`**: nueva const `WORLD_ICON_SIZE = 32.0` y
  `_fit_icon_to_world_size()`, llamado en `_ready()` justo después de
  `sprite.texture = item.icon`. Fija `sprite.scale = 32 / max(textura)`: los iconos de
  16×16 siguen a ×2 (idéntico a antes) y los de 32×32 bajan a ×1, así **todo pickup mide
  32 px en el mundo**. Si la textura no tiene tamaño, se queda la escena.
- **`docs/loot.md`**: bullet *Same size for every drop (2026-12-11, T-0139)* en
  *Pickup physics*.
- **Vault**: `bitacora.md`, `roadmap.md`, `changelog.md`, `estado.md`.
- **Comprobado**: estático (los 16×16 siguen con `scale` 2, los cuatro 32×32 pasan a 1).
  **Sin F5**: falta ver el collar de huesos (y el resto de drops) a tamaño normal en el mundo.
