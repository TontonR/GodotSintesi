# T-0201 · Parry con impacto direccional, aviso de ventana y bloqueo diferenciado

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `opencode` |
| Sistema | player (fx) |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0153, T-0030, T-0031 (T-0199 ya cogido en `fusion/test-ruben`) |

## Problema

El parry actual (`fx.parry()` + `SpriteFusionParry`) se siente soso: estrella
pequeña y muy breve, orientación aleatoria, `"PARRY!"` al mismo tamaño que un
número de daño, sacudida/flash tímidos y sin reacción del cuerpo. Además
`parry_ready()` son 4 chispas casi invisibles para una ventana de 0.2 s, y el
bloqueo normal no tiene ningún FX, así que el parry no contrasta con bloquear.

## Plan

1. `scripts/fx/spritefusion_parry.gd`: capas direccionales por código (núcleo
   más grande, arco de guardia, líneas de rechazo, anillo/esquirlas, chispas y
   rescoldos); `play(pos, aim)` con la dirección real del golpe.
2. `scripts/fx/parry_cue.gd`: nodo dibujado para el aviso persistente de ventana
   (`ready`, ~0.2 s) y para el bloqueo normal (`block`, arco gris corto).
3. `scripts/fx.gd`: `parry()` con `aim`, texto con pop, shake/flash por rol,
   hitstop de 2 frames solo en el parry del jugador; `parry_ready()` con duración;
   nuevo `block()`; `_number()` con escala opcional; `_hit_stop()` parametrizable.
4. `scripts/player.gd`: calcular la dirección del golpe, pasarla al FX, disparar
   `block()` en el bloqueo no perfecto, aviso con la ventana real y reacción
   visual del jugador (destello + micro retroceso) sin tocar la física.
5. `scripts/enemies/no_honour_warrior.gd`: pasar dirección hacia el jugador y
   duración de su ventana al aviso cian.
6. Revisión con `tools/parry_shot.gd` ampliado (parry dorado/cian 1× y 2×,
   bloqueo y aviso de ventana) mediante capturas en `/tmp/parry_*.png`.
7. Docs (`docs/fx.md`, `docs/player.md`, `docs/enemies.md`) y vault al día.

## Criterios de aceptación

- [ ] Parry reconocible en ≤2 frames, direccional hacia el atacante y ≤0.35 s.
- [ ] Aviso visible durante la ventana de 0.2 s.
- [ ] Parry perfecto, bloqueo normal y daño recibido se distinguen.
- [ ] Jugador dorado, enemigo cian; calidad baja reduce chispas.
- [ ] Sin cambios de daño, ventana, cooldown, stamina ni señales `parried`.
- [ ] `docs/<sistema>.md`, `changelog.md` y `estado.md` actualizados.

## Resultado

- `SpriteFusionParry.play(pos, aim)` alinea estrella, arco de guardia (~90°), líneas de
  rechazo, anillo, esquirlas, chispas y brasas con la dirección real del golpe; el parry
  del jugador dura hasta 0.36 s y el cian del guerrero mantiene su tinte.
- `ParryCue` dibuja el aviso de ventana (arco que se cierra durante los 0.2 s reales) y el
  bloqueo normal (arco acero apagado de 0.15 s, sin texto, flash ni sacudida).
- `fx.parry(pos, tint, aim)`: estrella direccional + `PARRY!` con pop (12 px jugador,
  10 px cian), `shake(2.0, 0.13)`/flash 0.26/hitstop de 2 frames solo en el jugador;
  enemigo `shake(0.9, 0.1)`, flash 0.12 y sin hitstop. `fx.block()` añadido.
- `player.gd`: dirección del atacante (`_parry_aim`), reacción visual (destello dorado en
  `animated_sprite.modulate` y retroceso de 2-3 px en `sprite_pivot.position.x`), aviso
  con la ventana real y `block()` en bloqueo no perfecto. Daño, ventana 0.2 s, cooldown
  0.3 s, reembolso 30 y señal `parried` intactos.
- Revisado con `tools/parry_shot.gd` (dorado 1×/2×, cian, ventana, bloqueo y ruta real de
  guardia: vida intacta en parry/bloqueo, estamina 100→60 en bloqueo, 4 FX creados).
  Docs (`fx`, `player`, `enemies`) y vault al día. Sin F5.
- Ajuste de encaje (2026-12-18, continuación del trabajo de opencode): el impacto estaba
  demasiado subido y grande respecto al sprite del jugador. `SpriteFusionParry.size`
  pasa de 1.0 a 0.7 y `fx.parry()` lo fija en 0.7; el jugador ancla parry, bloqueo y aviso
  de ventana en `PARRY_FX_OFFSET = (0, 2)` (antes -26 px, por encima del sprite) y `PARRY!`
  queda a -26 px del nuevo ancla para seguir sobre la cabeza; `tools/parry_shot.gd` usa el
  mismo ancla. Capturas de opencode con `tools/parry_shot.gd` (1×/2×, cian, ventana,
  bloqueo y ruta real de guardia) revisadas; sin F5.
