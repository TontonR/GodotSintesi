# T-0197 - Rayos del mago de tormenta más difíciles y cadena de cargas tras los rayos

- **Estado:** `resuelto`
- **Dueño:** `buffy`
- **Rama:** `feat/rayos-cadena`
- **Fecha:** 2026-12-18
- **Relacionado:** T-0187 (tres rayos), T-0192 (la cadena daña por los arcos), T-0194 (nube), T-0195 (dash)

## Objetivo

Ruben: la invocación de 3 rayos es demasiado fácil de esquivar; que guarde una
posición del jugador bastante más posterior. Además, que cada rayo al impactar deje
en el suelo una "carga de electricidad" (los puntos de la cadena) y que, cuando
acaben los rayos, los puntos se conecten para crear una cadena entre las cargas.

## Cambios

- `scripts/enemies/electric_wizard.gd`: `strike_telegraph` y
  `strike_telegraph_phase_two` bajan de 1.0 a 0.35 s. `_spawn_strike()` espera
  `FIRST_BOLT_TIME - warning` antes del primer aro para que los rayos sigan cayendo a
  1.0, 1.5 y 2.0 s desde el pick; la posición del jugador se guarda solo 0.35 s antes
  de cada rayo (los aros salen a 0.65, 1.15 y 1.65 s). `_on_strike_struck()` lleva la
  cuenta de rayos caídos, crea una `ChainNodes` en modo live y le añade una carga en el
  punto de impacto; con el tercer rayo llama a `connect_chain()`.
- `scripts/enemies/chain_nodes.gd`: modo live `setup_live()`, `add_charge(point)` y
  `connect_chain()`. Antes de conectar solo se dibujan las cargas (aro, chispas y
  núcleo); al conectar se lanzan los arcos y el aviso de `telegraph_time` con descarga
  normal (spots + arcos). Cargas a menos de 12 px comparten punto.
- Docs (`enemies`, `fx`) y vault al día.

## Resultado

- Los rayos caen en las mismas horas (1.0, 1.5, 2.0 s desde el pick) pero el aro avisa
  solo 0.35 s: mucho menos margen para salir.
- Cada rayo deja una carga visible; la cadena se forma con las 3 al caer el último rayo,
  avisa 0.7 s y descarga 9 por spot o arco.
- Sin F5 (no se ejecutó Godot). Pendiente: en un castillo de bosque rojo, ver que el aro
  de 0.35 s cuesta más de esquivar y que tras los tres rayos quedan 3 cargas que se
  conectan y descargan.
