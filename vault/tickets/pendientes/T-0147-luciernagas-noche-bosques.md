# T-0147 · Luciérnagas de noche en los bosques

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | world |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
| Relacionado | T-0126, T-0093, T-0146 |

## Problema

Ruben: de noche, en los bosques, deben salir luciérnagas como
<https://www.spritefusion.com/pixel-art-vfx/fireflies>.

## Causa / contexto

- `DayNightCycle` (`scripts/world/day_night.gd`) ya sabe la hora: `is_night()` (factor
  ≥ 0.5), `days_elapsed()` y `_night_factor_at()`. La noche aplica tinte de montañas y
  velo (T-0126) pero no hay ningún FX nocturno.
- Los FX de ambiente están en `scripts/world/biome_particles.gd` (`leaves`, `snow`,
  `sand`), con emisores world-space que siguen a la cámara y respetan la ventana del
  bioma. Un emisor de luciérnagas puede ser uno más, pero solo **encendido de noche**.
- La referencia: puntos cálidos que parpadean, flotan en curvas suaves cerca del suelo y
  de la vegetación, con estelas cortas; deben leerse sobre el fondo oscuro sin parecer
  estrellas (las estrellas ya existen en el cielo).
- "Bosques": decidir si es solo `Red Forest` o también `Meadow`/`Cemetery` (propuesta:
  Red Forest y Meadow; el cementerio ya gana la niebla de T-0146).

## Plan

1. Añadir un efecto `fireflies` (pool fijo de puntos con parpadeo, deriva sinusoidal y
   movimiento lento; sin partículas que se reciclen fuera de pantalla).
2. Encenderlo según `DayNightCycle`: aparecer con el factor de noche (fade, no
   interruptor) y apagarse de día; no debe verse dentro del dungeon.
3. Limitarlo a los biomas de bosque con la misma ventana de transición que el resto.
4. Comprobar legibilidad con la noche de T-0126 y que no se confunde con estrellas ni con
   chispas de combate.
5. Coste acotado y desactivable por calidad/VFX.

## Criterios de aceptación

- [ ] De noche en bosque se ven luciérnagas; de día no queda ninguna.
- [ ] Aparecen y desaparecen con un fade, sin salto, y no se ven en desierto, nieve ni
      dungeon.
- [ ] No tapan al jugador/enemigos ni compiten con las estrellas.
- [ ] Coste estable y desactivable por calidad/VFX.
- [ ] `docs/fx.md`/`docs/world.md` actualizados; changelog y estado al cerrar.

## Resultado

Pendiente.
