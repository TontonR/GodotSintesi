# T-0218 · Rendimiento: optimizar FX y juego con prueba de fuego real

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `sin asignar` |
| Sistema | fx / world / enemies / player |
| Creado | 2027-01-01 |
| Actualizado | 2027-01-01 |
| Relacionado | T-0189, T-0187, T-0196, T-0206, T-0210, T-0215 |

## Problema

Ruben reporta una **caída brutal de FPS** en una prueba de fuego concreta:

1. Activar **Ajustes → Debug tools**.
2. Ponerse **inmortal** (`KP5`).
3. Dar **todos los objetos** (picker de objetos `KP .`, `DebugItemPicker`, T-0206).
4. **Teletransportarse muy lejos** (objeto Teleport de 500 m o viaje rápido repetido) hasta una zona con **muchos enemigos**.
5. Empezar a **golpear** y observar la caída de FPS.

Hay que medir el rendimiento real, encontrar los cuellos de botella en los FX y en el juego en general, y optimizar sin romper la jugabilidad ni los efectos.

## Causa / contexto

- La densidad de enemigos puede llegar a ~160 por chunk maduro con el tope ×10 de T-0210; con todos los objetos activos (pasivas con VFX como Storm Capacitor, Venom Bloom, Forest's Might, etc.) y golpes rápidos se multiplican los nodos y dibujos por frame.
- Puntos calientes conocidos o sospechosos: `scripts/fx.gd` y los nodos de `scripts/fx/` (`SpriteFusionBlood`, `SpriteFusionFire`, `SpriteFusionPoison`, `SpriteFusionIce`, `SpriteFusionLightning`, `SpriteFusionEmbers`, `SpriteFusionShatter`, `PoisonFan`, etc.), `scripts/world/spritefusion_ambient.gd`, `spritefusion_rain.gd`, `swaying_grass.gd`, `PickupSparkles` (un nodo con `_draw()` por recogible), partículas/`_draw()` por efecto y la creación de nodos/canvas por golpe; `T-0189` ya arregló la caché de conteos de bioma y `T-0187` limitó el redibujado de rayos/nube, pero no hay una medición global con el loadout completo.
- El aviso de debug (`DebugHint`) ya muestra `fps` (`Engine.get_frames_per_second()`); se puede usar el profiler de Godot o sondas headless desechables para separar tiempo de script, física, dibujo y número de nodos.
- Esta petición **autoriza expresamente** ejecutar Godot/pruebas de rendimiento para medir el escenario; hay que dejar documentado el seed, posición/distancia, loadout y número de enemigos para poder reproducirlo.

## Plan

1. Reproducir el escenario exacto de Ruben (debug tools, KP5, todos los objetos, teleport lejos, muchos enemigos, golpear) con un seed concreto y anotar FPS base, frame time y nodos activos.
2. Perfilar con el profiler de Godot o sondas temporales para identificar los mayores costes (por script/nodo/efecto) antes de tocar código.
3. Optimizar por orden de impacto: reducir asignaciones/nodos por golpe, cachear/reciclar efectos, limitar redibujados o partículas cuando hay muchos a la vez, revisar `_process`/`_draw` de FX y VFX de pasivas, y aplicar límites por calidad gráfica donde tenga sentido sin quitar feedback.
4. Volver a medir el mismo escenario y comparar antes/después; comprobar que no se rompen daños, hitboxes, toggles de calidad ni el aspecto visual normal.
5. Documentar en `docs/fx.md` y `docs/world.md` (o crear `docs/performance.md` si el volumen lo justifica, añadiéndolo al índice de `AGENTS.md`) con la escena de prueba y los números.

## Criterios de aceptación

- [ ] Escenario de prueba reproducible documentado (seed, método de teletransporte, loadout de todos los objetos, inmortal, zona con muchos enemigos y secuencia de golpes).
- [ ] Medición antes/después con FPS o ms/frame y cuellos de botella identificados; la caída brutal de FPS mejora de forma medible.
- [ ] Sin regresiones de jugabilidad: daños, hitboxes, tiempos, drops, passives y toggles de calidad/FX siguen igual.
- [ ] `docs/fx.md` y `docs/world.md` (o `docs/performance.md` + índice) actualizados con la prueba y los resultados.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Se rellena al cerrar: método de medición, números antes/después, ficheros tocados, comprobaciones realizadas y qué quedó pendiente.
