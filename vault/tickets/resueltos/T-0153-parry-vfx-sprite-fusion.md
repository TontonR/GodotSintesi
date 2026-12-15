# T-0153 · Parry con el VFX `impact` de Sprite Fusion

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | player (fx) |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0030, T-0031, T-0144, T-0145 |

## Problema

Ruben: el parry necesita un efecto con el estilo de Sprite Fusion.

Hoy `fx.parry()` (`scripts/fx.gd:241`) son dos `_burst` de `CPUParticles2D` (16 chispas
blancas + 10 doradas) con el texto `PARRY!`, el destello y la sacudida: chispas genéricas
que no leen como el choque de la guardia contra el golpe, y que además no comparten el
lenguaje visual de los demás VFX ya portados (`blood`, `slash`, `heal`, `poison`,
`fireflies`).

## Causa / contexto

- La receta libre (MIT) **`impact`** de Sprite Fusion
  (<https://www.spritefusion.com/pixel-art-vfx/impact>) es exactamente un choque: estrella
  de púas, esquirlas, anillo, chispas con estela y un pop caliente en el punto de golpe.
- `scripts/fx.gd` es el punto de entrada único (`fx.parry(pos, tint)`) y lo llaman el
  jugador (`scripts/player.gd:865`) y el guerrero sin honor
  (`scripts/enemies/no_honour_warrior.gd:165`, tinte cian).
- El parry no tiene dirección ni superficie: se porta la variante `hit` de la receta, sin
  chips, polvo ni humo (eso es la variante `ricochet` contra una superficie).

## Plan

1. Guardar la receta en `assets/vfx/spritefusion/impact.ts` y portarla a un nodo
   world-space dibujado píxel a píxel, con dither Bayer.
2. Cambiar `fx.parry()` para instanciarlo (manteniendo `PARRY!`, sacudida y destello) y
   que el `tint` lo recoloree entero, como antes.
3. Revisarlo frame a frame con `tools/parry_shot.gd` (dorado, cian y 2×).

## Criterios de aceptación

- [x] El parry se lee como un choque, en el estilo del resto de VFX de Sprite Fusion.
- [x] El parry enemigo sigue teniendo su color propio (cian).
- [x] Sin texturas, escenas ni dependencias nuevas; se apaga con la calidad gráfica como
      el resto de partículas (`GameSettings.particle_scale()`).
- [x] `docs/fx.md` actualizado; changelog y estado al cerrar.

## Resultado

`SpriteFusionParry` (`scripts/fx/spritefusion_parry.gd`) porta la receta `impact` (MIT,
`assets/vfx/spritefusion/impact.ts`), variante `hit`: estrella de 8 púas en los dos primeros
frames de 60 fps, 4 esquirlas curvas sobre las púas más largas, anillo que abre a 20 px y
se apaga a los 0,2 s, chispas con estela de píxeles que caen con gravedad y un pop caliente
dithered de 50 ms. Todo dibujado en código, sin texturas; `z_index` 5 sobre la sangre.

`fx.parry()` instancia el nodo y le pasa su `tint` (transparente = rampa dorada de la
receta; cian en el guerrero) y conserva `PARRY!`, `shake(1.2, 0.1)` y el destello a 0.16.
`parry_ready()` no cambia. `GameSettings.particle_scale()` recorta las chispas en calidad
baja.

Verificado con `tools/parry_shot.gd` (dorado a 1×, cian y 2×; `/tmp/parry_*.png`). Falta
el F5 de Ruben.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
