# T-0148 · Lluvia ocasional en todos los biomas menos desierto y nieve

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | world |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
| Relacionado | T-0093, T-0126, T-0146, T-0147 |

## Problema

Ruben: muy de vez en cuando debe llover, en todos los sitios menos el desierto y la zona
nevada, como <https://www.spritefusion.com/pixel-art-vfx/rain>.

## Causa / contexto

- No existe clima: `SpriteFusionAmbient.rain` (`scripts/world/spritefusion_ambient.gd:152`)
  es otra cosa (el "rain" de hojas del bosque rojo), no lluvia.
- Los emisores de ambiente (`scripts/world/biome_particles.gd`) son de bioma y viven todo
  el rato; la lluvia es un estado temporal que aparece y desaparece.
- El bioma del jugador se puede consultar con `WorldGenerator.biome_at_world_x()`; el
  desierto y la nieve se identifican por su `display_name` (`Desert`, `Snow`) o por su
  `ambient` (`sand`, `snow`).
- La referencia: gotas alargadas en diagonal, salpicaduras al tocar el suelo, sonido
  opcional; intensidad variable y fundido de entrada/salida.
- Decisiones abiertas: duración, frecuencia (p. ej. una ventana de 20–40 s cada varios
  minutos), si la lluvia es solo visual o también moja (tinte/oscurecido) y si debe
  guardarse en la partida (propuesta: no, es efímera y determinista por seed + tiempo).
- Debe convivir con niebla (T-0146), luciérnagas (T-0147) y el ciclo día/noche (T-0126):
  de noche la lluvia debe leerse y las luciérnagas apagarse o atenuarse.

## Plan

1. Definir el estado de clima en `WorldGenerator` o en un nodo propio: probabilidad,
   duración, fundido y exclusión de `Desert`/`Snow`; determinista por seed.
2. Implementar el VFX de lluvia world-space (pool de gotas diagonales + salpicaduras al
   `ground_y_at()`) siguiendo el patrón de `SpriteFusionAmbient`, con recorte al rect
   visible.
3. Enganchar entrada/salida con fade y comprobar la transición entre biomas (si empieza a
   llover en bosque y cruzas a nieve, debe cortarse).
4. No llover dentro del castillo/dungeon ni durante el intro de caída.
5. Ajustar que sea raro: que se pueda jugar 10–15 minutos sin verlo.
6. Probar el coste con calidad baja y que se pueda desactivar con los ajustes de VFX.

## Criterios de aceptación

- [ ] Llueve de vez en cuando en bosque/pradera/cementerio, con entrada y salida suaves.
- [ ] Nunca llueve en desierto, nieve ni dungeon, y se corta al cruzar a esos biomas.
- [ ] Salpicaduras en el suelo real (también escalones) y sin gotas bajo tierra.
- [ ] Legible de noche y compatible con la niebla y las luciérnagas.
- [ ] Coste acotado, desactivable por VFX/calidad; `docs/fx.md`/`docs/world.md`
      actualizados; changelog y estado al cerrar.

## Resultado

Pendiente.
