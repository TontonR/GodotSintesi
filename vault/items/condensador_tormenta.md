# Storm Capacitor

_Item · pasiva · `Boss` · 2026-12-18_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Storm Capacitor** / Condensador de tormenta |
| Tipo | Pasiva — no ocupa slot, se equipa al tocarla |
| Calidad | `Boss` — nombre en cian eléctrico en inventario y tooltip |
| Estado | `icono asignado` |
| Textura en el juego | `res://assets/items/iconos/lightningW.png` — provisional, puede cambiar |
| Recurso | `res://resources/condensador_tormenta.tres` |
| Script | `res://scripts/collectables/StormChargePassive.gd` · carga: `storm_charge.gd` · proyectil: `storm_charge_bolt.gd` |
| Lo suelta | Wizard of the Storm (boss eléctrico) · 100 % |
| Doc técnica | [`docs/passives.md`](../../docs/passives.md) · [`docs/loot.md`](../../docs/loot.md) |

## Qué hace

> Hits stick a storm charge to the enemy for 6 s. Every 1 s, each charge fires a fast bolt (50% of your attack) at the nearest uncharged enemy within 12 m; bolts never target an enemy that already carries a charge or that another bolt is flying to. The hit leaves another charge. Every 1 s, charges within 10 m of each other form chains: every charged enemy takes 20% of your attack, doubled while it carries a charge.

- **Carga especial**: se pega al enemigo golpeado (melee o proyectiles del jugador), lo
  sigue y dura 6 s; volver a golpearlo renueva el tiempo. Máximo una por enemigo.
- **Búsqueda y disparo**: cada 1 s (T-0206) la carga busca al enemigo vivo sin carga más
  cercano a 12 m y le lanza un proyectil a 30 m/s; al impactar hace 50 % del ataque y deja
  otra carga (si no lo mata). Nunca apunta a un enemigo que ya lleva carga ni a uno al que
  ya vuela otro proyectil; si el objetivo recibe una carga mientras el proyectil vuela,
  el impacto hace daño pero no renueva ni aplica carga.
- **Cadena**: cada 1 s (T-0206), las cargas a 10 m o menos entre sí forman cadenas
  (prácticamente permanente). Golpea una vez a cada enemigo enlazado con el 20 % del
  ataque, el doble (40 %) por llevar carga.
- **Medidas en metros**: 1 m = 16 px (escala del HUD); las constantes se exportan en metros
  y se convierten al usarlas.
- **VFX**: carga con `crackle` + aro cian; cadena e impactos de `SpriteFusionLightning`;
  proyectil dibujado con estela. Sigue **Calidad gráfica** (Alta lo dibuja; en Baja el daño
  y los tiempos siguen, T-0190).

## Valores del recurso

| Campo | Valor |
|---|---|
| `charge_seconds` | `6.0` s |
| `fire_interval_seconds` | `1.0` s |
| `seek_radius_m` | `12.0` m |
| `projectile_speed_m` | `30.0` m/s |
| `projectile_lifetime_seconds` | `1.2` s |
| `projectile_damage_ratio` | `0.5` (50 % del ataque) |
| `chain_damage_ratio` | `0.2` (20 % del ataque) |
| `charged_chain_multiplier` | `2.0` (el doble con carga) |
| `chain_range_m` | `10.0` m |
| `chain_interval_seconds` | `1.0` s |

## Cómo conseguirlo

- **Drop**: Wizard of the Storm (boss del castillo de bosque rojo), 100 %.
- **Debug**: KP2 (pasiva aleatoria) con Debug tools activo.
- Catálogo: [items.md](../items.md) · enemigos: [enemies.md](../enemies.md)

## Pendiente

- [x] Icono provisional asignado en el `.tres` (`lightningW.png`; el arte puede cambiar).
- [ ] F5: drop del boss, cargas, cadenas, colores `Boss` y textos EN/ES.
