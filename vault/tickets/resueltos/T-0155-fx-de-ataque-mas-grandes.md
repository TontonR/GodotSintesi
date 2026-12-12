# T-0155 · FX de ataque un poco más grandes

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `cambio` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | fx |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0139, T-0149 |

## Problema

Ruben: el efecto de los ataques del jugador se ve un poquito pequeño.

## Causa / contexto

`PlayerSlash` (`scripts/fx/player_slash.gd`) copia la geometría de la estela que pinta el
artista (radio 21 px, banda de 5.5 px, estocada 16→54 px, T-0149), o sea que a 1:1 se queda
justo en el trazo y no cubre más que el sprite. La petición es de tamaño, no de forma ni de
temporización: basta con un factor aplicado a esa geometría.

## Plan

1. Añadir `SIZE_SCALE` (1.15) y aplicarlo al radio, al grosor de la banda y del eco y al
   alcance de la estocada, que crece desde la empuñadura.
2. Docs `fx`; changelog, bitácora y `estado.md`.

## Criterios de aceptación

- [x] Las tres formas (sube, baja, estocada) crecen lo mismo y el efecto sigue sin dibujar
      más allá de la hitbox.
- [x] Un solo número para retocarlo (`SIZE_SCALE`).
- [x] `docs/fx.md` actualizado.

## Resultado

Hecho el 2026-12-04 por `buffy`.

- `SIZE_SCALE := 1.15`: radio del arco 21 → 24 px, banda y eco 15 % más gruesos, y la
  estocada llega a ~60 px (`_thrust_end()` interpola desde `THRUST_BASE`, así que la
  empuñadura no se mueve).
- Las partículas salen con velocidad `radius × …` y el destello con brazo `radius × 0.22`, así
  que el golpe y el brillo crecen con el arco sin tocar sus números.
- `ARC_CENTER` no cambia: el arco sigue centrado donde lo pinta el arte y crece hacia dentro
  y hacia fuera.
- Sin F5: no se ha abierto Godot ni se ha vuelto a pasar `tools/slash_shot.gd`, así que el
  tamaño nuevo no se ha visto en pantalla.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
