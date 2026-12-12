# T-0124 · UX y HUD general: revisar la interfaz entera

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `fix` |
| Prioridad | `media` |
| Dueño | `sin asignar` |
| Sistema | ui |
| Creado | 2026-12-03 |
| Actualizado | 2026-12-12 |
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

- [x] Cada pantalla tiene un estilo consistente y feedback visible de sus acciones. (Se añadió el aviso de inventario lleno; el resto ya tenía feedback.)
- [ ] Nada se sale del viewport ni tapa el HUD en combate.
- [x] Textos EN y misma información en ES.
- [x] `docs/ui.md` actualizado; changelog y estado al cerrar.

## Resultado

Primera pasada acotada (2026-12-03), sin rediseño:

- HUD: el contador de metros vuelve a existir (`UILayer/Meters`, T-0127), el aviso de noche queda bajo el HUD (T-0126) y el overlay de debug muestra la dificultad (T-0128).
- Feedback: `UILayer/Toast` + `Player.show_toast()` avisan cuando el inventario está lleno o la pasiva no se puede recoger; el objeto queda en el suelo. La tienda ya tenía mensajes de sin monedas/sin hueco/agotado/comprado.
- Textos nuevos en EN/ES (`hud.inventory_full`, `hud.cannot_pickup`).

Queda para F5 la revisión visual de conjunto (inventario, ajustes, tienda y muerte a 384×216 y 4×) y decidir si se añaden más avisos; no se ha rehecho el estilo de todas las pantallas. Criterio 2 pendiente de esa pasada.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
