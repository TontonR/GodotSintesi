# T-0158 · Diez objetos nuevos para la tienda (mezclas simples y buffs raros)

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `opencode-jorge` |
| Sistema | inventory / player / ui |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-10 |
| Relacionado | T-0078 (tienda), T-0083 / T-0084 (rareza, pendientes) |

## Problema

La tienda solo vende los 12 consumibles del `Merchant.CATALOG` (`scripts/world/merchant.gd`),
y todos son o bien curas/estamina planas o bien efectos especiales ya conocidos (sigilo,
teletransporte, cadena). No hay opciones de stats mezcladas asequibles ni efectos
temporales de combate (más ataque o más velocidad por x tiempo), que es lo que se pide.

## Causa / contexto

- `Consumable` ya trae `heal_amount`, `stamina_amount` y `duration`, así que las mezclas
  planas no necesitan código: solo `.tres` nuevos.
- Los efectos temporales no tienen sitio donde vivir en el jugador: existe
  `apply_jump_bonus`, `apply_invulnerability`, `apply_slow` (T-0152) y
  `set_temporary_speed_bonus` (lo usa la pasiva `codice_bromista`, con su propio timer),
  pero no hay buff de ataque ni de defensa. Decisión: seguir el patrón de `apply_slow`
  (factor + timer en `Player`) en lugar de pasivas temporales, que entrarían en el
  `serialized_passives()` del guardado y en la barra de pasivas.
- `Merchant.price_of()` cobra 20 plano a todo lo que no tiene números, así que un buff
  que además cura saldría más barato que una poción de cura: hace falta una regla.

## Plan

1. `scripts/player.gd`: cuatro buffers con timer (`_buff_*_factor` / `_buff_*_timer`)
   con sus `apply_attack_buff`, `apply_speed_buff`, `apply_attack_speed_buff` y
   `apply_defense_buff`, y su uso en `_deal_damage`, `modify_projectile_damage`,
   `effective_move_speed`, `effective_attack_speed` y `_apply_damage`.
2. `scripts/collectables/BuffConsumable.gd`: consumible con `attack_factor`,
   `speed_factor`, `attack_speed_factor` y `defense_factor` + `duration`.
3. Diez `.tres` nuevos en `resources/`: 4 mezclas simples con `Consumable` y 6 buffs
   con `BuffConsumable` (calidad `Rare`), cada uno con su icono sin repetir.
4. `Merchant.CATALOG` con los diez y `price_of()` con la regla de los buffs
   (`max(20, puntos / 4)`).
5. Docs: `docs/items.md` (catálogo e iconos), `docs/shop.md` (stock y precios),
   `docs/player.md` (los buffs temporales).

## Criterios de aceptación

- [ ] Las 10 pociones se pueden comprar en la tienda y usarse con 1/2/3.
- [ ] El buff de ataque sube el daño cuerpo a cuerpo y el del arco; el de velocidad
      afecta a caminar y correr; el de defensa recorta el daño recibido; todos acaban
      solos y volver a usarlos reinicia la ventana.
- [ ] Los precios siguen la fórmula (mezclas) o caen en el mínimo de 20 (buffs).
- [ ] `docs/items.md`, `docs/shop.md` y `docs/player.md` actualizados.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Hecho el 2026-12-10 en la rama `feat/shop-new-items` (worktree `GodotSintesi-shop`, desde
`origin/main` `b0f68f8`), sin F5:

- **Código**: `scripts/collectables/BuffConsumable.gd` (nuevo), cuatro pares
  `_buff_*_factor`/`_buff_*_timer` + `apply_*_buff()` en `scripts/player.gd` (multiplican
  en `effective_move_speed()`, `effective_attack_speed()`, `_deal_damage()`,
  `modify_projectile_damage()` antes de las pasivas y `_apply_damage()` después),
  `Merchant.CATALOG` de 12 a 22, `price_of()` con mínimo 20 para buffs, y la lista de
  debug `KP 1` ampliada en `scenes/inventory/inventory.gd`.
- **Diez `.tres`**: `pocion_ligera`, `pocion_vigor`, `bebida_guardia`, `elixir_titan`
  (mezclas, `Consumable`) y `elixir_frenesi`, `pocion_viento`, `pocion_gatillo`,
  `pocion_piel_hierro`, `bebida_adrenalina`, `pocion_guerrero` (buffs, `Rare`), cada uno
  con su icono de `assets/potions/` sin repetir (verificados contra todos los `.tres`).
- **Docs y vault**: `docs/items.md` (catálogo de 22, tabla de iconos), `docs/shop.md`
  (stock y regla de precio), `docs/player.md` (los cuatro buffs), `vault/items.md` +
  diez fichas nuevas (`por revisar`), `changelog.md` y esta bitácora.
- **Fuera de alcance**: drops de enemigos, cajas rompibles (`BreakableBlock.CONSUMABLE_PATHS`),
  rareza ponderada en el sorteo de la tienda (T-0083/T-0084), indicador de buff en el HUD
  y cualquier indicador de duración.
- **Pendiente**: F5 (comprar, usar los 10 con `1`/`2`/`3`, comprobar precios 5/11/15/25 y
  20 en los buffs, y que los cuatro buffs acaben solos).
