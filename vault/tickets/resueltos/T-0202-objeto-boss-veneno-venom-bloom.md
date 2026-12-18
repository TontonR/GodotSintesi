# T-0202 · Objeto exclusivo del boss de veneno (Venom Bloom)

- **Estado:** `revision`
- **Dueño:** `buffy`
- **Tipo:** `feat`
- **Prioridad:** `media`
- **Sistema:** inventory / enemies / fx
- **Rama:** `feat/objeto-boss-veneno` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-18
- **Actualizado:** 2026-12-18
- **Relacionado:** T-0152 (Wizard of the Rot), T-0199 (Storm Capacitor y calidad `Boss`), T-0149 (estocada)

## Problema

El Wizard of the Rot (boss de veneno del castillo de pradera) no suelta ningún
objeto exclusivo. Ruben pide una pasiva que, al atacar y hacer daño a un enemigo,
lance un abanico amplio de partículas de veneno hacia delante. Solo debe ejecutarse
en estocadas.

## Decisiones acordadas (2026-12-18)

- Pasiva (coleccionable, sin slot) que suelta el boss al **100 %**, calidad `Boss`.
- Nombre **Venom Bloom**, icono `assets/items/iconos/poisonW.png` (provisional).
- **Solo veneno**: aplica el estado de veneno a los enemigos del cono, sin daño directo.
  4 dps durante 4 s (mismo veneno que el charco del boss).
- **Solo estocadas** (tercer golpe del combo) y solo cuando la estocada **hace daño**
  a un enemigo; **una vez por estocada** aunque golpee a varios.
- Cono **amplio**: 11,25 m de alcance (180 px), ±65° (130° total), 11 partículas.
  Medidas exportadas **en metros** (1 m = 16 px, escala del HUD).

## Plan

1. `VenomBloomPassive.gd` con el gancho nuevo `on_player_melee_hit(target, step, direction)`.
2. `PoisonFan` (`scripts/fx/poison_fan.gd`) para el abanico de partículas.
3. `resources/venom_bloom.tres` con `quality = "Boss"` y textos EN/ES.
4. Drop del 100 % en `scenes/enemies/poison_wizard.tscn` y debug KP2.
5. Docs y vault; commit, push y merge en `fusion/test-ruben`.

## Criterios de aceptación

- [x] La estocada que hace daño a un enemigo lanza el abanico una vez por estocada.
- [x] Los ataques 1 y 2, los fallos y los proyectiles no lanzan el abanico.
- [x] Todo enemigo dentro del cono (11,25 m, ±65°) recibe 4 dps de veneno durante 4 s.
- [x] El abanico se ve (11 partículas, cuña y arco) y respeta Calidad gráfica.
- [x] El Wizard of the Rot suelta Venom Bloom al 100 % (calidad `Boss`).
- [x] Docs (`passives`, `items`, `enemies`, `loot`, `fx`) y vault al día.
- [ ] F5 dentro de un castillo de pradera.

## Resultado

Implementado el 2026-12-18 en la rama `feat/objeto-boss-veneno` sin abrir Godot:
pasiva, VFX, recurso, gancho melee nuevo, drop del boss, debug KP2, textos EN/ES,
docs y vault. Queda el F5 de Ruben (drop, abanico en estocada, veneno en cono).
