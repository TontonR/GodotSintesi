# T-0217 · Boss de fuego: arreglar y acabar el Wizard of the Embers

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `fix` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | enemies / fx |
| Creado | 2027-01-01 |
| Actualizado | 2027-01-02 |
| Relacionado | T-0163, T-0173, T-0185, T-0149, T-0172, T-0216 |

## Problema

El boss de fuego del castillo de desierto (*Wizard of the Embers*) tenía el kit rehecho en T-0217 pero sin pulir visualmente: ataques por debajo de la calidad de hielo/electricidad/veneno y fallos detectados en la auditoría con capturas.

Ruben pide: investigar con capturas los bosses de vacío y fuego y dejar sus ataques al nivel de hielo, electricidad o veneno.

## Resultado

Auditoría (`tools/boss_shot.gd`, capturas de los 5 biomas) y cambios en `feat/bosses-void-fire-audit`:

- **Ola de fuego** (`scripts/enemies/flame_wave.gd`, nuevo): aviso de 0.55 s con carril quemado, brasas, sello inicial y chevrones; luego muro de fuego en dos capas `SpriteFusionFireFx` con brillo en el suelo, rastro quemado y chispas a 300 px/s (hasta 440 px). Sigue saltándose y hace 18 de daño una vez.
- **Columnas de fuego** (`scripts/enemies/flame_pillars.gd`, nuevo): aviso de 0.95 s con sello completo (doble aro, radios, anillo de cierre, rombo), brasas y columna de calor punteada; erupción de 0.7 s con columnas altas en dos capas, destello/anillo en el suelo, chispas, sacudida y quemadura. Golpe por huella en `_process`: fuera el error `Can't change this state while flushing queries` de los tweens sobre `CollisionShape2D.disabled`. 3 sitios a −110/0/+110, 22 de daño.
- **Orbes de brasa** (`ember_orb.gd`): cuerpo de 13 filas con halo, estela y guía punteada; `land()` deja el charco en el suelo con `_ground_y_at` (antes podía quedarse flotando a la altura del pecho) y difiere el aterrizaje desde `body_entered` (elimina el aviso de `monitoring`).
- **Charco de brasas** (`ember_puddle.gd`): sello de telegrafía con doble elipse, radios, anillo de cierre y chispas; parche de fuego de 38 px a 1.6 con estallido de ignición.
- **Ráfagas** (`fire_wizard.gd`): parche corto de `SpriteFusionFire` además de las partículas en ataque, repel, fase 2 y muerte. Se conserva la rotación y el balance (orbes 3×32°, 14 de daño; ola 18; columnas 22; cooldowns 5 s / 6.5 s).
- **Arena** (`dungeon_generator.gd`): `_spawn_arena_embers` sin tira `heat` (se veía como una línea punteada naranja flotando sobre la arena); se mantienen chispas y ascuas.
- **Comprobado** con Godot 4.7.2 y capturas antes/después (`_boss_shots/desert_*` vs `firefinal_*`, resumen en `docs/boss-fx-audit.md` y `docs/boss-audit/`); sin errores de script en consola. Falta F5 manual de la pelea completa.
- Docs: `docs/enemies.md`, `docs/fx.md`, `docs/boss-fx-audit.md`. Quedan fuera la quemadura (T-0149) y los scripts antiguos `fire_wall.gd`, `ember_rain.gd`, `fire_columns.gd` (no usados por el kit actual).
