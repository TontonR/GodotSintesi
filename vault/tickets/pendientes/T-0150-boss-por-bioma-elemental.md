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
| Relacionado | T-0137, T-0134, T-0149, T-0146, T-0147 |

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

## Plan (borrador; crece con las respuestas a las preguntas)

1. Separar la identidad del boss en datos: una variante = color de ropa + paleta de
   proyectiles + 1–2 ataques propios + elemento (estado y FX).
2. Elegir el modelo: N escenas hijas del mismo script con exports distintos
   (`bad_faith_wizard_poison.tscn`, etc.) o una sola escena con un `BiomeElement`
   inyectado al spawn.
3. Mantener la base que ya funciona (invocaciones, 75 % de daño, fase al 50 %, nova) y
   sustituir/añadir casts por elemento:
   - Veneno: charco/nube persistente y DOT (reutiliza `poison_cloud.gd` y T-0145).
   - Electricidad: cadena/rayo telegrafiado con salto entre objetivos.
   - Fuego: columna de fuego y quemadura (T-0149).
   - Hielo: proyectil/onda que ralentiza o congela y suelos resbaladizos.
   - Agujeros negros y explosiones: atracción breve + estallido, con telegráfico claro.
4. Definir qué es común a todos (stats, invocaciones, arena, portal, guardado T-0137) y
   qué cambia (ropa, proyectiles, FX, sonido, nombre).
5. Respetar el guardado del boss derrotado y el portal de la arena; si los bosses salen
   fuera del castillo, definir su persistencia por bioma.

## Preguntas para cerrar el diseño (Ruben)

- ¿Dónde aparece cada variante: solo en el castillo temático del bioma, en la arena final,
  o también como boss de mundo abierto en cada bioma?
- ¿Sustituyen al mago actual o conviven (el mago morado sigue existiendo)?
- ¿Los cinco comparten el mismo kit base (invocaciones, nova, fase) o cada uno tiene kit
  propio?
- ¿Cómo se elige la variante: bioma del castillo, seed, castillo de cada bioma?
- ¿La ropa cambia solo de color o también de silueta/sprite?
- ¿El elemento debe ser un estado (quemado, envenenado, congelado, electrocutado) o solo
  visual/damage type?
- ¿Loot y recompensa por variante? ¿Afecta al balance (vida/daño) o solo al moveset?

## Criterios de aceptación

- [ ] Cada bioma tiene su variante con ropa y ataques claramente distintos.
- [ ] El kit base del boss (fase, invocaciones, portal, guardado) se mantiene estable.
- [ ] Los ataques elementales tienen telegráfico y se leen a 1× y a 2×.
- [ ] Los FX elementales respetan los ajustes de calidad/VFX.
- [ ] `docs/enemies.md`/`docs/dungeon.md` actualizados; changelog y estado al cerrar.

## Resultado

Pendiente.
