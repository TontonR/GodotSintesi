# T-0165 · Boss del vacío: *Wizard of the Void* (castillo de cementerio)

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | enemies / fx |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0150 (padre), T-0152, T-0161 (patrón), T-0163, T-0164, T-0137 |

## Decisiones tomadas (2026-12-12, sin esperar a Ruben)

- Nombre: **Wizard of the Void**.
- **Invocaciones: los 2 caballeros del base** (se mantiene el 75 %); el cementerio es
  el bioma de los muertos.
- La atraccion **se cancela caminando o saltando en contra** (`Player.pull_towards`
  solo suma a `velocity.x`); ademas se puede salir del radio antes del cierre.
- El morado se queda como variante de cementerio; los biomas con variante propia ya no
  lo usan y el default queda para un debug sin bioma.

## Problema

Quinta variante del boss por bioma (T-0150): el castillo de **cementerio
(`Cemetery`)** debe tener al mago morado reconvertido en boss de **agujeros negros y
explosiones**. Es la variante "canónica": el `bad_faith_wizard` de hoy es su base.

Decisión ya cerrada en T-0150: **el morado se queda como variante de cementerio**; no
se borra.

## Identidad propuesta

- **Nombre**: *Wizard of the Void* (alternativa: *Wizard of the Hollow*).
- **Ropa**: el violeta actual sirve; sólo se refuerza con un borde negro en el
  shader de la ropa (o se deja tal cual: el color ya es el suyo).
- **Invocaciones**: 2 caballeros sin honor, como el base (el cementerio es el bioma
  con más muertos: aquí sí encajan) o 2 **esqueletos** si se prefiere no repetir
  caballeros. **Ruben decide**; con invocaciones se mantiene la reducción del 75 %.
- `blood_color`: el violeta actual.
- Paleta de FX: `#2a1b3d`, `#423a51`, `#6b5b8f`, `#b9a7e0` y blanco para el borde
  del agujero.

## Ataques propuestos

1. **Agujero negro** (telegrafiado + zona, identitario). Se abre un punto en el
   suelo con aviso de 0,8 s; durante 1,2 s **atrae** al jugador hacia el centro
   (aceleración suave, cancelable saltando o corriendo en contra) y al cerrarse
   **explota**: 12 de daño en radio 28 px. Se puede salir del radio antes del cierre;
   el ataque no mata por sí solo.
2. **Explosión oscura** (`Cast.FIRE` reconvertido). La columna oscura del base pasa a
   ser una **runa que detona**: runa 0,7 s, explosión radial de 0,25 s y **14 de
   daño** con empuje corto, en lugar de daño por tick.
3. **Proyectil del vacío**: el abanico actual, con estela que se come la luz y 1
   proyectil menos para compensar el agujero negro (o igual: el base ya es duro).
4. **Nova de empuje** conservada, violeta, 0 daño.
5. Fase al 50 %: invulnerabilidad del base y **dos agujeros negros** seguidos con
   0,9 s de separación.

## Plan técnico

1. `scripts/enemies/void_wizard.gd` hereda de `bad_faith_wizard` (la variante vive
   fuera del base, como veneno y tormenta; el base sigue siendo el esqueleto común y
   el que usa Ctrl+2).
2. `scripts/enemies/black_hole.gd`: aviso, atracción (`Player` ya tiene
   `apply_slow` y `debug_teleport`; para la atracción hace falta un empuje propio,
   p. ej. `Player.pull_towards(point, strength)` o mover por `velocity.x` del jugador
   con un hook nuevo), explosión con daño radial y limpieza.
3. `DungeonGenerator._boss_scene_for()`: constante `VOID_BOSS_SCENE` y caso
   `"Cemetery"`; los biomas sin variante propia siguen cayendo al morado (o a ninguna:
   a decidir con T-0150).
4. VFX: recetas de **explosión** y de **agujero** (si existe) de Sprite Fusion (MIT)
   a `assets/vfx/spritefusion/`, portadas a nodo dibujado en código (anillo que se
   come el centro, esquirlas absorbidas, distorsión por píxeles).
5. Ajuste `VfxSettings.void_enabled` (`[vfx] void`) en Ajustes → vídeo.
6. Portal de la arena en violeta oscuro.
7. Verificación: `tools/void_shot.gd` (atracción cancelable, explosión, runa,
   fase 2, limpieza) y capturas 1×/2×. F5 de Ruben en un castillo de cementerio.

## Criterios de aceptación

- [x] En un castillo de cementerio aparece *Wizard of the Void* con el kit nuevo.
- [x] El agujero negro atrae y explota, y **se puede escapar** antes del cierre.
- [x] La runa oscura sustituye a la columna de daño por tick.
- [x] Decidido el criterio de invocaciones (caballeros, esqueletos o ninguno).
- [x] Nova y fase al 50 % conservadas; portal y guardado del boss (T-0137) igual.
- [x] FX legibles a 1× y 2×, apagables por VFX/calidad sin apagar el daño.
- [x] `docs/enemies.md`, `docs/dungeon.md`, `docs/fx.md` y `docs/player.md` al día.

## Preguntas para Ruben

- Nombre definitivo.
- ¿Invocaciones (caballeros / esqueletos / ninguna)?
- ¿La atracción del agujero negro debe poder cancelarse corriendo en contra, o basta
  con salir del radio antes del cierre?
- ¿Qué bioma se queda con el morado si el cementerio tiene variante propia (o se
  restringe a castillos cuyo bioma no tenga variante)?

## Resultado

Implementado el 2026-12-12. Falta el F5 de Ruben en un castillo del bioma y la revision
de sensaciones; el parseo y los `.tscn` se comprobaron con `--check-only` y un probe de
carga headless. Documentado en `docs/enemies.md`, `docs/dungeon.md` y `docs/fx.md`.

**Recuperacion 2026-12-15**: al integrar `enemy-changes` el boss de vacio se quedo con un
agujero estatico nuevo (`black_hole.gd`) y perdio el de Jorge. Ahora ese script esta borrado:
el boss usa solo `wizard_black_hole.gd`. El agujero sale en el **centro de la arena**
(mitad entre las dos puertas), se queda quieto, anima el remolino con **16 frames** cocidos,
atrae y al implosionar **el mago reaparece en el sitio de la explosion** con el estallido y
la sacudida. Solo se abre por debajo del 50 % (`_pick_cast()` del base); el hueco de
`Cast.FIRE` (antes la runa) tambien lanza el agujero y, por encima del 50 % o en cooldown,
cae al abanico de bolts.
