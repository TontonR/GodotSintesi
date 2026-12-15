# T-0149 · El slash tiene que ir con cada ataque (sube, baja, estocada)

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | fx / player |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0139 |

> Renumerado de T-0143 a T-0149: el T-0143 lo ocupó el pase grande de interfaz mientras
> este ticket estaba en curso.

## Problema / petición

Ruben: «el efecto fx de slash está mal colocado: al principio va de abajo a arriba, luego
de arriba a abajo y finalmente una estocada; rehazlo y comprueba captura a captura por frame
si está perfectamente colocado todo».

## Causa / contexto

T-0139 inscribía **el mismo creciente** en la caja de golpe de los tres ataques: un círculo
de radio 33 centrado 25 px delante. Eso lo dejaba grande, demasiado adelantado y sin
dirección propia: ni el arco de ataque 1 subía, ni el de 2 bajaba, ni el de 3 era una
estocada. Además el barrido ocurría al 17 % de la animación, cuando la hoja todavía no ha
salido en ninguno de los tres sheets.

## Plan

1. Tres formas (`SHAPE_UP`, `SHAPE_DOWN`, `SHAPE_THRUST`) elegidas por paso del combo.
2. Geometría calcada de la estela que dibuja el artista en los propios sheets, no de la caja.
3. Ventana de barrido propia por ataque, leída frame a frame del sheet.
4. Herramienta de captura por frame (`tools/slash_shot.gd`) y revisión visual de cada frame.

## Criterios de aceptación

- [x] Ataque 1 sube, ataque 2 baja y ataque 3 es una estocada horizontal.
- [x] El creciente cae sobre la estela pintada del sheet y la punta blanca de la estocada
  sobre la punta de la espada (comprobado en píxeles de capturas reales).
- [x] El efecto no aparece antes de que la hoja salga, ni se queda tras el ataque.
- [x] Funciona a izquierda (todo espejado) y lo usan solo los ataques del jugador.
- [x] Docs actualizados y `changelog.md` / `estado.md` al cerrar.

## Resultado

- `scripts/fx/player_slash.gd` reescrito: `ARC_CENTER` (34, −3.5), `ARC_RADIUS` 21 y
  `ARC_END` ±1.48 rad salen de ajustar un círculo a la estela de `Attack 1 f4` /
  `Attack 2 f2` (art x 36..55, y −24..+17, convertido con la escala del sprite 0.7325).
  `THRUST_BASE` 16 / `THRUST_TIP` 54 / `THRUST_Y` +4 salen de la hoja estirada de
  `Attack 3 f2` (punta en art x 100..103 → mundo x ≈ 50). El nodo está sobre el centro del
  creciente, así que la estocada resta ese offset para dibujarse en espacio del jugador.
- Barrido por forma: `SWEEP_IN`/`SWEEP_OUT` = 0.20→0.55, 0.30→0.65 y 0.30→0.62 de la
  animación (los frames capturados lo confirman: ataque 1 frame 0 sin efecto y frame 2 a
  pleno; ataque 3 frame 2 con la estocada completa y la punta blanca sobre la espada).
- `scripts/player.gd::_spawn_slash()` ya no lee la caja: solo elige forma, cara y duración.
- `tools/slash_shot.gd` nuevo: jugador solo sobre un suelo plano, caja de golpe en magenta y
  una captura por frame de animación de cada ataque
  (`xvfb-run -a godot --path . --script res://tools/slash_shot.gd` → `/tmp/slash_N_*.png`).
- Revisado **con Godot 4.7.2 en xvfb**, capturas frame a frame de los tres ataques
  (25 PNG a zoom 4). Cuatro iteraciones: geometría de la caja → geometría del art → centrado
  de la espada → estocada sin desfase de 34 px y sin líneas punteadas.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
