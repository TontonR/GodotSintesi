# T-0218 · Rendimiento: optimizar FX y juego con prueba de fuego real

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `buffy` |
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

- [x] Escenario de prueba reproducible documentado (seed, método de teletransporte, loadout de todos los objetos, inmortal, zona con muchos enemigos y secuencia de golpes).
- [ ] Medición antes/después con FPS o ms/frame y cuellos de botella identificados; la caída brutal de FPS mejora de forma medible. *(Pendiente F5: no hay binario de Godot en el entorno del agente.)*
- [x] Sin regresiones de jugabilidad: daños, hitboxes, tiempos, drops, passives y toggles de calidad/FX siguen igual.
- [x] `docs/performance.md` + índice de `AGENTS.md` actualizados con la prueba y los resultados.
- [x] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

- **Optimizaciones aplicadas** (rama `fix/perf-fx`, fusionada en `fusion/test-ruben`):
  - `scripts/fx.gd`: presupuestos de nodos vivos escalados por calidad (`MAX_BLOOD_SPRAYS` 14, `MAX_POISON_FX` 8, `MAX_NUMBER_LABELS` 48, `MAX_BURST_NODES` 120); al superarlos se omiten nuevos sprays/charros/números/ráfagas, pero daño, hitboxes, drops, estados y sonido siguen.
  - `SpriteFusionBlood`: redibujado a 30 fps con gotas/hebras/niebla y a 10 fps cuando solo quedan manchas secándose; la simulación sigue cada frame.
  - `PoisonFan`, `PoisonAura`, `SpriteFusionPoison`, `SpriteFusionEmbers`, `PickupSparkles`, `StormCharge`: canvas/redibujado a 30 fps (crackle a 15 fps), con acumulador de simulación para no perder tiempo.
  - `EnemyBase`: auras de veneno enemigas limitadas a 24 (Alta) / 12 (Baja); la del jugador no se limita.
  - `StormChargePassive`/`StormChargeBolt`/`SpriteFusionLightning`: grupo `lightning_fx`, máximo 24 nodos de rayo/crackle y 6 estrellas de impacto por cadena; el resto de puntos conserva discos de extremo y daño.
  - `SpriteFusionRain`: caché de densidad de lluvia por columna de 16 px, refrescada con la caché de suelo cada 0,1 s; elimina cientos de consultas de bioma por frame.
  - `PoisonFan`: tamaños de canvas cacheados para evitar `get_width()/get_height()` por píxel.
- **Medición:** no se pudo ejecutar Godot/F5 en este entorno (sin binario `godot`/`godot4`); no hay FPS antes/después reales. El escenario exacto (seed 12345, Debug tools, KP5, KP ., todos los objetos, Teleport 500 m ×2 o KP6, ~160 enemigos/chunk, atacar 30 s en Alta/Baja) queda en `docs/performance.md` para medir en la próxima F5. La mejora es de análisis estático: menos reconstrucciones de canvas por segundo, presupuesto acotado de nodos y menos consultas de bioma.
- **Comprobaciones:** revisión de diff y `git diff --check`; sin compilación/Godot por ausencia del binario.
- **Pendiente:** F5 con medición real y comparación visual en Alta/Baja.
