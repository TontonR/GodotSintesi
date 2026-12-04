# Demonio

_Enemigo · volador, chorro de fuego · **activo** · `por revisar` · 2026-12-03_

| Campo | Valor |
|---|---|
| Nombre en el juego | **Demon** (`demon.tscn`, clase `demon`) |
| Escena | `res://scenes/enemies/demon.tscn` |
| Script | `res://scripts/enemies/demon.gd` |
| Ataque | `res://scenes/enemies/demon_fire.tscn` |
| Base | `EnemyBase` |
| Estado | `por revisar` (F5 pendiente) |
| Spawn | Cementerio, 1 por chunk |
| Capa / máscara | Raíz capa 0 · `hurtbox` capa 3 (golpeable) · máscara 0 (vuela a través del mundo) |
| Doc técnica | [`docs/enemies.md`](../../docs/enemies.md) · [`docs/player.md`](../../docs/player.md) |

## Stats

| Stat | Valor | Notas |
|---|---|---|
| Vida | 180 → **243** | el más tanque del juego |
| Daño | 5 → **6.25** | ×1.25; el daño real es el chorro |
| Vuelo | 70 px/s | `flying_enemy` |
| Altura | `fly_height` 80 px sobre su spawn | |
| Ciclo | 3 s volando | |
| Aviso | 0.75 s | antes de encender el chorro |
| Chorro | 3 s | `demon_fire`, se estira hasta el suelo |
| Escala | ×2 | |

## Mecánicas

- Ciclo fijo: 3 s volando a 80 px sobre su spawn, 0.75 s de aviso y 3 s de **chorro de
  fuego vertical** que llega al suelo.
- El chorro (`demon_fire.tscn`, escala 1 × 0.55) es el ataque real: `base_attack` solo
  marca el daño base.
- **La guardia lo castiga**: bloquear el chorro lo aturde 5 s o hasta recibir 3 golpes.
  Es la única ventana clara para matarlo.
- Ignora la gravedad mientras vuela; se coloca sobre `fly_height` y no persigue a pie.
- Drops: Ashes of Suffering, Sorrow y Life Sentence al 10 % cada uno (tirada única de 30 %).

## Reactivación (T-0119, 2026-12-03)

- `cementerio.tres` lo lista junto al fantasma y dos esqueletos (`enemy_counts = [1, 1, 2]`).
- Con 243 HP y un chorro de 3 s sigue siendo el enemigo más duro; su bioma propio es el
  cementerio, no la pradera.
- Para quitarlo, edita a la vez `enemy_scenes` y `enemy_counts` del cementerio (mismo orden).

## Drops

| Objeto | Prob. |
|---|---|
| Ashes of Suffering | 10 % |
| Sorrow | 10 % |
| Life Sentence | 10 % |

- Tirada única: **30 %** de que caiga uno de los tres (ponderado).

## Cómo comprobarlo (F5)

- [ ] Se mantiene 80 px sobre su spawn y no cae.
- [ ] El ciclo es 3 s de vuelo, 0.75 s de aviso y 3 s de chorro.
- [ ] El chorro llega al suelo y hace daño en toda su altura.
- [ ] Bloquearlo con la guardia lo aturde 5 s o hasta 3 golpes.
- [ ] Al morir suelta moneda (45 %) y, a veces, uno de sus tres objetos.

## Enlaces

- Lista general: [enemies.md](../enemies.md) · catálogo: [items.md](../items.md)
- Ideas y estado del sistema: [`vault/ideas.md`](../ideas.md) · [`docs/enemies.md`](../../docs/enemies.md)
