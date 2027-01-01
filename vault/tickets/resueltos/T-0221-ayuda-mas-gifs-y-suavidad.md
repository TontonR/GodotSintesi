# T-0221 · Ayuda: GIFs más suaves y secciones de estructuras, bosses, objetos y días

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | ui / docs |
| Creado | 2027-01-01 |
| Actualizado | 2027-01-01 |
| Relacionado | T-0219, T-0220 |

## Problema

Tras T-0220, Ruben pide pulir más los GIFs de la ayuda: a veces se ven raros,
hay cosas que desaparecen de golpe o transiciones demasiado bruscas. Además
faltan ejemplos para **Estructuras**, **Bosses**, **Objetos** y **Días**.

## Causa / contexto

- Varias animaciones cambian de estado de golpe (el slime muere y reaparece de
  golpe, iconos que aparecen a media altura, el castillo del GIF de mundo aparece
  y desaparece por tiempo, las escenas de guardado cambian de golpe) y el bucle
  vuelve al frame 0 sin transición.
- `HelpPanel` tiene 6 tarjetas; faltan secciones para castillos/tiendas/cajas,
  jefes por bioma, objetos y el ciclo día/noche. La tarjeta actual «Objetos y
  tienda» mezcla objetos con tienda; se separa: **Objetos** cubre consumibles,
  pasivas y botín, y la tienda pasa a **Estructuras**.
- Datos reales para los textos: día 300 s y noche 180 s (ciclo 480 s), el HUD
  muestra `DAY 1` / `DÍA 1`, los castillos tienen pisos con cajas/arqueros y jefe
  en el último, las tiendas se usan con F, y solo algunos jefes (Rot y Storm)
  tienen pasiva exclusiva confirmada.

## Plan

1. Suavizar las seis animaciones existentes: bucles con fundido corto, entrada/
   salida por los bordes, muertes con partículas/desvanecido, iconos que entran
   desde fuera, cruces entre escenas de guardado, castillo de mundo deslizándose
   sin aparecer por tiempo y paleta día/noche continua.
2. Añadir tres GIF nuevos (`help_days`, `help_structures`, `help_bosses`, 30
   frames) y rehacer `help_items` centrado en objetos (sin tienda): objetivo,
   controles, mundo, días, estructuras, combate, bosses, objetos y guardado.
3. Añadir tarjetas, claves EN/ES y textos corregidos en `help_panel.tscn` y
   `game_settings.gd`; actualizar `docs/ui.md` y el probe si cambia algo.
4. Generar spritesheets + GIF en `docs/`, revisar frames con PIL y validar
   estáticamente. F5 pendiente (sin Godot en el entorno).

## Criterios de aceptación

- [x] Los GIFs no tienen apariciones/desapariciones ni cortes bruscos evidentes;
      los bucles no saltan de golpe.
- [x] La ayuda muestra tarjetas para **Estructuras**, **Bosses**, **Objetos** y
      **Días**, cada una con su animación en bucle.
- [x] Textos EN/ES fieles al juego y sin afirmaciones no confirmadas.
- [x] `docs/ui.md`, assets e `.import` actualizados; sin estilos inline.
- [x] `git diff --check` limpio y ticket/vault al día. F5 pendiente.

## Resultado

- **Implementado** (rama `feat/help-visual-2`, fusionada en `fusion/test-ruben`):
  - `tools/help_gifs.py`: helpers de suavizado (`smoothstep`, `ease_out`, `loop_fade`, `crossfade`, partículas, telegrafía, jefes/estructuras del juego) y las nueve animaciones de 176×96 a 12 fps. Se regeneraron los 6 spritesheets existentes y se añadieron `help_days_sheet.png`, `help_structures_sheet.png` y `help_bosses_sheet.png` (30 frames, con `.import`), más los nueve GIF equivalentes en `docs/ui-help-*.gif`. `help_items` se rehízo sin tienda (consumibles, chip de pasiva y botín); la tienda pasó a Estructuras.
  - `scenes/ui/help_panel.tscn`: nueve tarjetas en orden Goal, Controls, World, Days, Structures, Combat, Bosses, Items y Saves, con previews `HelpPreview` 24/30 frames y claves `metadata/locale_key`; sin estilos inline. `scripts/game_settings.gd`: claves EN/ES `help.days_*`, `help.structures_*`, `help.bosses_*` y textos reescritos de `help.world_body`, `help.items_*` y `help.bosses_*` (solo las pasivas exclusivas confirmadas se anuncian como drop garantizado de su jefe).
  - `docs/ui.md`: sección Help actualizada con las 9 previews, la nota de suavidad y los GIFs incrustados.
- **Comprobaciones:** revisión visual de frames y bordes de bucle con PIL (muertes con desvanecido/partículas, iconos sin cruzar el HUD, fundido a oscuro entre escenas de guardado, parry y barras de vida suavizadas) y validación estática de escena (padres, 9 previews, frames de sheet contra `frame_count`), claves EN/ES, GIFs (176×96, 24/30 frames; items/saves 22 tras optimizar duplicados), `.import` (md5 de ruta y UID único), `py_compile` y `git diff --check` limpio. **No se pudo ejecutar Godot, `tools/ui_probe.gd` ni F5** (sin binario en el entorno). Queda pendiente en F5 abrir Help/Ayuda en EN/ES y revisar las 9 tarjetas, el scroll, las animaciones y Back/Esc/foco.
