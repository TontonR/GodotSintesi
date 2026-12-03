# T-0124 · UX y HUD general: revisar la interfaz entera

| Campo | Valor |
|---|---|
| Estado | `abierto` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | ui |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-03 |
| Relacionado | T-0127 |

## Problema

Ruben: mejorar el UX y el HUD general del juego, sobre todo la interfaz. Hoy hay
parches de varias tandas (HUD de vida/stamina/monedas, rejilla de pasivas 6×10,
inventario con pestañas, menú, ajustes, tienda) y no hay una pasada de conjunto:
sitios donde falta feedback, textos inconsistentes, elementos que se tapan o no
escalan, y controles poco claros.

## Causa / contexto

- Docs de referencia: `docs/ui.md` (HUD, rejilla de pasivas, inventario, menú) y
  `docs/items.md`/`docs/shop.md` para las pantallas de objetos y tienda.
- CanvasLayer 10 para UI, viewport 384×216: cualquier elemento debe seguir legible a
  esa resolución y a 4×.
- Convención EN para textos de UI (ver `AGENTS.md`).

## Plan

1. Listar pantallas y estados (HUD, inventario, pasivas, menú, ajustes, tienda,
   muerte) y anotar qué falta o está roto en cada una.
2. Unificar estilo: tipografía, tamaños, márgenes, colores y espaciado; feedback de
   acciones (comprar, equipar, usar, sin espacio, sin monedas).
3. Revisar navegación con mando/teclado y que las flechas sigan siendo solo de UI.
4. Aplicar por tandas pequeñas, con captura real de cada pantalla.

## Criterios de aceptación

- [ ] Cada pantalla tiene un estilo consistente y feedback visible de sus acciones.
- [ ] Nada se sale del viewport ni tapa el HUD en combate.
- [ ] Textos EN y misma información en ES.
- [ ] `docs/ui.md` actualizado; changelog y estado al cerrar.

## Resultado

Pendiente.
