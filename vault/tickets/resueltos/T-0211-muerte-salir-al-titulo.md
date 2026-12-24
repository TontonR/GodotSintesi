# T-0211 - Pantalla de muerte: salir al título, no del juego

- **Estado:** `revision`
- **Dueño:** `opencode`
- **Tipo:** `fix`
- **Prioridad:** `alta`
- **Sistema:** ui
- **Rama:** `fix/muerte-salir-titulo` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-24
- **Actualizado:** 2026-12-24
- **Relacionado:** T-0059

## Petición de Ruben (2026-12-24)

Que el botón de salir al morir sirva para salir al título (menú principal), no
para cerrar el juego.

## Cambios

- `scripts/ui/death_screen.gd`: fuera `_quit_button` y `_quit()`; la pantalla de
  muerte solo vuelve al título (`_back_to_menu()` despausea y carga
  `scenes/main_menu.tscn`).
- `scenes/ui/death_screen.tscn`: eliminado el botón `Quit`; el botón restante
  (`Menu`) pasa a decir `Exit to title` / «Salir al título».
- `scripts/game_settings.gd`: fuera la clave `death.quit`; `death.menu` pasa a
  `Exit to title` / «Salir al título».
- `docs/ui.md` actualizado.

## Criterios de aceptación

- [x] Morir no ofrece ningún botón que cierre el juego.
- [x] El botón de la pantalla de muerte vuelve al título.
- [ ] F5: morir, pulsar «Salir al título» y comprobar que aparece el menú principal.
- [x] `docs/ui.md` actualizado.
- [x] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Implementado el 2026-12-24 en la rama `fix/muerte-salir-titulo`, sin abrir Godot.
Queda el F5 de Ruben.
