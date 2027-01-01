# T-0219 · Menú principal: botón de ayuda / guía del juego

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | ui / docs |
| Creado | 2027-01-01 |
| Actualizado | 2027-01-01 |
| Relacionado | T-0041, T-0060, T-0143, T-0166 |

## Problema

El menú principal (`scenes/main_menu.tscn`, `scripts/ui/main_menu.gd`) solo ofrece **New Game / Continue / Load / Settings / Quit**. No hay ningún botón de **ayuda / guía** que explique cómo se juega, los controles, la progresión, los objetos o los objetivos.

Ruben pide añadir en el menú principal un **botón de ayuda / guía** donde se explique el juego.

## Causa / contexto

- El menú principal es un `CanvasLayer` con un `VBoxContainer` `Menu/Layout` y botones con variación de tema `MenuAction`; la escena ya tiene `SettingsPanel` y diálogos (`SeedDialog`, `LoadDialog`) como precedente de panel modal con **Back/Esc**.
- Todos los textos van en **EN/ES** vía `GameSettings.TRANSLATIONS` (`tr_key`, `localize_tree`, señal `language_changed`); las claves actuales del menú están en `scripts/game_settings.gd` (`menu.*`).
- El estilo debe salir de `resources/ui/game_theme.tres` (sin estilos inline), caber a 768×432 y dejar el foco de teclado en un estado coherente al cerrar (volver al botón Help).
- Los controles y mecánicas reales están documentados en `docs/player.md`, `docs/items.md`, `docs/passives.md`, `docs/dungeon.md`, `docs/biomes.md` y `README.md`; la guía debe resumirlos sin inventar teclas ni valores.

## Plan

1. Añadir el botón **Help / Ayuda** al `Menu/Layout` de `main_menu.tscn` y su conexión en `main_menu.gd`.
2. Crear un panel/diálogo de ayuda (escena hija en `main_menu.tscn` o `scenes/ui/help_panel.tscn` con script propio, siguiendo el patrón de `SettingsPanel`) con secciones claras y concisas: objetivo de la run, controles (movimiento, salto, carrera, atacar, defender/parry, inventario Tab, consumibles 1-3), biomas/día-noche/dificultad, enemigos/jefes, objetos/pasivas/tienda y guardado/slots.
3. Añadir las claves EN/ES a `GameSettings.TRANSLATIONS` y actualizar los textos al cambiar de idioma; navegación con teclado/ratón, cierre con Back y Esc, y devolución del foco al botón Help.
4. Verificar que el panel cabe a 768×432 y que no rompe los diálogos existentes (SeedDialog, LoadDialog, SettingsPanel).
5. Documentar en `docs/ui.md` (sección Main menu) y, si aplica, actualizar capturas/probe de UI.

## Criterios de aceptación

- [ ] El menú principal muestra el botón **Help / Ayuda** y abre la guía al pulsarlo.
- [ ] La guía explica el juego de forma útil y breve, con controles reales y textos completos en inglés y español.
- [ ] Se puede cerrar con Back y Esc; el foco vuelve a Help y los demás diálogos/ajustes siguen funcionando.
- [ ] Usa `resources/ui/game_theme.tres`, cabe en 768×432 y no introduce estilos inline.
- [ ] `docs/ui.md` actualizado.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Se rellena al cerrar: qué se hizo, ficheros, cómo se comprobó (capturas/probe de UI o F5) y qué quedó fuera.
