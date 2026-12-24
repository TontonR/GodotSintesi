# T-0212 - Storm Capacitor: error de instancia liberada en on_update

- **Estado:** `revision`
- **Dueño:** `opencode`
- **Tipo:** `fix`
- **Prioridad:** `alta`
- **Sistema:** inventory / passives
- **Rama:** `fix/storm-charge-freed` (mergeada en `fusion/test-ruben`)
- **Creado:** 2026-12-24
- **Actualizado:** 2026-12-24
- **Relacionado:** T-0199, T-0207

## Problema

En ejecución salía:

```
StormChargePassive.on_update: Trying to assign invalid previously freed instance.
StormChargePassive.gd:91 @ StormChargePassive.on_update()
```

## Causa

`_charges` guarda cargas por id de enemigo. Si un enemigo desaparece sin emitir
`died`, su `StormCharge` hijo se libera y la entrada queda en el diccionario. Las
lecturas tipadas `var charge: StormCharge = _charges.get(...)` fallaban antes de
llegar a `is_instance_valid(charge)`, así que el update no podía limpiar la entrada.

## Cambios

- `scripts/collectables/StormChargePassive.gd`: lecturas de `_charges` sin tipar en
  `on_update`, `_apply_charge`, `_remove_charge` y `_has_charge`; el chequeo
  `is_instance_valid` existente las descarta y borra la entrada.
- `docs/passives.md` actualizado.

## Criterios de aceptación

- [x] Ninguna asignación tipada desde `_charges` antes de validar la instancia.
- [ ] F5: con Storm Capacitor, comprobar que no aparece el error al morir/desaparecer
      enemigos con carga.
- [x] `docs/passives.md`, `changelog.md` y `estado.md` actualizados.

## Resultado

Implementado el 2026-12-24 en la rama `fix/storm-charge-freed`, sin abrir Godot.
Queda el F5 de Ruben.
