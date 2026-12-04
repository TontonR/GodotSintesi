# Esqueleto

_Enemigo · melee · activo · `por revisar` · 2026-12-03_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Skeleton** (`skeleton.tscn`, clase `skeleton`) |
| Escena | `res://scenes/enemies/skeleton.tscn` |
| Script | `res://scripts/enemies/skeleton.gd` |
| Base | `EnemyBase` |
| Estado | `por revisar` (F5 y revisión pendientes) |
| Spawn | Nieve 2, desierto 2 y cementerio 2 por chunk |
| Capa / máscara | Capa 3 (`enemies`) · máscara 1 (solo mundo) |
| Doc técnica | [`docs/enemies.md`](../../docs/enemies.md) · [`docs/fx.md`](../../docs/fx.md) |

## Stats

| Stat | Base → final | Notas |
|---|---|---|
| Vida | 40 → **54** | ×1.35 |
| Daño | 10 → **12.5** | ×1.25 |
| Velocidad | 50 px/s | |
| Cooldown | 2.0 s | |
| Ventana de golpe | 0.4 s | la más rápida de los melee |
| Animación de ataque | 0.8 s | |
| Escala | ×2 | |

## Mecánicas

- Melee de ritmo rápido: ventana de 0.4 s y animación corta, pero cooldown de 2 s.
- **El primer golpe que recibe hace 0**: `_first_hit_blocked` se come el primer `take_damage()` y solo hace destellar el sprite. Sirve para "romper" la guardia del jugador con un ataque gratis.
- Cualquier override de `take_damage` debe respetar la firma `(amount, critical = false)` y pasar `critical` a `super`, o la escena no parsea.
- Daño por `Area2D`; el jugador lo atraviesa con coste de contacto.
- Drops: Flail, Vengeance y Skull al 10 % cada uno (tirada única de 30 %).

## Drops

| Objeto | Prob. |
|---|---|
| Flail | 10 % |
| Vengeance | 10 % |
| Skull | 10 % |

- Tirada única: **30 %** de que caiga uno de los tres (ponderado).
- Moneda: 45 % de serie.

## Spawn

- `nieve.tres`: `enemy_scenes` = [esqueleto, arquero, lobo], `enemy_counts` = [2, 2, 1] → **2 esqueletos por chunk**.
- `desierto.tres`: `enemy_scenes` = [esqueleto, arquero], `enemy_counts` = [2, 2] → **2 esqueletos por chunk**.
- `cementerio.tres`: `enemy_scenes` = [fantasma, demonio, esqueleto], `enemy_counts` = [1, 1, 2] → **2 esqueletos por chunk**.
- Chunks 0–1 al ×0.5; hasta ×1.8 en chunks maduros.
- No sale en pradera ni en bosque rojo.

## Cómo comprobarlo (F5)

- [ ] Aparece en nieve y persigue.
- [ ] El primer golpe que le das **no baja vida** (solo destello) y el segundo sí.
- [ ] Golpea a los ~0.4 s y termina la animación antes de volver a moverse.
- [ ] Al morir suelta moneda (~45 %) y, a veces, uno de sus tres objetos.
- [ ] No se puede empujar ni atravesar con daño de cuerpo del jugador sin coste.

## Enlaces

- Lista general: [enemies.md](../enemies.md) · catálogo: [items.md](../items.md)
- Pasivas: [items.md](../items.md) · [`docs/passives.md`](../../docs/passives.md).
