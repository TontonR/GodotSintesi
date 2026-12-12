# T-0152 · Boss de veneno: *Wizard of the Rot* (castillo de pradera)

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | enemies / fx |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0150 (padre), T-0145 (veneno), T-0149 (quemado), T-0146, T-0137, T-0134 |

## Problema

Variante de veneno del boss por bioma (T-0150): el castillo de **pradera (Meadow)**
debe tener su propio Bad Faith Wizard, con ropa verde, orbes de veneno y charcos, en
lugar del mago morado. Nombre aprobado por Ruben: **Wizard of the Rot**.

## Identidad

- Mago con ropa verde tóxica: tinte del sprite y `blood_color` verde
  (propuesta `0.35, 0.85, 0.30` para la sangre/chispas; ropa en verdes oliva/bilis).
- Proyectiles y FX: lima/verde ácido (`0.45, 0.9, 0.2` a `0.2, 0.55, 0.1`), coherentes
  con el veneno de T-0145.
- Kit base heredado: fase de invulnerabilidad al 50 %, 75 % de daño mientras queden
  invocaciones, portal de arena y guardado de boss derrotado (T-0137).

## Decisiones cerradas (2026-12-04, Ruben)

- **Invocaciones**: 2 **slimes normales** (`scenes/enemies/slime.tscn`) en lugar de los
  caballeros `no_honour_warrior`. Mantienen el rol de escudo (75 % de daño mientras
  vivan). No llevarles el fuego oscuro (`_dress_in_dark_fire`).
- **`Cast.FIRE` (columna de fuego oscuro) desaparece** en esta variante; lo sustituye
  el ataque de charco telegrafiado.
- **Ataque de empuje (nova, `Cast.REPEL`) se mantiene** tal cual, teñido de verde.
- **Proyectil**: esferas verdes que **explotan en una nube de veneno**; el veneno que
  aplican dura **poco**.
- **Ataque de zona**: **puddles** (charcos) telegrafiados en el mapa.
- Efectos **visuales** de veneno/verdes por todo el boss (aura, orbe, nube, charco).
- Loot: fuera de este ticket (se decide aparte, ver T-0150).

## Ataques

1. **Orbe venenoso** (proyectil).
   - Esfera verde hacia el jugador; viaja en recta/leve arco, con estela de gotas.
   - Al impactar en jugador, suelo o al caducar: **explota en una nube pequeña**.
   - Nube: radio ~26 px, ~2 s, tick 2 daño / 0,5 s; aplica veneno corto (~3 s, ~2 dps).
   - El impacto directo hace poco daño (p. ej. 8): el peligro real es la nube.
2. **Charco de veneno** (ataque telegrafiado en el mapa).
   - Runa verde bajo el jugador durante ~0,6 s (marca legible, no instantánea).
   - Al activarse queda un **charco persistente** ~3 s que envenena y **ralentiza ~20 %**
     mientras estés dentro.
   - Máximo 3 charcos activos a la vez (si hace falta, el más viejo se desvanece).
3. **Nova de empuje** (`Cast.REPEL`): se conserva; tinte verde y chispas de veneno.
   Opcional (si queda bien): deja un anillo de 2–3 charcos pequeños al empujar.
4. **Invocación**: 2 slimes al ser visto y otra vez al bajar del 50 % de vida, igual que
   hoy con los caballeros.

**Reparto de casts** (orientativo): orbe ~50 %, charco ~35 %, nova por cercanía/cooldown
como ahora. Nunca dos ataques de zona seguidos sin respiro.

## Efecto "guapo" (estilo Sprite Fusion, sin arte nuevo)

- **Aura de esporas**: burbujas 1×1 verdes que suben alrededor del mago con deriva
  sinusoidal, siempre activa y más intensa al castear. Mismo truco que
  `_dress_in_dark_fire` (CPUParticles2D con textura 1×1), pero verde y alrededor del
  cuerpo, no sobre las invocaciones.
- **Carga del orbe**: fogonazo/goteo verde en la mano antes de lanzar.
- **Explosión**: salpicaduras + anillo de gas + burbujas que estallan.
- **Charco**: borde irregular, burbujas que suben y estallan, alpha bajo para no tapar
  el combate; borde de aviso más brillante durante el telegráfico.
- **Al morir**: estallido verde y charco final breve (sin dejar daño tras la muerte).

## Valores iniciales (ajustables al probar)

| Cosa | Valor |
|---|---|
| Orbe: daño directo | 8 |
| Orbe: velocidad | ~140 px/s |
| Nube del orbe: radio / vida / tick | 26 px / 2 s / 2 daño cada 0,5 s |
| Veneno del orbe | ~2 dps durante ~3 s |
| Charco: radio / vida | 34 px / 3 s |
| Charco: tick | 2 daño cada 0,5 s |
| Charco: slow | −20 % movimiento |
| Telegráfico del charco | 0,6 s |
| Charcos simultáneos | 3 |
| Slimes invocados | 2 + 2 (segunda oleada al 50 %) |

## Plan técnico

1. **Bioma del castillo (prerrequisito, sirve a las 5 variantes).**
   - `DungeonEntrance` resuelve `biome_at_world_x()` **antes** de descargar el mundo y
     guarda el nombre del bioma.
   - `DungeonLayer.enter()` lo pasa a `DungeonGenerator.start(seed, floor, biome)` y lo
     incluye en `save_state()`/`restore_from_save()` para que cargar dentro del castillo
     no cambie de variante.
   - `DungeonGenerator` mapea bioma → escena de boss; valor por defecto el mago actual
     (cementerio), así las variantes que falten no rompen nada.
2. **Andamiaje de la variante.**
   - `scripts/enemies/bosses/poison_wizard.gd` hereda de `bad_faith_wizard` y sobrescribe
     el reparto de casts y la ejecución; **no** meter un `if element == ...` en el base.
   - `scenes/enemies/poison_wizard.tscn` hereda la escena del mago y solo cambia tinte,
     paletas, `summon_scene = slime.tscn`, `blood_color` y valores exportados.
   - Evitar el fuego oscuro de los summons: override/flag para no llamar a
     `_dress_in_dark_fire` (o hacerlo opcional en el base).
3. **Generalizar `PoisonCloud`** (`scripts/collectables/poison_cloud.gd`), no duplicar:
   - Añadir a quién daña (grupo/máscara) y `setup(radius, dps, lifetime, tick, color)`,
     con el comportamiento actual de la pasiva como valores por defecto.
   - La versión del boss va por la ruta normal de daño del jugador (`take_damage_from`,
     con guardia), no por `take_damage` a secas.
4. **Estado de veneno del jugador** (mínimo, o consumir T-0145 si ya existe):
   - `apply_poison(dps, seconds)` con tick, no acumulable sin control, y tinte verde
     mientras dure. Si T-0145 ya lo implementó, este ticket solo lo usa.
5. **Orbe** (`poison_orb.gd/.tscn`): proyectil con `explode()` al impactar/caducar; instancia
   la nube generalizada; pool/límite para no acumular nodos.
6. **Charco** (`poison_puddle.gd/.tscn`): telegráfico → área con DOT + slow; límite de 3
   activos; `queue_free()` limpio.
7. **FX**: aura/esporas, estela del orbe, anillo de explosión, burbujas del charco; respetar
   ajustes de VFX/calidad y no tapar al jugador ni el HUD a 768×432.
8. **Probe headless** (patrón de `tools/`): forzar cada cast, comprobar daño/estado,
   que la nube y los charcos se limpian y que las invocaciones son slimes.
9. **Docs**: `docs/enemies.md` (ficha de la variante), `docs/dungeon.md` (bioma del
   castillo), `docs/fx.md` (veneno); changelog, estado y ticket al cerrar.

## Preguntas menores (no bloquean empezar)

- ¿El orbe explota **también** al caducar sin tocar nada, o solo al impactar? (propuesta:
  también al caducar, para no dejar proyectiles vivos).
- ¿La nube del orbe y el charco dañan también a los **slimes** del boss? (propuesta: no,
  son inmunes a su propio veneno).
- ¿El slow del charco afecta a enemigos o solo al jugador? (propuesta: solo jugador).

## Criterios de aceptación

- [x] En el castillo de pradera aparece *Wizard of the Rot*, no el mago morado.
- [x] Ropa/sangre/FX verdes y coherentes con el veneno de T-0145 (ropa por tinte, sin arte nuevo).
- [x] Orbe verde que explota en nube pequeña y envenena poco tiempo.
- [x] Charco telegrafiado en el mapa que envenena (y ralentiza) mientras estés dentro.
- [x] Nova de empuje conservada; `Cast.FIRE` oscuro ya no aparece en esta variante.
- [x] Invoca 2 slimes normales (y otra oleada al 50 %) sin fuego oscuro encima.
- [ ] Efectos visuales verdes legibles a 1× y a 2×, sin tapar combate ni HUD (**sin revisar: no se ha abierto Godot**).
- [x] Charcos/nubes limitados y limpiados; desactivable por ajustes de VFX/calidad (el daño sigue con el VFX apagado).
- [x] `docs/enemies.md`/`docs/dungeon.md`/`docs/fx.md` actualizados; changelog y estado
      al cerrar.

## Resultado

Hecho el 2026-12-04 por `buffy`, **sin texturas nuevas** (la ropa es un tinte del sprite).

- **Bioma del castillo**: `DungeonLayer.enter()` lee `biome_at_world_x()` en la puerta antes
  de descargar el mundo y se lo pasa a `DungeonGenerator.start(seed, floor, biome_name)`;
  `save_state()` guarda `{seed, floor, biome}` y `restore_from_save()` lo devuelve.
  `_boss_scene_for()` mapea `Meadow` → `poison_wizard.tscn`; el resto sigue con el morado.
  El portal de la arena se pinta verde en un castillo de pradera.
- **`poison_wizard.gd`** (hereda `bad_faith_wizard`): ropa y sangre verdes, esporas, tell
  verde de la nova, orbe de veneno en vez del abanico, charco telegrafiado en vez de la
  columna oscura, y **2 slimes** en vez de caballeros (sin fuego oscuro). Se mantienen la
  fase del 50 %, el 75 % de daño con invocaciones vivas, la nova y la muerte de los summons.
- **`poison_orb.gd/.tscn`**: orbe a 140 px/s, 8 de daño directo, estalla en nube de 26 px.
- **`poison_puddle.gd`**: runa de 0,6 s, charco de 3 s, 2 de daño + 2 dps/3 s de veneno +
  20 % de slow por tic (0,5 s), máximo 3 y parry que lo apaga.
- **`poison_cloud.gd` generalizada**: `setup(radio, dps, vida, segundos, sólo_jugador)` y
  `hits_player`/`hits_enemies`; la pasiva de los túberculos se comporta igual que antes.
- **`Player.apply_slow(multiplier, seconds)`**: slow genérico de hazard, multiplica en
  `effective_move_speed()`, no se acumula y se renueva.
- **Sin comprobar en Godot**: no se ha abierto el juego ni pasado probe, así que el parseo y
  el aspecto de la variante están sin ver. `tools/golden/*.json` no se ve afectado (no cambia
  el mundo).

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
