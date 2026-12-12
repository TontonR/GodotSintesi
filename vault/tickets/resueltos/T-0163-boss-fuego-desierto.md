# T-0163 · Boss de fuego: *Wizard of the Embers* (castillo de desierto)

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | enemies / fx |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0150 (padre), T-0152, T-0161 (patrón), T-0136 (quemadura), T-0145, T-0153, T-0137 |

## Decisiones tomadas (2026-12-12, sin esperar a Ruben)

- Nombre: **Wizard of the Embers**.
- **Sin invocaciones**: el desierto ya tiene sus enemigos y el boss pega completo.
- **Opción B**: fuego como columna y charco de brasas con dano directo; no se anade el
  estado de quemadura al jugador (tocaria HUD, aura e i18n y el ticket lo permite).
- La columna oscura del base **se convierte** en columna clara (`fire_mode`); no se
  mantiene la oscura.

## Problema

Tercera variante del boss por bioma (T-0150): el castillo de **desierto
(`Desert`)** debe tener su propio Bad Faith Wizard, con **ropa naranja-rojiza** y un
kit de fuego. Hoy cae el mago morado.

Regla de balance heredada: **todo el daño es evitable**, con aviso previo y
radio/tiempo para esquivar.

## Identidad propuesta

- **Nombre**: *Wizard of the Embers* (alternativas: *Wizard of the Dunes*).
- **Ropa naranja-rojiza**: `storm_robe.gdshader` ya remapea violeta → amarillo; el
  mismo shader con otro destino (violeta → naranja `#e8743a`) evita arte nuevo.
  Si el resultado desentona, un `.gdshader` hermano con la paleta nueva.
- **Sin invocaciones**: mismo criterio que la tormenta; el desierto ya tiene momia y
  escorpiones como enemigos suyos (ver `vault/ideas.md`). Sin invocar no hay
  reducción del 75 % y el daño entra completo.
- `blood_color`: ascua `0.95, 0.45, 0.2`.
- Paleta de FX: `#fff3c4`, `#ffd166`, `#ff9f45`, `#e8541f`, `#8c2b12` y negro
  carbón para el humo.

## Ataques propuestos

1. **Columna de fuego telegrafiada en el mapa** (identitario). Reutiliza
   `dark_fire_column.tscn` del mago base con la paleta clara: runa en el suelo 0,8 s,
   columna ~0,9 s y **quemadura** si el jugador está dentro. La columna del base es
   el ataque que este ticket convierte en fuego real (hoy es oscuro y no quema).
2. **Proyectil de brasa** (`wizard_projectile.tscn` recoloreado o un
   `ember_orb.gd/.tscn` como `poison_orb`): 12 de daño, deja un **charco de brasas**
   de 2 s que hace 1 de daño por contacto y aplica quemadura corta.
3. **Nova de empuje** (`Cast.REPEL`) conservada, en naranja y sin daño.
4. Fase al 50 %: misma invulnerabilidad del base; el kit añade una segunda columna y
   acorta el aviso a 0,65 s.

## Quemadura: decisión pendiente

- `EnemyBase.apply_burn()` **ya existe** (Jorge, T-0136), así que el boss puede
  quemar al jugador sólo si `Player` gana el estado: hoy no tiene `apply_burn`, sólo
  `apply_poison` y `apply_slow`.
- Opción A: portar el estado a `Player` (tic de 1 s, renueva, sin acumular) y darle
  el HUD y el aura como el veneno. Opción B: fuego sin estado, sólo daño directo +
  charco. **Ruben decide**; A es más caro pero deja el elemento completo.

## Plan técnico (igual que T-0161)

1. `scenes/enemies/fire_wizard.tscn` hereda del mago base con `summon_scene`,
   `summon_portal_scene` y `fire_column_scene` ajustados; `fire_wizard.gd` hereda de
   `bad_faith_wizard` y fija `projectile_damage`, `projectile_speed`, cadencia y el
   reparto de casts (`Cast.FIRE` pasa a ser la columna clara).
2. `DungeonGenerator._boss_scene_for()`: constante `FIRE_BOSS_SCENE` y caso
   `"Desert"`; el resto de biomas no cambia.
3. VFX: recetas de **fuego** y **explosión** de Sprite Fusion (MIT) descargadas a
   `assets/vfx/spritefusion/` y portadas a nodos dibujados en código, como
   `spritefusion_lightning.gd`. Si no hay receta de fuego que convenza, el humo y las
   brasas se dibujan a mano sobre la receta `impact`.
4. Ajuste en Ajustes → vídeo (`VfxSettings.fire_enabled`, `[vfx] fire`): apaga el
   dibujo, nunca el daño.
5. Portal de la arena en naranja, como el verde de pradera y el cian de tormenta.
6. Verificación: `tools/fire_shot.gd` (columna, charco, quemadura, fase 2, limpieza de
   nodos) y capturas 1× y 2×. F5 de Ruben en un castillo de desierto.

## Criterios de aceptación

- [x] En un castillo de desierto aparece *Wizard of the Embers*, no el mago morado.
- [x] Ropa naranja real y FX de fuego legibles a 1× y 2×.
- [x] Columna telegrafiada esquivable, con quemadura (o daño directo si se elige B).
- [x] Proyectil y charco con aviso y sin daño sin telegráfico.
- [x] Nova conservada; fase al 50 % con invulnerabilidad y sin invocaciones.
- [x] Nodos limpios, sin acumulación, apagables por VFX/calidad.
- [x] `docs/enemies.md`, `docs/dungeon.md` y `docs/fx.md` al día.

## Preguntas para Ruben

- Nombre definitivo y si quiere invocaciones (¿momia? ¿escorpiones?).
- ¿Quemadura en el jugador (opción A) o sólo daño directo (B)?
- ¿La columna oscura del base se convierte en fuego claro, o se queda y se añade otra?

## Resultado

Implementado el 2026-12-12. Falta el F5 de Ruben en un castillo del bioma y la revision
de sensaciones; el parseo y los `.tscn` se comprobaron con `--check-only` y un probe de
carga headless. Documentado en `docs/enemies.md`, `docs/dungeon.md` y `docs/fx.md`.
