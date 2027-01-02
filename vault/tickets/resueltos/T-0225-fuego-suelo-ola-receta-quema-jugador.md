# T-0225 · Fuego: pilares al suelo, ola con receta y jugador quemado visible

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | enemies / fx |
| Creado | 2027-01-02 |
| Actualizado | 2027-01-02 |
| Relacionado | T-0216, T-0217 |

## Problema

Tras la auditoría de T-0217, Ruben señaló en las capturas:

1. `desert_after_pillars_3`: las columnas atraviesan el suelo y se dibujan por debajo.
2. `desert_after_wave_0`: la aviso de la ola parece bloques; debe parecer FX de Sprite Fusion.
3. `desert_after_orbs_3`: el fuego del charco está volando.
4. Si el jugador se quema, no se ve; debe verse como el efecto original `fire` de Sprite Fusion.

## Plan

1. Anclar los sprites de `flame_pillars.gd` por su borde inferior en `pos.y`.
2. Cambiar el aviso de `flame_wave.gd` y su muro a `SpriteFusionFire` (receta `fire.ts`).
3. Pasar el parche de `ember_puddle.gd` a una banda plana en el suelo.
4. Añadir el modo actor a `SpriteFusionFire` y `player.show_burn_fx()` al recibir daño de fuego.
5. Capturar de nuevo con `tools/boss_shot.gd` y actualizar docs y capturas.

## Criterios de aceptación

- [x] Pilares apoyados en el suelo, sin parte inferior bajo el muro.
- [x] Aviso y muro de la ola con fuego de receta, sin bloques rectangulares.
- [x] Charco de brasas plano en el suelo.
- [x] Quema visible del jugador con silueta real de la receta `fire`.
- [x] `docs/enemies.md`, `docs/fx.md`, `docs/boss-audit/` y vault al día.

## Resultado

- `flame_pillars.gd`: `back/front.global_position` restan media altura del sprite; las
  columnas quedan apoyadas en `pos.y`.
- `flame_wave.gd`: carril de aviso con `SpriteFusionFire` (4 px de alto) y sello fino;
  muro móvil con `SpriteFusionFire` siguiendo el nodo (`fire_size` 1.7). Sin bloques.
- `ember_puddle.gd`: parche `Rect2(x - radius, y - 4, radius*2, 4)` con `fire_size` 1.2;
  las llamas salen del suelo.
- `spritefusion_fire.gd`: modo actor (`play_on_actor`, `_read_actor`, `_actor_silhouette`)
  con la silueta del frame actual, lean por velocidad y `release_follow()`.
- `player.gd`: `show_burn_fx(seconds)` visual; lo llaman `ember_orb`, `ember_puddle`,
  `flame_wave`, `flame_pillars` y `dark_fire_column` cuando el golpe quita vida.
- `tools/boss_shot.gd`: captura `desert_burn` tras los escenarios de Desert.
- Verificado con Godot 4.7.2 (`boss_shot.gd -- Desert`): 21 capturas, sin errores de
  script; revisadas wave_0/2, pillars_3, orbs_3 y burn. Sin F5 manual.
- Rama `feat/fire-boss-fx-fixes`; capturas nuevas en `docs/boss-audit/desert_after_*.png`.
