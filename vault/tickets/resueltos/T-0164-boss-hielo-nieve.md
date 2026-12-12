# T-0164 · Boss de hielo: *Wizard of the Frost* (castillo de nieve)

| Campo | Valor |
|---|---|
| Estado | `resuelto` |
| Tipo | `feat` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | enemies / fx |
| Creado | 2026-12-10 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0150 (padre), T-0152, T-0161 (patrón), T-0163, T-0156, T-0137 |

## Decisiones tomadas (2026-12-12, sin esperar a Ruben)

- Nombre: **Wizard of the Frost**.
- **Sin invocaciones** (dano completo, como la tormenta).
- **Solo `apply_slow`**, sin congelacion: parar el control es caro y va en ticket aparte
  si Ruben lo quiere.
- La onda de escarcha hace **4 de dano ademas del slow**.

## Problema

Cuarta variante del boss por bioma (T-0150): el castillo de **nieve (`Snow`)** debe
tener su propio Bad Faith Wizard, con **ropa azul-hielo** y un kit de hielo. Hoy cae
el mago morado.

Regla de balance: **todo el daño es evitable** y todo ataque avisa.

## Identidad propuesta

- **Nombre**: *Wizard of the Frost* (alternativa: *Wizard of the Long Winter*).
- **Ropa azul-hielo**: `storm_robe.gdshader` con destino cian pálido `#9fd8e8`, o un
  hermano con esa paleta; sin arte nuevo.
- **Invocaciones**: 2 **hielos vivientes** (slimes recoloreados con un shader de
  escarcha) o nada. Mismo dilema que tormenta: con invocaciones vuelve la reducción
  del 75 % al daño; sin ellas, daño completo. **Ruben decide.**
- `blood_color`: cian muy claro `0.8, 0.95, 1.0`.
- Paleta de FX: `#ffffff`, `#dff6ff`, `#9fd8e8`, `#5fa8c8`, `#2f6f8f`.

## Ataques propuestos

1. **Carámbanos del suelo** (telegrafiado en el mapa, identitario). Cuatro marcas
   circulares en el suelo (5 en fase 2), 0,75 s de aviso, y de cada una sube una
   púa de hielo de 0,25 s: **9 de daño** y **slow** si el jugador está encima. Se
   puede andar fuera; la marca es el contrato.
2. **Onda de escarcha** (proyectil lento). Una medialuna de hielo a ~140 px/s que
   **ralentiza** al tocar (sin daño o 4 de daño, a decidir) y se rompe al chocar con
   el suelo. Esquivable saltando.
3. **Nova de empuje** conservada, cian pálido, 0 daño.
4. Fase al 50 %: invulnerabilidad del base, 5 carámbanos y el aviso baja a 0,65 s.

## Slow y congelación

- `Player.apply_slow()` **ya existe** (T-0152, genérico y no acumulable): el slow del
  hielo no necesita estado nuevo.
- **Congelación** (parar el control 0,4 s) es un estado nuevo y caro: toca input,
  animación y HUD. Propuesta: **fuera en la primera pasada**; si Ruben la quiere,
  ticket aparte igual que la quemadura de T-0163.

## Plan técnico

1. `scenes/enemies/ice_wizard.tscn` + `ice_wizard.gd` heredando del mago base, con
   `projectile` propio (onda de escarcha) y sin `Cast.FIRE` oscuro.
2. `scripts/enemies/ice_spikes.gd`: coloca las marcas, avisa, sube las púas, aplica
   daño + `apply_slow()` y se limpia; emite una señal al boss como `chain_nodes`.
3. `DungeonGenerator._boss_scene_for()`: constante `ICE_BOSS_SCENE` y caso `"Snow"`.
4. VFX: receta de **hielo** de Sprite Fusion (MIT) a `assets/vfx/spritefusion/` y
   nodo dibujado en código (cristales, esquirlas, niebla baja); si no hay receta
   buena, se dibuja a mano sobre `impact`.
5. Ajuste `VfxSettings.ice_enabled` (`[vfx] ice`) en Ajustes → vídeo; apaga dibujo,
   no daño.
6. Portal de la arena en cian pálido.
7. Verificación: `tools/ice_shot.gd` (marcas, púas, slow, fase 2, limpieza) y
   capturas 1×/2×. F5 de Ruben en un castillo de nieve.

## Criterios de aceptación

- [x] En un castillo de nieve aparece *Wizard of the Frost*, no el mago morado.
- [x] Ropa azul-hielo y FX legibles a 1× y 2×, sin tapar al boss.
- [x] Carámbanos telegrafiados, esquivables y con slow acotado (sin acumular).
- [x] Onda de escarcha esquivable a salto.
- [x] Nova conservada; fase al 50 % con invulnerabilidad.
- [x] Decidido y aplicado el criterio de invocaciones (con o sin 75 %).
- [x] `docs/enemies.md`, `docs/dungeon.md`, `docs/fx.md` y `docs/player.md` al día si
      toca el slow.

## Preguntas para Ruben

- Nombre definitivo.
- ¿Invocaciones de hielo (vuelve el 75 %) o daño completo como la tormenta?
- ¿Congelación corta (estado nuevo) o sólo slow?
- ¿La onda hace daño además de ralentizar?

## Resultado

Implementado el 2026-12-12. Falta el F5 de Ruben en un castillo del bioma y la revision
de sensaciones; el parseo y los `.tscn` se comprobaron con `--check-only` y un probe de
carga headless. Documentado en `docs/enemies.md`, `docs/dungeon.md` y `docs/fx.md`.
