# T-0161 · Boss de electricidad: *Wizard of the Storm* (castillo de bosque rojo)

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | enemies / fx |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0150 (padre), T-0152 (patrón de variante), T-0145, T-0149, T-0153, T-0137, T-0154 |

## Problema

Segunda variante del boss por bioma (T-0150): el castillo de **bosque rojo
(`Red Forest`)** debe tener su propio Bad Faith Wizard, con **ropa amarilla** y un kit
basado en los efectos de electricidad de Sprite Fusion. Nombre aprobado:
**Wizard of the Storm**.

Regla de balance: **todo el daño es evitable**; cada ataque tiene aviso previo,
radio/tiempo para esquivar y ninguna cadena hace daño sin telegráfico.

## Identidad

- **Ropa amarilla**. El sprite es morado y un `modulate` multiplicativo no lo vuelve
  amarillo: hace falta un **shader de reemplazo de tono** (morado → amarillo,
  conservando luminancia) aplicado al `AnimatedSprite2D` de la variante, o arte nuevo.
  Es el único punto del ticket que no se resuelve con exports.
- Rayos y partículas en la paleta `VOLT` de Sprite Fusion: blanco `#ffffff`,
  `#e9f8ff`, `#a3dcff`, `#5eb0ff`, `#5b6cff`, `#4733c4` y azul noche `#2a1b78`.
  El rayo es **blanco-azul, no amarillo**, para no confundirse con el oro de la UI ni
  con el parry.
- `blood_color`: amarillo eléctrico suave (propuesta `0.95, 0.85, 0.3`) para que las
  chispas del golpe acompañen a la ropa; ajustable a cian si desentona.
- **Sin invocaciones**: no hay caballeros, slimes ni storm wisps. Por tanto tampoco
  hay reducción del 75 % al daño: el boss recibe daño completo. Se mantienen la fase
  de invulnerabilidad al 50 %, el portal y el guardado del boss (T-0137).

## Efectos de Sprite Fusion que se usan

Referencias (MIT): <https://www.spritefusion.com/pixel-art-vfx/lightning> y
<https://www.spritefusion.com/pixel-art-vfx/energy>. Se guardan las recetas en
`assets/vfx/spritefusion/lightning.ts` y `energy.ts` y se portan a nodos dibujados en
código, sin texturas, como `spritefusion_parry.gd`/`spritefusion_blood.gd`.

| Receta | Variante | Dónde se usa |
|---|---|---|
| `lightning` | **arc (chain)** | **Ataque insignia**: hasta 3 puntos de electricidad (4 en fase 2) que se encienden y se conectan en cadena; los arcos saltan de uno a otro |
| `lightning` | **impact** | Estallido en cada punto de la cadena, en los extremos del beam, al impactar el bolt y al morir el boss |
| `lightning` | **crackle** | Aura del boss y marco de la pantalla al recibir el shock |
| `lightning` | **strike** | No se usa en la primera pasada (queda como opción futura) |
| `energy` | **charge** | Aviso de 0,35 s en la mano antes de lanzar el bolt |
| `energy` | **bolt** | Proyectil básico con estela afilada |
| `energy` | **beam** | **Rayo horizontal** telegrafiado que cruza la arena y se salta |
| `energy` | **orb** | No se usa (era el peligro de la fase 2 con invocaciones) |

Recetas reales: `arc` enlaza puntos cada 0,05 s durante ~0,9 s, con marcas en el suelo
y descargas al conectar; `impact` es una estrella de 7 rayos de 0,3 s + anillo + 64
chispas; `beam` abre en 0,07 s con borde dentado y pulso; `crackle` dibuja arcos sobre
el contorno.

## Ataques

1. **Cadena de puntos** (zona telegrafiada; ataque principal).
   - Aparecen **3 puntos** de electricidad en el suelo (en fase 2, **4**): uno bajo el
     jugador y el resto a los lados, dentro de la sala.
   - **0,7 s de aviso**: cada punto es un círculo/aro cian con chispas que suben; se
     puede andar fuera.
   - Al cerrarse: `lightning.arc` conecta los puntos en cadena y cada uno estalla con
     `lightning.impact`.
   - **9 de daño** al jugador por cada punto que pise en el instante de la descarga
     (radio 16 px). Los arcos entre puntos son **solo visuales**: no dañan la línea.
   - Los puntos se colocan con `clamp_x_to_hall()` y sobre `ground_y_at()`.
2. **Beam horizontal** (zona telegrafiada; “invocar rayos”).
   - Una línea fina cian a la altura del pecho del jugador cruza la arena durante
     **0,7 s** (aviso), con chispas en el suelo bajo la línea.
   - Después, `energy.beam` dispara un rayo horizontal durante **0,3 s**.
   - **14 de daño** una vez si el jugador está en la franja; **se salta** (el salto
     limpia la altura) o se esquiva saliendo del tramo.
   - El beam se ancla en dos puntos del suelo que estallan con `lightning.impact` al
     empezar y al terminar: el impacto tiene función, no es solo decoración.
   - En fase 2 el aviso baja a 0,6 s y el beam puede salir dos veces con 0,9 s de
     separación; sigue siendo esquivable con un salto bien timed.
3. **Energy bolt** (proyectil básico).
   - `energy.charge` en la mano 0,35 s y una esfera a ~200 px/s.
   - **10 de daño** + `lightning.impact`; al impactar aplica el **shock** (punto 3).
   - Si lo para o bloquea, muere **sin** aplicar shock (mismo contrato que el orbe de
     veneno de T-0152: defender bien no castiga).
4. **Nova de empuje** (`Cast.REPEL`): se conserva, cian, **0 daño**; solo desplaza.
5. **Sin invocaciones**: la oleada al 50 % no existe; la fase solo cambia el kit
   (4 puntos de cadena, beam más rápido) y mantiene la invulnerabilidad del break.

**Reparto de casts**: nova si el jugador está pegado; el resto alterna cadena y beam
con el bolt como relleno. Nunca dos cadenas seguidas sin respiro.

## Shock: aturdimiento de pantalla

Al recibir un ataque eléctrico (bolt, cadena o beam):

- **Un frame congelado** (hit-stop de un solo frame renderizado).
- **Brillo cian-blanca más alto** durante **0,2 s** (flash a alpha ~0,55).
- Después **se desvanece durante ~1 s**, no de golpe.
- No hace daño por tick, no ralentiza ni bloquea el control más allá del frame
  congelado: el castigo es el daño del golpe y la pérdida de lectura.
- El estado no se guarda ni se acumula: cada impacto reinicia el flash.

Implementación propuesta en `FX`: `shock_screen()`, con un `CanvasLayer` de flash en
`process_mode = ALWAYS`; congela un frame con `get_tree().paused = true` + espera un
`process_frame` y despausa, y mantiene el tween de alpha en tiempo real. Si el pause
choca con el menú/inventario, la alternativa es `Engine.time_scale = 0` durante un
frame con un nodo ALWAYS que lo restaure. Es la única pieza delicada del ticket.

## Valores iniciales (ajustables)

| Cosa | Valor |
|---|---|
| Vida / daño base | 750 / 15 (igual que el mago actual) |
| Cadena: puntos / aviso / daño / radio | 3 (4 en fase 2) / 0,7 s / 9 / 16 px |
| Beam: daño / aviso / activo / franja | 14 / 0,7 s / 0,3 s / ~16 px de alto |
| Bolt: daño / velocidad / radio | 10 / 200 px/s / 5 px |
| Shock: freeze / brillo / fundido | 1 frame / 0,2 s / 1 s |
| Nova | 0 daño, igual que el base |

Con 100 hp, fallar la cadena entera (9) o el beam (14) deja margen; el bolt (10) no
mata ni encadenado con un solo fallo.

## Plan técnico

1. **VFX compartidos**
   - `scripts/fx/spritefusion_lightning.gd` (`SpriteFusionLightning`): `arc`, `impact`
     y `crackle` en world-space con dither Bayer y `particle_scale`; `strike` se puede
     portar ya o dejar para después.
   - `scripts/fx/spritefusion_energy.gd` (`SpriteFusionEnergy`): `charge`, `bolt` y
     `beam`.
   - `FX.shock_screen()` con el hit-stop y el flash descritos.
   - Guardar las recetas MIT en `assets/vfx/spritefusion/` y anotarlas en el README.
2. **Ropa amarilla**
   - `resources/shaders/storm_robe.gdshader` (o similar): convierte los tonos morados
     del sprite a amarillo conservando brillo/sombra; se aplica solo en la escena de la
     variante. Si el resultado no convence, la alternativa es arte dedicado.
3. **Selección por bioma**
   - `DungeonGenerator`: `ELECTRIC_BOSS_SCENE` y caso `"Red Forest"` en
     `_boss_scene_for()`; el resto sigue cayendo al mago morado.
   - `scenes/enemies/electric_wizard.tscn` hereda la escena del mago, **sin**
     `summon_scene`, con `projectile` = bolt eléctrico y los valores de arriba.
4. **Variante** (`scripts/enemies/electric_wizard.gd`, hereda de `bad_faith_wizard`)
   - `_init`: ropa/`blood_color`, `projectile_damage = 10`, `projectile_speed = 200`,
     `burst_count = 1`, `attack_cooldown` ~2,4 s.
   - `_pick_cast`/`_perform_attack`: `BURST` = bolt, `CAST_CHAIN = 7`,
     `CAST_BEAM = 8`, `REPEL` se conserva; `Cast.FIRE` no sale nunca.
   - `_spawn_chain()`: pide a `ChainNodes` los puntos y espera su señal de descarga
     para aplicar daño; máximo de puntos según fase.
   - `_spawn_beam()`: instancia `ElectricBeam`; fase 2 cambia aviso/cadencia.
   - `_summon_wave()`: no se llama (sin escena de invocación).
   - `_build_crackle()`: aura del cuerpo (partículas 1×1 + arcos procedurales).
   - `_on_death`: `lightning.impact` grande + cadena de arcos, sin daño.
5. **Nodos de ataque**
   - `scripts/enemies/chain_nodes.gd`: coloca 3–4 puntos, dibuja aros/chispas de
     aviso, conecta con arcos, aplica daño en cada punto y se limpia; emite `zapped`.
   - `scripts/enemies/electric_beam.gd`: línea de aviso, beam activo, hitbox/franja,
     anclajes con impact y limpieza.
   - `scripts/enemies/electric_bolt.gd` (+ `.tscn`): mismo contrato que
     `poison_orb.gd` (`setup(dir, speed, damage, shooter)`), dibujo propio, impacto
     `lightning.impact` y `FX.shock_screen()` al acertar; guardia/parry lo destruyen
     sin shock.
6. **Ajustes VFX**
   - `VfxSettings.lightning_enabled` (config `[vfx] lightning`) + fila en Ajustes si
     entra en T-0143; el daño no se apaga, solo el dibujo. El shock visual también
     respeta el ajuste (el daño sigue).
7. **Verificación**
   - `tools/electric_shot.gd`: forzar cada cast, comprobar aviso/daño, que la cadena
     respeta 3/4 puntos, que el beam se salta, que el parry anula el shock, que el
     hit-stop dura un frame y que todos los nodos se limpian.
   - Capturas 1× y 2×: cadena antes/después, beam, bolt, aura, shock y muerte.
8. **Docs**: `docs/enemies.md` (ficha de la variante), `docs/dungeon.md` (mapa de
   biomas → boss), `docs/fx.md` (rayo/energía y shock), `docs/player.md` si toca el
   estado; changelog, estado y ticket al cerrar.

## Decisiones ya cerradas (2026-12-10, Ruben)

- Nombre **Wizard of the Storm**.
- **Sin invocaciones**: la identidad son los puntos de electricidad conectados en
  cadena (un ataque).
- Shock = **pantalla congelada un frame + brillo alto 0,2 s + fundido de 1 s**.
- El **impact** de Sprite Fusion se usa en cadena, beam, bolt y muerte.
- El boss **invoca rayos** con el **beam**.
- **Ropa amarilla**.

## Criterios de aceptación

- [ ] En el castillo de bosque rojo aparece *Wizard of the Storm*, no el mago morado.
- [ ] Ropa amarilla real (shader o arte), con rayos blanco-azules.
- [ ] Cadena de 3 puntos (4 en fase 2) telegrafiada 0,7 s, esquivable, con arcos e
      `impact` en cada punto.
- [ ] Beam horizontal telegrafiado que se puede saltar/esquivar, con anclajes de
      `impact`.
- [ ] Bolt con aviso de carga y shock que no se aplica si se para.
- [ ] Shock: un frame congelado, brillo 0,2 s y fundido ~1 s, sin DOT ni bloqueo extra.
- [ ] Nova de empuje conservada; `Cast.FIRE` oscuro ya no aparece.
- [ ] Sin invocaciones y sin reducción del 75 %; fase al 50 % con invulnerabilidad.
- [ ] Aura/crackle legibles a 1× y 2×, sin tapar el combate ni el HUD.
- [ ] Todos los nodos se limpian; sin acumulación; desactivable por VFX/calidad.
- [ ] `docs/enemies.md`/`docs/dungeon.md`/`docs/fx.md` actualizados; changelog y
      estado al cerrar.

## Resultado

Implementado el 2026-12-10 sin abrir Godot (regla del repo): queda el F5.

- **Escena y variante**: `electric_wizard.tscn` hereda del mago base con
  `projectile` = `electric_bolt.tscn` y `summon_scene` / `summon_portal_scene` /
  `fire_column_scene` a `null`. `electric_wizard.gd` fija `projectile_damage` 10,
  `projectile_speed` 200, `burst_count` 1 y `attack_cooldown` 2.4, y reparte
  `CAST_CHAIN`/`CAST_BEAM`/`BURST` sin dos cadenas seguidas. `_phase_break()` es el
  base, así que la invulnerabilidad al 50 %, el portal y el guardado siguen ahí;
  sin invocaciones no hay reducción del 75 %.
- **Ropa amarilla**: `resources/shaders/storm_robe.gdshader` sobre el sprite de la
  variante; remapea la banda violeta a amarillo conservando saturación y valor,
  con máscara por saturación para no tocar contornos ni piel. El tinte de blood es
  el amarillo eléctrico del ticket y el tell del repel es cian.
- **Ataques**: `chain_nodes.gd` (3 puntos, 4 en fase 2; aviso 0.7 s; 9 de daño por
  punto en radio 16 px con distancia a los pies; arcos visuales), `electric_beam.gd`
  (aviso 0.7 s / 0.6 en fase 2, 320 px centrados en el jugador y recortados a la
  sala, activo 0.3 s, 14 de daño si el cuerpo cruza la línea, segunda pasada a 0.9 s
  en fase 2, anclajes con impact al empezar y terminar) y `electric_bolt.gd/.tscn`
  (carga 0.28 s, 200 px/s, 10 de daño, shock solo en impacto limpio; guardia/parry
  lo apagan con `fizzle()`).
- **VFX**: `SpriteFusionLightning` (arc, chain, impact de 7 rayos + anillo + 64
  chispas, crackle) y `SpriteFusionEnergy` (charge, beam) portados de las recetas
  `lightning.ts` (descargada y guardada) y `energy.ts`. `FX.shock_screen()` congela
  un frame con `Engine.time_scale = 0`, flash cian-blanco 0.55 durante 0.2 s y
  fundido de 1 s; no se acumula ni pelea con el árbol pausado.
- **Selección por bioma**: `ELECTRIC_BOSS_SCENE` y caso `"Red Forest"` en
  `_boss_scene_for()`; el resto sigue igual.
- **Ajuste**: `VfxSettings.lightning_enabled` (`[vfx] lightning`) con fila nueva
  **Lightning effects / Efectos eléctricos** en Ajustes → vídeo. El daño no se
  apaga.
- **Docs**: `docs/enemies.md`, `docs/dungeon.md` y `docs/fx.md` actualizados, más
  la tabla de recetas en `assets/vfx/spritefusion/README.md`.
- **Falta**: F5 dentro de un castillo de bosque rojo — parseo, compilación del
  shader, aspecto de la ropa, avisos, shock a 1× y 2× y que el beam se salte.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
