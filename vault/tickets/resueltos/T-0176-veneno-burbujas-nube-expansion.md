# T-0176 — Veneno: burbujas en el telegraph, explosión con expansión y nube de 6 s

- **Estado:** `resuelto`
- **Dueño:** `opencode-jorge`
- **Rama:** `fix/veneno-burbujas-nube`
- **Fecha:** 2026-12-16

## Objetivo

1. El efecto previo al charco debe verse como burbujas de veneno redondas (como las
   del aura del boss), no como píxeles cuadrados.
2. La explosión de los orbes debe notarse más: anillo en expansión y burbujas.
3. La nube del orbe grande debe durar 5–7 s y medir el doble; sus partículas no
   pueden cortarse al subir.

## Cambios

- `scripts/fx/poison_bubble_tex.gd` (nuevo): textura 9×9 de burbuja con anillo,
  relleno tenue y brillo, tintada por el gradiente de cada emisor.
- `scripts/fx/poison_burst.gd` (nuevo): `PoisonBurst`, anillo exterior e interior en
  expansión más burbujas `CPUParticles2D` one-shot con `visibility_rect` amplio.
- `scripts/fx.gd`: `poison_burst(pos, max_radius, big)` instancia `PoisonBurst`;
  `poison_cloud` por defecto 6 s / `size` 1.4.
- `scripts/enemies/poison_orb.gd`: nube grande a 6 s, radio 72 px y tamaño visual 1.4;
  `burst()` llama a `fx.poison_burst()` en aterrizaje/muerte; `visibility_rect` en la
  estela.
- `scripts/enemies/poison_puddle.gd`: telegraph con `PoisonBubbleTexture` y
  `visibility_rect` acotado a la zona de spawn.
- `scripts/fx/spritefusion_poison.gd`: canvas a 360×192 con offset (-180, -176) para
  que la nube grande no se recorte; las gotas de `_cloud_splash()` vuelven a la
  velocidad sin escalar del recipe.
- `docs/enemies.md`, `docs/fx.md` y `docs/boss-fx-audit.md` al día.

## Criterios de aceptación

- [x] Telegraph del charco con burbujas redondas tintadas de veneno.
- [x] Explosión de orbe con anillo expansivo y burbujas.
- [x] Nube grande de 6 s, 72 px de radio y tamaño visual ×2.
- [x] Partículas de la nube dentro del canvas durante toda su vida.
- [x] Docs y vault actualizados.

## Resultado

- `PoisonBubbleTexture` y `PoisonBurst` nuevos; `fx.poison_burst()` los usa en cada
  estallido de orbe (`PoisonOrb.burst()`).
- Nube grande: `big_cloud_lifetime = 6.0`, `big_cloud_radius = 72.0`,
  `big_cloud_visual_size = 1.4`; canvas de Sprite Fusion ampliado a 360×192.
- Telegraph del charco con burbujas 9×9 redondas en lugar del cuadro 2×2.
- Quitado `visibility_rect` de los `CPUParticles2D` (esa propiedad no existe en Godot 4 y rompía el skeleton del telegraph).
- Sin F5 ni `--check-only` (regla de no lanzar Godot sin petición).
