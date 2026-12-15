# T-0167 · Borrar el checkout de ACE-Step 1.5 y archivar los scripts

| Campo | Valor |
|---|---|
| Estado | `cerrado` |
| Tipo | `chore` |
| Prioridad | `alta` |
| Dueño | `buffy` |
| Sistema | audio |
| Creado | 2026-12-11 |
| Actualizado | 2026-12-12 |
| Relacionado | T-0158 · T-0160 · T-0162 |

## Petición

> Borrar todo el proyecto de ACE-Step 1.5 y sus relacionados para recuperar GB, salvo que
> haya modificaciones valiosas; si volver a instalarlo no es trivial, no borrarlo y subirlo
> a un repo.

## Contexto

ACE-Step 1.5 se instaló el 2026-12-10 fuera del repo, en
`C:\Users\Usuario\Documents\programacion\personal\ACE-Step-1.5`, para generar la OST. Ocupa
29 GB (`checkpoints` 14 GB de pesos, `.venv` 6,4 GB, `.cache` 8 GB) en un disco al 95 %.
El clon en sí es el upstream público (`github.com/ACE-Step/ACE-Step-1.5`, sin commits
locales), pero **dentro** había dos ficheros sin seguimiento que sólo existían ahí:
`ost_gen.py` (captions, 64 pasos, modelo SFT) y `make_loops.py` (corte por compases,
crossfade, denoise y ganancia estática). Eso es la modificación valiosa.

## Criterios de aceptación

- [x] Los dos scripts quedan versionados en el repo.
- [x] El checkout y sus cachés desaparecen y se recuperan los GB.
- [x] `docs/audio.md` explica dónde viven ahora los scripts y cómo reponer el generador.
- [x] Nada de la OST depende del checkout para reproducirse.

## Resultado

Hecho el 2026-12-11 por `buffy`. Los scripts se copiaron a `tools/ace-step/` (`ost_gen.py`,
`make_loops.py`, sin cambios) y se borró el checkout entero, incluidos `checkpoints`,
`.venv`, `.cache`, `ost_out` y los `api*.log`; antes hubo que matar el servidor
`acestep-api.exe` que mantenía bloqueado `.venv` y el Redis local. **De 53 GB a 82 GB
libres** (29 GB recuperados). La caché de HuggingFace (`~/.cache/huggingface`) sólo tenía
1 KB de referencias, así que no se tocó.

Reponerlo no es trivial (descarga de ~14 GB de pesos en el primer arranque), pero es
repetible y está documentado: clonar el upstream, copiar `tools/ace-step/*.py` junto a
`cli.py` y regenerar desde `docs/ost-prompts.md`. Con eso no hace falta guardar una copia
del checkout.

## Cierre

F5 de Ruben dado por bueno en el cierre en bloque del 2026-12-12 (T-0082). Ticket cerrado.
