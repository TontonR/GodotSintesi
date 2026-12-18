# T-0199 · Objeto exclusivo del boss de electricidad (Storm Capacitor)

| Campo | Valor |
|---|---|
| Estado | `revision` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `buffy` |
| Sistema | inventory / enemies / ui |
| Creado | 2026-12-18 |
| Actualizado | 2026-12-18 |
| Relacionado | T-0161, T-0166, T-0184, T-0037, T-0081 |

## Problema

El Wizard of the Storm (boss del castillo de bosque rojo) no suelta ningún objeto
exclusivo. Se pide una pasiva de máxima calidad, exclusiva de boss, con cargas
eléctricas especiales que se pegan a los enemigos, buscan a otros enemigos cercanos,
les disparan un proyectil veloz que deja otra carga y forman cadenas que dañan.

## Decisiones acordadas (2026-12-18)

- Pasiva (coleccionable, sin slot) que suelta el boss al **100 %**.
- Calidad nueva **`Boss`** en `Items.quality`, con color cian exclusivo en la UI.
- Una carga por enemigo, 6 s, se renueva al volver a golpear; un disparo cada 1.5 s.
- Busca al enemigo sin carga más cercano a 12 m; proyectil a 30 m/s; impacto con
  50 % del ataque y deja otra carga.
- Cadena solo al crearse, a 10 m o menos entre cargas; 20 % del ataque una vez,
  el doble en enemigos con carga.
- **Todas las medidas en metros** (1 m = 16 px, escala del HUD), no en píxeles.

## Plan

1. Scripts `StormChargePassive.gd`, `storm_charge.gd` y `storm_charge_bolt.gd`.
2. `resources/condensador_tormenta.tres` con `quality = "Boss"` y textos EN/ES.
3. Drop del 100 % en `scenes/enemies/electric_wizard.tscn` y debug KP2.
4. Color de calidad `Boss` en inventario y tooltip del suelo.
5. Docs y vault; commit, push y merge en `fusion/test-ruben`.

## Criterios de aceptación

- [ ] Al golpear a un enemigo se le pega una carga visible que lo sigue 6 s.
- [ ] Cada carga busca a 12 m y dispara un proyectil a 30 m/s que daña y pega carga.
- [ ] Al nacer una carga cerca de otra hay cadena con daño (doble con carga).
- [ ] El mago eléctrico suelta Storm Capacitor al 100 %; no se repite si ya se tiene.
- [ ] El nombre del objeto sale en cian en inventario y tooltip.
- [ ] Docs (`passives`, `items`, `enemies`, `loot`) y vault al día.
- [ ] F5 dentro de un castillo de bosque rojo.

## Resultado

Implementado el 2026-12-18 en la rama `feat/objeto-boss-electricidad` sin abrir Godot:
pasiva, carga, proyectil, recurso, calidad `Boss` con color en UI, drop del boss,
debug KP2, textos EN/ES, docs y vault. Queda el F5 de Ruben (drop, cargas, cadenas,
colores y textos).

- Fix 2026-12-18 (`fix/storm-passive-parser`): `StormChargePassive.gd` ya no llama a
  `get_tree()` (es `Resource`); obtiene el árbol con `_scene_tree()` desde `_player`.
