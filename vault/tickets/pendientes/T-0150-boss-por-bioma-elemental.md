# T-0150 · Boss por bioma: variantes elementales del Bad Faith Wizard

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | enemies |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-04 |
| Relacionado | T-0137, T-0134, T-0149, T-0146, T-0147, T-0152, T-0161 |

## Tickets por variante

Este ticket es el **paraguas**: define lo común (bioma del castillo, selección,
kit base, portal y guardado). Cada variante concreta vive en su propio ticket, que la
desarrolla con detalle y referencia a este.

| Bioma | Elemento | Ticket |
|---|---|---|
| Pradera (Meadow) | veneno | **T-0152 · *Wizard of the Rot*** (hecho, en `revision`) |
| Bosque rojo (Red Forest) | electricidad | **T-0161 · *Wizard of the Storm*** |
| Desierto | fuego | pendiente de abrir |
| Zona nevada (Snow) | hielo | pendiente de abrir |
| Cementerio | agujeros negros y explosiones | pendiente de abrir (reconversión del mago actual) |

Cada ticket de variante debe cerrar: nombre e identidad, color de ropa, ataques
(proyectil y/o telegrafiado), estados, invocaciones, valores y FX. El loot queda fuera
de todos.

## Problema

Ruben: el boss actual (Bad Faith Wizard) debe tener una variante por bioma, una por
elemento. Cada variante cambia el color de la ropa y los ataques:

| Bioma | Elemento |
|---|---|
| Bosque (Meadow) | veneno |
| Bosque rojo (Red Forest) | electricidad |
| Desierto | fuego |
| Zona nevada (Snow) | hielo |
| Cementerio | agujeros negros y explosiones |

## Causa / contexto

- El boss actual es `bad_faith_wizard` (`scripts/enemies/bad_faith_wizard.gd`,
  `scenes/enemies/bad_faith_wizard.tscn`): mago a distancia con tres cast tipos
  (`Cast.BURST` abanico de proyectiles, `Cast.FIRE` columna de fuego oscuro telegrafiada,
  `Cast.REPEL` nova de empuje), invoca 2 caballeros
  (`summon_scene`/`no_honour_warrior`), recibe 75 % de daño mientras queden suyos y tiene
  una fase de invulnerabilidad al 50 % de vida.
- Hoy solo aparece en la arena de la última planta del castillo
  (`DungeonGenerator._spawn_floor_boss()`, docs/dungeon.md «Boss arena»). El color actual
  es morado (`blood_color = 0.58, 0.22, 0.98`; fuego oscuro `0.75, 0.3, 1.0` → `0.3,
  0.08, 0.55`). No hay nociones de bioma ni de elemento en el boss ni en su escena.
- El bioma se consulta con `WorldGenerator.biome_at_world_x()` / `display_name`
  (`Meadow`, `Red Forest`, `Desert`, `Snow`, `Cemetery`); el dungeon no tiene bioma, así
  que **dónde** aparece cada variante está por decidir (ver preguntas).
- Los FX útiles ya existen o están pedidos: fuego (T-0149), veneno (T-0145), hielo,
  electricidad, agujeros negros/explosiones (nuevos). La ropa se puede teñir con
  `modulate`/paleta mientras no haya arte nuevo.
- Referencias del proyecto: `EnemyBase` exporta stats por escena y `blood_color`; los
  ataques de área/proyectil se resuelven con escenas hijas (`dark_fire_column.tscn`,
  `wizard_projectile.tscn`).

## Decisiones cerradas (2026-12-04, Ruben)

- **Dónde**: la variante sale en la **arena del castillo según el bioma en el que está el
  castillo** (castillo de pradera → veneno, de bosque rojo → electricidad, de desierto →
  fuego, de nieve → hielo, de cementerio → agujeros negros y explosiones). No hay bosses
  elementales de mundo abierto.
- **Mago actual**: el morado **se queda como variante de cementerio** (agujeros negros y
  explosiones); no se borra, se reconvierte.
- **Moveset**: **personalizado por variante**, no un kit único recoloreado. Aprovechar al
  máximo los VFX de Sprite Fusion. Cada variante debe tener al menos uno de estos dos
  tipos de ataque: **lanzar un proyectil** o **generar un ataque telegrafiado en el mapa**
  (marca/runa en el suelo antes de golpear). El detalle de cada uno lo dará Ruben.
- **Arte**: tinte de ropa + **FX nuevos** por elemento (sin sprite nuevo por ahora).
- **Estados**: cada elemento aplica su estado (veneno, electrocutado, quemado, congelado;
  el agujero negro con su efecto propio). **El loot no lo hace este ticket**: la
  recompensa se decidirá aparte.

## Plan

1. Llevar el bioma del castillo al dungeon: `WorldStructures`/`WorldChunkBuilder` saben el
   bioma de la puerta; `DungeonGenerator`/`DungeonLayer` deben recibirlo (seed + bioma) y
   elegir la variante en `_spawn_floor_boss()`.
2. Modelo de datos de variante: color de ropa, paleta de proyectiles/FX, estado que aplica
   y 1–2 ataques propios. Mantener el kit base que ya funciona (invocaciones, 75 % de daño
   con caballeros vivos, fase de invulnerabilidad al 50 %, nova) salvo que el ataque
   elemental lo sustituya.
3. Ataques por elemento (borrador a concretar con Ruben):
   - **Veneno (T-0152, cerrado)**: orbes que explotan en nube + charco telegrafiado;
     invoca 2 slimes; sin fuego oscuro; conserva la nova.
   - **Electricidad (T-0161)**: rayo telegrafiado + proyectil de energía + orbe de
     fase 2; invoca 2 storm wisps (a confirmar).
   - **Fuego**: columna/bola de fuego con quemadura (T-0149).
   - **Hielo**: onda o proyectil que ralentiza/congela.
   - **Cementerio (mago actual)**: agujero negro que atrae y explota; el `Cast.FIRE` oscuro
     pasa a ser la explosión telegrafiada.
4. Elegir la variante con el bioma guardado y hacerla determinista por seed; el guardado
   del boss derrotado (T-0137) sigue siendo el mismo por castillo.
5. Mantener el portal de la arena y su desbloqueo igual para las cinco variantes.

## Preguntas pendientes (por variante, Ruben las detallará)

- **Pradera**: cerrada en T-0152 (slimes, sin fuego oscuro, nova sí).
- **Bosque rojo**: ficha propuesta en T-0161 (*Wizard of the Storm*, rayo, bolt,
  orbe de fase 2 y storm wisps); pendiente del visto bueno de Ruben.
- **Fuego / hielo / cementerio**: ataque concreto de cada elemento
  (¿proyectil, telegrafiado en el mapa o ambos?), nombre, color de ropa, valores
  (daño, cadencia, radio, duración de estados y telegráfico), invocaciones (caballeros u
  otra cosa) y qué ocurre si el castillo cae en un bioma sin variante definida.

## Criterios de aceptación

- [ ] Cada bioma tiene su variante con ropa y ataques claramente distintos.
- [ ] Cada variante tiene su ticket propio enlazado desde la tabla de arriba.
- [ ] El kit base del boss (fase, invocaciones, portal, guardado) se mantiene estable.
- [ ] Cada variante tiene al menos un proyectil o un ataque telegrafiado en el mapa.
- [ ] Los ataques elementales aplican su estado y tienen telegráfico legible a 1× y a 2×.
- [ ] Los FX elementales respetan los ajustes de calidad/VFX.
- [ ] `docs/enemies.md`/`docs/dungeon.md` actualizados; changelog y estado al cerrar.

## Resultado

Pendiente. Diseño base cerrado con Ruben (2026-12-04); la variante de pradera ya tiene
ficha completa en T-0152. Faltan las otras cuatro variantes y sus tickets. El loot queda
fuera.
