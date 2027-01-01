# T-0216 · Boss de vacío: fantasmas, agujero negro de Sprite Fusion y rayo holy light

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `feat` |
| Prioridad | `alta` |
| Dueño | `sin asignar` |
| Sistema | enemies / fx |
| Creado | 2027-01-01 |
| Actualizado | 2027-01-01 |
| Relacionado | T-0165, T-0172, T-0190, T-0204 |

## Problema

El *Wizard of the Void* (`scenes/enemies/void_wizard.tscn`, `scripts/enemies/void_wizard.gd`) tiene tres frentes pendientes pedidos por Ruben:

1. **Invocaciones**: ahora hereda `_summon_wave()` de `basic_wizard` y la escena base `bad_faith_wizard.tscn` trae `summon_scene = no_honour_warrior.tscn`; por tanto invoca **dos caballeros oscuros**. Se quieren cambiar por **fantasmas** (`scenes/enemies/ghost.tscn`).
2. **Agujero negro**: el actual `scripts/enemies/wizard_black_hole.gd` (`WizardBlackHole`) es un port parcial de `assets/vfx/spritefusion/black-hole.ts` (bake de 16 frames y varias simplificaciones). Hay que **arreglarlo** para que el efecto y el comportamiento se vean y funcionen como la receta de Sprite Fusion (remolino, disco, implosión, atracción, daño, retorno del mago) sin errores ni artefactos en F5.
3. **Rayo de luz sagrada**: añadir el VFX `holy-light` de Sprite Fusion (https://www.spritefusion.com/pixel-art-vfx/holy-light), en su versión **smite** pero con **otra paleta** (violeta/oscuro del vacío en vez del dorado sagrado), integrado como ataque del boss.

## Causa / contexto

- `basic_wizard._summon_wave()` hace `summon_scene.instantiate() as no_honour_warrior` (`scripts/enemies/basic_wizard.gd`), así que cambiar solo `summon_scene` en `void_wizard.tscn` a un fantasma haría que el cast devolviera `null` y no invocara nada. Hay que overridear `_summon_wave()` en `void_wizard.gd` (o generalizar el base con cuidado) y ajustar la configuración del fantasma (escala, tinte, vida/daño, fuego oscuro si procede) para que sea una invocación del boss y no un fantasma salvaje.
- El contrato actual del vacío incluye el corte de daño del 75 % mientras viva alguna invocación y una segunda oleada al 50 % (`_living_summons()`, `summon_below_health_ratio`); los fantasmas deben seguir contando para ese contrato o documentar el cambio de balance.
- El agujero negro solo se abre por debajo del 50 % (`black_hole_below_health_ratio`), cada 14 s y con `black_hole_chance` 0.3; el mago desaparece mientras vive y reaparece en la explosión. La receta original `black-hole.ts` (MIT) incluye más capas (discos, chorro/streaks, anillos, partículas, sacudida/feed) que el port actual no reproduce; revisar `assets/vfx/spritefusion/black-hole.ts` y `wizard_black_hole.gd/.tscn`.
- Los efectos de jefes elementales se apagan con **Calidad gráfica Baja** (`elemental_vfx_enabled` / `_high_quality_fx()`); el rayo nuevo debe respetar ese comportamiento o tener un aviso dibujado de reserva, sin apagar el daño.
- La receta `holy-light` todavía no está en `assets/vfx/spritefusion/` ni en el índice de `assets/vfx/spritefusion/README.md`.

## Plan

1. `void_wizard.gd` / `void_wizard.tscn`: sobrescribir la invocación para lanzar **fantasmas** (dos, uno por lado, con portal de invocación), con tinte/escala de invocación y sin romper `_living_summons()` ni la segunda oleada. Mantener el 75 % de daño recibido mientras queden vivos (o acordarlo en la bitácora si se cambia).
2. Descargar la receta MIT de `https://www.spritefusion.com/pixel-art-vfx/holy-light`, guardarla en `assets/vfx/spritefusion/holy-light.ts` (nombre a confirmar), añadirla al `README.md` de recetas y portarla a `scripts/fx/` con una clase propia (`SpriteFusionHolyLight` o similar).
3. Integrar el rayo `holy-light` como cast telegrafiado del *Wizard of the Void*: paleta violeta/oscura del vacío, aviso en el suelo, daño/dodge coherente con el resto de casts y respeto al toggle de calidad. Definir si comparte rotación con el agujero negro o tiene cooldown/tiempo propios.
4. Arreglar `wizard_black_hole.gd`: comparar capas/efectos con `black-hole.ts`, corregir draw/animación/escala, revisar que la atracción y el daño del núcleo respeten `PULL_RADIUS`/`CORE_DAMAGE`, que `finished` dispare el retorno del mago y que no se queden instancias vivas tras morir o cambiar de piso.
5. Documentación: `docs/enemies.md` (sección *Wizard of the Void*), `docs/fx.md`, `docs/boss-fx-audit.md` y `assets/vfx/spritefusion/README.md`.

## Criterios de aceptación

- [ ] El *Wizard of the Void* invoca **fantasmas**, no caballeros, al entrar en combate y al cruzar el 50 % de salud; se ven salir del portal, luchan y desaparecen al morir el boss.
- [ ] El agujero negro sale en el centro de la arena, atrae, daña una sola vez en el núcleo, implosiona y devuelve al mago a su sitio sin errores en consola.
- [ ] El rayo `holy-light` se ve como la receta de Sprite Fusion en su versión smite, con paleta distinta de la dorada, y funciona como ataque telegrafiado del boss con daño/dodge claros.
- [ ] En Calidad gráfica Baja se apaga el dibujo de los VFX sin apagar el daño ni los tiempos (o se mantiene el aviso dibujado de reserva).
- [ ] `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md` y el README de recetas actualizados.
- [ ] Entrada en `changelog.md` y `estado.md` al cerrar.

## Resultado

Se rellena al cerrar: qué se hizo, en qué ficheros, cómo se comprobó (F5 en castillo de cementerio y probes estáticos) y qué quedó fuera.
