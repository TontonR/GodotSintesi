# T-0216 · Boss de vacío: fantasmas, agujero negro de Sprite Fusion y rayo holy light

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | enemies / fx |
| Creado | 2027-01-01 |
| Actualizado | 2027-01-02 |
| Relacionado | T-0165, T-0172, T-0190, T-0204, T-0217 |

## Problema

El *Wizard of the Void* (`scenes/enemies/void_wizard.tscn`, `scripts/enemies/void_wizard.gd`) tiene tres frentes pendientes pedidos por Ruben:

1. **Invocaciones**: ahora hereda `_summon_wave()` de `basic_wizard` y la escena base `bad_faith_wizard.tscn` trae `summon_scene = no_honour_warrior.tscn`; por tanto invoca **dos caballeros oscuros**. Se quieren cambiar por **fantasmas** (`scenes/enemies/ghost.tscn`).
2. **Agujero negro**: el actual `scripts/enemies/wizard_black_hole.gd` (`WizardBlackHole`) es un port parcial de `assets/vfx/spritefusion/black-hole.ts` (bake de 16 frames y varias simplificaciones). Hay que **arreglarlo** para que el efecto y el comportamiento se vean y funcionen como la receta de Sprite Fusion (remolino, disco, implosión, atracción, daño, retorno del mago) sin errores ni artefactos en F5.
3. **Rayo de luz sagrada**: añadir el VFX `holy-light` de Sprite Fusion (https://www.spritefusion.com/pixel-art-vfx/holy-light), en su versión **smite** pero con **otra paleta** (violeta/oscuro del vacío en vez del dorado sagrado), integrado como ataque del boss.

## Resultado

- **Fantasmas**: `void_wizard.gd::_summon_wave()` invoca dos `ghost.tscn` desde portal lateral (escala 0.75, 35 HP, ataque base 4, `summon_tint`), manteniendo el corte del 75 % y la segunda oleada al 50 %.
- **Agujero negro**: ya en `fusion/test-ruben` sobre `wizard_black_hole.gd` (remolino de 16 frames, atracción, núcleo de 80, implosión y retorno del mago al centro de la arena); cambios adicionales de explosión viven como WIP sin commitear en la carpeta principal y no se tocaron aquí.
- **Holy light**: `SpriteFusionHolyLight` (`scripts/fx/spritefusion_holy_light.gd`) reescrito para la auditoría T-0216/T-0217 sobre rejilla de 2 px y dither Bayer: aviso con doble sello en el suelo (aros con borde oscuro, radios, anillo de cierre, rombo), columna guía punteada con bordes oscuros y núcleo claro, y motas ascendentes; golpe de 0.45 s con haz de píxeles violeta (núcleo blanco, vetas, bordes irregulares), destello y anillo de choque en el suelo, púas radiales, chispas y quemadura que se apaga. Paleta `VOID_RAMP`, radio 34, daño 24, mismo callback y reserva de calidad baja (solo se dibuja el aviso).
- **Comprobado** con Godot 4.7.2 y `tools/boss_shot.gd` en el cementerio (`_boss_shots/cemetery_*` y `voidv_*`), capturas antes/después en `docs/boss-audit/` y análisis en `docs/boss-fx-audit.md`. Sin errores de script en consola.
- **Pendiente/limitación**: el brillo del agujero negro todavía pinta discos tenues por debajo de la línea del suelo; la corrección está en `wizard_black_hole.gd`, que tiene cambios sin commitear ajenos en la carpeta principal. Falta F5 manual de la pelea completa.
- Docs: `docs/enemies.md` (sección *Wizard of the Void*), `docs/fx.md` y `docs/boss-fx-audit.md`.
