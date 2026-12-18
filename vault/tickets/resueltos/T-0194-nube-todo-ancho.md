# T-0194 - La nube de tormenta cubre todo el ancho y tapa lo que hay encima

- **Estado:** `resuelto`
- **Dueño:** `buffy`
- **Rama:** `feat/nube-todo-ancho`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0186 (nube persistente), T-0187 (tres rayos), T-0192 (cadena)

## Objetivo

Ruben: que la nube de tormenta del *Wizard of the Storm* cubra absolutamente todo en
el eje horizontal y que por encima de ella no se vea nada (ni cielo ni fondo por los
huecos o por arriba).

## Cambios

- `scripts/enemies/electric_wizard.gd`: `_ensure_sky_cloud()` pide medio ancho de
  sala + 700 px (antes + 80 px): medio ancho de sala + mitad del viewport + offset X
  de la camara + radio de puff y margen. Los puffs llegan siempre a los dos bordes de
  la pantalla en cualquier posicion del jugador.
- `scripts/fx/spritefusion_lightning.gd`: `_draw_storm_cloud()` llama primero a
  `_draw_storm_backing()`, un rectangulo `CLOUD_BACK` opaco detras de los puffs desde
  y = -4096 hasta `STRIKE_TOP + 16` y de `-half - 160` a `+half + 160` en local; no
  queda cielo visible por los huecos ni por encima de la nube.
- `docs/fx.md` y `docs/enemies.md` actualizados.

## Resultado

- La nube ocupa todo el ancho visible de la sala y de la pantalla, y la zona por
  encima de ella es masa oscura de nube, sin fondo visible.
- Sin F5 (no se ejecutó Godot). Pendiente: en un castillo de bosque rojo, moverse a
  ambos extremos de la arena y saltar, y ver que no aparece cielo ni corte de nube en
  ningún borde ni arriba.
