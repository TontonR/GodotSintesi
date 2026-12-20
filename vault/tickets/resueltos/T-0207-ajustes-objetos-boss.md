# T-0207 · Ajustes de Venom Bloom y Storm Capacitor

- **Estado:** `revision`
- **Dueño:** `buffy`
- **Tipo:** `feat`
- **Prioridad:** `media`
- **Sistema:** passives / items
- **Rama:** `feat/objetos-boss-ajustes` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-18
- **Actualizado:** 2026-12-18
- **Relacionado:** T-0202 (Venom Bloom), T-0199 (Storm Capacitor), T-0190 (calidad gráfica)

## Petición de Ruben (2026-12-18)

1. **Venom Bloom**: que se active siempre y no al golpear; reducir el área un 20 %.
2. **Storm Capacitor**: los proyectiles se lanzan cada segundo, pero nunca a enemigos ya
   afectados por la carga de tormenta; la cadena aparece también cada segundo
   (prácticamente permanente).

## Decisiones

- **Venom Bloom**: el abanico sale al **empezar** la estocada (tercer golpe del combo),
  acierte o falle, una vez por estocada. El alcance baja un 20 %: de 11,25 m a **9 m**
  (144 px); se mantienen ±65° y 11 partículas. El veneno (4 dps, 4 s) no cambia.
- **Storm Capacitor**:
  - `fire_interval_seconds` 1.5 → **1.0 s**.
  - Los proyectiles no apuntan a enemigos con carga ni a enemigos a los que ya vuela otro
    proyectil (reserva de objetivo en vuelo). Si el objetivo recibe una carga mientras el
    proyectil vuela, el impacto hace daño pero no aplica ni renueva la carga.
  - La cadena ya no sale solo al nacer una carga: hay un pulso periódico cada **1.0 s**
    (`chain_interval_seconds`) que enlaza las cargas a 10 m o menos y golpea a cada
    enemigo enlazado con el 20 % del ataque, el doble (40 %) por llevar carga.

## Cambios

- `scripts/collectables/VenomBloomPassive.gd`: usa `on_player_attack_started()`; fuera
  `on_player_melee_hit()` y `_fan_used`; `reach_m` 9.0.
- `scripts/collectables/StormChargePassive.gd`: intervalo 1.0 s; `chain_interval_seconds`
  1.0; `_trigger_chains()` por componentes conexas; `_is_target_reserved()`; impacto sin
  renovar carga si el objetivo ya la tiene.
- `scripts/collectables/storm_charge_bolt.gd`: campo `target` para reservar el objetivo.
- `resources/venom_bloom.tres`, `resources/condensador_tormenta.tres` y
  `scripts/game_settings.gd` (EN/ES) actualizados.
- Docs (`passives`, `items`, `enemies`, `fx`) y vault (`items/*`, ticket, changelog,
  bitácora, estado) al día.

## Criterios de aceptación

- [x] El abanico de Venom Bloom sale en toda estocada, aunque no golpee, con 9 m de alcance.
- [x] Los proyectiles de Storm Capacitor salen cada 1 s y no apuntan a enemigos con carga
      ni a objetivos ya reservados por otro proyectil.
- [x] La cadena de Storm Capacitor se repite cada 1 s mientras haya cargas enlazadas.
- [x] Docs y vault al día.
- [ ] F5: comprobar en juego el abanico sin golpe, el alcance de 9 m, el ritmo de 1 s de
      proyectiles y cadenas, y que no salen proyectiles hacia enemigos con carga.

## Resultado

Implementado el 2026-12-18 en la rama `feat/objetos-boss-ajustes` sin abrir Godot.
Queda el F5 de Ruben.
