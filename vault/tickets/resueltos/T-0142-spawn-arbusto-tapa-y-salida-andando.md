# T-0142 · El arbusto tapa el spawn y el jugador sale andando solo

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | world / player |
| Creado | 2026-12-04 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0141 (descartado), T-0120, T-0129, T-0133 |

## Problema / petición

Ruben: fuera toda la invisibilidad del spawn. El **arbusto tiene que taparlo siempre**
(mientras cae y al aterrizar) y, en vez de fundidos, el jugador **se mueve solo hacia la
derecha hasta salir** del arbusto, y ahí se puede jugar.

## Causa / contexto

T-0141 había metido `modulate.a = 0` durante la caída y un fundido tras aterrizar. Eso deja
al jugador desaparecido sin que el arbusto haga su trabajo, y el fundido alarga el bloqueo
de control. La copia frontal del arbusto (`z_index` 11, encima del jugador) ya existe desde
T-0120: es la que debe taparlo todo el rato.

## Plan

1. `FallIntro`: quitar `modulate.a` y los exports `reveal_delay_seconds` / `reveal_seconds`.
2. Al aterrizar, en vez de revelar: `spawn_auto_walk` en el jugador, correr solo a la derecha
   hasta pasar el borde derecho de la copia + `exit_margin_px`.
3. `Player._physics_process()`: con control off y `spawn_auto_walk`, la X va hacia
   `effective_move_speed()` en vez de frenar.
4. Al salir: quitar la copia, mostrar el arbusto real detrás y devolver el control. Red de
   seguridad `max_walk_seconds` (2.5 s) si algo lo bloquea. La cámara acompaña en horizontal
   durante la salida para que no salte al entregar el control.
5. Actualizar `docs/player.md`, `docs/world.md` y `docs/decor.md`.

## Criterios de aceptación

- [ ] En F5, la caída y el aterrizaje ocurren tapados por el arbusto, sin transparencias.
- [ ] Al tocar el suelo el jugador corre solo a la derecha, sale del arbusto y entonces
  responde al teclado.
- [ ] La cámara no salta al devolver el control.
- [x] Docs actualizados y `changelog.md` / `estado.md` al cerrar.

## Resultado

- `scripts/world/fall_intro.gd`: sin `modulate` ni fundidos. `_start_walk()` pone
  `spawn_auto_walk`, calcula `_exit_x` desde el borde derecho real de la copia
  (`Sprite2D.get_rect()` × escala global) + `exit_margin_px` (24) y `_finish()` quita la
  copia, devuelve el arbusto real detrás y el control. `max_walk_seconds` 2.5 de red.
  `_place_camera()` sigue cada frame, así que la cámara acompaña la salida.
- `scripts/player.gd`: nuevo `spawn_auto_walk`; en la rama `not control_enabled` la X tiende a
  `effective_move_speed()` cuando está en el suelo (antes frenaba siempre).
- `docs/player.md`, `docs/world.md` y `docs/decor.md` reescritos: ya no hay fundido ni
  invisibilidad en el spawn.
- Comprobación **estática**; sin Godot, la salida andando y el encuadre de la cámara quedan
  para el F5.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
