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

> When the stab (third combo hit) starts, it releases a wide fan of poison 9 m forward (±65°), hit or miss: every enemy inside takes 4 poison per second for 4 s.

- **Solo estocada** (tercer golpe del combo). El abanico sale **siempre** al empezar la
  estocada, acierte o falle (T-0207); una vez por estocada.
- **Abanico**: 11 partículas de veneno hacia delante, 9 m de alcance (20 % menos que
  los 11,25 m anteriores, T-0207) y ±65° de apertura (130° en total). El alcance se
  exporta en **metros** (1 m = 16 px, escala del HUD).
- **Efecto**: todo enemigo dentro del cono recibe el estado de veneno existente
  (`EnemyBase.apply_poison`): 4 de daño por segundo durante 4 s. Sin daño directo.
- **VFX**: `PoisonFan` (rehecho en T-0208) sigue el recetario `poison` de Sprite Fusion:
  ola de gas venenoso con volumen (puffs de humo verdes en capas, con ruido y crecimiento),
  11 burbujas pixel con aro, brillo y pop, gotas de ácido con gravedad y motas brillantes,
  con la paleta de 8 tonos y tramado Bayer del recetario. **Sin cuña ni arco marcador**.
  Sigue **Calidad gráfica** (en Baja no se dibuja, pero el veneno se aplica igual, T-0190).

## Valores del recurso

| Campo | Valor |
|---|---|
| `reach_m` | `9.0` m (144 px) |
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
