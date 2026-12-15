# T-0147 · Luciérnagas de noche en los bosques

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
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

- [x] De noche en bosque se ven luciérnagas; de día no queda ninguna.
- [x] Aparecen y desaparecen con un fade, sin salto, y no se ven en desierto, nieve ni
      dungeon.
- [x] No tapan al jugador/enemigos ni compiten con las estrellas.
- [x] Coste estable y desactivable por calidad/VFX.
- [x] `docs/fx.md`/`docs/world.md` actualizados; changelog y estado al cerrar.

## Resultado

Entregado en `revision` (2026-12-04, `buffy`).

- **`Fireflies`** (`scripts/world/fireflies.gd`) porta la receta `fireflies` (MIT, fuente en
  `assets/vfx/spritefusion/fireflies.ts`): pool fijo de 26 puntos con núcleo `#faffbe`, anillo
  `#c8ff5a` y estela `#6f8f2a`, parpadeo propio (2.2–3.6 Hz) y deriva en curvas suaves.
  1–2 px por luciérnaga: no tapan al jugador y no se confunden con las estrellas (blancas
  y fijas en el cielo).
- **Noche y bosque**: `DayNightCycle.night_factor()` (método público nuevo, el mismo fade
  que el cielo, las estrellas y el velo) × la parte del bioma
  (`ambient_amount_at_world_x`), y sólo para `Red Forest` y `Meadow` (`forest_biomes`; el
  cementerio se queda con su niebla). El nivel entra en `modulate.a` con `move_toward` a
  4/s, así que aparecen y desaparecen sin salto; en el castillo/dungeon `is_unloaded()` lo
  deja a 0 y no se ve nada.
- **Pool**: hogares a 8–74 px sobre `ground_y_at()` dentro del rect visible de la cámara
  (el zoom se divide, así que sirve igual con cámara normal o de prueba), reciclados por el
  lado opuesto al salir: andar nunca deja una pantalla sin luciérnagas y no se crea ni se
  libera ningún nodo.
- **Coste y ajustes**: un `_draw()` con ~26 rects por frame, cantidad × `density` ×
  `GameSettings.particle_scale()`; casilla **Fireflies at night** en Ajustes → vídeo
  (`VfxSettings.fireflies_enabled`, `[vfx] fireflies`, EN/ES).
- **Verificado** con `tools/fireflies_shot.gd` (noche / toggle off / día, capturas en
  `/tmp/fireflies_shots`) y con una sonda de la escena real (`game.tscn`, Meadow, noche):
  nodo `fireflies` presente, `night_factor 1.0`, visible y luciérnagas sobre el bosque en la
  captura. Falta el F5 de Ruben.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
