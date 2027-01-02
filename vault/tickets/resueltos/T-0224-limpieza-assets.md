# T-0224 · Limpiar los assets que no se usan

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `chore` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | repo |
| Creado | 2027-01-02 |
| Actualizado | 2027-01-02 |
| Relacionado | T-0111 |

## Problema

`assets/` tenia 1991 archivos sin contar `.import`: packs crudos completos, cientos
de iconos de objeto y pociones que ningun `.tres` referencia y `.DS_Store` de map.
La mayoria no se usa y pesa en el repo.

## Plan

1. Auditar todos los archivos de `assets/` contra referencias de scripts, escenas,
   recursos, tools y las tablas de audio (`scripts/audio/*.gd`).
2. Borrar packs crudos, iconos y pociones sin uso, frames sueltos, tiles sin uso y
   `.DS_Store`, tambien sus `.import`.
3. Dejar documentado el layout y el criterio; anadir `.local/` a `.gitignore`.
4. Verificar que ninguna ruta `res://assets/` del codigo queda rota.

## Criterios de aceptación

- [x] Sin referencias rotas a `res://assets/` en scripts, escenas y recursos.
- [x] `docs/assets.md` creado e indexado en `AGENTS.md`.
- [x] Entrada en `changelog.md`, `bitacora.md` y `estado.md`.

## Resultado

Se borraron 1640 archivos (mas sus `.import`): packs `assets/19+ icons/`,
`assets/mystic_woods_free_2.2/`, `assets/Tiny RPG Character Asset Pack 01 v2.0 -Free
Soldier&Orc/` y `assets/old_map/`; 1211 archivos sin uso en `assets/items/`, 246 en
`assets/potions/` (quedan los 7 referenciados), 29 frames de enemigos, 2 del jugador,
1 moneda, 30 de `assets/map/` (incluidos `.DS_Store`) y 2 iconos sueltos. Quedan 351
archivos (167 MB, casi todo audio usado). No se reorganizo nada ni se toco
`assets/downloads/` (ignorado) ni `assets/vfx/spritefusion/` (fuentes y licencia de
las recetas). `assets/map/structures/dessert_tiles.png` se queda por T-0111.
Verificado con auditoria de `res://assets/` (0 rutas rotas); sin Godot/F5.
Rama `feat/assets-cleanup`.
