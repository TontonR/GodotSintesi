# T-0208 · FX de veneno de Venom Bloom según la receta de Sprite Fusion

- **Estado:** `revision`
- **Dueño:** `buffy`
- **Tipo:** `feat`
- **Prioridad:** `media`
- **Sistema:** fx / passives
- **Rama:** `feat/fx-veneno-receta` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-18
- **Actualizado:** 2026-12-18
- **Relacionado:** T-0202 (Venom Bloom), T-0207 (abanico 9 m siempre), T-0190 (calidad gráfica)

## Petición de Ruben (2026-12-18)

Mejorar los FX de veneno, que son solo burbujas, para que se parezcan mucho más al de
la página de Sprite Fusion; sobre todo por Venom Bloom. Además, quitar el marcador del
ataque que indica por dónde irá el veneno.

## Análisis

La página https://www.spritefusion.com/pixel-art-vfx/poison describe el efecto como
"toxic gas drawn the way smoke is, in sickly greens" (gas tóxico dibujado como humo, en
verdes enfermizos): nube al romper el frasco, charco humeante con burbujas y personaje
envenenado. La receta MIT ya está en `assets/vfx/spritefusion/poison.ts`: puffs de gas
con discos alfa apilados, crecimiento, ruido, tonos que oscurecen con la edad y
tramado Bayer; burbujas pixel con aro + brillo + pop; gotas con gravedad; motas
luminosas. La paleta `POISON` tiene 8 tonos ácidos.

`PoisonFan` era lo menos fiel: solo una cuña con arco (marcador del área) y burbujas
con textura. Se rehace con la receta y se quita el marcador.

## Decisiones

- **Venom Bloom (`PoisonFan`)**:
  - Ola frontal de **gas tóxico** con puffs de humo verdes en capas (discos alfa,
    ruido, crecimiento y oscurecimiento), 11 burbujas pixel con aro, brillo blanco y
    pop, gotas de ácido con gravedad y motas brillantes; paleta de 8 tonos y Bayer.
  - **Sin cuña ni arco**: el gas marca el área; no hay marcador de ataque.
  - Se mantienen alcance 9 m, ±65°, 11 burbujas, 4 dps / 4 s y el respeto a
    `fx.poison_vfx_enabled()`.
  - Duración del FX 0.95 s (antes 0.5 s).

## Cambios

- `scripts/fx/poison_fan.gd`: reescrito como canvas RGBA8 pixel art con gas, gotas,
  motas, burbujas y pops de la receta; fuera cuña, arco y `PoisonBubbleTexture`.
- Docs (`fx`, `passives`) y vault (`items/venom_bloom`, ticket, changelog, bitácora,
  estado) al día.

## Criterios de aceptación

- [x] El abanico se ve como nube de gas tóxico con burbujas, gotas y motas, no solo burbujas.
- [x] No hay cuña ni arco marcando el ataque.
- [x] El área de juego no cambia (9 m, ±65°, veneno 4 dps / 4 s).
- [ ] F5: mirar el abanico en estocada (aspecto, densidad, legibilidad) y que en Calidad
      baja no se dibuja pero el veneno se aplica igual.

## Resultado

Implementado el 2026-12-18 en la rama `feat/fx-veneno-receta` sin abrir Godot.
Queda el F5 de Ruben.
