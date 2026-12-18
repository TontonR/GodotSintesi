# T-0204 · Ajustes del boss de hielo y arena nevada

- **Estado:** `revision`
- **Dueño:** `buffy`
- **Tipo:** `feat`
- **Prioridad:** `media`
- **Sistema:** enemies / fx / dungeon
- **Rama:** `feat/hielo-ajustes-ruben` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-18
- **Actualizado:** 2026-12-18
- **Relacionado:** T-0164 (Wizard of the Frost), T-0196 (cristales), T-0198 (orbe de hielo), T-0173 (nova/pinchos), T-0200 (nubes de la arena)

## Problema

Ruben pide cuatro cambios en el boss de hielo:
1. El proyectil triple debe ser **uno** y **mucho más lento**.
2. La explosión de hielo (nova) debe **tardar más en cargarse**.
3. El aviso del cristal **no debe ser un círculo**; debe marcarse con **partículas de hielo bonitas**.
4. La arena del boss de hielo debe estar **nevada** y **nevar mucho**.

## Cambios

- `scripts/enemies/ice_wizard.gd`: `projectile_speed` 140 → **60 px/s**; `nova_charge`
  (y `charge_time` de `ice_nova.gd`) 0.8 → **1.8 s**; `_shoot_burst()` fuerza
  `burst_count = 1` y `burst_spread_deg = 0`, y `scenes/enemies/ice_wizard.tscn` los
  declara explícitos para garantizar un solo orbe.
- `scripts/enemies/frost_orb.gd`: velocidad por defecto 140 → **60 px/s**; duración
  3.5 → **6.0 s** para conservar alcance al ir más lento.
- `scripts/enemies/ice_crystal.gd`: fuera el círculo/ruina de `_draw()`; el aviso de
  1.1 s son `TelegraphSparkles` (`CPUParticles2D`, 30 estrellas de 7 px blancas/celestes
  subiendo desde la zona del suelo, con fade de entrada/salida). Se apaga al salir los
  cristales, con parry o al cerrar; respeta Calidad gráfica.
- `scripts/structures/castle/arena_snow.gd` (nuevo `ArenaSnow`): manta de nieve estática
  (z = -1) dibujada a mano en `_draw()` sobre el suelo de la arena, las cimas de las masas
  laterales y las almenas de las dos puertas; incluye copos, carámbanos y destellos.
  Solo para `ICE_BOSS_SCENE`/bioma nieve.
- `scripts/structures/castle/dungeon_generator.gd`: `_update_arena_snow()` crea y
  configura `ArenaSnow`; `_spawn_arena_atmosphere()` pasa a **nevada fuerte** en hielo
  (170 copos en vez de 28, más grandes, con viento y caída más marcada).
- Docs (`enemies`, `fx`, `dungeon`) y vault al día.

## Criterios de aceptación

- [x] El mago de hielo lanza un solo orbe por ataque, a 60 px/s.
- [x] La nova de hielo tarda 1.8 s en cargar antes de expandirse.
- [x] El cristal avisa solo con partículas de hielo (sin círculo).
- [x] La arena del castillo de nieve está nevada y nieva mucho.
- [x] Docs y vault al día.
- [ ] F5 en un castillo de nieve.

## Resultado

Implementado el 2026-12-18 en la rama `feat/hielo-ajustes-ruben` sin abrir Godot.
Queda el F5 de Ruben (orbe único lento, nova más lenta, partículas de cristal y arena
nevada con nevada fuerte).
