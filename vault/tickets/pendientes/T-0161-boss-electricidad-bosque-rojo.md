# T-0161 · Boss de electricidad: *Wizard of the Storm* (castillo de bosque rojo)

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | enemies / fx |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-10 |
| Relacionado | T-0150 (padre), T-0152 (patrón de variante), T-0145, T-0149, T-0153, T-0137, T-0154 |

## Problema

Segunda variante del boss por bioma (T-0150): el castillo de **bosque rojo
(`Red Forest`)** debe tener su propio Bad Faith Wizard, con ropa eléctrica y un kit
basado en los efectos de electricidad de Sprite Fusion. Nombre propuesto:
**Wizard of the Storm**.

Regla de balance de este ticket: **todo el daño es evitable**; cada ataque tiene
aviso previo, radio/tiempo para esquivar y ninguna cadena hace daño sin telegráfico.

## Identidad

- Ropa cian/azul eléctrico: tinte del sprite (multiply, como el verde de T-0152) y
  `blood_color` cian.
- Paleta de Sprite Fusion `VOLT` (la de `lightning`): blanco `#ffffff`, `#e9f8ff`,
  `#a3dcff`, `#5eb0ff`, `#5b6cff`, `#4733c4` y azul noche `#2a1b78`. El rayo es
  **blanco-azul, no amarillo**, para no confundirse con el oro de la UI ni con el parry.
- Kit base heredado: fase de invulnerabilidad al 50 %, 75 % de daño mientras queden
  invocaciones, portal de arena y guardado del boss (T-0137).

## Efectos de Sprite Fusion que se usan

Referencias (MIT): <https://www.spritefusion.com/pixel-art-vfx/lightning> y
<https://www.spritefusion.com/pixel-art-vfx/energy>. Se guardan las recetas en
`assets/vfx/spritefusion/lightning.ts` y `energy.ts` y se portan a nodos dibujados en
código, sin texturas, como `spritefusion_parry.gd`/`spritefusion_blood.gd`.

| Receta | Variante | Dónde se usa en el boss |
|---|---|---|
| `lightning` | **strike** | Ataque de zona: nube/aviso, rayo triple desde el cielo, destello, sacudida, marca quemada y arcos que reptan |
| `lightning` | **impact** | Impacto del proyectil (estrella de rayos, anillo, chispas y humo) y estallido al morir |
| `lightning` | **arc** | Cadena visual entre el punto de impacto y 2 puntos laterales; arcos del orbe de fase 2 |
| `lightning` | **crackle** | Aura del boss y estado “electrocutado” del jugador (arcos sobre el contorno) |
| `energy` | **charge** | Aviso de 0,35 s en la mano antes de lanzar el proyectil (motas que convergen) |
| `energy` | **bolt** | Proyectil: esfera/rayo con estela afilada y fogonazo de salida |
| `energy` | **orb** | Peligro de fase 2: orbe flotante que descarga contra el suelo cada ~1,4 s |
| `energy` | **beam** | Opcional, no en la primera pasada: barrido horizontal telegrafiado |

La receta `strike` real: aviso de nubes (0,42 s), 3 descargas a 0,62/1,02/1,36 s,
destello, `ripple` y sacudida; `impact`: estrella de 7 rayos 0,3 s + anillo + 64
chispas; `arc`: saltos cada 0,05 s durante 0,9 s; `crackle`: arcos sobre la silueta
y descargas cada 0,5–0,8 s; `orb`: orbe con filamentos y zap al suelo cada 1,1–1,5 s.

## Ataques

1. **Sky strike** (zona telegrafiada, sustituye al `Cast.FIRE` oscuro).
   - Runa circular bajo el jugador con **0,8 s** de aviso (se puede andar fuera).
   - Al caer: rayo triple de `lightning.strike` en el punto marcado.
   - **16 de daño** una sola vez en 28 px de radio; no deja tick ni charco.
   - Tras el impacto, 2 arcos cortos reptan hacia los lados: **solo visual**, sin daño.
   - Deja marca quemada 2 s y sacudida suave.
2. **Energy bolt** (proyectil, sustituye al abanico de 3 bolas).
   - `energy.charge` en la mano durante el wind-up (0,35 s) y una sola esfera.
   - Velocidad ~200 px/s, legible; se puede saltar o esquivar.
   - Impacto: **10 de daño** + `lightning.impact` + estado *electrocutado* (~2,5 s).
   - Si el jugador lo para o bloquea, el proyectil muere **sin** aplicar el estado
     (mismo contrato que el orbe de veneno de T-0152: defender bien no castiga).
3. **Nova de empuje** (`Cast.REPEL`): se conserva, cian, **0 daño**; solo desplaza.
4. **Plasma orb** (fase 2, por debajo del 50 %).
   - Un orbe flotante en la arena (`energy.orb`), máximo **1** a la vez, 6 s de vida.
   - Descarga contra el suelo cada **1,4 s**, con brillo de aviso 0,25 s antes.
   - **8 de daño** en 14 px; se esquiva andando. Reaparece 4 s después mientras el
     boss siga en fase 2.
5. **Invocaciones**: 2 **storm wisps** propuestos = `ghost.tscn` a escala 0,7, tinte
   cian, `base_attack` 5 y recarga 3,0 s (más lentos y flojos que uno salvaje), sin
   fuego oscuro. Alternativa si resulta caótico: 2 slimes cian como en pradera.

**Reparto de casts**: nova si el jugador está pegado; en fase 2 el orbe cuando no haya
uno activo; el resto, ~50 % strike y ~50 % bolt. Nunca dos strikes seguidos sin respiro.

## Estado “electrocutado” (jugador)

- Duración **2,5 s**, se refresca pero no se acumula.
- **−15 % velocidad** de movimiento (reutiliza `apply_slow(0.85, 2.5)` de T-0152).
- **Sin daño por tick**: el daño va en el golpe, así que todo el daño sigue siendo
  evitable y no hay muertes por un DOT que no se ve.
- Visual: `lightning.crackle` sobre el jugador (arcos cian) mientras dure; si los VFX
  están apagados, el estado sigue aplicando el slow.

## Valores iniciales (ajustables)

| Cosa | Valor |
|---|---|
| Vida / daño base | 750 / 15 (igual que el mago actual) |
| Strike: daño / radio / aviso | 16 / 28 px / 0,8 s |
| Bolt: daño / velocidad / radio | 10 / 200 px/s / 5 px |
| Shock: duración / slow | 2,5 s / −15 % |
| Orbe fase 2: daño / radio / intervalo / vida | 8 / 14 px / 1,4 s / 6 s |
| Aviso del zap del orbe | 0,25 s |
| Nova | 0 daño, igual que el base |
| Storm wisps | 2 + 2 (oleada al 50 %), 40 hp, escala 0,7 |

Con 100 hp de jugador, un fallo del strike (16) o del bolt (10) deja margen para
seguir; dos fallos seguidos no matan.

## Plan técnico

1. **VFX compartidos**
   - `scripts/fx/spritefusion_lightning.gd` (`SpriteFusionLightning`): `strike`,
     `impact`, `arc` y `crackle` en world-space, con dither Bayer y `particle_scale`.
   - `scripts/fx/spritefusion_energy.gd` (`SpriteFusionEnergy`): `charge`, `bolt` y
     `orb`; el `beam` se deja para una segunda pasada.
   - Guardar las recetas MIT en `assets/vfx/spritefusion/` y anotarlas en el README.
2. **Selección por bioma**
   - `DungeonGenerator`: nueva constante `ELECTRIC_BOSS_SCENE` y caso `"Red Forest"`
     en `_boss_scene_for()`; el resto sigue cayendo al mago morado.
   - `scenes/enemies/electric_wizard.tscn` hereda la escena del mago y solo cambia
     `projectile` (bolt eléctrico), `summon_scene` (ghost), `blood_color` y valores.
3. **Variante** (`scripts/enemies/electric_wizard.gd`, hereda de `bad_faith_wizard`)
   - `_init`: tinte/tint de ropa, `projectile_damage = 10`, `projectile_speed = 200`,
     `burst_count = 1`, `attack_cooldown` ~2,4 s.
   - `_pick_cast`/`_perform_attack`: `BURST` = bolt, `CAST_STRIKE = 7` = rayo,
     `REPEL` se conserva, `CAST_ORB = 8` en fase 2; `Cast.FIRE` no sale nunca.
   - `_spawn_strike()`: instancia `LightningStrike` en la posición del jugador.
   - `_spawn_orb()`: instancia `PlasmaOrb` con límite de 1 y lo recuerda.
   - `_summon_wave()`: 2 ghosts con tinte/escala/daño ajustados, sin
     `_dress_in_dark_fire`.
   - `_build_crackle()`: aura del cuerpo (partículas 1×1 + arcos procedurales).
   - `_on_death`: `lightning.impact` grande + cadena de arcos, sin daño.
4. **Nodos de ataque**
   - `scripts/enemies/lightning_strike.gd` (+ escena o instancia directa): rune de
     aviso, rayo, daño único, marca y limpieza; `setup(damage, telegraph, radius)`.
   - `scripts/enemies/electric_bolt.gd` (+ `.tscn`): mismo contrato que
     `poison_orb.gd` (`setup(dir, speed, damage, shooter)`), dibujo propio, impacto
     `lightning.impact` y `apply_shock` al jugador; guardia/parry lo destruyen sin estado.
   - `scripts/enemies/plasma_orb.gd`: flota, aviso, zap al `ground_y_at()`, límite y
     `queue_free()` limpio.
5. **Jugador**
   - `apply_shock(seconds)` (o llamada directa a `apply_slow`) + `ShockAura` visual;
     `_clear_shock` al morir/cargar y `save_state` sin persistir el estado.
   - No duplicar el sistema de veneno: el shock no hace DOT.
6. **Ajustes VFX**
   - `VfxSettings.lightning_enabled` (config `[vfx] lightning`) + fila en Ajustes si
     entra en el alcance de T-0143; el daño no se apaga, solo el dibujo.
7. **Verificación**
   - `tools/electric_shot.gd`: forzar cada cast, comprobar daño y aviso, que el orbe
     se limita a 1, que los nodos se limpian y que el parry anula el shock.
   - Capturas 1× y 2× de: strike antes/después, bolt, aura, orbe y muerte.
8. **Docs**: `docs/enemies.md` (ficha de la variante), `docs/dungeon.md` (mapa de
   biomas → boss), `docs/fx.md` (sección de rayo/energía), `docs/player.md` (shock);
   changelog, estado y ticket al cerrar.

## Decisiones a confirmar (Ruben)

- ¿Nombre **Wizard of the Storm** o prefieres otro?
- ¿Invocaciones: 2 ghosts (“storm wisps”) o 2 slimes cian? ¿O ninguna?
- ¿El shock solo ralentiza y se ve, o quieres también 1 dps durante 2,5 s?
- ¿El **plasma orb** solo en fase 2 o también antes, con menos frecuencia?
- ¿Quieres el `beam` horizontal telegrafiado como ataque extra, o lo dejamos fuera?
- ¿El strike es uno solo por cast o quieres dos marcas seguidas (la segunda en la
  posición actual del jugador) para castigar quedarse quieto?

## Criterios de aceptación

- [ ] En el castillo de bosque rojo aparece *Wizard of the Storm*, no el mago morado.
- [ ] Ropa/sangre/FX cian-blancos coherentes con `lightning`/`energy`.
- [ ] Strike telegrafiado (0,8 s) que se puede esquivar andando; daño único.
- [ ] Bolt con aviso de carga, esquivable, y shock que no se aplica si se para.
- [ ] Nova de empuje conservada; `Cast.FIRE` oscuro ya no aparece.
- [ ] Plasma orb de fase 2 limitado a 1, con aviso antes de cada descarga.
- [ ] 2 invocaciones ajustadas, sin fuego oscuro, y segunda oleada al 50 % intacta.
- [ ] Aura/crackle del boss y del jugador legibles a 1× y 2×, sin tapar el combate.
- [ ] Todos los nodos se limpian; sin acumulación; desactivable por VFX/calidad.
- [ ] `docs/enemies.md`/`docs/dungeon.md`/`docs/fx.md`/`docs/player.md` actualizados;
      changelog y estado al cerrar.

## Resultado

Pendiente. Diseño propuesto a partir de las recetas MIT de Sprite Fusion; Ruben
revisa y dice qué cambiar antes de implementar.
