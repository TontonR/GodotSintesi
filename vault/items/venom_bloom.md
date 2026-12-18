# Venom Bloom

_Item · pasiva · `Boss` · 2026-12-18_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Venom Bloom** / Floración venenosa |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Boss` — nombre en cian eléctrico en inventario y tooltip |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/iconos/poisonW.png` — provisional, puede cambiar |
| Recurso | `res://resources/venom_bloom.tres` |
| Script | `res://scripts/collectables/VenomBloomPassive.gd` · VFX: `scripts/fx/poison_fan.gd` |
| Lo suelta | Wizard of the Rot (boss de veneno, castillo de pradera) · 100 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> When the stab (third combo hit) damages an enemy, it releases a wide fan of poison 11.25 m forward (±65°): every enemy inside takes 4 poison per second for 4 s.

- **Solo estocada** (tercer golpe del combo). El abanico sale cuando la estocada
  **hace daño** de verdad a un enemigo; si falla, no sale. Como máximo una vez por
  estocada aunque golpee a varios enemigos.
- **Abanico**: 11 partículas de veneno hacia delante, 11,25 m de alcance y ±65° de
  apertura (130° en total). El alcance se exporta en **metros** (1 m = 16 px, escala
  del HUD).
- **Efecto**: todo enemigo dentro del cono recibe el estado de veneno existente
  (`EnemyBase.apply_poison`): 4 de daño por segundo durante 4 s. Sin daño directo.
- **VFX**: `PoisonFan` dibuja cuña de gas, arco exterior y burbujas del recetario
  `poison` de Sprite Fusion. Sigue **Calidad gráfica** (en Baja no se dibuja, pero el
  veneno se aplica igual, T-0190).

## Valores del recurso

| Campo | Valor |
|---|---|
| `reach_m` | `11.25` m (180 px) |
| `spread_degrees` | `130.0` (±65°) |
| `particle_count` | `11` |
| `poison_dps` | `4.0` |
| `poison_seconds` | `4.0` |

## Cómo conseguirlo

- **Drop**: Wizard of the Rot (boss del castillo de pradera), 100 %.
- **Debug**: KP2 (pasiva aleatoria) con Debug tools activo.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono provisional asignado en el `.tres` (`poisonW.png`; el arte puede cambiar).
- [ ] F5: drop del boss, abanico en estocada, veneno en cono y textos EN/ES.
