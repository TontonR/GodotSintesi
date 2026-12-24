# T-0214 - Parry al frente de la pose de guardia y controles de ataque/defensa

- **Estado:** `revision`
- **Dueño:** `opencode`
- **Tipo:** `fix`
- **Prioridad:** `media`
- **Sistema:** player / fx / ui
- **Rama:** `fix/parry-controls` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-24
- **Actualizado:** 2026-12-24
- **Relacionado:** T-0213, T-0201, T-0101

## Problema

1. El FX de parry seguía demasiado a la izquierda tras T-0213 (`PARRY_FX_OFFSET = (-5, 2)`):
   el estallido y el arco caían sobre el torso/escudo trasero en vez de delante del escudo.
2. Atacar (clic izquierdo) y defenderse (clic derecho o E) estaban fijos en
   `scripts/player.gd` y no se podían cambiar desde Ajustes > Controles.

## Cambios

- `scripts/player.gd`: `PARRY_FX_OFFSET` pasa a `(4, 2)`, alineado con el frente del
  escudo de la animación `defend`; el ataque lee la acción `attack` y la defensa la
  acción `guard` (ambas espejadas con la mirada para el FX).
- `project.godot`: nuevas acciones `attack` (clic izquierdo) y `guard` (clic derecho y E).
- `scripts/game_settings.gd`: `attack` y `guard` añadidas a `ACTION_SLOTS`; soporte de
  botones de ratón en el remapeo (códigos negativos: -1 izquierdo, -2 derecho, -3 central),
  con textos traducidos EN/ES.
- `scripts/ui/settings_panel.gd`: la captura acepta teclas o botones de ratón y se hace
  en `_input` para que la UI no se coma el clic; `Esc` cancela.
- `tools/parry_shot.gd`: poses la animación `defend` (frame 0) y usa el ancla real.
- Docs `fx`, `player`, `ui` actualizados.

## Criterios de aceptación

- [x] El estallido y el arco quedan por delante del personaje, a la altura del escudo
      en la pose de guardia (capturas 1×/2× revisadas contra `Defend.png`).
- [x] Ajustes > Controles muestra Atacar, Defenderse y Defenderse (2.ª) con sus valores
      por defecto (Clic izquierdo; Clic derecho; E).
- [x] Se puede remapear a tecla o botón de ratón; `Reset keys` restaura los valores de
      `project.godot`.
- [x] `tools/parry_shot.gd` y la comprobación de guardia pasan sin errores.
- [x] `docs/fx.md`, `docs/player.md`, `docs/ui.md`, `changelog.md` y `estado.md`
      actualizados.

## Resultado

Implementado el 2026-12-24 en la rama `fix/parry-controls`. Verificado con capturas
propias contra la animación de defensa, carga de la escena del panel (11 filas) y
simulación de remapeo en memoria; sin F5 manual.
