# T-0122 · Avanzar muy lejos a x64: el jugador atraviesa el suelo

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `bug` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | player |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-03 |
| Relacionado | T-0121 |

## Problema

Ruben: "ahora mismo funciona hasta que avanzas demasiado en el mundo; comprueba que
no se rompa al avanzar demasiado por decimales o por lo que sea."

A x64 el jugador recorre ~139 px por frame (130 px/s * 1,067 s). Pasado un rato
recorriendo el mundo en recta, en algunos tramos se cae **a través del suelo** y ya no
vuelve: se le ve caer sin fondo. A x8/x16 no pasa.

## Causa / contexto

No es precisión de `float32` al avanzar: a x1 el jugador camina, sube escalones y se
para en muros igual a 10M px que a 10k (probado con seed 12345).

Lo que rompe es el paso de física:

- `Engine.time_scale = 64` → `delta ≈ 1,067 s`. La gravedad (1400 px/s²) mete
  ≈ 1493 px de velocidad vertical en **un** frame y `move_and_slide` recorre cientos
  de píxeles de golpe; con los tiles de 16 px y el cuerpo ya apoyado/penetrado, el
  sweep acaba dentro o por debajo del suelo.
- Observado (seed 12345, x64, D pulsada): desde x = 1.000.000 el jugador caía al frame
  ≈ 17; desde x = 10.000.000, al frame ≈ 145. A x8 y x16, 600 frames sin caer.
- Antes de la caída se ve el ciclo de T-0121 (sube/cae unos 30 px varias veces), así
  que los dos bugs están acoplados: la subida corta deja el cuerpo 1 px dentro del
  bloque y el paso enorme lo expulsa hacia abajo.

Mitigación ya aplicada en `scripts/player.gd`:

- `MAX_FALL_PX_PER_FRAME = 16`: si el frame dura más de 1/30 s y la caída del frame
  supera 16 px, se limita la velocidad vertical para ese `move_and_slide` y se
  restaura después si el cuerpo sigue en el aire. En frames de 1/30 s o menos no se
  usa, así que el juego normal (60/120 FPS) mantiene su velocidad de caída.
- Verificado: a x64 desde x = 1.000.000, 600 frames sin caer (antes caía en el 17).
- **Sigue fallando** a x64 desde x = 10.000.000 (cae en el frame ≈ 145), aunque a x8 y
  x16 va bien. Queda por ver si es la componente horizontal (139 px/frame entra en el
  terreno) o un caso del step-up; el clamp solo cubre la vertical.

## Plan

1. Arreglar T-0121 primero (subidas que dejan el cuerpo dentro del bloque).
2. Repetir la prueba a 10M x64 y mirar el frame exacto de la caída: `y`, `velocity`,
   `is_on_floor`, `ground_y_at(x)` y `test_move` con el cuerpo en ese punto.
3. Si sigue: subdividir el movimiento del jugador en varios `move_and_slide` por frame
   (o limitar también el avance horizontal por frame) cuando `delta` sea grande.
4. Comprobar que a 60 FPS el comportamiento normal no cambia (caída, salto y
   escalones).

## Criterios de aceptación

- [ ] A x64 se puede recorrer el mundo en recta sin caer a través del suelo, al menos
      hasta donde el mapa tiene colisión (probado ≥ 10.000.000 px).
- [ ] A 60 FPS la caída y el salto se sienten igual que antes (sin frenar la caída).
- [ ] `docs/player.md` actualizado; entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Parcial (2026-12-03): clamp `MAX_FALL_PX_PER_FRAME` en `scripts/player.gd`, que evita
la caída a x64 en 1M px pero no en 10M. Investigación y método de prueba descritos
arriba; falta el arreglo completo.
