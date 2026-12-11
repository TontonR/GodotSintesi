# Bóveda de ideas — diseño de OffBeaten Path

_2026-11-06 · `buffy` · fuente: notas de `humano-ruben` (texto pegado sin formato).
Actualizado 2026-11-17: sin skills ni armas, inventario = consumibles + coleccionables._

Este documento reúne **todo el diseño propuesto** en un solo sitio: lo que ya está
hecho, lo que falta y lo que todavía no tiene decisión. No sustituye a `docs/`
(verdad técnica) ni a `vault/tickets/` (trabajo en curso): sirve para decidir **qué
se construye después** y para que otra persona o IA lo retome sin la conversación
original.

## Cómo leerlo

| Estado | Significado |
|---|---|
| `hecho` | Está en `main` y funciona según el código y `docs/`. |
| `parcial` | Existe una pieza, pero no el sistema completo. |
| `idea` | Diseñada y entendible, sin implementar. |
| `por definir` | La nota no alcanza para implementar: falta una decisión de diseño. |
| `por buscar` | No hay ni diseño cerrado ni assets: hay que explorar. |

- Estados comprobados contra el código de `main` el **2026-11-06**. Si este documento
  y el código discrepan, gana el código y se corrige aquí.
- Nombres, cifras y calidades se mantienen como los escribió Ruben. Cuando el balance
  implementado cambia una cifra, se anota en la columna de estado/notas.
- `—` = dato que falta en la nota original.
- La tabla original tenía una columna **`Imagen (ruta)`** que quedó vacía en todas las
  filas. Los objetos implementados usan iconos provisionales de 16×16 en
  `assets/items/iconos/`; el resto no tiene icono asignado.
- El encabezado original puntuaba Personaje, Enemigos, De/buffs y Objetos con un "2"
  sin definir la escala, así que **no** se usa como prioridad.

## 1. Personaje

| Idea | Estado | Dónde / notas |
|---|---|---|
| 3 tajos diferentes | `hecho` | Combo `attack_1`/`attack_2`/`attack_3` con clic izquierdo y ventana de 0,35 s (`scripts/player.gd`). |
| 1 estocada | `hecho`, por confirmar | No hay acción aparte: el 3.er golpe (`attack_3`) lleva una hitbox mucho mayor (`AttackHitbox3`, 71×48 px). Confirmar si "estocada" es ese tercer golpe o falta una tecla propia. |
| Escudo | `hecho` | Guardia con clic derecho o E (coste 15 + 20/s), parry de 0,2 s con enfriamiento y devolución de stamina. Ver `docs/player.md`. |

No hay ataque a distancia ni magia para el jugador en el diseño actual.

## 2. Enemigos

| Enemigo | Zona del diseño | Estado | Notas |
|---|---|---|---|
| Ogro | Bosque | `hecho` | `scenes/enemies/orc.tscn`; en código se llama orco. Melee. |
| Lobo | Bosque | `hecho` | `werewolf.tscn`; merodea, embiste y cada 2 embestidas salta con daño doble. |
| Rana (sapo mutante) | Bosque | `hecho` | `mutant_toad.tscn`; salta y cada 3 aterrizajes lanza 3 proyectiles destructibles. |
| Arquero | Bosque | `hecho` | `archer.tscn`; dispara flechas. **Sin pasivas propias todavía.** |
| Esqueleto | Desierto | `hecho` | `skeleton.tscn`; hoy aparece en Nieve, no en Desierto. |
| Slime | Bosque | `hecho` | `slime.tscn`; añadido con el trabajo del compañero. |
| Momia | Desierto | `por buscar` | Sin escena, script ni assets. |
| Fantasma | Cementerio | `hecho`, aparcado | `ghost.tscn`; se teletransporta y es invulnerable durante el TP. |
| Demonio | Cementerio | `hecho`, aparcado | `demon.tscn`; vuela y escupe fuego. Si le paran el chorro, queda aturdido. |

Notas de verificación:

- **Aparcado no significa desactivado.** `WorldGenerator.DISABLED_ENEMY_SCENES` nombra
  fantasma y demonio, pero la constante **no se usa** y `pradera.tres` /
  `bosque_rojo.tres` todavía los listan. Hay que comprobar en F5 si aparecen y
  arreglarlo antes de dar por cerrada la lista de enemigos activos.
- Todos los enemigos del compañero están escalados ×2; el slime, ×1,2.
- El reparto actual por bioma no coincide con el diseño: Pradera mezcla orco y
  fantasma; Bosque rojo, lobo/sapo/demonio; Nieve, esqueleto/arquero/lobo. El diseño
  pide ogro/lobo/rana en el bosque y deja esqueleto y momia para el desierto.

## 3. Efectos y estados

No existe un sistema común de efectos. Lo único implementado es la nube de veneno de
los túberculos y el aturdimiento del demonio; todo lo demás es diseño y depende de
que se cree ese sistema.

### 3.1 Daño en el tiempo (DOT)

| Efecto | Regla de diseño | Estado | Dudas abiertas |
|---|---|---|---|
| Veneno | DOT puro, sin efecto extra. Si el enemigo muere envenenado, el veneno se propaga a los cercanos. | `parcial` | `poison_cloud.gd` hace 2 de daño cada 0,5 s en 44 px durante 4 s, pero no hay DOT sobre el enemigo ni propagación al morir. Falta radio/duración de la propagación. |
| Quemadura | DOT que se acumula en el enemigo. | `hecho` | Máximo 5 quemaduras normales; no se propaga al morir. `EnemyBase.apply_burn()`. |
| Pena | Quemadura especial, un 25 % más fuerte que la base. **No** cuenta para el límite de quemaduras normales. | `hecho` | Umbral ">3"; una sola Pena activa a la vez (`PenaPassive`). |
| Sangrado | Daño verdadero (ignora defensa) + un porcentaje de la vida actual. | `idea` | ¿Porcentaje por tick, por golpe o al moverse? ¿Cada cuánto? ¿Tope? |
| Alma en pena | Mientras el enemigo tenga una quemadura, tus golpes hacen +10 % de daño. | `hecho` | Aplicado a golpes del jugador; los ticks de DOT no se multiplican (`AlmaPenaPassive`). |

### 3.2 Estados y control

| Efecto | Regla de diseño | Estado | Dudas abiertas |
|---|---|---|---|
| Blind | Los ataques pueden fallar. Si lo recibe el jugador, la pantalla se oscurece un poco. | `idea` | ¿Probabilidad? ¿Solo ataques básicos o también proyectiles? ¿Cuánto oscurece? |
| Electrocutado | Al atacar al primer enemigo, este recibe 2 stacks de "superconductor". Los enemigos muy cercanos que reciben daño de superconductor conducen 1 stack a otro enemigo y se quedan con otro; la cadena no tiene límite. El superconductor hace un 5 % del daño base. | `idea` | ¿Qué aplica el estado? ¿Radio de la cadena? ¿Los stacks suman daño? |
| CC (control) | Empujes y aturdimiento. | `parcial` | Hay `knockback`, `knockup` y el aturdimiento del demonio (5 s o 3 golpes), pero no un estado "aturdido" reutilizable. |
| Inmovilizar | No puedes moverte, pero sí atacar o usar objetos. | `idea` | ¿Aplica a jugador y enemigos? Al inmovilizado, ¿se le puede empujar? |
| Rabia | Más daño, pero con fuego amigo. | `idea` | ¿Es buff del jugador o de un enemigo? ¿El fuego amigo daña a otros enemigos? |
| Inmune | Inmune a los efectos especiales; el daño normal sí entra. | `idea` | ¿Temporal o permanente? ¿A todos los DOT y CC o solo a algunos? |
| Invulnerable | Inmune a todo el daño. | `parcial` | Existen la inmortalidad de debug (KP5) y el TP del fantasma, pero no es un estado de diseño del jugador. |
| Vortex | Atrae a los enemigos y tiene propiedades de knock-up. | `idea` | Radio, duración y si también afecta al jugador. |

Reglas transversales que faltan por decidir: cómo se acumulan y refrescan los
efectos, quién puede aplicarlos (jugador, enemigos u objetos), si hay resistencias e
inmunidades por enemigo, y si los efectos activos se muestran en el HUD.

## 4. Objetos e inventario

### 4.1 Estructura (decidida 2026-11-17)

Solo hay **dos tipos de objeto**. Ni skills ni armas: nunca las habrá.

| Tipo | Dónde | Regla |
|---|---|---|
| **Consumible** | Huecos 1, 2, 3 (teclas `1`/`2`/`3`); se pueden **obtener más huecos** | Se gasta al usarlo. Curación, estamina, buffs temporales… |
| **Coleccionable** | `PlayerPassives`, en la rejilla paginada del HUD | No ocupa hueco. Da una **habilidad pasiva**, siempre activa o bajo condición |

Ejemplos: el **taparrabos** es un coleccionable siempre activo (+10 de estamina);
las garras de lobo solo actúan por debajo del 30 % de vida. En código se les sigue
llamando *pasivas* (`PassiveItems`), el nombre de diseño es **coleccionable**.

Queda por definir solo la ampliación de huecos: cuántos y cómo se obtienen.

### 4.2 Coleccionables por enemigo (pasivas en código)

17 de las 32 ideas de la tabla están implementadas y ya entran en el `item_drops` de la
escena del enemigo correspondiente, cada una con su probabilidad. Las calidades
implementadas son `Normal` y `Raro`; `Épico` y `Mítico` del diseño **no existen todavía**
en `Items`.

**Ogro** — las cinco implementadas y en su pool de drop:

| Objeto | Efecto | Calidad | Estado / notas |
|---|---|---|---|
| Tapoarrabos | +10 de estamina base | Normal | `hecho` |
| Maza | +1 de ataque | Normal | `hecho`; implementado con +2 por balance (T-0020). |
| Uña de ogro | +5 de velocidad | Normal | `hecho` (`una_ogro.tres`). |
| Colgante de hierro (forma de corazón) | +25 de vida máxima; no cura | Normal | `hecho` |
| Piedra con oro | +5 % de probabilidad de monedas al matar | Raro | `hecho`; implementado con +10 % (T-0020). |

**Lobo** — las cuatro implementadas y en su pool:

| Objeto | Efecto | Calidad | Estado / notas |
|---|---|---|---|
| Piel de lobo | +15 de vida base y +5 de estamina base | Normal | `hecho` |
| Colmillo de lobo | +2 de ataque | Normal | `hecho`; implementado con +3 (T-0020). |
| Garras de lobo | Con menos del 30 % de vida, +20 % de ataque | Normal | `hecho` (×1,2 mientras dure). |
| ADN de hombre lobo | De noche, +15 % de ataque y +15 % de velocidad | Raro | `hecho` (×1,15 de noche). |

**Rana** — las cuatro implementadas y en su pool:

| Objeto | Efecto | Calidad | Estado / notas |
|---|---|---|---|
| Saliva de rana | Al terminar el combo, lanza un proyectil de saliva hacia delante: 25 % del daño base y atraviesa todo | — | `hecho`; en código salta en el 3.er golpe, no al cortar el combo. |
| Lengua de rana | Al golpear a un enemigo, le bajas la velocidad | — | `hecho` (×0,5 durante 3 s). |
| Burbuja de rana | Al terminar el combo, lanza 3 proyectiles de saliva en abanico: 15 % del daño base y atraviesan todo | — | `hecho` |
| Túberculos cutáneos | Al recibir daño, generas una nube de veneno | Raro | `hecho`; nube de 44 px, 2 de daño cada 0,5 s durante 4 s. |

**Slime** — las cuatro implementadas y en su pool:

| Objeto | Efecto | Calidad | Estado / notas |
|---|---|---|---|
| Moco | Sueltas partículas de moco permanentemente | Normal | `hecho`; cada nivel da +0,5 de defensa plana. |
| Poción de mocos | Aumenta el salto durante 60 s (consumible) y sueltas partículas de moco | Normal | `hecho`; salto ×1,3 y +1 nivel de moco. |
| Moco compacto | Generas moco permanentemente; cuantas más partículas, más defensa | Normal | `hecho` (+1 nivel de moco). |
| Corazón mucosil | Duplicas las partículas de moco | Raro | `hecho`; dobla el nivel de moco. |

**Arquero** — implementada; `vault/pasivas/arquero.md` actualizado:

| Objeto | Efecto | Calidad | Estado / notas |
|---|---|---|---|
| Arco básico | El primer enemigo que golpeas en melee queda fijado; el arco le dispara una flecha de 5 de daño cada 3 s hasta que muera. Golpear a otro enemigo cambia el objetivo | — | `hecho`; `arco_basico`, `player_arrow.tscn`. |
| Capa de caza | +10 de vida y +5 de estamina máxima | — | `hecho`; `capa_caza`, confirmado máximo, no regeneración. |
| Maestría a distancia | +15 % de daño con proyectiles al impactar fuera del alcance (`attack_range`) del enemigo | — | `hecho`; `maestria_distancia`. |
| Fuerza del bosque | Cada 7 s sueltas una rata de 8 s que corre por el suelo hasta el enemigo más cercano y le pega una vez (5 % del ATK + 3) antes de ir a por el siguiente; todos los pelajes valen igual y la rata blanca tiene 1 % de soltar oro | — | `hecho` (reescrito 2026-12-11); `fuerza_bosque`. |

**Esqueleto** — implementada:

| Objeto | Efecto | Calidad | Estado / notas |
|---|---|---|---|
| Mangual | +2 de ataque | — | `hecho`; `mangual`. |
| Venganza | Al quedarte sin estamina, 20 s con 20 % de probabilidad de crítico; se pierde al superar el 75 % de estamina | — | `hecho`; `venganza`. |
| Cráneo | −20 de vida máxima; al recibir daño reflejas el 5 % de tu vida actual por golpe | — | `hecho`; `craneo`; el 5 % es de vida actual y cada golpe cuenta. |
| Fragmento | Parece que no hace nada; quizá al obtenerlo 5 veces haga algo | — | `por definir`; no se crea. |

**Fantasma** — implementada. La nota marca varias como `cons`; se interpreta
como **consumible**:

| Objeto | Efecto | Calidad | Estado / notas |
|---|---|---|---|
| Capa de inv | Consumible: esquivas el siguiente ataque recibido dentro de una ventana de 2 s | — | `hecho`; `capa_inv`. |
| Teleport | Consumible: te teletransportas 96 px hacia delante con 0.6 s de casteo | — | `hecho`; `teleport`; se detiene ante una pared. |
| Códice del bromista | Tras cada salto (máximo 3), tu siguiente ataque lanza un proyectil por salto (5 % del ataque); cada impacto da +5 % de velocidad de movimiento durante 3 s, hasta +15 % | — | `hecho`; `codice_bromista`. |
| Alma en pena | El daño de veneno, quemadura y similares hace que el enemigo reciba un 10 % más de daño de todas las fuentes | — | `hecho`; `alma_pena`, usa `EnemyBase.has_dot()` para los golpes del jugador. |

**Demonio** — implementada; usa el sistema de quemadura de `EnemyBase`:

| Objeto | Efecto | Calidad | Estado / notas |
|---|---|---|---|
| Cadena perpetua | Consumible: quemas al siguiente enemigo que te golpee; si ya está quemado, lo inmovilizas 2 s | — | `hecho`; `cadena_perpetua`, 20 s armado. |
| Cenizas de sufrimiento | Cada ataque aplica una quemadura del 20 % de tu ataque por segundo (mínimo 1 dps) durante 5 s; se acumula hasta 5 quemaduras activas | — | `hecho`; `cenizas_sufrimiento`, `fx.burn_tick()`. |
| Pena | Si el enemigo tiene más de 3 quemaduras, sufre Pena: una quemadura un 25 % más fuerte que la base, especial y fuera del conteo normal | — | `hecho`; `pena`. |

Fuera de esta tabla siguen existiendo los objetos antiguos del compañero y de T-0017
(amuleto de ataque, armaduras, pociones, `vampirismo`, `espinas`, `codicia`…). Están
en el debug, pero no en el diseño de arriba ni en el loot: decidir si se conservan.

## 5. Tienda y estructuras

**Estado: `idea`.** No hay código de tienda, moneda de tienda ni sistema de
estructuras. Las monedas actuales (`current_coins`) son el único candidato a moneda.

Diseño tal como está escrito:

1. La **primera tienda** aparece a una distancia fija (X por definir).
2. Después, las tiendas aparecen de forma aleatoria con una **distancia mínima**
   respecto a la anterior.
3. Como máximo hay **una tienda por zona**.
4. Una tienda por zona **no está asegurada**; la excepción sería la zona siguiente.
   La frase original ("no es asegurado a menos que sea a la siguiente zona") es
   ambigua: falta aclarar si la tienda de la zona siguiente sí está garantizada.
5. La tienda es una **zona segura**: los enemigos se quedan parados en su animación
   actual, sin atacar.
6. Surtido: probabilidad fija de tener **3 objetos**, con un **máximo de 5**.
7. "Solo uno puede ser de categoría: común, raro, épico o mítico" admite dos lecturas:
   un objeto de cada rareza, o un único objeto de rareza alta. **Por definir.**

Faltan además: precios, si se puede comprar varias veces, qué pasa al salir de la
zona segura y si hay más estructuras aparte de la tienda (la nota solo dice
"¿Estructuras?").

### 5.1 Estructuras por chunk (decidido 2026-11-18)

**Estado: `parcial`.** El prototipo (`T-0074`) ya coloca estructuras decididas por
semilla; solo existen los tipos "sprite" (placeholder) y "escena". Tienda real,
bloques rompibles y mazmorra no existen.

Reglas de aparición:

1. El pipeline de un chunk es: **1 terreno → 2 bioma → 3 decoración → 4 estructuras →
   5 enemigos y monedas**. Las estructuras son decoración grande y no bloquean el paso
   (sin colisión en el prototipo).
2. Cada bioma lista sus estructuras y **una probabilidad por estructura**.
3. Se hace **una tirada independiente por estructura** y chunk: un chunk puede no tener
   ninguna o tener todas las del bioma; **nunca dos de la misma**, porque hay una sola
   tirada por tipo.
4. Las probabilidades no tienen que sumar 1; son independientes (dos al 50 % pueden salir
   las dos).

Ejemplo (inventado, sirve de forma, no de contenido):

| Pradera | Prob. | Bosque rojo | Prob. |
|---|---|---|---|
| Tienda de campaña | 40 % | Tienda de campaña | 35 % |
| Tienda ambulante | 15 % | Tienda ambulante | 15 % |
| Ruinas | 10 % | Ruinas | 15 % |
| Torre | 5 % | Cueva | 2 % |

Tipos de estructura:

- **Simple / sprite único.** Un sprite y ya (una tienda de campaña). Puede llevar
  opcionales alrededor: enemigos exclusivos al spawnear o un objeto exclusivo tirado en
  el suelo desde su propia loot table. Nada complejo.
  Dificultad: **baja**. Estimación: **~1 h** base (10 min el sistema, luego ~20–30 min por
  estructura con sus extras).
- **Generación a bloques / complejo.** Tiles que dan forma a la estructura (ruinas de
  ladrillo roto). Puede contener **bloques especiales rompibles** que sueltan loot, o
  combinar con estructuras simples dentro. Dificultad: **media**. Estimación:
  **4–8 h** (lo único nuevo: tiles rompibles con vida, drop y "ya roto" persistido, más el
  encaje del patrón con el terreno de ±1 escalón; estampar el patrón es copiar el pipeline
  del decor).
- **Explorable.** Pocas y exclusivas: se "entra dentro" y se genera una mazmorra
  procedural con sus propios enemigos y reglas de generación (p. ej. castillo por pisos).
  Al final, un **boss** con objetos exclusivos y/u objetos rotos (todo o casi todo el
  loot). Dificultad: **muy alta**. Estimación: **15–30 h** (generador de interiores 5–8,
entrada/salida y transición 3–4, reglas y persistencia por piso 3–5, boss y arena 2–3,
loot exclusivo 2–3, balance y F5 3–5). El rango alto solo si F5 descubre algo estructural
(guardado por piso, ciclo de vida del segundo mundo).

Orden recomendado: **tipo 2 primero** (desbloquea el arte de estructuras y el 3 se apoya en
él); el tipo 1 se resuelve casi de paso. Calendario, tickets y reparto hasta el 2026-12-11:
[`planning-estructuras.md`](planning-estructuras.md).


## 6. Biomas

| Bioma | Rol | Enemigos del diseño | Gimmick | Estado |
|---|---|---|---|---|
| Bosque (Pradera en código) | Zona inicial | Ogro, hombre lobo, sapo mutante | Nada especial | `hecho` como bioma; la composición actual (orco + fantasma) no coincide. |
| Bosque rojo | Inicial-medio | Ogro, hombre lobo, sapo mutante | Nada especial; es una variante de color con relieve más marcado | `hecho`; hoy tiene lobo, sapo y demonio. |
| Desierto | Medio | Esqueletos y momia, con efectos de fuego más probables | Arenas movedizas, filtro de desierto, idea de deshidratación que se cura rompiendo cactus | `idea`; no existe el bioma, ni la momia, ni el sistema de fuego. |
| Zona nevada | — | Enemigos con efectos de frío más probables | Hielo resbaladizo, nieve constante, idea de congelación que se evita con antorchas | `parcial`; el bioma y los copos existen, pero no el hielo, el frío ni las antorchas. |
| Cementerio | — | Mayoría de fantasmas, teletransporte y quizá más de una vida por enemigo; muchos DOT | Sin definir | `idea`; no existe el bioma. Fantasma y demonio están aparcados. |

Notas:

- La nota del bioma nevado dice "objetos con elemento fuego más probable", pero por
  contexto debería ser **frío**. Confirmar.
- El desierto y el cementerio no existen como recursos `Biome`; el generador solo
  tiene `pradera.tres`, `bosque_rojo.tres` y `nieve.tres`.
- "Bosque" y "Bosque rojo" figuran los dos como zona inicial. El reparto de pesos
  actual es 0,55 / 0,3 / 0,2.

## 7. Decisiones pendientes

Sistemas:

1. ¿Un único sistema de efectos para jugador y enemigos, o los efectos solo los
   aplican los enemigos al jugador?
2. ¿Cómo se acumulan y refrescan los stacks? ¿Hay límite por efecto?
3. ¿Los efectos activos se muestran en el HUD con icono y contador?
4. ¿"Rabia", "Vortex", "Inmune" e "Invulnerable" son estados del jugador, de los
   enemigos o efectos de objetos?
5. ¿BLIND afecta solo a ataques básicos o también a proyectiles?
6. Superconductor: ¿qué lo aplica, cuál es el radio de la cadena y cuánto suma cada
   stack?
7. Sangrado: ¿porcentaje de vida actual por tick? ¿Cada cuánto? ¿Ignora defensa?
8. ¿Inmune e invulnerable son temporales? ¿Qué fuentes los otorgan?

Contenido:

9. ¿La momia es el enemigo principal del desierto? ¿Qué mecánica la distingue?
10. ¿Se recuperan fantasma y demonio para el cementerio? ¿Se arregla antes la
    constante `DISABLED_ENEMY_SCENES`, que hoy no se usa?
11. ¿El cementerio necesita enemigos con "más de una vida"? ¿Cómo se representa?
12. ¿El slime entra en la lista oficial de enemigos?
13. ¿Se implementan las cuatro pasivas del arquero tal cual? Falta la calidad de
    todas y el efecto exacto de dos.

Inventario:

14. ~~¿Se cambia el inventario de 5 huecos (2 skills + 3 consumibles) por 2
    consumibles + 3 armas mejorables?~~ Resuelto: consumibles en 1/2/3 (ampliables) y
    coleccionables fuera de la UI. Sin armas ni skills.
15. ¿Cuántos huecos extra se pueden obtener y con qué (monedas, hito, zona)?
16. ¿Los coleccionables se ocultan de la UI o se quedan en la rejilla actual?

Tienda:

17. ¿Qué moneda usa, ¿qué moneda usa, qué precios tiene y se puede comprar más de una vez?
18. Tienda: ¿"una por zona, no asegurada salvo la siguiente" significa que la
    primera es fija y luego hay como máximo una por zona?
19. Tienda: ¿el surtido es un objeto de cada rareza o un único objeto de rareza alta?
20. ¿Hay más estructuras además de la tienda?

Mundo:

21. ¿Hidratación, calor y frío son barras nuevas o modificadores de stamina?
22. ¿Arenas movedizas e hielo resbaladizo son tiles con física o hazards con daño?
23. ¿El "filtro México" del desierto es post-proceso de pantalla, tinte o assets?

## 8. Trazabilidad

| Dónde | Qué aporta |
|---|---|
| `docs/player.md` | Combo, guardia, parry y estadísticas implementadas. |
| `docs/enemies.md` | Enemigos activos, IA por tipo y estado de los voladores. |
| `docs/items.md` | Inventario, pasivas implementadas y reglas de drop. |
| `docs/world.md` | Biomas, generación y partículas de ambiente. |
| `docs/fx.md` | Efectos visuales ya existentes (chispas, sangre, parry, daño). |
| `vault/pasivas/` | Tabla por enemigo del loot implementado; `arquero.md` sigue vacío. |
| `vault/tickets/` | T-0001 (enemigos del compañero), T-0007 (pulido), T-0008 (biomas), T-0019/T-0020 (loot y balance), T-0031/T-0032 (stats). |

Este documento no abre tickets: cada idea que se apruebe debe pasar a
`vault/roadmap.md` con su ticket antes de tocar código.
