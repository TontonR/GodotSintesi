# T-0220 · Ayuda del menú: jerarquía visual y GIF de ejemplo por sección

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | ui / docs |
| Creado | 2027-01-01 |
| Actualizado | 2027-01-01 |
| Relacionado | T-0219 |

## Problema

Tras el F5 de T-0219, Ruben reporta que la guía del menú principal se ve fea: los
títulos de sección (`Goal`, `Controls`, `World and progression`…) salen **más
pequeños que el cuerpo del texto**, es un muro de texto sin jerarquía visual y no
hay ejemplos visuales. Pide mejorar mucho la presentación y acompañar cada
ejemplo/sección con un GIF que reproduzca la ayuda.

## Causa / contexto

- `scenes/ui/help_panel.tscn` usa `SectionTitle` para los títulos de sección y
  `DialogBody` para el cuerpo; en `resources/ui/game_theme.tres` `SectionTitle`
  mide 13 px y `DialogBody` 16 px, de ahí la inversión de jerarquía.
- Todas las secciones son etiquetas apiladas en un único `VBoxContainer`: sin
  tarjetas, sin separación visual y sin apoyo gráfico.
- Godot no reproduce `.gif` de forma nativa; para la UI se usarán tiras de
  sprites (`*_sheet.png`) animadas por un pequeño `HelpPreview`, y se generarán
  además los `.gif` equivalentes para documentación y vista previa.

## Plan

1. Añadir variaciones de tema propias de la ayuda (`HelpPanelTitle`,
   `HelpSectionTitle`, `HelpBody`, `HelpCard`) para que los títulos de sección
   sean claramente mayores que el cuerpo (20 px frente a 14 px) y las secciones
   vivan en tarjetas con el estilo compartido.
2. Rediseñar `HelpPanel` (744×408, cabe en 768×432) con cabecera, subtítulo,
   tarjetas con vista animada a la izquierda y texto a la derecha, y pie con
   **Back / Volver**.
3. Crear `HelpPreview` (`scripts/ui/help_preview.gd`) que reproduce una tira
   horizontal de frames a 12 fps con filtro nearest.
4. Generar con Python/PIL seis animaciones de 176×96 (`.gif` + `_sheet.png`) a
   partir de sprites del juego: objetivo, controles, mundo/progresión, combate,
   objetos/tienda y guardado. Guardar el generador en `tools/help_gifs.py`.
5. Actualizar textos EN/ES (subtítulo de la ayuda si aplica), `tools/ui_probe.gd`
   con las nuevas variaciones y el nuevo tamaño, y `docs/ui.md`.
6. Verificar estáticamente escenas, script y assets; F5 pendiente (sin binario
   de Godot en el entorno del agente). Actualizar vault al cerrar.

## Criterios de aceptación

- [x] Los títulos de sección de la ayuda son visualmente mayores que el cuerpo
      (20 px vs 14 px) y usan una variación del tema compartido, sin estilos inline.
- [x] Cada sección tiene una tarjeta con una animación de ejemplo (GIF/sheet)
      reproducible en bucle dentro del panel.
- [x] El panel cabe en 768×432, hace scroll, cierra con Back/Esc y conserva EN/ES.
- [x] Existen `.gif` e imágenes de ejemplo para cada sección y el generador es
      reproducible.
- [x] `tools/ui_probe.gd` y `docs/ui.md` actualizados; entrada en `changelog.md`,
      `estado.md` y `bitacora.md` al cerrar.

## Resultado

- **Implementado** (rama `feat/help-visual`, fusionada en `fusion/test-ruben`):
  - `resources/ui/game_theme.tres`: variaciones propias de la ayuda `HelpPanelTitle` (28 px), `HelpSectionTitle` (**20 px, dorado**, antes se usaba `SectionTitle` de 13 px frente al cuerpo de 16 px), `HelpBody` (14 px) y `HelpCard` (tarjeta con borde y padding).
  - `scenes/ui/help_panel.tscn`: panel 744×408 con cabecera, subtítulo EN/ES (`help.subtitle`), scroll y seis tarjetas con vista animada 176×96 a la izquierda y texto a la derecha; `Back`/Esc y foco se mantienen.
  - `scripts/ui/help_preview.gd` (`class_name HelpPreview`): reproduce una tira horizontal de 24 frames a 12 fps con `AtlasTexture` y filtro nearest, solo mientras el panel está visible (Godot no reproduce `.gif` de forma nativa).
  - `tools/help_gifs.py`: generador PIL reproducible que compone sprites del juego (héroe, slime, iconos) y produce los seis spritesheets `assets/ui/help/help_*_sheet.png` (con `.import`) y los GIF equivalentes `docs/ui-help-*.gif` (176×96, 12 fps, bucle).
  - `scripts/game_settings.gd`: clave `help.subtitle` EN/ES. `tools/ui_probe.gd`: cuatro variaciones nuevas y tamaño 744×408. `docs/ui.md`: sección Help actualizada con los GIFs.
- **Comprobaciones:** sí se generaron y revisaron visualmente los GIF/frames con PIL; revisión estática de escena, tema, scripts y referencias, y `git diff --check` limpio. **No se pudo ejecutar Godot, `tools/ui_probe.gd` ni F5** (no hay binario en el entorno del agente). Queda pendiente en F5 comprobar el panel a 768×432, el scroll, las animaciones, EN/ES, Back/Esc y foco.
